//
//  AudioPlayer.swift
//  ShaderInitiation
//
//  Original playback code in ViewController.swift
//  Created by adrien on 9/17/17.
//  Copyright © 2017 Adrien Coye de Brunelis. All rights reserved.
//

import AVFoundation

enum AudioAnalysis: String {
  case fft, averagePower
}

@MainActor
final class AudioPlayer {
  private var player: AVAudioPlayer?
  private var levels = FilteredData()
  private var analysis = AudioAnalysis.fft
  private var fft: FFT?
  private var channel: PCMChannel?

  func start() throws {
    guard player?.isPlaying != true else { return }
    guard let url = Bundle.main.url(forResource: "bensound-epic", withExtension: "mp3") else {
      throw CocoaError(.fileNoSuchFile)
    }
    try start(track: AVAudioPlayer(contentsOf: url))
  }

  func start(track: AVAudioPlayer) throws {
    stop()
    track.numberOfLoops = -1
    track.isMeteringEnabled = true
    guard track.play() else { throw PlaybackError.cannotPlay }
    player = track
  }

  // Both modes follow the same playback clock. Decode channel zero only when FFT is requested.
  func select(_ mode: AudioAnalysis) async throws {
    guard let player else { return }
    analysis = mode
    levels = FilteredData()
    if mode == .fft && channel == nil {
      guard let url = player.url else { throw CocoaError(.fileNoSuchFile) }
      let decoded = try await PCMChannel.decode(url)
      try Task.checkCancellation()
      guard self.player === player, analysis == .fft else { return }
      fft = try FFT()
      channel = decoded
    }
  }

  func stop() {
    player?.stop()
    player = nil
    analysis = .fft
    channel = nil
    fft = nil
    levels = FilteredData()
  }

  func snapshot() -> AudioSnapshot {
    guard let player, player.isPlaying else { return .silence }
    switch analysis {
    case .averagePower:
      player.updateMeters()
      return levels.update(decibels: player.averagePower(forChannel: 0))
    case .fft:
      guard let channel, let result = fft?.perform(samples: channel.window(at: player.currentTime))
      else { return .silence }
      return levels.update(magnitudes: result.magnitudes, power: result.power)
    }
  }

  private enum PlaybackError: LocalizedError {
    case cannotPlay

    var errorDescription: String? { "Unable to start music playback." }
  }
}

// Keep decoding off the render thread and avoid sharing mutable buffers with an audio tap.
struct PCMChannel: Sendable {
  let samples: [Float]
  let sampleRate: Double

  static func decode(_ url: URL) async throws -> PCMChannel {
    let file = try AVAudioFile(forReading: url)
    guard let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 16384),
      let channel = buffer.floatChannelData?[0]
    else { throw CocoaError(.fileReadCorruptFile) }
    var samples = [Float]()
    samples.reserveCapacity(Int(file.length))
    while file.framePosition < file.length {
      try Task.checkCancellation()
      let remaining = file.length - file.framePosition
      let count = AVAudioFrameCount(min(remaining, AVAudioFramePosition(buffer.frameCapacity)))
      try file.read(into: buffer, frameCount: count)
      guard buffer.frameLength > 0 else { break }
      samples.append(
        contentsOf: UnsafeBufferPointer(start: channel, count: Int(buffer.frameLength)))
      if buffer.frameLength < count { break }
    }
    guard samples.count >= FFT.sampleCount else { throw CocoaError(.fileReadCorruptFile) }
    return PCMChannel(samples: samples, sampleRate: file.processingFormat.sampleRate)
  }

  func window(at time: TimeInterval) -> [Float] {
    let start = Int(max(0, time) * sampleRate) % samples.count
    let end = min(start + FFT.sampleCount, samples.count)
    var window = Array(samples[start..<end])
    // Continue into the next loop when the last window straddles the track boundary.
    window.append(contentsOf: samples.prefix(FFT.sampleCount - window.count))
    return window
  }
}

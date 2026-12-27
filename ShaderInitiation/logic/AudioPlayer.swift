//
//  AudioPlayer.swift
//  ShaderInitiation
//
//  Original playback code in ViewController.swift
//  Created by adrien on 9/17/17.
//  Copyright © 2017 Adrien Coye de Brunelis. All rights reserved.
//

import AVFoundation

@MainActor
final class AudioPlayer {
  private var player: AVAudioPlayer?
  private var levels = FilteredData()

  func start() throws {
    guard player?.isPlaying != true else { return }
    guard let url = Bundle.main.url(forResource: "bensound-epic", withExtension: "mp3") else {
      throw CocoaError(.fileNoSuchFile)
    }

    let track = try AVAudioPlayer(contentsOf: url)
    track.numberOfLoops = -1
    track.isMeteringEnabled = true
    guard track.play() else { throw PlaybackError.cannotPlay }
    player = track
  }

  func stop() {
    player?.stop()
    player = nil
    levels = FilteredData()
  }

  // Sample on the main actor once per frame to avoid sharing state with an audio callback.
  func snapshot() -> AudioSnapshot {
    guard let player, player.isPlaying else { return .silence }
    player.updateMeters()
    return levels.update(decibels: player.averagePower(forChannel: 0))
  }

  private enum PlaybackError: LocalizedError {
    case cannotPlay

    var errorDescription: String? { "Unable to start music playback." }
  }
}

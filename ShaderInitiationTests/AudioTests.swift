//
//  AudioTests.swift
//  ShaderInitiationTests
//
//  Tests for Adrien Coye de Brunélis’s shader classroom.
//

import AVFoundation
import Testing

@testable import ShaderInitiation

struct AudioTests {
  @Test
  func bundledTrackDecodes() throws {
    let url = try #require(Bundle.main.url(forResource: "bensound-epic", withExtension: "mp3"))
    let file = try AVAudioFile(forReading: url)
    let buffer = try #require(
      AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 1024))
    try file.read(into: buffer)
    #expect(buffer.frameLength > 0)
  }

  @Test @MainActor
  func playbackIsOptIn() {
    let player = AudioPlayer()
    #expect(player.snapshot() == .silence)
    player.stop()
    #expect(player.snapshot() == .silence)
  }

  @Test
  func metersConvertDecibelsAndSmoothAmplitude() {
    var levels = FilteredData()
    #expect(levels.update(decibels: -160) == .silence)

    let onset = levels.update(decibels: -20)
    #expect(abs(onset.beat - 0.1) < 0.00001)
    #expect(abs(onset.rms - 0.02) < 0.00001)
    #expect(onset.vrms == SIMD4(onset.rms / 4, 0, 0, 0))

    let steady = levels.update(decibels: -20)
    #expect(steady.beat == 0)
    #expect(abs(steady.rms - 0.036) < 0.00001)
  }

  @Test
  func historyPropagatesToEachShaderLaneEveryFourFrames() {
    var levels = FilteredData()
    let onset = levels.update(decibels: 0)
    for lane in 1...3 {
      for _ in 1...3 {
        #expect(levels.update(decibels: -160).vrms[lane] == 0)
      }
      #expect(levels.update(decibels: -160).vrms[lane] == onset.vrms.x)
    }
  }
}

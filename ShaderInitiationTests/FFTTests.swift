//
//  FFTTests.swift
//  ShaderInitiationTests
//
//  Tests for Adrien Coye de Brunélis’s shader classroom.
//

import Foundation
import Testing

@testable import ShaderInitiation

struct FFTTests {
  @Test
  func sinePeaksAtExpectedBinAndSilenceResetsTheTransform() throws {
    let fft = try FFT()
    let samples = (0..<1024).map { sin(2 * Float.pi * 16 * Float($0) / 1024) }
    let tone = try #require(fft.perform(samples: samples))
    #expect(tone.magnitudes.count == 512)
    #expect(tone.magnitudes.max() == tone.magnitudes[16])
    #expect(tone.power > 0)
    let lowBand = tone.magnitudes.prefix(32).reduce(0, +) / 32
    #expect(abs(tone.power - lowBand) < 0.01)

    let silence = try #require(fft.perform(samples: Array(repeating: 0, count: 1024)))
    #expect(silence.power == 0)
    #expect(silence.magnitudes.allSatisfy { $0 == 0 })
  }

  @Test
  func rejectsIncompleteOversizedAndNonfiniteFrames() throws {
    let fft = try FFT()
    for size in [0, 1023, 1025] {
      #expect(fft.perform(samples: Array(repeating: 0, count: size)) == nil)
    }
    #expect(fft.perform(samples: Array(repeating: .nan, count: 1024)) == nil)
  }

  @Test
  func spectralFilterPreservesClassroomScaleHistoryAndBeatThreshold() {
    var levels = FilteredData()
    let loud = Array(repeating: Float(4096), count: 512)
    let quiet = Array(repeating: Float.zero, count: 512)
    let onset = levels.update(magnitudes: loud, power: 5000)
    #expect(onset.spectrum == Array(repeating: 1, count: 512))
    #expect(onset.rms == 1)
    #expect(onset.vrms == SIMD4(0.25, 0, 0, 0))
    #expect(onset.beat == 0.5)

    #expect(levels.update(magnitudes: [], power: 1) == .silence)
    let decay = levels.update(magnitudes: quiet, power: 5000)
    #expect(abs(decay.rms - 0.8) < 0.00001)
    #expect(decay.beat == 0)
    #expect(levels.update(magnitudes: loud, power: 20_000).beat == 1)
  }
}

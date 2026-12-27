//
//  FilteredData.swift
//  ShaderInitiation
//
//  Created by adrien on 9/17/17.
//  Copyright © 2017 Adrien Coye de Brunélis. All rights reserved.
//

import Accelerate
import Foundation

struct AudioSnapshot: Sendable, Equatable {
  let vrms: SIMD4<Float>
  let rms: Float
  let beat: Float
  let spectrum: [Float]

  init(vrms: SIMD4<Float>, rms: Float, beat: Float, spectrum: [Float] = []) {
    self.vrms = vrms
    self.rms = rms
    self.beat = beat
    self.spectrum = spectrum
  }

  static let silence = AudioSnapshot(vrms: .zero, rms: 0, beat: 0)
}

struct FilteredData {
  private var history = Array(repeating: Float.zero, count: 16)
  private var previousLevel: Float = 0
  private var previousPower: Float = 0
  private var spectrum: [Float] = []

  mutating func update(magnitudes: [Float], power: Float) -> AudioSnapshot {
    guard magnitudes.count == FFT.binCount, power.isFinite,
      magnitudes.allSatisfy({ $0.isFinite && $0 >= 0 })
    else { return .silence }

    let beat = min(abs(power - previousPower) / 10_000, 1)
    previousPower = power
    let scaled = vDSP.divide(magnitudes, 4096)
    spectrum = scaled.quickWeightedIncrementalAveraging(weight: 0.2, previousData: spectrum)
    // The original GLSL uniforms call the mean of scaled spectral powers "rms".
    return record(rms: spectrum.quickMean(), beat: beat, spectrum: spectrum)
  }

  mutating func update(decibels: Float) -> AudioSnapshot {
    // AVAudioPlayer reports silence at -160 dBFS. Convert to linear amplitude.
    let level: Float = decibels <= -160 ? 0 : pow(10, min(decibels, 0) / 20)
    let beat = abs(level - previousLevel)
    previousLevel = level

    let rms = history[0] * 0.8 + level * 0.2
    return record(rms: rms, beat: beat)
  }

  private mutating func record(rms: Float, beat: Float, spectrum: [Float] = []) -> AudioSnapshot {
    history.removeLast()
    history.insert(rms, at: 0)

    // The shader reads four groups of four frames, newest first.
    func mean(from start: Int) -> Float {
      history[start..<(start + 4)].quickMean()
    }
    let vrms = SIMD4(mean(from: 0), mean(from: 4), mean(from: 8), mean(from: 12))
    return AudioSnapshot(vrms: vrms, rms: rms, beat: beat, spectrum: spectrum)
  }
}

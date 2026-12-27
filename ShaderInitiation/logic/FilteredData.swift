//
//  FilteredData.swift
//  ShaderInitiation
//
//  Created by adrien on 9/17/17.
//  Copyright © 2017 Adrien Coye de Brunélis. All rights reserved.
//

import Foundation

struct AudioSnapshot: Sendable, Equatable {
  let vrms: SIMD4<Float>
  let rms: Float
  let beat: Float

  static let silence = AudioSnapshot(vrms: .zero, rms: 0, beat: 0)
}

struct FilteredData {
  private var history = Array(repeating: Float.zero, count: 16)
  private var previousLevel: Float = 0

  mutating func update(decibels: Float) -> AudioSnapshot {
    // AVAudioPlayer reports silence at -160 dBFS. Convert to linear amplitude.
    let level: Float = decibels <= -160 ? 0 : pow(10, min(decibels, 0) / 20)
    let beat = abs(level - previousLevel)
    previousLevel = level

    let rms = history[0] * 0.8 + level * 0.2
    history.removeLast()
    history.insert(rms, at: 0)

    // The shader reads four groups of four frames, newest first.
    func mean(from start: Int) -> Float {
      history[start..<(start + 4)].reduce(0, +) / 4
    }
    let vrms = SIMD4(mean(from: 0), mean(from: 4), mean(from: 8), mean(from: 12))
    return AudioSnapshot(vrms: vrms, rms: rms, beat: beat)
  }
}

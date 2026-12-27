//
//  SpectrumTexture.swift
//  ShaderInitiation
//
//  Grayscale packing adapted from Arthur Guibert’s Knitstagram TextureLoader.swift.
//  Copyright © 2017 Arthur Guibert. All rights reserved.
//

enum SpectrumTexture {
  static let width = FFT.binCount
  static let silence = [UInt32](repeating: 0, count: width)

  static func pixels(_ bins: [Float]) -> [UInt32] {
    guard bins.count == width else { return silence }
    // Both renderers replicate each clamped bin across RGBA, including alpha.
    return bins.map { level in
      guard level.isFinite else { return 0 }
      return UInt32(min(max(level, 0), 1) * 255) * 0x0101_0101
    }
  }
}

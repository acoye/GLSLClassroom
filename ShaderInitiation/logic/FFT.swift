//
//  FFT.swift
//  ShaderInitiation
//
//  Created by adrien on 9/17/17.
//  Copyright © 2017 adrien.coye. All rights reserved.
//

import Accelerate
import Foundation

/// Reuse the transform and its scratch buffers across display frames.
final class FFT {
  private static let log2n: vDSP_Length = 10
  static let sampleCount = 1 << log2n
  static let binCount = sampleCount / 2

  private let transform: vDSP.FFT<DSPSplitComplex>
  private let window = vDSP.window(
    ofType: Float.self, usingSequence: .hanningNormalized, count: FFT.sampleCount,
    isHalfWindow: false)
  private var windowed = Array(repeating: Float.zero, count: FFT.sampleCount)
  private var input = Array(repeating: Float.zero, count: FFT.sampleCount)
  private var output = Array(repeating: Float.zero, count: FFT.sampleCount)

  init() throws {
    guard
      let transform = vDSP.FFT(
        log2n: Self.log2n, radix: .radix2, ofType: DSPSplitComplex.self)
    else { throw SetupError.unavailable }
    self.transform = transform
  }

  func perform(samples: [Float]) -> (magnitudes: [Float], power: Float)? {
    guard samples.count == Self.sampleCount, samples.allSatisfy(\.isFinite) else { return nil }

    vDSP.multiply(samples, window, result: &windowed)
    // Pack even and odd samples into the two halves of the input buffer.
    for bin in 0..<Self.binCount {
      input[bin] = windowed[2 * bin]
      input[bin + Self.binCount] = windowed[2 * bin + 1]
    }

    return input.withUnsafeMutableBufferPointer { source in
      output.withUnsafeMutableBufferPointer { destination in
        guard let x = source.baseAddress, let y = destination.baseAddress else { return nil }
        let signal = DSPSplitComplex(realp: x, imagp: x + Self.binCount)
        var bins = DSPSplitComplex(realp: y, imagp: y + Self.binCount)
        transform.forward(input: signal, output: &bins)

        // Preserve the classroom's squared magnitudes and low-frequency beat detector.
        var magnitudes = Array(repeating: Float.zero, count: Self.binCount)
        vDSP.squareMagnitudes(bins, result: &magnitudes)
        return (magnitudes, magnitudes.prefix(32).quickMean())
      }
    }
  }

  private enum SetupError: LocalizedError {
    case unavailable

    var errorDescription: String? { "Unable to initialize audio analysis." }
  }
}

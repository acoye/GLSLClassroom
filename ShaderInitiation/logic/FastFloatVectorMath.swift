//
//  FastFloatVectorMath.swift
//  Knitstagram
//
//  Created by Adrien Coye de Brunélis on 15/02/2017.
//  Copyright © 2017 Adrien Coye de Brunélis. All rights reserved.
//

import Accelerate

extension AccelerateBuffer where Element == Float {
  func quickMean() -> Float {
    count == 0 ? 0 : vDSP.mean(self)
  }
}

extension Array where Element == Float {
  func quickWeightedIncrementalAveraging(weight: Float, previousData: [Float]) -> [Float] {
    // The first complete frame seeds the filter. Interpolate equal-length vectors only.
    guard !isEmpty, previousData.count == count else { return self }
    return vDSP.linearInterpolate(previousData, self, using: weight)
  }
}

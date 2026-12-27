//
//  NoiseTexture.swift
//  Knitstagram
//
//  Created by Arthur Guibert on 15/03/17.
//  Copyright © 2017 Knitstagram SA. All rights reserved.
//

import Foundation

enum NoiseTexture {
  static let size = 256

  // Keep the pattern stable when switching lessons.
  static let pixels: [UInt32] = {
    var bytes = [UInt8](repeating: 0, count: size * size)
    bytes.withUnsafeMutableBytes { buffer in
      if let address = buffer.baseAddress { arc4random_buf(address, buffer.count) }
    }
    return bytes.map { UInt32($0) * 0x0101_0101 }
  }()
}

//
//  MetalTextureLoader.swift
//  ShaderInitiation
//
//  Metal texture bindings for Adrien Coye de Brunélis’s shader classroom.
//

import Metal
import os

struct MetalTextureLoader {
  private let noise: MTLTexture?
  private let spectra: [MTLTexture]
  private let available: OSAllocatedUnfairLock<[Int]>

  init(device: MTLDevice, bindings: [MTLBinding]) throws {
    let slots = bindings.filter { $0.type == .texture }.map(\.index)
    if slots.contains(1) {
      let texture = try Self.makeTexture(
        device, width: NoiseTexture.size, height: NoiseTexture.size)
      Self.upload(NoiseTexture.pixels, to: texture)
      noise = texture
    } else {
      noise = nil
    }

    // Keep an independent spectrum for each drawable in flight.
    let count = slots.contains(0) ? 3 : 0
    spectra = try (0..<count).map { _ in
      try Self.makeTexture(device, width: SpectrumTexture.width, height: 1)
    }
    available = OSAllocatedUnfairLock(initialState: Array(spectra.indices))
  }

  func bind(_ bins: [Float], encoder: MTLRenderCommandEncoder, buffer: MTLCommandBuffer) -> Bool {
    if let noise { encoder.setFragmentTexture(noise, index: 1) }
    guard !spectra.isEmpty else { return true }
    // Never overwrite pixels still being sampled by the GPU. Skip a frame if it falls behind.
    guard let index = available.withLock({ $0.popLast() }) else { return false }
    let texture = spectra[index]
    Self.upload(SpectrumTexture.pixels(bins), to: texture)
    encoder.setFragmentTexture(texture, index: 0)
    buffer.addCompletedHandler { [available] _ in
      available.withLock { $0.append(index) }
    }
    return true
  }

  private static func makeTexture(_ device: MTLDevice, width: Int, height: Int) throws -> MTLTexture
  {
    let descriptor = MTLTextureDescriptor.texture2DDescriptor(
      pixelFormat: .rgba8Unorm, width: width, height: height, mipmapped: false)
    descriptor.storageMode = .shared
    descriptor.usage = .shaderRead
    guard let texture = device.makeTexture(descriptor: descriptor) else {
      throw RenderError.unavailable
    }
    return texture
  }

  private static func upload(_ pixels: [UInt32], to texture: MTLTexture) {
    texture.replace(
      region: MTLRegionMake2D(0, 0, texture.width, texture.height), mipmapLevel: 0,
      withBytes: pixels, bytesPerRow: texture.width * MemoryLayout<UInt32>.stride)
  }
}

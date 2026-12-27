//
//  RendererTests.swift
//  ShaderInitiationTests
//
//  Tests for Adrien Coye de Brunélis’s shader classroom.
//

import Metal
import Testing

@testable import ShaderInitiation

struct RendererTests {
  @Test(arguments: Lesson.allCases)
  func pipelineLoads(lesson: Lesson) throws {
    let device = try #require(MTLCreateSystemDefaultDevice())
    _ = try Renderer(device: device, lesson: lesson)
  }

  @Test
  func rectangleIsCenteredInLandscape() throws {
    let image = try render(.solution2)
    #expect(image[128 * 512 + 256] == 0xFFFF_FFFF)
    #expect(image[128 * 512 + 280] == 0xFF00_0000)
    #expect(image[135 * 512 + 256] == 0xFF00_0000)
  }

  @Test
  func logoUsesAnalysisSpecificGain() throws {
    let level = SIMD4<Float>(repeating: 0.1)
    let meter = AudioSnapshot(vrms: level, rms: 0.1, beat: 0)
    let fft = AudioSnapshot(
      vrms: level, rms: 0.1, beat: 0, spectrum: Array(repeating: 0.1, count: FFT.binCount))
    let red = 157 * 512 + 354
    let quiet = try render(.solution6, audio: meter)
    let full = try render(.solution6, audio: fft)
    #expect(quiet[red] == 0xFF00_0000)
    #expect(full[red] == 0xFFFF_0000)
  }

  @Test
  func logoRespondsToAudioHistory() throws {
    // Bottom row is 1.75 pitches below center. Check both ends of the logo.
    let blue = 157 * 512 + 157
    let red = 157 * 512 + 354
    let logo = try render(.solution5)
    #expect(logo[red] == 0xFFFF_0000)
    #expect(logo[blue] == 0xFF00_C7F2)

    let silence = try render(.solution6)
    #expect(silence.allSatisfy { $0 == 0xFF00_0000 })
    let onset = try render(
      .solution6, audio: AudioSnapshot(vrms: SIMD4(1, 0, 0, 0), rms: 1, beat: 1))
    #expect(onset[blue] == logo[blue])
    #expect(onset[red] == 0xFF00_0000)
  }

  private func render(_ lesson: Lesson, audio: AudioSnapshot = .silence) throws -> [UInt32] {
    let device = try #require(MTLCreateSystemDefaultDevice())
    let renderer = try Renderer(device: device, lesson: lesson)
    return try renderMetal(renderer, audio: audio)
  }
}

func renderMetal(_ renderer: Renderer, audio: AudioSnapshot) throws -> [UInt32] {
  let device = renderer.queue.device
  let descriptor = MTLTextureDescriptor.texture2DDescriptor(
    pixelFormat: .bgra8Unorm, width: 512, height: 256, mipmapped: false)
  descriptor.usage = .renderTarget
  descriptor.storageMode = .shared
  let target = try #require(device.makeTexture(descriptor: descriptor))
  let pass = MTLRenderPassDescriptor()
  pass.colorAttachments[0].texture = target
  pass.colorAttachments[0].storeAction = .store
  let uniforms = Uniforms(size: CGSize(width: 512, height: 256), time: 0, audio: audio)
  let buffer = try #require(
    renderer.encode(pass: pass, uniforms: uniforms, spectrum: audio.spectrum))
  buffer.commit()
  buffer.waitUntilCompleted()
  try #require(buffer.status == .completed)

  var pixels = [UInt32](repeating: 0, count: 512 * 256)
  target.getBytes(
    &pixels, bytesPerRow: 512 * 4, from: MTLRegionMake2D(0, 0, 512, 256), mipmapLevel: 0)
  return pixels
}

//
//  Renderer.swift
//  ShaderInitiation
//
//  Metal port of the classroom renderer in ViewController.swift
//  Created by adrien on 9/17/17.
//  Copyright © 2017 Adrien Coye de Brunelis. All rights reserved.
//

import MetalKit

// Matches Uniforms in Classroom.h (48-byte stride).
struct Uniforms {
  let vrms: SIMD4<Float>
  let resolution: SIMD2<Float>
  let time: Float
  let beat: Float
  let rms: Float
  let logoGain: Float

  init(size: CGSize, time: Float, audio: AudioSnapshot) {
    vrms = audio.vrms
    resolution = SIMD2(Float(size.width), Float(size.height))
    self.time = time
    beat = audio.beat
    rms = audio.rms
    // The original FFT produces mean squared magnitudes. Metering gives linear amplitude.
    logoGain = audio.spectrum.isEmpty ? 3 : 10
  }
}

struct Renderer {
  let queue: MTLCommandQueue
  let pipeline: MTLRenderPipelineState
  private let textures: MetalTextureLoader

  init(device: MTLDevice, lesson: Lesson) throws {
    guard let queue = device.makeCommandQueue(), let library = device.makeDefaultLibrary(),
      let vertex = library.makeFunction(name: "fullscreenVertex"),
      let fragment = library.makeFunction(name: lesson.rawValue)
    else { throw RenderError.unavailable }

    let descriptor = MTLRenderPipelineDescriptor()
    descriptor.vertexFunction = vertex
    descriptor.fragmentFunction = fragment
    descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
    var reflection: MTLRenderPipelineReflection?
    pipeline = try device.makeRenderPipelineState(
      descriptor: descriptor, options: .bindingInfo, reflection: &reflection)
    guard let reflection else { throw RenderError.unavailable }
    textures = try MetalTextureLoader(device: device, bindings: reflection.fragmentBindings)
    self.queue = queue
  }

  func encode(pass: MTLRenderPassDescriptor, uniforms: Uniforms, spectrum: [Float] = [])
    -> MTLCommandBuffer?
  {
    guard let buffer = queue.makeCommandBuffer(),
      let encoder = buffer.makeRenderCommandEncoder(descriptor: pass)
    else { return nil }

    var frame = uniforms
    encoder.setRenderPipelineState(pipeline)
    guard textures.bind(spectrum, encoder: encoder, buffer: buffer) else {
      encoder.endEncoding()
      return nil
    }
    encoder.setFragmentBytes(&frame, length: MemoryLayout<Uniforms>.stride, index: 0)
    encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
    encoder.endEncoding()
    return buffer
  }
}

enum RenderError: LocalizedError {
  case unavailable

  var errorDescription: String? {
    "Couldn’t load Metal or the classroom shaders on this device."
  }
}

final class ClassroomView: MTKView {
  var audio: AudioPlayer?
  private weak var errorLabel: UILabel?
  private var lesson: Lesson?
  private var renderer: Renderer?
  private var start = CACurrentMediaTime()

  func select(_ selection: Lesson) {
    guard lesson != selection else { return }
    lesson = selection
    errorLabel?.removeFromSuperview()
    do {
      guard let device else { throw RenderError.unavailable }
      renderer = try Renderer(device: device, lesson: selection)
      start = CACurrentMediaTime()
      isPaused = false
    } catch {
      isPaused = true
      let label = UILabel(frame: bounds)
      label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      label.text = error.localizedDescription
      label.numberOfLines = 0
      label.textAlignment = .center
      addSubview(label)
      errorLabel = label
    }
  }

  override func draw(_ rect: CGRect) {
    guard let renderer, let pass = currentRenderPassDescriptor, let drawable = currentDrawable
    else { return }
    let snapshot = audio?.snapshot() ?? .silence
    let uniforms = Uniforms(
      size: drawableSize, time: Float(CACurrentMediaTime() - start),
      audio: snapshot)
    guard let buffer = renderer.encode(pass: pass, uniforms: uniforms, spectrum: snapshot.spectrum)
    else { return }
    buffer.present(drawable)
    buffer.commit()
  }
}

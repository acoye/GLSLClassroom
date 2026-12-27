//
//  OpenGLRenderer.swift
//  ShaderInitiation
//
//  Original ViewController.swift
//  Created by adrien on 9/17/17.
//  Copyright © 2017 Adrien Coye de Brunelis. All rights reserved.
//
//  Original Knitstagram shader loader and geometry by Arthur Guibert.
//  Copyright © 2017 Arthur Guibert. All rights reserved.
//
//  Original Knitstagram uniform handling by Adrien Coye de Brunélis.
//  Copyright © 2017 Adrien Coye de Brunélis. All rights reserved.
//

import GLKit
import SwiftUI

struct OpenGLView: UIViewControllerRepresentable {
  let lesson: Lesson
  let audio: AudioPlayer

  func makeUIViewController(context: Context) -> UIViewController {
    guard let gl = EAGLContext(api: .openGLES2) else {
      return UIHostingController(
        rootView: Text("OpenGL ES 2 is unavailable. Select Metal to continue."))
    }
    let controller = OpenGLController()
    let canvas = GLKView(frame: .zero, context: gl)
    canvas.delegate = controller
    controller.view = canvas
    return controller
  }

  func updateUIViewController(_ controller: UIViewController, context: Context) {
    guard let controller = controller as? OpenGLController else { return }
    controller.audio = audio
    controller.select(lesson)
  }

  static func dismantleUIViewController(_ controller: UIViewController, coordinator: ()) {
    (controller as? OpenGLController)?.releaseProgram()
  }
}

final class OpenGLController: GLKViewController {
  var audio: AudioPlayer?
  private var lesson: Lesson?
  private var program: GLProgram?
  private var start = CACurrentMediaTime()
  private let errorLabel = UILabel()

  override func viewDidLoad() {
    super.viewDidLoad()
    preferredFramesPerSecond = 60
    errorLabel.frame = view.bounds
    errorLabel.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    errorLabel.numberOfLines = 0
    errorLabel.textAlignment = .center
    view.addSubview(errorLabel)
  }

  func select(_ selection: Lesson) {
    guard lesson != selection else { return }
    lesson = selection
    releaseProgram()
    do {
      guard let context = (view as? GLKView)?.context, EAGLContext.setCurrent(context) else {
        throw ShaderError("OpenGL ES 2 is unavailable. Select Metal to continue.")
      }
      defer { EAGLContext.setCurrent(nil) }
      program = try GLProgram(lesson: selection)
      start = CACurrentMediaTime()
      errorLabel.text = nil
      isPaused = false
    } catch {
      errorLabel.text = error.localizedDescription
    }
  }

  func releaseProgram() {
    isPaused = true
    if let context = (viewIfLoaded as? GLKView)?.context, EAGLContext.setCurrent(context) {
      program?.delete()
      EAGLContext.setCurrent(nil)
    }
    program = nil
  }

  override func glkView(_ view: GLKView, drawIn rect: CGRect) {
    let size = CGSize(width: view.drawableWidth, height: view.drawableHeight)
    let snapshot = audio?.snapshot() ?? .silence
    program?.draw(
      Uniforms(size: size, time: Float(CACurrentMediaTime() - start), audio: snapshot),
      spectrum: snapshot.spectrum)
  }
}

private struct ShaderError: LocalizedError {
  let errorDescription: String?
  init(_ message: String) { errorDescription = message }
}

// All operations, including deletion, must run with the owning context current.
@MainActor
struct GLProgram {
  private let id: GLuint
  private let spectrumTexture: TextureLoader?
  private let noiseTexture: TextureLoader?

  init(lesson: Lesson) throws {
    let path: String
    switch lesson {
    case .textures: path = "extra/Textures"
    case .shaderDemo: path = "extra/ShaderDemo"
    default:
      let folder = lesson.rawValue.hasPrefix("solution") ? "Solutions/" : ""
      path = folder + "EX_" + lesson.rawValue.suffix(1)
    }
    try self.init(
      vertexSource: Self.source(path + ".vsh"), fragmentSource: Self.source(path + ".fsh"),
      path: path)
  }

  private static func source(_ file: String) throws -> String {
    guard let url = Bundle.main.url(forResource: file, withExtension: nil, subdirectory: "GLSL")
    else { throw ShaderError("Missing GLSL/" + file) }
    return try String(contentsOf: url, encoding: .utf8)
  }

  init(vertexSource: String, fragmentSource: String, path: String) throws {
    let vertex = try Self.compile(vertexSource, file: path + ".vsh", type: GLenum(GL_VERTEX_SHADER))
    defer { glDeleteShader(vertex) }
    let fragment = try Self.compile(
      fragmentSource, file: path + ".fsh", type: GLenum(GL_FRAGMENT_SHADER))
    defer { glDeleteShader(fragment) }

    id = glCreateProgram()
    glAttachShader(id, vertex)
    glAttachShader(id, fragment)
    glBindAttribLocation(id, 0, "u_position")
    glBindAttribLocation(id, 1, "u_tex_coord")
    glLinkProgram(id)
    var linked: GLint = 0
    glGetProgramiv(id, GLenum(GL_LINK_STATUS), &linked)
    guard linked == GL_TRUE else {
      var log = [GLchar](repeating: 0, count: 4096)
      glGetProgramInfoLog(id, GLsizei(log.count), nil, &log)
      glDeleteProgram(id)
      throw ShaderError(
        path + ": " + log.withUnsafeBufferPointer { String(cString: $0.baseAddress!) })
    }
    spectrumTexture = TextureLoader(
      program: id, sampler: "u_texture", unit: 0, width: SpectrumTexture.width,
      pixels: SpectrumTexture.silence)
    noiseTexture = TextureLoader(
      program: id, sampler: "u_noise", unit: 1, width: NoiseTexture.size,
      pixels: NoiseTexture.pixels)
  }

  private static func compile(_ source: String, file: String, type: GLenum) throws -> GLuint {
    let shader = glCreateShader(type)
    source.withCString { text in
      var pointer: UnsafePointer<GLchar>? = text
      glShaderSource(shader, 1, &pointer, nil)
    }
    glCompileShader(shader)
    var compiled: GLint = 0
    glGetShaderiv(shader, GLenum(GL_COMPILE_STATUS), &compiled)
    guard compiled == GL_TRUE else {
      var log = [GLchar](repeating: 0, count: 4096)
      glGetShaderInfoLog(shader, GLsizei(log.count), nil, &log)
      glDeleteShader(shader)
      throw ShaderError(
        file + ": " + log.withUnsafeBufferPointer { String(cString: $0.baseAddress!) })
    }
    return shader
  }

  func delete() {
    spectrumTexture?.delete()
    noiseTexture?.delete()
    glUseProgram(0)
    glDeleteProgram(id)
  }

  func draw(_ frame: Uniforms, spectrum: [Float] = []) {
    glUseProgram(id)
    glUniform2f(glGetUniformLocation(id, "u_resolution"), frame.resolution.x, frame.resolution.y)
    glUniform1f(glGetUniformLocation(id, "u_time"), frame.time)
    glUniform1f(glGetUniformLocation(id, "u_beat"), frame.beat)
    glUniform1f(glGetUniformLocation(id, "u_rms"), frame.rms)
    glUniform1f(glGetUniformLocation(id, "u_logoGain"), frame.logoGain)
    let v = frame.vrms
    glUniform4f(glGetUniformLocation(id, "u_vrms"), v.x, v.y, v.z, v.w)

    spectrumTexture?.bindSpectrum(spectrum)
    noiseTexture?.bind()
    Geometry.draw()
  }
}

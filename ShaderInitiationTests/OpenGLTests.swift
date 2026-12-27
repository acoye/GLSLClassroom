//
//  OpenGLTests.swift
//  ShaderInitiationTests
//
//  Tests for Adrien Coye de Brunélis’s shader classroom.
//

import Metal
import OpenGLES
import Testing

@testable import ShaderInitiation

@MainActor
struct OpenGLTests {
  @Test
  func textureLessonMatchesMetalAcrossFrames() throws {
    let device = try #require(MTLCreateSystemDefaultDevice())
    let metal = try Renderer(device: device, lesson: .textures)
    try withFramebuffer {
      let gl = try GLProgram(lesson: .textures)
      defer { gl.delete() }
      var tone = [Float](repeating: 0, count: FFT.binCount)
      tone[136] = 1
      // Reuse both pipelines through several updates, including a return to silence.
      for bins in [tone, [], tone, tone, []] {
        let frame = AudioSnapshot(vrms: .zero, rms: 0, beat: 0, spectrum: bins)
        let image = try renderMetal(metal, audio: frame)
        gl.draw(
          Uniforms(size: CGSize(width: 512, height: 256), time: 0, audio: frame), spectrum: bins)
        // The middle bar samples bin 136. Check its gap and two repeats of the noise tile too.
        for x in [8, 256, 264, 280] {
          let bgra = image[157 * 512 + x]
          let rgb = [16, 8, 0].map { Int((bgra >> $0) & 255) }
          let reference = pixel(GLint(x))
          for c in 0..<3 {
            #expect(abs(rgb[c] - Int(reference[c])) <= 1)
          }
          if x == 264 && !bins.isEmpty {
            #expect(rgb.allSatisfy { $0 > 100 })
          } else {
            let grain = Int(NoiseTexture.pixels[157 * 256 + x % 256] & 255)
            #expect(abs(rgb[0] - Int((7.65 + 0.12 * Double(grain)).rounded())) <= 1)
          }
        }
      }
    }
  }

  @Test
  func allLessonsDrawInES2() throws {
    try withFramebuffer {
      let size = CGSize(width: 512, height: 256)
      for lesson in Lesson.allCases {
        let program = try GLProgram(lesson: lesson)
        defer { program.delete() }
        program.draw(Uniforms(size: size, time: 0, audio: .silence))
        if lesson == .solution5 {
          #expect(pixel(354) == [255, 0, 0, 255])
          #expect(pixel(157) == [0, 199, 242, 255])
        }
        if lesson == .solution6 {
          #expect(pixel(157) == [0, 0, 0, 255])
          let levels = SIMD4<Float>(0.1, 0, 0, 0)
          let meter = AudioSnapshot(vrms: levels, rms: 0.1, beat: 1)
          program.draw(Uniforms(size: size, time: 0, audio: meter))
          #expect(pixel(157) == [0, 0, 0, 255])

          let bins = [Float](repeating: 0.1, count: FFT.binCount)
          let fft = AudioSnapshot(vrms: levels, rms: 0.1, beat: 1, spectrum: bins)
          program.draw(Uniforms(size: size, time: 0, audio: fft), spectrum: bins)
          #expect(pixel(157) == [0, 199, 242, 255])
          #expect(pixel(354) == [0, 0, 0, 255])
        }
        #expect(glGetError() == GLenum(GL_NO_ERROR), "Drawing \(lesson.title)")
      }
    }
  }

  @Test
  func shadersCanSampleSpectrumAndNoiseIndependently() throws {
    try withFramebuffer {
      let program = try GLProgram(
        vertexSource: "attribute vec4 u_position; void main() { gl_Position = u_position; }",
        fragmentSource: """
          precision highp float;
          uniform sampler2D u_texture;
          uniform sampler2D u_noise;
          void main() {
              vec2 uv = vec2(gl_FragCoord.x / 512.0, 0.5);
              float bin = texture2D(u_texture, uv).r;
              float noise = texture2D(u_noise, gl_FragCoord.xy / 256.0).r;
              gl_FragColor = vec4(bin, noise, 0.0, 1.0);
          }
          """, path: "samplers")
      defer { program.delete() }
      let frame = Uniforms(size: CGSize(width: 512, height: 256), time: 0, audio: .silence)
      var spectrum = [Float](repeating: 0, count: FFT.binCount)
      spectrum[0] = 2
      spectrum[1] = 0.5
      spectrum[2] = .nan
      program.draw(frame, spectrum: spectrum)
      #expect(pixel(0)[0] == 255)
      #expect(pixel(1)[0] == 127)
      #expect(pixel(2)[0] == 0)
      let noise = UInt8(truncatingIfNeeded: NoiseTexture.pixels[(255 - 157) * NoiseTexture.size])
      #expect(pixel(0)[1] == noise)
      program.draw(frame)
      #expect(pixel(0) == [0, noise, 0, 255])
      #expect(glGetError() == GLenum(GL_NO_ERROR))
    }
  }

  private func pixel(_ x: GLint) -> [UInt8] {
    var rgba = [UInt8](repeating: 0, count: 4)
    // Same bottom row as the Metal test, measured from the lower left.
    glReadPixels(x, 255 - 157, 1, 1, GLenum(GL_RGBA), GLenum(GL_UNSIGNED_BYTE), &rgba)
    return rgba
  }

  private func withFramebuffer(_ draw: () throws -> Void) throws {
    let context = try #require(EAGLContext(api: .openGLES2))
    let previous = EAGLContext.current()
    try #require(EAGLContext.setCurrent(context))
    defer { EAGLContext.setCurrent(previous) }

    var framebuffer: GLuint = 0
    var color: GLuint = 0
    glGenFramebuffers(1, &framebuffer)
    glGenRenderbuffers(1, &color)
    defer {
      glDeleteFramebuffers(1, &framebuffer)
      glDeleteRenderbuffers(1, &color)
    }
    glBindFramebuffer(GLenum(GL_FRAMEBUFFER), framebuffer)
    glBindRenderbuffer(GLenum(GL_RENDERBUFFER), color)
    glRenderbufferStorage(GLenum(GL_RENDERBUFFER), GLenum(GL_RGBA8_OES), 512, 256)
    glFramebufferRenderbuffer(
      GLenum(GL_FRAMEBUFFER), GLenum(GL_COLOR_ATTACHMENT0), GLenum(GL_RENDERBUFFER), color)
    try #require(
      glCheckFramebufferStatus(GLenum(GL_FRAMEBUFFER)) == GLenum(GL_FRAMEBUFFER_COMPLETE))
    glViewport(0, 0, 512, 256)

    try draw()
  }
}

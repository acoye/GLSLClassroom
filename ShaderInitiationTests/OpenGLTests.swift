//
//  OpenGLTests.swift
//  ShaderInitiationTests
//
//  Tests for Adrien Coye de Brunélis’s shader classroom.
//

import OpenGLES
import Testing

@testable import ShaderInitiation

@MainActor
struct OpenGLTests {
  @Test
  func allLessonsDrawInES2() throws {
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

    func pixel(_ x: GLint) -> [UInt8] {
      var rgba = [UInt8](repeating: 0, count: 4)
      // Same bottom row as the Metal test, measured from the lower left.
      glReadPixels(x, 255 - 157, 1, 1, GLenum(GL_RGBA), GLenum(GL_UNSIGNED_BYTE), &rgba)
      return rgba
    }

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
        let onset = AudioSnapshot(vrms: SIMD4(1, 0, 0, 0), rms: 1, beat: 1)
        program.draw(Uniforms(size: size, time: 0, audio: onset))
        #expect(pixel(157) == [0, 199, 242, 255])
        #expect(pixel(354) == [0, 0, 0, 255])
      }
      #expect(glGetError() == GLenum(GL_NO_ERROR), "Drawing \(lesson.title)")
    }
  }
}

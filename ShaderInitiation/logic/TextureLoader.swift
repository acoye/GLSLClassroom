//
//  TextureLoader.swift
//  Knitstagram
//
//  Created by Arthur Guibert on 09/01/2017.
//  Copyright © 2017 Arthur Guibert. All rights reserved.
//

import OpenGLES

// One GL texture per active sampler. Load a full image once and update the
// spectrum in place so the render loop never allocates new texture names.
@MainActor
struct TextureLoader {
  static let spectrumWidth = FFT.binCount
  static let silence = [UInt32](repeating: 0, count: spectrumWidth)

  private let id: GLuint
  private let location: GLint
  private let unit: GLint

  init?(
    program: GLuint, sampler: String, unit: GLint, width: Int, pixels: @autoclosure () -> [UInt32]
  ) {
    location = glGetUniformLocation(program, sampler)
    guard location >= 0 else { return nil }

    self.unit = unit
    var texture: GLuint = 0
    glGenTextures(1, &texture)
    id = texture
    glActiveTexture(GLenum(GL_TEXTURE0) + GLenum(unit))
    let target = GLenum(GL_TEXTURE_2D)
    glBindTexture(target, id)
    glTexParameteri(target, GLenum(GL_TEXTURE_WRAP_S), GL_REPEAT)
    glTexParameteri(target, GLenum(GL_TEXTURE_WRAP_T), GL_REPEAT)
    glTexParameteri(target, GLenum(GL_TEXTURE_MIN_FILTER), GL_LINEAR)
    glTexParameteri(target, GLenum(GL_TEXTURE_MAG_FILTER), GL_LINEAR)

    let image = pixels()
    glTexImage2D(
      target, 0, GL_RGBA, GLsizei(width), GLsizei(image.count / width), 0,
      GLenum(GL_RGBA), GLenum(GL_UNSIGNED_BYTE), image)
  }

  func bind() {
    glActiveTexture(GLenum(GL_TEXTURE0) + GLenum(unit))
    glBindTexture(GLenum(GL_TEXTURE_2D), id)
    glUniform1i(location, unit)
  }

  func bindSpectrum(_ bins: [Float]) {
    bind()
    // Replicate amplitude across RGBA, including alpha, as in the original shader lab.
    let pixels =
      bins.count == Self.spectrumWidth
      ? bins.map { level -> UInt32 in
        guard level.isFinite else { return 0 }
        return UInt32(min(max(level, 0), 1) * 255) * 0x0101_0101
      } : Self.silence
    glTexSubImage2D(
      GLenum(GL_TEXTURE_2D), 0, 0, 0, GLsizei(Self.spectrumWidth), 1,
      GLenum(GL_RGBA), GLenum(GL_UNSIGNED_BYTE), pixels)
  }

  func delete() {
    var texture = id
    glDeleteTextures(1, &texture)
  }
}

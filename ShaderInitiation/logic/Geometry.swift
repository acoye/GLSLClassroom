//
//  Geometry.swift
//  Knitstagram
//
//  Created by Arthur Guibert on 09/01/2017.
//  Copyright © 2017 Arthur Guibert. All rights reserved.
//

import OpenGLES

enum Geometry {
  // A full-screen triangle with interleaved clip positions and top-left UVs.
  private static let vertices: [GLfloat] = [
    -1, -1, 0, 1,
    3, -1, 2, 1,
    -1, 3, 0, -1,
  ]

  @MainActor
  static func draw() {
    vertices.withUnsafeBytes { bytes in
      let stride = GLsizei(4 * MemoryLayout<GLfloat>.stride)
      glBindBuffer(GLenum(GL_ARRAY_BUFFER), 0)
      glEnableVertexAttribArray(0)
      glEnableVertexAttribArray(1)
      glVertexAttribPointer(0, 2, GLenum(GL_FLOAT), GLboolean(GL_FALSE), stride, bytes.baseAddress)
      glVertexAttribPointer(
        1, 2, GLenum(GL_FLOAT), GLboolean(GL_FALSE), stride,
        bytes.baseAddress?.advanced(by: 2 * MemoryLayout<GLfloat>.stride))
      glDrawArrays(GLenum(GL_TRIANGLES), 0, 3)
      glDisableVertexAttribArray(0)
      glDisableVertexAttribArray(1)
    }
  }
}

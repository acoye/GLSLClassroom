//
//  ClassroomApp.swift
//  ShaderInitiation
//
//  Original AppDelegate.swift and ViewController.swift
//  Created by adrien on 9/17/17.
//  Copyright © 2017 Adrien Coye de Brunelis. All rights reserved.
//

import MetalKit
import SwiftUI

@main
struct ClassroomApp: App {
  var body: some Scene {
    WindowGroup {
      Classroom()
        .preferredColorScheme(.dark)
    }
  }
}

enum Lesson: String, CaseIterable {
  case exercise1, exercise2, exercise3, exercise4, exercise5, exercise6
  case solution1, solution2, solution3, solution4, solution5, solution6
  case textures, shaderDemo

  var title: String {
    switch self {
    case .textures: "Textures"
    case .shaderDemo: "Bonus demo"
    default: rawValue.dropLast().capitalized + " " + rawValue.suffix(1)
    }
  }
}

private struct Classroom: View {
  @Environment(\.scenePhase) private var phase
  @State private var lesson = Lesson.solution5
  @AppStorage("useMetal") private var useMetal = true
  @AppStorage("analysis") private var analysis = AudioAnalysis.fft
  @State private var audio = AudioPlayer()
  @State private var playing = false
  @State private var problem: String?

  var body: some View {
    ZStack {
      Group {
        if useMetal {
          ShaderView(lesson: lesson, audio: audio)
        } else {
          OpenGLView(lesson: lesson, audio: audio)
        }
      }
      .ignoresSafeArea()
      VStack {
        HStack {
          Picker("Lesson", selection: $lesson) {
            ForEach(Lesson.allCases, id: \.self) { item in
              Text(item.title).tag(item)
            }
          }
          .pickerStyle(.menu)
          Spacer(minLength: 0)
          Picker("Renderer", selection: $useMetal) {
            Text("Metal").tag(true)
            Text("OpenGL ES").tag(false)
          }
          .pickerStyle(.menu)
          .fixedSize()
          Spacer(minLength: 0)
          Button(action: togglePlayback) {
            Label(playing ? "Stop" : "Play", systemImage: playing ? "stop.fill" : "play.fill")
              .labelStyle(.iconOnly)
          }
        }
        .buttonStyle(.bordered)
        .tint(.white)
        .padding(8)
        .background(.ultraThinMaterial, in: Capsule())
        Spacer()
        if lesson == .solution6 && !playing {
          Text("Tap Play to animate the logo.")
        }
        if lesson == .textures && (analysis != .fft || !playing) {
          Text(
            analysis == .fft ? "Tap Play to see the spectrum." : "Select FFT to see the spectrum.")
        }
        Picker("Audio analysis", selection: $analysis) {
          Text("FFT").tag(AudioAnalysis.fft)
          Text("averagePower").tag(AudioAnalysis.averagePower)
        }
        .pickerStyle(.segmented)
        .frame(maxWidth: 280)
        .padding(6)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 13))
      }
      .padding()
    }
    .onChange(of: phase) { phase in
      if phase != .active && playing { togglePlayback() }
    }
    .task(id: playing ? analysis : nil) {
      guard playing else { return }
      do {
        try await audio.select(analysis)
      } catch {
        guard !Task.isCancelled else { return }
        problem = error.localizedDescription
        analysis = .averagePower
      }
    }
    .alert("Audio error", isPresented: .constant(problem != nil)) {
      Button("OK") { problem = nil }
    } message: {
      Text(problem ?? "")
    }
  }

  private func togglePlayback() {
    do {
      if playing {
        audio.stop()
      } else {
        try audio.start()
      }
      playing.toggle()
    } catch {
      problem = error.localizedDescription
    }
  }
}

private struct ShaderView: UIViewRepresentable {
  let lesson: Lesson
  let audio: AudioPlayer

  func makeUIView(context: Context) -> ClassroomView {
    ClassroomView(frame: .zero, device: MTLCreateSystemDefaultDevice())
  }

  func updateUIView(_ view: ClassroomView, context: Context) {
    view.audio = audio
    view.select(lesson)
  }
}

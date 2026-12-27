# Deezer Classroom · Metal and OpenGL ES on iOS

Build a music-reactive logo in six fragment shader exercises. Start with a solid color, draw a rectangle, then use loops and audio levels to animate five columns.

[![Original classroom animation](deezer.gif)](https://deezer.com/)

## Run the classroom

Use Xcode 16 or newer with Swift 6, the Metal toolchain and a Metal-capable iPhone, iPad or simulator running iOS 16 or newer. If Xcode reports a missing Metal toolchain, run `xcodebuild -downloadComponent MetalToolchain`.

1. Open `ShaderInitiation.xcodeproj`, select **ShaderInitiation**, choose a destination and press ⌘R.
2. The app opens on **Solution 5**, the finished static logo. Pick **Solution 6** and tap **Play** to animate it with the bundled track. **Stop** resets the levels to silence.
3. Use the renderer menu to switch between **Metal** and **OpenGL ES** without changing lessons. Metal is the default. The app remembers your renderer across rebuilds.
4. Choose **Exercise 1** and follow the [workshop guide](RESOURCES.MD). Edit [EX_1.metal](ShaderInitiation/shaders/Metal/EX_1.metal) or [EX_1.fsh](ShaderInitiation/shaders/GLSL/EX_1.fsh), rebuild and select your exercise again.

The [original slides](Slides/) cover GLSL and OpenGL ES. Both renderers draw one full-screen triangle and share audio metering. Xcode builds the Metal files into the default library. The OpenGL ES 2 renderer loads the selected vertex and fragment files from the app bundle and reports compiler errors on screen. Apple deprecated OpenGL ES in iOS 12. This path is included for teaching on runtimes that still support it.

## Audio levels

The [original FFT](https://github.com/acoye/GLSLClassroom/blob/faa65c4a15dcf3dec8634fa21b9b6bd1687412bd/ShaderInitiation/logic/FFT.swift) used Accelerate/vDSP. Changes in the first 32 bins drove the beat uniform, while a smoothed mean across the spectrum drove the logo. The current [audio player](ShaderInitiation/logic/AudioPlayer.swift) reads the first channel’s overall level from AVFoundation. Both renderers use that level for the logo and its frame-to-frame change for the beat uniform. The meter provides no frequency bins, so the animation responds differently.

## Tests

Press ⌘U with an iOS 17 or newer simulator that supports both APIs. The Swift Testing suite checks audio metering, loads every lesson in both renderers and reads pixels from offscreen Metal and OpenGL ES renders. To run it from Terminal, substitute an installed simulator name if needed.

```sh
xcodebuild test -project ShaderInitiation.xcodeproj -scheme ShaderInitiation \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -parallel-testing-enabled NO
```

### Bibliography

[Shadertoy](https://www.shadertoy.com)

[The Book of Shaders](https://thebookofshaders.com/)

[GLSL @ khronos group](https://www.khronos.org/opengl/wiki/OpenGL_Shading_Language)

[Knitstagram](https://github.com/ArthurGuibert/Knitstagram)

### Big thanks to 

Arthur Guibert / Axelle Migniot / Bertrand Longevialle / Dorothée Doublet @Deezer 

[Hugues Bernet-Rollande](xdev.fr)

[And Deezer for sponsoring this event](http://jobs.deezer.com/)

### License

This software is under Beerware.

It is based on another cool project, Knitstagram, from Arthur Guibert @birslip

[Availlable here under MIT](https://github.com/ArthurGuibert/Knitstagram)


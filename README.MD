# Deezer Classroom · Metal and OpenGL ES on iOS

Build a music-reactive logo in six fragment shader exercises. Start with a solid color, draw a rectangle, then use loops and audio levels to animate five columns.

[![Original classroom animation](deezer.gif)](https://deezer.com/)

## Run the classroom

Use Xcode 16 or newer with Swift 6, the Metal toolchain and a Metal-capable iPhone, iPad or simulator running iOS 16 or newer. If Xcode reports a missing Metal toolchain, run `xcodebuild -downloadComponent MetalToolchain`.

1. Open `ShaderInitiation.xcodeproj`, select **ShaderInitiation**, choose a destination and press ⌘R.
2. The app opens on **Solution 5**, the finished static logo. Pick **Solution 6** and tap **Play** to animate it with the bundled track. **Stop** resets the levels to silence.
3. Switch between **Metal** and **OpenGL ES** at the top and **FFT** and **averagePower** at the bottom. You can change either while the track plays. The app starts with Metal and FFT and remembers both choices across rebuilds.
4. Choose **Textures** with **FFT** playing to see the spectrum over a noise pattern. Compare the [Metal](ShaderInitiation/shaders/Metal/extra/Textures.metal) and [GLSL](ShaderInitiation/shaders/GLSL/extra/Textures.fsh) versions. Switching to **averagePower** leaves just the noise.
5. Choose **Exercise 1** and follow the [workshop guide](RESOURCES.MD). Edit [EX_1.metal](ShaderInitiation/shaders/Metal/EX_1.metal) or [EX_1.fsh](ShaderInitiation/shaders/GLSL/EX_1.fsh), rebuild and select your exercise again.

The [original slides](Slides/) cover GLSL and OpenGL ES. Both renderers draw one full-screen triangle and share audio metering. Xcode builds the Metal files into the default library. The OpenGL ES 2 renderer loads the selected vertex and fragment files from the app bundle and reports compiler errors on screen. Apple deprecated OpenGL ES in iOS 12. This path is included for teaching on runtimes that still support it.

## Audio levels

Both methods follow the same [audio player](ShaderInitiation/logic/AudioPlayer.swift). Switching methods resets the smoothing history and keeps the current playback position.

| Method | Logo input | Beat input |
| --- | --- | --- |
| [FFT](ShaderInitiation/logic/FFT.swift) | Mean of 512 smoothed spectral powers, 10× gain | Change in mean power of the first 32 bins |
| averagePower | AVFoundation’s first-channel meter converted from dBFS to linear amplitude, 3× gain | Change in linear amplitude |

The FFT uses the [original classroom algorithm](https://github.com/acoye/GLSLClassroom/blob/faa65c4a15dcf3dec8634fa21b9b6bd1687412bd/ShaderInitiation/logic/FFT.swift) with a reusable Accelerate/vDSP transform. The first time you select FFT during playback, the app decodes the first channel in the background. It keeps those samples until you stop playback, so switching back to FFT is immediate.

## Tests

Press ⌘U with an iOS 17 or newer simulator that supports both APIs. The Swift Testing suite checks frequency analysis, muted playback switching, all lesson pipelines and both logo gains. It also compares texture samples rendered by Metal and OpenGL ES. To run it from Terminal, substitute an installed simulator name if needed.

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


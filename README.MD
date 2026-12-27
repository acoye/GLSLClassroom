# Deezer Classroom · Metal on iOS

Build a music-reactive logo in six fragment shader exercises. Start with a solid color, draw a rectangle, then use loops and audio levels to animate five columns.

[![Original classroom animation](deezer.gif)](https://deezer.com/)

## Run the classroom

Use Xcode 16 or newer with Swift 6, the Metal toolchain and a Metal-capable iPhone, iPad or simulator running iOS 16 or newer. If Xcode reports a missing Metal toolchain, run `xcodebuild -downloadComponent MetalToolchain`.

1. Open `ShaderInitiation.xcodeproj`, select **ShaderInitiation**, choose a destination and press ⌘R.
2. The app opens on **Solution 5**, the finished static logo. Pick **Solution 6** and tap **Play** to animate it with the bundled track. **Stop** resets the levels to silence.
3. Choose **Exercise 1** and follow the [workshop guide](RESOURCES.MD). Edit [Classroom.metal](ShaderInitiation/shaders/Classroom.metal), rebuild and select your exercise again.

The [original slides](Slides/) cover GLSL and OpenGL ES. The current app uses a SwiftUI lesson picker, a MetalKit view and a single full-screen triangle. Xcode compiles the shaders into the app’s default Metal library.

## Tests

Press ⌘U with a Metal-capable iOS 17 or newer simulator selected. The Swift Testing suite checks audio metering, loads every pipeline and reads pixels from offscreen Metal renders. To run it from Terminal, substitute an installed simulator name if needed.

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


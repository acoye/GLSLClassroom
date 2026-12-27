# Metal workshop

[Run the app](README.MD#run-the-classroom) and open [Classroom.metal](ShaderInitiation/shaders/Classroom.metal). Each exercise has a working starting point marked `TODO`. Edit the matching fragment function, rebuild with ⌘R and select the exercise in the app. Use the picker to compare your result with the corresponding solution.

## 1. Fill the screen

In `exercise1`, change the return value from red to blue. A fragment returns a `float4` containing red, green, blue and alpha in that order. Each channel ranges from 0 to 1. Keep the result opaque.

## 2. Draw a rectangle

Metal supplies a pixel position measured from the top left. The helper `centered(position.xy, u.resolution)` places the origin at the screen center and makes the shorter side one unit long. Positive x points right and positive y points down.

In `exercise2`, replace the white mask with `rectangle(point, rectangleSize)`. Inspect the edges. The helper uses `fwidth` to smooth the transition over roughly one pixel.

## 3. Move the origin

Translate the rectangle in `exercise3` by subtracting `bottomRight` from the centered point. The rectangle now sits at the base of the rightmost column. Try changing the sign and predict where it will go before rebuilding.

## 4. Stack three rectangles

In `exercise4`, use a loop to accumulate three rectangle masks. Add `pitch.y` to the sample point’s y coordinate after each step. This moves the next rectangle **up** because the sample point moves down.

## 5. Color the logo

In `exercise5`, the outer loop walks left across five columns. The inner loop starts at the bottom of each column and draws as many rectangles as `columnHeight` requests. Replace the white tint with `columnColor(column, row)`. Check that the rightmost column starts red and the leftmost starts blue.

## 6. Animate with music

Tap **Play**. In `exercise6`, replace the fixed height with `animatedHeight(column, u.vrms)`. The result should disappear when you tap **Stop**.

[AudioPlayer.swift](ShaderInitiation/logic/AudioPlayer.swift) loops the bundled track and reads its level once per frame. [FilteredData.swift](ShaderInitiation/logic/FilteredData.swift) converts decibels to linear amplitude, smooths it and averages four groups of four frames. The newest group is `u.vrms.x` and the oldest is `u.vrms.w`. Try reversing their order to change the direction of motion.

## Bonus

Select **Bonus demo** and compare it with and without music. In `shaderDemo`, find the hue calculation that uses `u.time` in seconds. Try using `hsvToRGB(float3(fract(u.time / 8.0), 0.8, 1.0))` as a tint in exercise 5. For a second experiment, modulate brightness with the smoothed level `u.rms` or the change in level `u.beat`.

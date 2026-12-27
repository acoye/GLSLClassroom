//
//  Textures.metal
//  ShaderInitiation
//
//  Bonus exercise using the classroom's spectrum and noise textures.
//

#include "../Classroom.h"

fragment float4 textures(float4 position [[position]], constant Uniforms &u [[buffer(0)]],
                         texture2d<float> u_texture [[texture(0)]],
                         texture2d<float> u_noise [[texture(1)]]) {
    float2 uv = position.xy / u.resolution;
    float grain = u_noise.sample(classroomSampler, position.xy / 256.0).r;
    float3 background = float3(0.03, 0.04, 0.12) + 0.12 * grain;

    // Give bass frequencies more space by squaring the column position.
    float column = 32.0 * uv.x;
    float x = (floor(column) + 0.5) / 32.0;
    float bin = floor(x * x * 512.0);
    float power = u_texture.sample(classroomSampler, float2((bin + 0.5) / 512.0, 0.5)).r;

    // Reflect the spectrum across the center and leave a gap between bars.
    float height = 0.42 * min(1.0, 2.0 * sqrt(power));
    float distanceFromCenter = abs(uv.y - 0.5);
    float bar = step(0.09, fract(column)) * (1.0 - step(0.91, fract(column)));
    bar *= 1.0 - step(height, distanceFromCenter);
    float3 tint = mix(float3(0.1, 1.0, 0.9), float3(1.0, 0.2, 0.7), x);
    return float4(mix(background, tint, bar), 1.0);
}

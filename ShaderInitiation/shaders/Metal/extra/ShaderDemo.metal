//
//  ShaderDemo.metal
//  ShaderInitiation
//
//  Metal port of the original GLSL ShaderDemo.fsh
//  Created by Adrien Coye de Brunélis on 30/01/17.
//

#include "../Classroom.h"

float3 hsvToRGB(float3 hsv) {
    float3 offsets = float3(0, 2.0 / 3.0, 1.0 / 3.0);
    float3 wave = abs(fract(hsv.x + offsets) * 6.0 - 3.0);
    return hsv.z * mix(float3(1), saturate(wave - 1.0), hsv.y);
}

float blurredBar(float2 point, float2 size, float blur) {
    float2 edge = 0.25 * size - point * point;
    float2 mask = smoothstep(float2(0), float2(blur), edge);
    return mask.x * mask.y;
}

fragment float4 shaderDemo(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 point = centered(position.xy, u.resolution);
    point += 0.25 * sin(float2(u.time, u.time * 0.5));

    float3 left = hsvToRGB(float3(sin(u.time / 8.0), 0.69, 0.425));
    float3 right = hsvToRGB(float3(sin((u.time - 5.952) / 8.0), 0.78, 0.34));
    float3 color = mix(left, right, sin(5.0 * (0.5 - point.x) / M_PI_F));

    // Rotate four frames independently, painting from back to front.
    const float4 blur = float4(0.001, 0.002, 0.0035, 0.005);
    for (int i = 3; i >= 0; --i) {
        float angle = u.vrms[i] * 2.0 * M_PI_F;
        float c = cos(angle), s = sin(angle);
        float2x2 rotation = float2x2(float2(c, -s), float2(s, c));
        float2 p = abs(rotation * float2(-point.x, point.y));
        float2 size = float2(0.02 + i * 0.01, 1.0 - i * 0.1);
        float2 offset = float2(0.3, 0);
        float3 tint = hsvToRGB(float3(u.vrms[i], 0.5 + i * 0.1, 1));
        color = mix(color, tint, blurredBar(p - offset, size, blur[i]));
        color = mix(color, tint, blurredBar(p.yx - offset, size, blur[i]));
    }
    return float4(color, 1);
}

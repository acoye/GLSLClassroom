//
//  EX_2.metal
//  ShaderInitiation
//
//  Original GLSL source at GLSL/EX_2.fsh by Adrien Coye de Brunélis (2017).
//

#include "Classroom.h"

fragment float4 exercise2(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    const float2 point [[maybe_unused]] = centered(position.xy, u.resolution);
    // TODO: Replace the constant with a call to rectangle using point and rectangleSize.
    float mask = 1.0;
    return float4(float3(mask), 1);
}

//
//  EX_4.metal
//  ShaderInitiation
//
//  Original GLSL source at GLSL/EX_4.fsh by Adrien Coye de Brunélis (2017).
//

#include "Classroom.h"

fragment float4 exercise4(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 point = centered(position.xy, u.resolution) - bottomRight;
    float mask = 0;
    // TODO: Repeat three times, adding pitch.y to point.y after each rectangle.
    mask += rectangle(point, rectangleSize);
    return float4(float3(mask), 1);
}

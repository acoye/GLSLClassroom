//
//  EX_3.metal
//  ShaderInitiation
//
//  Original GLSL source at GLSL/EX_3.fsh by Adrien Coye de Brunélis (2017).
//

#include "Classroom.h"

fragment float4 exercise3(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 point = centered(position.xy, u.resolution);
    // TODO: Move the origin to bottomRight.
    float mask = rectangle(point, rectangleSize);
    return float4(float3(mask), 1);
}

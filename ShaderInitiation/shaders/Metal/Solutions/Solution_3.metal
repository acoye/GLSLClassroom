//
//  Solution_3.metal
//  ShaderInitiation
//
//  Original GLSL source at GLSL/Solutions/EX_3.fsh by Adrien Coye de Brunélis (2017).
//

#include "../Classroom.h"

fragment float4 solution3(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 point = centered(position.xy, u.resolution) - bottomRight;
    float mask = rectangle(point, rectangleSize);
    return float4(float3(mask), 1);
}

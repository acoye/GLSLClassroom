//
//  EX_5.metal
//  ShaderInitiation
//
//  Original GLSL source at GLSL/EX_5.fsh by Adrien Coye de Brunélis (2017).
//

#include "Classroom.h"

fragment float4 exercise5(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 origin = centered(position.xy, u.resolution) - bottomRight;
    float3 color = float3(0);
    for (int column = 0; column < 5; ++column) {
        float2 point = origin;
        for (int row = 0; row < columnHeight(column); ++row) {
            // TODO: Replace white with the result of columnColor.
            color += float3(1) * rectangle(point, rectangleSize);
            point.y += pitch.y;
        }
        origin.x += pitch.x;
    }
    return float4(color, 1);
}

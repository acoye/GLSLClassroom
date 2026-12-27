//
//  Solution_4.metal
//  ShaderInitiation
//
//  Original GLSL source at GLSL/Solutions/EX_4.fsh by Adrien Coye de Brunélis (2017).
//

#include "../Classroom.h"

fragment float4 solution4(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 point = centered(position.xy, u.resolution) - bottomRight;
    float mask = 0;
    for (int row = 0; row < 3; ++row) {
        mask += rectangle(point, rectangleSize);
        point.y += pitch.y;
    }
    return float4(float3(mask), 1);
}

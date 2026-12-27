//
//  EX_6.metal
//  ShaderInitiation
//
//  Original GLSL source at GLSL/EX_6.fsh by Adrien Coye de Brunélis (2017).
//

#include "Classroom.h"

fragment float4 exercise6(float4 position [[position]], constant Uniforms &u [[buffer(0)]],
                         texture2d<float> u_texture [[texture(0)]],
                         texture2d<float> u_noise [[texture(1)]]) {
    float2 point = centered(position.xy, u.resolution) - bottomRight;
    float3 color = float3(0);
    for (int column = 0; column < 5; ++column) {
        // TODO: Drive the height with animatedHeight(column, u.vrms, u.logoGain).
        int height = columnHeight(column);
        color += drawColumn(point, column, height);
        point.x += pitch.x;
    }
    return float4(color, 1);
}

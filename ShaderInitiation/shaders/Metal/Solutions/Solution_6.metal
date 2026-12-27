#include "../Classroom.h"

fragment float4 solution6(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 point = centered(position.xy, u.resolution) - bottomRight;
    float3 color = float3(0);
    for (int column = 0; column < 5; ++column) {
        int height = animatedHeight(column, u.vrms);
        color += drawColumn(point, column, height);
        point.x += pitch.x;
    }
    return float4(color, 1);
}

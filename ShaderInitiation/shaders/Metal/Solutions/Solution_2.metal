#include "../Classroom.h"

fragment float4 solution2(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 point = centered(position.xy, u.resolution);
    float mask = rectangle(point, rectangleSize);
    return float4(float3(mask), 1);
}

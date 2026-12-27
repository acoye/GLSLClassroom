#include <metal_stdlib>
using namespace metal;

// Match Swift's field order and alignment. The renderer sends one copy per frame.
struct Uniforms {
    float4 vrms;
    float2 resolution;
    float time;
    float beat;
    float rms;
};

struct VertexOutput {
    float4 position [[position]];
};

vertex VertexOutput fullscreenVertex(uint id [[vertex_id]]) {
    // One oversized triangle covers the entire viewport.
    const float2 corners[] = { float2(-1, -1), float2(3, -1), float2(-1, 3) };
    return { float4(corners[id], 0, 1) };
}

// Metal counts pixels from the top left. Move (0, 0) to the center and use
// the shorter side as one unit so shapes keep their proportions on rotation.
float2 centered(float2 pixel, float2 resolution) {
    return (pixel - 0.5 * resolution) / min(resolution.x, resolution.y);
}

constant float2 rectangleSize = float2(0.171, 0.0428);
constant float margin = 0.0214;
constant float2 pitch = rectangleSize + margin;
constant float2 bottomRight = float2(2, 1.75) * pitch;

// Return 1 inside the rectangle and 0 outside, smoothing a pixel at the edges.
float rectangle(float2 point, float2 size) {
    float2 edge = 0.5 * size - abs(point);
    float2 radius = 0.5 * fwidth(point);
    float2 coverage = smoothstep(-radius, radius, edge);
    return coverage.x * coverage.y;
}

// Count columns from right to left and rows from the bottom up.
int columnHeight(int column) {
    const int heights[] = { 5, 3, 7, 5, 8 };
    return heights[column];
}

float3 columnColor(int column, int row) {
    const float3 base[] = {
        float3(255, 0, 0), float3(255, 237, 0), float3(255, 0, 146),
        float3(190, 214, 47), float3(0, 199, 242)
    };
    const float3 pastel[] = {
        float3(255, 170, 170), float3(255, 237, 0), float3(255, 194, 229),
        float3(221, 232, 155), float3(193, 241, 252)
    };
    return (row < 3 ? base[column] : pastel[column]) / 255.0;
}

int animatedHeight(int column, float4 vrms) {
    // Each component is a different slice of recent audio history.
    // Square the amplitude to emphasize peaks.
    float4 amplitude = 3.0 * vrms;
    float4 level = saturate(amplitude * amplitude);
    const float heights[] = {
        5 * level.w, 3 * level.w, 7 * level.z, 5 * level.y, 7 * level.x
    };
    return int(heights[column]);
}

// MARK: Exercises

fragment float4 exercise1() {
    // TODO: Change this RGBA color to opaque blue.
    return float4(1, 0, 0, 1);
}

fragment float4 exercise2(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    const float2 point [[maybe_unused]] = centered(position.xy, u.resolution);
    // TODO: Replace the constant with a call to rectangle using point and rectangleSize.
    float mask = 1.0;
    return float4(float3(mask), 1);
}

fragment float4 exercise3(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 point = centered(position.xy, u.resolution);
    // TODO: Move the origin to bottomRight.
    float mask = rectangle(point, rectangleSize);
    return float4(float3(mask), 1);
}

fragment float4 exercise4(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 point = centered(position.xy, u.resolution) - bottomRight;
    float mask = 0;
    // TODO: Repeat three times, adding pitch.y to point.y after each rectangle.
    mask += rectangle(point, rectangleSize);
    return float4(float3(mask), 1);
}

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

float3 drawColumn(float2 point, int column, int height) {
    float3 color = float3(0);
    for (int row = 0; row < height; ++row) {
        color += columnColor(column, row) * rectangle(point, rectangleSize);
        point.y += pitch.y;
    }
    return color;
}

fragment float4 exercise6(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 point = centered(position.xy, u.resolution) - bottomRight;
    float3 color = float3(0);
    for (int column = 0; column < 5; ++column) {
        // TODO: Drive the height with animatedHeight and u.vrms.
        int height = columnHeight(column);
        color += drawColumn(point, column, height);
        point.x += pitch.x;
    }
    return float4(color, 1);
}

// MARK: Solutions

fragment float4 solution1() {
    return float4(0, 0, 1, 1);
}

fragment float4 solution2(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 point = centered(position.xy, u.resolution);
    float mask = rectangle(point, rectangleSize);
    return float4(float3(mask), 1);
}

fragment float4 solution3(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 point = centered(position.xy, u.resolution) - bottomRight;
    float mask = rectangle(point, rectangleSize);
    return float4(float3(mask), 1);
}

fragment float4 solution4(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 point = centered(position.xy, u.resolution) - bottomRight;
    float mask = 0;
    for (int row = 0; row < 3; ++row) {
        mask += rectangle(point, rectangleSize);
        point.y += pitch.y;
    }
    return float4(float3(mask), 1);
}

fragment float4 solution5(float4 position [[position]], constant Uniforms &u [[buffer(0)]]) {
    float2 origin = centered(position.xy, u.resolution) - bottomRight;
    float3 color = float3(0);
    for (int column = 0; column < 5; ++column) {
        float2 point = origin;
        for (int row = 0; row < columnHeight(column); ++row) {
            color += columnColor(column, row) * rectangle(point, rectangleSize);
            point.y += pitch.y;
        }
        origin.x += pitch.x;
    }
    return float4(color, 1);
}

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

// MARK: Bonus demo, adapted from Adrien Coye de Brunélis's ShaderDemo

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

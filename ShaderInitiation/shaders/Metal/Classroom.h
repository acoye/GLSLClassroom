//
//  Classroom.h
//  ShaderInitiation
//
//  Shared helpers adapted from Adrien Coye de Brunélis’s GLSL exercises (2017).
//  Rectangle masking follows The Book of Shaders, https://thebookofshaders.com/07/
//

#pragma once

#include <metal_stdlib>
using namespace metal;

// Match the normalized, repeating, linearly filtered OpenGL ES samplers.
constexpr sampler classroomSampler(coord::normalized, address::repeat, filter::linear);

// Match Swift's field order and alignment. The renderer sends one copy per frame.
struct Uniforms {
    float4 vrms;
    float2 resolution;
    float time;
    float beat;
    float rms;
    float logoGain;
};

// Metal counts pixels from the top left. Move (0, 0) to the center and use
// the shorter side as one unit so shapes keep their proportions on rotation.
inline float2 centered(float2 pixel, float2 resolution) {
    return (pixel - 0.5 * resolution) / min(resolution.x, resolution.y);
}

static constant float2 rectangleSize = float2(0.171, 0.0428);
static constant float margin = 0.0214;
static constant float2 pitch = rectangleSize + margin;
static constant float2 bottomRight = float2(2, 1.75) * pitch;

// Return 1 inside the rectangle and 0 outside, smoothing a pixel at the edges.
inline float rectangle(float2 point, float2 size) {
    float2 edge = 0.5 * size - abs(point);
    float2 radius = 0.5 * fwidth(point);
    float2 coverage = smoothstep(-radius, radius, edge);
    return coverage.x * coverage.y;
}

// Count columns from right to left and rows from the bottom up.
inline int columnHeight(int column) {
    const int heights[] = { 5, 3, 7, 5, 8 };
    return heights[column];
}

inline float3 columnColor(int column, int row) {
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

inline int animatedHeight(int column, float4 vrms, float gain) {
    // Each component is a different slice of recent audio history.
    // Square the amplitude to emphasize peaks.
    float4 amplitude = gain * vrms;
    float4 level = saturate(amplitude * amplitude);
    const float heights[] = {
        5 * level.w, 3 * level.w, 7 * level.z, 5 * level.y, 7 * level.x
    };
    return int(heights[column]);
}

inline float3 drawColumn(float2 point, int column, int height) {
    float3 color = float3(0);
    for (int row = 0; row < height; ++row) {
        color += columnColor(column, row) * rectangle(point, rectangleSize);
        point.y += pitch.y;
    }
    return color;
}

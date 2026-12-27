//
//  Fullscreen.metal
//  ShaderInitiation
//
//  Full-screen triangle for Adrien Coye de Brunélis’s shader classroom.
//

#include <metal_stdlib>
using namespace metal;

struct VertexOutput {
    float4 position [[position]];
};

vertex VertexOutput fullscreenVertex(uint id [[vertex_id]]) {
    // One oversized triangle covers the entire viewport.
    const float2 corners[] = { float2(-1, -1), float2(3, -1), float2(-1, 3) };
    return { float4(corners[id], 0, 1) };
}

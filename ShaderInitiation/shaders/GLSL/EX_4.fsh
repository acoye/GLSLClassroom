//
//  EX_4.fsh
//  ShaderInitiation
//
//  Original GLSL exercise by Adrien Coye de Brunélis (2017).
//

#ifdef GL_ES
precision highp float;
#endif

uniform vec2 u_resolution;
varying highp vec2 v_tex_coord;

const vec2 DZR_RECTANGLE = vec2(0.171, 0.0428);
const float DZR_RECTANGLE_MARGIN = 0.0214;
const vec2 pitch = DZR_RECTANGLE + DZR_RECTANGLE_MARGIN;
const vec2 bottomRight = vec2(2.0, 1.75) * pitch;

// One unit spans the shorter side. Positive y points down.
vec2 centered(vec2 uv) {
    return (uv - 0.5) * u_resolution / min(u_resolution.x, u_resolution.y);
}

// Smooth a one-pixel transition at the border.
// See https://thebookofshaders.com/07/
float is_coordinates_within_rectangle(vec2 coordinates, vec2 size) {
    vec2 edge = 0.5 * size - abs(coordinates);
    float radius = 0.5 / min(u_resolution.x, u_resolution.y);
    vec2 coverage = smoothstep(vec2(-radius), vec2(radius), edge);
    return coverage.x * coverage.y;
}

void main() {
    vec2 coordinates = centered(v_tex_coord);
    coordinates -= bottomRight;
    float mask = 0.0;
    // TODO: Repeat three times, adding pitch.y to coordinates.y after each rectangle.
    mask += is_coordinates_within_rectangle(coordinates, DZR_RECTANGLE);
    gl_FragColor = vec4(vec3(mask), 1.0);
}

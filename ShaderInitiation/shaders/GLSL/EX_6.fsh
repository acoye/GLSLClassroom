//
//  EX_6.fsh
//  ShaderInitiation
//
//  Original GLSL exercise by Adrien Coye de Brunélis (2017).
//

#ifdef GL_ES
precision highp float;
#endif

uniform vec2 u_resolution;
varying highp vec2 v_tex_coord;
uniform vec4 u_vrms;
uniform float u_time;
uniform float u_beat;
uniform float u_rms;
uniform float u_logoGain;
uniform sampler2D u_texture;
uniform sampler2D u_noise;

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

// dzr colors
#define DZR_RGB_VEC3(r, g, b) vec3(r/255.0, g/255.0, b/255.0)

#define DZR_RED_COLOR       DZR_RGB_VEC3(255.0,     0.0,    0.0)
#define DZR_YELLOW_COLOR    DZR_RGB_VEC3(255.0,     237.0,  0.0)
#define DZR_PURPLE_COLOR    DZR_RGB_VEC3(255.0,     0.0,    146.0)
#define DZR_GREEN_COLOR     DZR_RGB_VEC3(190.0,     214.0,  47.0)
#define DZR_BLUE_COLOR      DZR_RGB_VEC3(0.0,       199.0,  242.0)

#define DZR_RED_PASTEL_COLOR       DZR_RGB_VEC3(255.0,     170.0,    170.0)
#define DZR_PURPLE_PASTEL_COLOR    DZR_RGB_VEC3(255.0,     194.0,    229.0)
#define DZR_GREEN_PASTEL_COLOR     DZR_RGB_VEC3(221.0,     232.0,    155.0)
#define DZR_BLUE_PASTEL_COLOR      DZR_RGB_VEC3(193.0,     241.0,    252.0)

// number of items in a vertical stack
int num_of_rectangles_for_column (int section) {
    int offset = 0;
    if (section == 0) {
        offset = 2;
    } else if (section == 2) {
        offset = 4;
    } else if (section == 3) {
        offset = 2;
    } else if (section == 4) {
        offset = 5;
    }

    return 3 + offset;
}

// get a color for a rectangle
vec3 color_for_index_path(int column, int row) {
    vec3 color = vec3(1.0);
    if (column == 0) {
        if (row > 2) {
            color = DZR_RED_PASTEL_COLOR;
        } else {
            color = DZR_RED_COLOR;
        }
    } else if (column == 1) {
        color = DZR_YELLOW_COLOR;
    } else if (column == 2) {
        if (row > 2) {
            color = DZR_PURPLE_PASTEL_COLOR;
        } else {
            color = DZR_PURPLE_COLOR;
        }
    } else if (column == 3) {
        if (row > 2) {
            color = DZR_GREEN_PASTEL_COLOR;
        } else {
            color = DZR_GREEN_COLOR;
        }
    } else if (column == 4) {
        if (row > 2) {
            color = DZR_BLUE_PASTEL_COLOR;
        } else {
            color = DZR_BLUE_COLOR;
        }
    }

    return color;
}

int num_of_rectangles_for_column_animated (int section) {
    // Square the amplitude to emphasize peaks.
    vec4 amplitude = u_logoGain * u_vrms;
    vec4 rms_pow = clamp(amplitude * amplitude, 0.0, 1.0);
    int offset = 0;
    if (section == 0) {
        offset = int(rms_pow.w * 5.0);
    } else if (section == 1) {
        offset = int(rms_pow.w * 3.0);
    } else if (section == 2) {
        offset = int(rms_pow.z * 7.0);
    } else if (section == 3) {
        offset = int(rms_pow.y * 5.0);
    } else if (section == 4) {
        offset = int(rms_pow.x * 7.0);
    }

    return offset;
}

void main() {
    vec2 coordinates = centered(v_tex_coord);
    coordinates -= bottomRight;
    vec3 color = vec3(0.0);

    for (int column = 0; column < 5; ++column) {
        vec2 point = coordinates;
        // TODO: Use num_of_rectangles_for_column_animated to respond to music.
        int height = num_of_rectangles_for_column(column);
        // GLSL ES 1.00 needs a constant loop bound.
        for (int row = 0; row < 8; ++row) {
            if (row >= height) break;
            float mask = is_coordinates_within_rectangle(point, DZR_RECTANGLE);
            color += color_for_index_path(column, row) * mask;
            point.y += pitch.y;
        }
        coordinates.x += pitch.x;
    }

    gl_FragColor = vec4(color, 1.0);
}

//
//  Textures.fsh
//  ShaderInitiation
//
//  Bonus exercise using the classroom's spectrum and noise textures.
//

#ifdef GL_ES
precision highp float;
#endif

varying highp vec2 v_tex_coord;
uniform vec2 u_resolution;
uniform sampler2D u_texture;
uniform sampler2D u_noise;

void main() {
    vec2 uv = v_tex_coord;
    float grain = texture2D(u_noise, uv * u_resolution / 256.0).r;
    vec3 background = vec3(0.03, 0.04, 0.12) + 0.12 * grain;

    // Give bass frequencies more space by squaring the column position.
    float column = 32.0 * uv.x;
    float x = (floor(column) + 0.5) / 32.0;
    float bin = floor(x * x * 512.0);
    float power = texture2D(u_texture, vec2((bin + 0.5) / 512.0, 0.5)).r;

    // Reflect the spectrum across the center and leave a gap between bars.
    float height = 0.42 * min(1.0, 2.0 * sqrt(power));
    float distanceFromCenter = abs(uv.y - 0.5);
    float bar = step(0.09, fract(column)) * (1.0 - step(0.91, fract(column)));
    bar *= 1.0 - step(height, distanceFromCenter);
    vec3 tint = mix(vec3(0.1, 1.0, 0.9), vec3(1.0, 0.2, 0.7), x);
    gl_FragColor = vec4(mix(background, tint, bar), 1.0);
}

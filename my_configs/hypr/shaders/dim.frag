// Full-screen software dim overlay for Hyprland.
// Applied through the `decoration:screen_shader` option by dim-screen.sh
// (auto dim after 45s idle + manual keybind: SUPER + SHIFT + D).
//
// Tune the dim level with DIM: 1.0 = no dim, 0.0 = black. Default 0.65.
//
// NOTE: since Hyprland 0.50, screen shaders must be written in GLSL ES 3.00
// (#version 300 es, in/out, texture()) - the legacy varying/gl_FragColor style
// fails to link with "all shaders must use same shading language version".

#version 300 es
precision highp float;

in vec2 v_texcoord;
out vec4 FragColor;
uniform sampler2D tex;

const float DIM = 0.65;

void main() {
    vec4 color = texture(tex, v_texcoord);
    FragColor = vec4(color.rgb * DIM, color.a);
}

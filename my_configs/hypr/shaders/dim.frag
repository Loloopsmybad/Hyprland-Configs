// Full-screen software dim overlay for Hyprland.
// Applied through the `decoration:screen_shader` keyword by toggle-dim.sh
// (default keybind: SUPER + SHIFT + D).
//
// Tune the dim level with DIM: 1.0 = no dim, 0.0 = black. Default 0.65.

precision mediump float;

varying vec2 v_texcoord;
uniform sampler2D tex;

const float DIM = 0.65;

void main() {
    vec4 color = texture2D(tex, v_texcoord);
    gl_FragColor = vec4(color.rgb * DIM, color.a);
}

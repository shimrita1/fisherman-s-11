shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform vec4 panel_color : source_color = vec4(0.2, 0.5, 0.8, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 1.0;

void fragment() {
    vec3 base = texture(screen_texture, SCREEN_UV).rgb;
    vec3 blend = panel_color.rgb;

    vec3 result = mix(
        2.0 * base * blend,
        1.0 - 2.0 * (1.0 - base) * (1.0 - blend),
        step(vec3(0.5), blend)
    );

    COLOR = vec4(result, COLOR.a * panel_color.a * strength);
}
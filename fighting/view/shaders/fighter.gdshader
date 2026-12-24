shader_type canvas_item;
// Brilho de acerto e tinta de status sobre o sprite, sem mudar a textura original.

uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec3 flash_color : source_color = vec3(1.0);
uniform float tint : hint_range(0.0, 1.0) = 0.0;
uniform vec3 tint_color : source_color = vec3(1.0, 0.2, 0.2);

void fragment() {
	vec4 base = COLOR;
	vec3 color = mix(base.rgb, base.rgb * tint_color * 1.6, tint);
	COLOR = vec4(mix(color, flash_color, flash), base.a);
}

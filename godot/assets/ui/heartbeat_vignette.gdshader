shader_type canvas_item;

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float pulse : hint_range(0.0, 1.0) = 0.0;
uniform vec4 edge_color : source_color = vec4(0.76, 0.05, 0.08, 1.0);

void fragment() {
	vec2 centered = (UV - vec2(0.5)) * vec2(1.18, 1.0);
	float dist = length(centered) * 1.4142;
	// Keep the center 100% clear so Sang's path and puzzle numbers stay sharp.
	float inner_clear = mix(0.56, 0.44, intensity);
	float outer_edge = 1.02;
	float ring = smoothstep(inner_clear, outer_edge, dist);
	float breath = 0.80 + 0.20 * pulse;
	float alpha = clamp(ring * intensity * 0.72 * breath, 0.0, 0.74);
	COLOR = vec4(edge_color.rgb, alpha);
}

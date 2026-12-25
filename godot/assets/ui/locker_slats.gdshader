shader_type canvas_item;

uniform float visibility : hint_range(0.0, 1.0) = 0.0;
uniform vec4 slat_color : source_color = vec4(0.025, 0.032, 0.05, 1.0);

void fragment() {
	// Horizontal locker louver slats framing a narrow dim viewing band in the center.
	float dist_y = abs(UV.y - 0.5);
	float dist_x = abs(UV.x - 0.5);

	// Outer locker metal frame edges
	float frame_x = smoothstep(0.32, 0.48, dist_x);
	float frame_y = smoothstep(0.18, 0.36, dist_y);
	float frame_mask = clamp(max(frame_x, frame_y), 0.0, 1.0);

	// Crisp horizontal ventilation slits inside the middle viewing window
	float slat_wave = sin((UV.y - 0.5) * 78.0);
	float slat_bar = smoothstep(0.05, 0.32, slat_wave);
	float slat_rim = smoothstep(-0.08, 0.08, slat_wave) * (1.0 - slat_bar);

	// Inside slits: clear dim peek (alpha ~0.16), on slat bars: dark iron (alpha ~0.88), frame: ~0.94
	float peek_alpha = mix(0.16, 0.88, slat_bar);
	float final_alpha = mix(peek_alpha, 0.94, frame_mask) * visibility;
	vec3 col = mix(slat_color.rgb, vec3(0.14, 0.17, 0.24), slat_rim * (1.0 - frame_mask) * 0.65);
	COLOR = vec4(col, clamp(final_alpha, 0.0, 0.95));
}


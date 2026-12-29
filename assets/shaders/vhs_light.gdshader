shader_type canvas_item;
// Agente 3 — Shader VHS ligero optimizado para 60 FPS en gama media.

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float scanline_strength : hint_range(0.0, 0.35) = 0.12;
uniform float chroma_offset : hint_range(0.0, 0.006) = 0.0018;
uniform float glitch_intensity : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	float wave = sin(uv.y * 90.0 + TIME * 8.0) * 0.002 * glitch_intensity;
	vec2 shifted_uv = vec2(uv.x + wave, uv.y);

	float r = texture(screen_texture, shifted_uv + vec2(chroma_offset, 0.0)).r;
	float g = texture(screen_texture, shifted_uv).g;
	float b = texture(screen_texture, shifted_uv - vec2(chroma_offset, 0.0)).b;

	vec3 col = vec3(r, g, b);
	float scan = sin(uv.y * 540.0) * scanline_strength;
	col -= scan;

	// Viñeta sutil para atmósfera de horror
	float dist = distance(uv, vec2(0.5));
	col *= smoothstep(0.95, 0.38, dist);

	COLOR = vec4(col, 1.0);
}

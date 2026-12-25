shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(0.17, 0.11, 0.10, 1.0);

void fragment() {
	// COLOR to już tekstura + Tint – nie ruszamy go dla szczura
	if (COLOR.a < 0.1) {
		vec2 px = TEXTURE_PIXEL_SIZE;
		float a = texture(TEXTURE, UV + vec2(px.x, 0.0)).a
				+ texture(TEXTURE, UV - vec2(px.x, 0.0)).a
				+ texture(TEXTURE, UV + vec2(0.0, px.y)).a
				+ texture(TEXTURE, UV - vec2(0.0, px.y)).a;
		if (a > 0.0) {
			COLOR = outline_color;
		}
	}
}

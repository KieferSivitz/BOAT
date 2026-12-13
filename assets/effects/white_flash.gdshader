shader_type canvas_item;

uniform bool active = false;

void fragment() {
	vec4 previous_color = texture(TEXTURE, UV);
	float mult = 2.0;
	vec4 white_color = vec4(previous_color.r * mult, previous_color.g * mult, previous_color.b * mult, previous_color.a);
	vec4 new_color = previous_color;
	if (active) {
		new_color = white_color;
	}
	COLOR = new_color;
}
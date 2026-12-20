shader_type canvas_item;

uniform float turn = 0.0;
uniform vec2 card_size = vec2(88.0, 132.0);

void vertex() {
	vec2 center = card_size * 0.5;
	vec2 offset = VERTEX - center;
	float depth = offset.x * sin(turn);
	float perspective = 1.0 / (1.0 + depth / 175.0);
	VERTEX = center + vec2(offset.x * cos(turn), offset.y) * perspective;
}

shader_type canvas_item;

uniform vec2 screen_size = vec2(1920.0, 1080.0);
uniform vec2 center = vec2(960.0, 540.0);
uniform float opening = 1.0;

void fragment() {
	float radius = opening * length(screen_size);
	float dist = distance(UV * screen_size, center);
	COLOR = vec4(0.0, 0.0, 0.0, smoothstep(radius - 2.0, radius + 2.0, dist + 2.0));
}

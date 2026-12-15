shader_type canvas_item;
// Recolours vehicle paint. Paint layers are drawn in five greys (see
// tools/spritekit.py) and tinted with the paint colour, passed as the draw
// colour (or `tint`). Instead of a flat multiply, each grey maps onto a ramp
// built from the paint: purple-ish shadows, warm highlights, so every paint
// job keeps its shading.
//
// With a non-white colour, only greys are recoloured: other colours in the
// same image (outlines, a jacket, eyes) keep their own colour, so one image
// can hold skin in greys next to fixed-colour clothes. Pure white is still
// multiplied (glows take the colour they're drawn with). With white, it's
// the usual texture times colour, so the whole buddy can use this material.

uniform vec4 tint : source_color = vec4(1.0);

const float DARKEST = 92.0 / 255.0;
const float LIGHTEST = 237.0 / 255.0;

vec3 ramp(vec3 paint, float t) {
	vec3 outline = mix(paint * 0.28, vec3(0.13, 0.08, 0.2), 0.45);
	vec3 shadow = mix(paint * 0.68, vec3(0.25, 0.2, 0.45), 0.18);
	vec3 light = mix(paint, vec3(1.0, 0.96, 0.85), 0.28);
	vec3 highlight = mix(paint, vec3(1.0, 0.98, 0.92), 0.6);
	if (t < 0.25) return mix(outline, shadow, t / 0.25);
	if (t < 0.5) return mix(shadow, paint, (t - 0.25) / 0.25);
	if (t < 0.75) return mix(paint, light, (t - 0.5) / 0.25);
	return mix(light, highlight, (t - 0.75) / 0.25);
}

// In fragment(), COLOR already includes the texture, so keep the plain draw colour.
varying vec4 draw_color;

void vertex() {
	draw_color = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec4 color = draw_color * tint;
	bool grey = abs(tex.r - tex.g) < 0.01 && abs(tex.g - tex.b) < 0.01 && tex.r < 0.97;
	bool tinted = distance(color.rgb, vec3(1.0)) > 0.01;
	if (grey && tinted) {
		float t = clamp((tex.r - DARKEST) / (LIGHTEST - DARKEST), 0.0, 1.0);
		COLOR = vec4(ramp(color.rgb, t), tex.a * color.a);
	} else if (tinted && tex.r < 0.97) {
		COLOR = vec4(tex.rgb, tex.a * color.a);
	} else {
		COLOR = tex * color;
	}
}

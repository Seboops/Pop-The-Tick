shader_type canvas_item;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 tex = texture(TEXTURE,UV);
	vec2 uv = UV-vec2(0.05,0.5);
	float dist = sqrt(uv.x*uv.x + uv.y*uv.y)/2.0;
	vec4 ring = vec4(sin(dist*10.0));
	COLOR = tex;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

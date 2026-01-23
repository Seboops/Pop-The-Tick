shader_type canvas_item;

uniform vec4 color : source_color;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 tex = texture(TEXTURE,UV);

	float output_alpha = tex.a * color.a;

	COLOR = vec4(color.r,color.g,color.b,output_alpha);

}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

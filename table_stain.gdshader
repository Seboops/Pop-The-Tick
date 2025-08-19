shader_type canvas_item;
uniform sampler2D stainTexture : filter_nearest;
uniform vec2 stainOffset;
void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	
	
	vec4 tex = texture(TEXTURE,UV);
	vec2 modifiedStainUV = UV;
	modifiedStainUV *= (vec2(textureSize(TEXTURE,0))/vec2(textureSize(stainTexture,0)));
	modifiedStainUV -= stainOffset/ vec2(textureSize(stainTexture,0)) ;
	vec4 stain = texture(stainTexture, modifiedStainUV);
	
	COLOR = mix(tex,stain,stain.a);

}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

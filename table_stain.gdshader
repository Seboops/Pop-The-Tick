shader_type canvas_item;
uniform sampler2D stainTexture : filter_nearest;
uniform vec2 stainOffset;
uniform bool transparent_background;

mat4 brightness_matrix(float b){
	return mat4(
		vec4(1,0,0,0),
		vec4(0,1,0,0),
		vec4(0,0,1,0),
		vec4(b,b,b,1)
	);
}

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	
	
	vec4 tex = texture(TEXTURE,UV);
	vec2 modifiedStainUV = UV;
	modifiedStainUV *= (vec2(textureSize(TEXTURE,0))/vec2(textureSize(stainTexture,0)));
	modifiedStainUV -= stainOffset/ vec2(textureSize(stainTexture,0)) ;
	vec4 stain = texture(stainTexture, modifiedStainUV);
	
	//COLOR = vec4(tex.rgb - ((1.0-stain.rgb)*stain.a),tex.a);
	//float Brightness = (tex.r * 0.2126) + (tex.g * 0.7152) + (tex.b * 0.0722);
	//float stainBrightness =  (stain.r * 0.2126) + (stain.g * 0.7152) + (stain.b * 0.0722);
	vec4 darkenedTex = stain;
	if(!transparent_background)
	{
		darkenedTex = vec4(mix(tex.rgb,vec3(min(tex.r,stain.r),min(tex.g,stain.g),min(tex.b,stain.b)),stain.a),tex.a);
	}
	COLOR = darkenedTex;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

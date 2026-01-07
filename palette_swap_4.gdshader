shader_type canvas_item;

uniform vec4 base_color_one : source_color; 
uniform vec4 base_color_two : source_color; 
uniform vec4 base_color_three : source_color; 
uniform vec4 base_color_four : source_color; 
uniform vec4 replacement_color_one : source_color; 
uniform vec4 replacement_color_two : source_color; 
uniform vec4 replacement_color_three : source_color; 
uniform vec4 replacement_color_four : source_color; 

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 tex = texture(TEXTURE,UV);
	
	int colorID;
	if(tex == base_color_one) colorID = 1;
	else if(tex == base_color_two) colorID = 2;
	else if(tex == base_color_three) colorID = 3;
	else if(tex == base_color_four) colorID = 4;
	
	switch(colorID)
	{
		default: break;
		case 1: 
		{
			tex = replacement_color_one;
			break;
		}
		case 2: 
		{
			tex = replacement_color_two;
			break;
		}
		case 3: 
		{
			tex = replacement_color_three;
			break;
		}
		case 4: 
		{
			tex = replacement_color_four;
			break;
		}
	}
	
	
	COLOR = tex;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

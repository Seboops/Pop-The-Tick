shader_type canvas_item;

uniform vec2 size = vec2(100, 100);
// If you intend to read from mipmaps with `textureLod()` LOD values greater than `0.0`,
// use `filter_nearest_mipmap` instead. This shader doesn't require it.
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
        vec2 norm_size = size * SCREEN_PIXEL_SIZE;
		float scaleFactor = 32.0;
        vec2 uv = (floor((SCREEN_UV * vec2(scaleFactor,scaleFactor)) / norm_size) / vec2(scaleFactor,scaleFactor)) * norm_size;

        COLOR = textureLod(screen_texture,uv,0.0);
		//COLOR = vec4(uv.x,uv.y,0,1);
		
}
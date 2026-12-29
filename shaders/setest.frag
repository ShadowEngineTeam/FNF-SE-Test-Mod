#pragma header
uniform float uFloat;
uniform int uInt;
uniform bool uBool;
uniform vec3 uVec;
uniform ivec2 uIVec;
uniform bvec2 uBVec;
uniform sampler2D uImage;

void main()
{
	vec4 color = flixel_texture2D(bitmap, openfl_TextureCoordv) + texture2D(uImage, openfl_TextureCoordv) * 0.01;
	color.rgb += uVec * uFloat * 0.01 + float(uInt + uIVec.x) * 0.001 + (uBool || uBVec.x ? 0.01 : 0.0);
	gl_FragColor = color;
}

shader_type canvas_item;

vec3 palette( in float t)
{
    vec3 a = vec3(0.868, 0.778, 0.500);
    vec3 b = vec3(0.118, 0.358, 0.500);
    vec3 c = vec3(1.000, 1.000, 1.000);
    vec3 d = vec3(0.000, 0.333, 0.667);
    
    return a + b*cos( 6.283185*(c*t+d) );
}

void fragment() {
	
	vec2 iResolution = 1. / SCREEN_PIXEL_SIZE.xy;
	
	vec2 uv = (FRAGCOORD.xy * 2.0 - iResolution.xy) / iResolution.y;
    vec2 uv0 = uv;
    vec3 final = vec3(0.0);

    for (float i = 0.0; i < 1.4; i++) {
        uv = fract(uv * 1.0) - 0.5;
        
        float d = length(uv);
    
        vec3 col = palette(length(uv0) + TIME*.4);
    
        d = sin(d*8. + TIME*.4)/8.;
        d = abs(d);
        
        d = pow(0.01 / d, 2.0);
        
        final += col * d;
    }

    
    COLOR = vec4(final, 1.0);
}

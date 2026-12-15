// The same cutout on boughs and leaves keeps the traveler readable when a
// canopy passes between the spring arm and the character. Ignore the minimap.
global uniform vec3 traveler_focus;
bool obstructs(vec3 eye,vec3 focus,vec2 pixel){
	if(focus.z < -7. || focus.z > -.01 || eye.z < focus.z-.36) return false;
	vec2 offset = eye.xy - focus.xy*(eye.z/focus.z);
	float radius = length(offset*vec2(1.,.79));
	float f = smoothstep(.86,1.49,radius);
	float threshold = fract(52.982*fract(dot(pixel,vec2(.06711,.005837))));
	return f < threshold;
}

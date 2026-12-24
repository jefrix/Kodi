shader_type spatial;
render_mode unshaded;
uniform float tide;
varying vec2 world;
void vertex(){
 world = (MODEL_MATRIX * vec4(VERTEX,1.)).xz;
 VERTEX.y += .1*sin(world.x*1.8+tide)+.14*sin(world.y*.8+tide*1.2);
}
void fragment(){
 vec2 p=world*vec2(1.2,4.);
 float swell=sin(p.y+sin(p.x*.6+tide)+tide*1.6)+cos(p.x+tide*.8)+sin(p.y*.41-tide);
 vec3 c=mix(vec3(.012,.23,.39),vec3(.03,.59,.64),smoothstep(-2.,2.,swell));
 if(swell>2.4)c=vec3(.67,.94,.91);
 ALBEDO=c;
}


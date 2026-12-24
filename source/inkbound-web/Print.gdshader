shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture,filter_nearest;
uniform float ink = 1.0;
float gray(vec2 uv){return dot(texture(screen,uv).rgb,vec3(.299,.587,.114));}
void fragment(){
 vec2 p=SCREEN_UV;
 // Keep the print dots the same size on every screen.
 vec2 size=vec2(720.*SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x,720.);
 float g=gray(p);
 float edge=abs(g-gray(p+vec2(.0015,0.)))+abs(g-gray(p+vec2(0.,.002)));
 float dotmask=step(.7,sin(p.x*size.x*1.4)*cos(p.y*size.y*1.4));
 float shade=floor(g*5.)*.23-edge*1.6-dotmask*.16;
 COLOR=vec4(mix(texture(screen,p).rgb,vec3(.99,.965,.89)*clamp(shade+.1,.035,1.),ink),1.);
}

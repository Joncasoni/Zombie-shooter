shader_type sky;
render_mode disable_fog;

float seed(vec3 p) {
    p = fract(p*vec3(.1031,.1030,.0973));
    p += dot(p,p.yxz+33.33);
    return fract((p.x+p.y)*p.z);
}
float noise_field(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f *= f*(3.-2.*f);
    return mix(mix(seed(vec3(i,0.)),seed(vec3(i+vec2(1.,0.),0.)),f.x),
               mix(seed(vec3(i+vec2(0.,1.),0.)),seed(vec3(i+1.,0.)),f.x),f.y);
}
float cloud(vec2 p) {
    float total=0., amp=.5;
    for(int i=0;i<4;i++){
        total+=amp*noise_field(p);
        p=mat2(vec2(1.72,1.29),vec2(-1.29,1.72))*p+7.8;
        amp*=.49;
    }
    return total;
}
float stars(vec3 ray) {
    vec3 grid=ray*116.;
    float s=seed(floor(grid));
    float r=length(fract(grid)-.5);
    return smoothstep(.89,1.,s)*(1.-smoothstep(.018,.134,r));
}
vec3 orbit(vec3 sky, vec3 ray, vec3 direction, float radius, bool giant) {
    vec3 center=normalize(direction);
    float f=dot(ray,center);
    if(f<.80) return sky;
    vec3 right=normalize(cross(center,vec3(0.,1.,0.)));
    vec3 north=cross(right,center);
    vec2 uv=vec2(dot(ray,right),dot(ray,north))/(f*radius);
    float d=length(uv);
    if(d>2.31) return sky;
    vec2 axis=mat2(vec2(.954,-.3),vec2(.3,.954))*uv;
    float edge=clamp(1.-d,0.,1.);
    float glow=exp(-abs(1.-d)*14.);
    vec3 aqua=vec3(.27,.93,1.46);
    vec3 gold=vec3(1.,.59,.37);
    vec3 rim=giant?aqua:gold;
    sky+=rim*glow*.16;
    if(d<1.007) {
        float z=sqrt(max(0.,1.-d*d));
        float lit=dot(vec3(uv,z),normalize(vec3(.94,-.14,-.37)));
        float latitude=axis.y-.255*z;
        vec2 land=vec2(axis.x,latitude);
        float billow=cloud(land*vec2(6.,14.));
        float belts=cloud(vec2(land.x*1.61,latitude*41.+billow*2.));
        float marble=cloud(land*43.+billow*3.);
        float texture_mix=giant?(.5*belts+.35*billow+.15*marble):(.6*billow+.4*marble);
        vec3 rock=mix(giant?vec3(.018,.142,.21):vec3(.32,.11,.062),rim,smoothstep(.23,.77,texture_mix));
        vec3 dark=mix(vec3(.012,.033,.073),vec3(.073,.175,.21),texture_mix);
        vec3 globe=mix(dark,rock*(.43+1.3*max(lit,0.)),smoothstep(-.19,.27,lit+.18*(marble-.5)));
        globe+=rim*(.09+1.7*max(lit,0.))*pow(1.-z,2.1);
        globe+=rim*glow*.095;
        sky=mix(sky,globe,1.-smoothstep(.993,1.006,d));
    }
    // The front half of the inclined dust belt transits the limb.
    float r=length(axis*vec2(1.,3.96));
    if(giant && r>1.10 && r<2.10 && (axis.y<0. || d>1.)) {
        float lanes=noise_field(vec2(r*39.,13.));
        float band=smoothstep(1.10,1.29,r)*(1.-smoothstep(1.78,2.09,r));
        band*=1.-.96*(smoothstep(1.50,1.52,r)-smoothstep(1.57,1.58,r));
        band*=1.-.84*(smoothstep(1.79,1.80,r)-smoothstep(1.83,1.84,r));
        vec3 dust=mix(vec3(.19,.39,.49),vec3(1.22,.83,.58),smoothstep(-.8,1.5,axis.x));
        sky=mix(sky,dust,band*(.21+.52*lanes));
    }
    return sky;
}
void sky() {
    vec3 ray=normalize(EYEDIR);
    float h=max(ray.y,0.);
    vec3 sun_dir=normalize(vec3(-.36,.101,1.));
    float dist=length(ray-sun_dir);
    float sunrise=exp(-dist*2.2);
    vec3 high=mix(vec3(.017,.056,.126),vec3(.003,.009,.034),smoothstep(.14,.93,h));
    vec3 base=high+vec3(.19,.33,.48)*exp(-h*8.);
    // Thin stellar dust behind the moons. Project from the upper hemisphere
    // to keep the band continuous as the player turns through north.
    vec2 field=ray.xz/(1.+h);
    float lane=ray.y-.34-.22*ray.x+.19*ray.z;
    float wisps=cloud(field*vec2(9.,15.)+4.2);
    float filament=exp(-abs(lane+.24*(wisps-.5))*10.);
    float night=smoothstep(.07,.38,h);
    base+=vec3(.16,.089,.23)*filament*night*smoothstep(.25,.82,wisps);
    base+=(stars(ray)+.56*stars(ray.zxy*1.82))*night*vec3(1.24,1.54,2.);
    base+=vec3(1.02,.46,.15)*sunrise*exp(-h*6.);
    base=orbit(base,ray,vec3(.23,.32,1.),.215,true);
    base=orbit(base,ray,vec3(1.,.246,.117),.088,false);
    base=orbit(base,ray,vec3(-1.,.36,-.21),.055,false);
    vec2 p=ray.xz/max(h+.019,.035);
    float mist=cloud(p*vec2(1.1,2.3)+7.);
    float veil=smoothstep(.49,.79,mist)*exp(-h*5.6);
    vec3 horizon=mix(vec3(.39,.27,.25),vec3(1.97,.77,.27),sunrise);
    base=mix(base,horizon,clamp(.81*exp(-h*16.)+veil,.0,1.));
    base+=vec3(1.,.47,.155)*(.069/max(dist,.011))*exp(-dist*5.);
    base+=vec3(8.,5.9,3.7)*(1.-smoothstep(.020,.022,dist));
    COLOR=mix(vec3(.09,.077,.113),base,smoothstep(-.09,.025,ray.y));
}

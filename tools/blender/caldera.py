"""Bake a continuous terraced caldera outside the deck. No gameplay RNG."""
import bpy, random
from math import pi,sin,cos,exp
from pathlib import Path
bpy.ops.wm.read_factory_settings(use_empty=True)
rng=random.Random(824)
verts=[]; faces=[]; paint=[]
# Radius, elevation relative to mesa height, tint. Narrow ledges catch dawn.
strata=[(0,-.15,'44333f'),(6,.13,'825446'),(9,.18,'af7353'),
        (10,.42,'533848'),(11,.47,'d69468'),(12,.82,'774650'),
        (12.7,.88,'ae6752'),(13,1,'694451'),(14,1.02,'efb37d'),(21,.95,'bb805f'),(28,-.12,'453341')]
N=256
for i in range(N):
    a=i*2*pi/N
    x,z=sin(a),cos(a)
    # Sightline corridors from the deck to the ringed planet and sunrise.
    rise=9+3.3*sin(7*a+.6)+2.2*cos(11*a)+1.35*sin(29*a)+rng.uniform(-1.2,1.2)
    if z>0:
        rise*=1-.83*exp(-((x-.04)/.22)**2)-.65*exp(-((x-.46)/.15)**2)
    if abs(x)>.85: rise*=.60
    toe=62+4*sin(9*a)+3*cos(4*a)+rng.uniform(-1.4,1.4)
    for j,(r,h,color) in enumerate(strata):
        dist=toe+r+rng.uniform(-.28,.28)
        y=-1 if h<0 else h*rise+.19*sin(a*20+j*.6)
        verts.append((x*dist,-z*dist,y))
        mult=rng.uniform(.74,1.03)
        paint.append(tuple(mult*(k/255)**2.2 for k in bytes.fromhex(color))+(1,))
        if j:
            m=len(strata)
            u=i*m+j; v=((i+1)%N)*m+j
            faces.append((u-1,u,v,v-1))
mesh=bpy.data.meshes.new('Caldera')
mesh.from_pydata(verts,[],faces)
mesh.update()
c=mesh.color_attributes.new(name='Strata',type='FLOAT_COLOR',domain='POINT')
for pt,value in zip(c.data,paint): pt.color=value
obj=bpy.data.objects.new('Caldera',mesh)
bpy.context.scene.collection.objects.link(obj)
bpy.ops.export_scene.gltf(filepath=str(Path(__file__).resolve().parents[2]/'art'/'caldera.glb'),export_materials='NONE',export_vertex_color='ACTIVE',export_all_vertex_colors=True)

"""Relay Nine optical effects. Blender +Y points down the bore.
UV.x mixes plasma and white, UV.y controls additive intensity.
"""
import bpy
from math import sin,cos,tau
from pathlib import Path
from random import Random
root=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
rng=Random(22)
verts,faces,uv=[],[],[]
def strip(rows):
    for j,(a,b,heat,alpha) in enumerate(rows):
        k=len(verts)
        verts.extend((a,b))
        uv.extend([(heat,alpha)]*2)
        if j: faces.append((k-2,k-1,k+1,k))
def pt(t,r,d): return (cos(t)*r,d,sin(t)*r)
def plume(n,spread,length,curl=0,offset=0):
    for i in range(n):
        t=tau*i/n+offset
        h=length*rng.uniform(.62,1.12)
        r=spread*rng.uniform(.64,1.08)
        strip([(pt(t+curl*f,r*a,h*f),pt(t+curl*f,r*b,h*f),heat,power)
               for f,a,b,heat,power in [(0,0,.08,1,1),(.22,.04,.54,.62,.98),
                                        (.59,.46,.78,.12,.6),(1,1,1.006,0,0)]])
def ring(r,d,n=32):
    strip([(pt(i*tau/n,r*.91,d),pt(i*tau/n,r,d),.16,.92) for i in range(n+1)])
def core(radius,length):
    for i in range(12):
        a=tau*i/12
        strip([(pt(a,r*radius,y*length),pt(a+tau/12,r*radius,y*length),heat,power)
               for y,r,heat,power in [(0,.48,.8,.96),(.17,1,.55,.9),(.59,.56,.07,.3),(1,.01,0,0)]])
def save(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    layer=mesh.uv_layers.new(name='Energy')
    for loop in mesh.loops: layer.data[loop.index].uv=uv[loop.vertex_index]
    ob=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(ob)
    bpy.context.view_layer.objects.active=ob
    verts.clear();faces.clear();uv.clear()
for name,n,r,h,twist in [('Petal',5,.09,.22,.15),('Fork',3,.108,.34,0),
                          ('Crown',13,.215,.32,.32),('Lance',6,.064,.57,-.27),
                          ('Vortex',9,.175,.29,1.22),('Arc',2,.23,.26,.88)]:
    plume(n,r,h,twist)
    core(.038,h*.94)
    if name in ('Vortex','Lance','Arc'): ring(r*.78,.075)
    if name=='Vortex': ring(.083,.15)
    save(name)
# Tapered filaments trailing the projectile, in local positive Godot Z.
for sign in (0,3.141593):
    strip([(pt(sign+f*4,.029*(1-f),-f),pt(sign+f*4,.047*(1-f),-f),.21,1-f)
           for f in [j/10 for j in range(11)]])
save('Wake')
for i in range(19):
    t=tau*i/19+rng.uniform(-.1,.1)
    r=rng.uniform(.16,.62)
    d=rng.uniform(.09,.48)
    w=rng.uniform(.008,.023)
    strip([(pt(t-w,r*a,d*a),pt(t+w,r*a,d*a),heat,power)
           for a,heat,power in [(.38,0,0),(.88,.28,.81),(1,.9,1)]])
save('Sparks')
ring(1,0,48)
save('Wave')
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'discharge.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(root.parents[1]/'art/discharge.glb'),export_format='GLB',export_animations=False,export_yup=True)

"""Power Hall. Centred on the alternator shaft, positive Blender Y faces the room."""
import bpy, bmesh
from pathlib import Path
from math import sin, cos, tau
bpy.ops.wm.read_factory_settings(use_empty=True)
folder=Path(__file__).resolve().parent
def arc(inner,outer,centre,width,depth,thick,sweep=0,steps=5):
    base=len(verts)
    for j in range(steps+1):
        t=centre+width*(j/steps-.5)
        for r,a,y in [(inner,t,depth),(outer,t+sweep,depth),
                      (outer,t+sweep,depth+thick),(inner,t,depth+thick)]:
            verts.append((r*cos(a),y,r*sin(a)))
        if j:
            k=base+4*j
            for m in range(4):
                n=(m+1)%4
                faces.append((k+m,k+n,k+n-4,k+m-4))
    faces.append(tuple(base+i for i in range(4)))
    faces.append(tuple(base+4*steps+i for i in reversed(range(4))))
def finish(name,color,bevel=0):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    mat=bpy.data.materials.new(name)
    mat.diffuse_color=(*color,1)
    mat.metallic=.58
    mat.roughness=.28
    mesh.materials.append(mat)
    if bevel:
        edge=obj.modifiers.new('Machined edges','BEVEL')
        edge.width=bevel
        edge.segments=1
        edge.angle_limit=.45
    verts.clear()
    faces.clear()
verts,faces=[],[]
for i in range(12):
    a=tau*i/12
    arc(.32,1.08,a,.20,.02,.095,.51)
    arc(.26,.4,a,.50,.09,.10)
    arc(.92,1.075,a,.50,.11,.04)
finish('Rotor',(.13,.19,.21),.012)
for i in range(12):
    a=tau*i/12
    arc(.43,.91,a,.07,.12,.037,.42)
    arc(1.02,1.14,a,.29,.16,.04)
    arc(1.38,1.50,a,.45,.07,.045)
finish('Copper',(.65,.22,.057),.008)
for i in range(6):
    a=tau*i/6
    arc(.17,.25,a,.98,.22,.02,steps=9)
    arc(.39,.81,a+.17,.082,.165,.02,.35)
    arc(1.17,1.24,a,.83,.19,.03,steps=10)
    arc(1.51,1.55,a+.06,.38,.135,.017)
    for j in range(3):
        arc(.87,.994,a+.18+j*.084,.049,.21,.02,steps=1)
arc(.002,.142,0,tau,.17,.02,steps=32)
finish('Flux',(.07,.88,.85))
for i in range(6):
    a=tau*i/6
    arc(1.25,1.36,a,.99,.018,.094)
    arc(1.57,1.64,a,.99,.02,.052)
finish('Rim',(.24,.31,.34),.009)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(folder/'dynamo.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(folder.parents[1]/'art/dynamo.glb'),export_format='GLB',
    export_yup=True,export_apply=True,export_animations=False)

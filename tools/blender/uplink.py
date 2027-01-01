"""Relay Nine steerable array, metres. The dish pivot is at mast height."""
import bpy, bmesh
from math import sin, cos, tau
from mathutils import Vector
from pathlib import Path
root=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
colors={'Carbon':'182538','Steel':'697e8d','Ceramic':'e2e3ce','Copper':'d66932','Cyan':'48edff','Lamp':'ff5225'}
palette=[]
for key,h in colors.items():
    m=bpy.data.materials.new(key)
    rgb=tuple((int(h[i:i+2],16)/255)**2.2 for i in (0,2,4))
    m.diffuse_color=(*rgb,1)
    m.metallic=.28
    m.roughness=.37
    m.use_nodes=True
    bs=m.node_tree.nodes.get('Principled BSDF')
    bs.inputs['Base Color'].default_value=(*rgb,1)
    bs.inputs['Metallic'].default_value=.25
    bs.inputs['Roughness'].default_value=.38
    bs.inputs['Emission Color'].default_value=(*rgb,1)
    bs.inputs['Emission Strength'].default_value=5 if key in ('Cyan','Lamp') else .15
    palette.append(m)
verts,faces,ids=[],[],[]
def face(indices,m):
    faces.append(indices)
    ids.append(list(colors).index(m))
def tube(a,b,r,m,n=8,top=None):
    a,b=Vector(a),Vector(b)
    d=(b-a).normalized()
    u=d.orthogonal().normalized()
    v=d.cross(u)
    k=len(verts)
    for o,rad in ((a,r),(b,top or r)):
        for i in range(n):
            t=i*tau/n
            verts.append(o+rad*(cos(t)*u+sin(t)*v))
    for i in range(n):
        j=(i+1)%n
        face((k+i,k+j,k+j+n,k+i+n),m)
    face(tuple(reversed(range(k,k+n))),m)
    face(tuple(range(k+n,k+2*n)),m)
def finish(name,z):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    for m in palette: mesh.materials.append(m)
    for f,i in zip(mesh.polygons,ids): f.material_index=i
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    o=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(o)
    o.location.z=z
    verts.clear();faces.clear();ids.clear()
def base(z,h,r,color,r2=None):
    tube((0,0,z),(0,0,z+h),r,color,16,r2)
base(-.5,1.6,3.1,'Carbon',2.75)
base(1, .2,2.84,'Copper')
base(1.2,5.7,1.38,'Carbon',.8)
for i in range(8):
    a=i*tau/8
    def leg(r,z): return (r*cos(a),r*sin(a),z)
    tube(leg(2.61,1.1),leg(1.02,6.65),.21,'Ceramic',6)
    tube(leg(2.1,1.15),leg(1.54,3.2),.29,'Copper',6)
for z,r in [(1.8,1.36),(4.4,1.14),(6.4,1.72),(6.85,1.68),(7.25,1.19)]:
    base(z,.25,r,'Steel')
    base(z+.25,.08,r*.96,'Cyan' if z==6.4 else 'Carbon')
base(6.68,.69,1.32,'Carbon')
finish('Mast',0)
for side in [-1,1]:
    tube((side*.98,0,-2.6),(side*1.62,0,0),.43,'Copper',6)
    tube((side*1.32,0,0),(side*2.1,0,0),.73,'Carbon',16)
    tube((side*2.09,0,0),(side*2.18,0,0),.54,'Steel',16)
    tube((side*2.17,0,0),(side*2.21,0,0),.29,'Cyan',12)
finish('Fork',9.8)
def dish(r,t,dy=0): return (r*cos(t),.087*r*r+dy,r*sin(t))
# Segmented paraboloid with dark backing and individually framed petals.
for j in range(24):
    t=tau*j/24
    end=t+tau/24
    for row in range(5):
        r=.44+row*.828
        s=r+.815
        k=len(verts)
        for y in [0,-.106]:
            verts.extend(dish(radius,angle,y) for radius,angle in [(r,t+.003),(r,end-.003),(s,end-.003),(s,t+.003)])
        face((k,k+1,k+2,k+3),'Copper' if row==4 and j%6 in (0,1) else 'Ceramic')
        face((k+7,k+6,k+5,k+4),'Steel')
        for i in range(4):
            q=(i+1)%4
            face((k+i,k+q,k+4+q,k+4+i),'Carbon')
    tube(dish(4.59,t),dish(4.59,end),.085,'Carbon',6)
    tube(dish(4.6,t,.08),dish(4.6,end,.08),.035,'Cyan' if j%3 else 'Steel',5)
    tube(dish(.58,t,-.5),dish(4.53,t,-.11),.064,'Carbon',5)
    if j%6==0:
        tube(dish(4.43,t),(0,3.74,0),.074,'Carbon',8)
        tube(dish(4.6,t),dish(4.78,t),.105,'Lamp',8)
for a,b,r,m in [(-.94,.24,.84,'Carbon'),(.25,.41,.69,'Copper'),(.41,3.34,.15,'Steel'),(3.3,3.93,.45,'Carbon'),(3.91,4.02,.4,'Cyan'),(4,4.28,.26,'Copper')]:
    tube((0,a,0),(0,b,0),r,m,16)
finish('Dish',9.8)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'uplink.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(root.parents[1]/'art/uplink.glb'),export_format='GLB',export_animations=False,export_yup=True)

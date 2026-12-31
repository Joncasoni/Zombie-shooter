"""Blender geometry helpers.
Build the editable scene, then consolidate parts by joint and finish for Godot.
Model coordinates in mm: right, forward, up. Positive Y exports to negative Z.
"""
import bpy
import bmesh
from pathlib import Path
from math import pi, sin, cos, radians
from mathutils import Vector

folder = Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = 'METRIC'
scene.unit_settings.length_unit = 'MILLIMETERS'
bpy.context.preferences.filepaths.save_version = 0
paint = {}
def color(tag, hexvalue):
    mat = bpy.data.materials.new(tag)
    col = tuple((i/255)**2.2 for i in bytes.fromhex(hexvalue)) + (1,)
    mat.diffuse_color = col
    mat.use_nodes = True
    bs = mat.node_tree.nodes['Principled BSDF']
    bs.inputs['Base Color'].default_value = col
    bs.inputs['Metallic'].default_value = .6 if tag in ('edge','steel','copper') else .21
    bs.inputs['Roughness'].default_value = .32 if tag!='rubber' else .71
    bs.inputs['Emission Color'].default_value = col
    bs.inputs['Emission Strength'].default_value = 1.55 if tag=='glow' else .24
    paint[tag] = mat

for tag, hexvalue in dict(ink='142029', rubber='26333a', steel='586972',
        edge='aebabc', jade='467e71', shell='96bbab', amber='ec853c',
        copper='b96534', glow='63ffb2', pearl='ece6ce').items():
    color(tag, hexvalue)

groups = {}
for name in ['Frame','Slide','Magazine','Pump']:
    groups[name] = bpy.data.collections.new(name)
    scene.collection.children.link(groups[name])
joint = 'Frame'

def part(name, material, verts, faces, bevel=0):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata([Vector(v)*.001 for v in verts], [], faces)
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(paint[material])
    obj = bpy.data.objects.new(name,mesh)
    groups[joint].objects.link(obj)
    if bevel:
        edge = obj.modifiers.new('Highlight bevel','BEVEL')
        edge.width = bevel*.001
        edge.segments = 2 if bevel>=3 else 1
        edge.harden_normals = True
        obj.modifiers.new('Hard surface normals','WEIGHTED_NORMAL')
    return obj

def prism(name, m, axis, lo, hi, shape, bevel=1):
    def point(a,b,h):
        return [(h,a,b),(a,h,b),(a,b,h)][axis]
    n = len(shape)
    verts = [point(a,b,h) for h in (lo,hi) for a,b in shape]
    faces = [list(range(n)),list(range(n,2*n))]
    faces.extend((i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n))
    return part(name,m,verts,faces,bevel)

def box(m,x,y,z,w,d,h,b=1):
    return prism('Panel',m,1,y-d/2,y+d/2,[(x+i*w/2,z+j*h/2) for i,j in
        [(-1,-1),(1,-1),(1,1),(-1,1)]],b)

def tube(m,x,y,z,r,length,axis=1,n=16,b=0):
    a,c,h=[(y,z,x),(x,z,y),(x,y,z)][axis]
    return prism('Ferrule',m,axis,h-length/2,h+length/2,
        [(a+r*cos(i*2*pi/n),c+r*sin(i*2*pi/n)) for i in range(n)],b)

def shell(m,y0,y1,w,low,high,cut,b=2):
    return prism('Cowl',m,1,y0,y1,[(-w+cut,low),(w-cut,low),(w,low+cut),
        (w,high-cut),(w-cut,high),(-w+cut,high),(-w,high-cut),(-w,low+cut)],b)

def flank(m,s,x,w,profile,b=1):
    prism('Inset',m,0,s*x,s*(x+w),profile,b)


"""Run with blender -b --factory-startup -P tools/blender/bandrunner.py.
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
for tag, hexvalue in dict(ink='142029', rubber='26333a', steel='586972',
        edge='aebabc', jade='467e71', shell='96bbab', amber='ec853c',
        copper='b96534', glow='63ffb2', pearl='ece6ce').items():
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

groups = {}
for name in ['Frame','Slide','Magazine']:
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

# Tapered lower frame, grip and rounded power-cell socket
shell('rubber',-16,360,54,-79,31,15,4)
prism('Grip','ink',0,-36,36,[(-20,-43),(63,-61),(18,-207),(-54,-202)],6)
prism('Grip pad','rubber',0,-38,38,[(-22,-80),(36,-94),(3,-192),(-48,-188)],4)
box('steel',0,106,-124,28,131,12,3)
box('ink',0,75,-95,16,14,46,3)
shell('ink',138,278,58,-123,-55,12)
shell('steel',136,280,60,-119,-104,6)
box('rubber',0,398,-62,102,218,75,8)
for i in range(7):
    box('ink',0,327+i*22,-91,102,12,21,3)
# Vented jacket and split accelerator
tube('ink',0,456,0,51,377,1,20,3)
for i in range(9):
    tube('glow',0,339+i*24,0,52,8)
for y,r,l,m in [(558,58,24,'jade'),(574,49,9,'edge'),(589,45,21,'ink'),
                 (602,44,6,'glow'),(631,47,50,'steel'),(657,41,8,'copper'),
                 (668,38,17,'ink'),(677,32,3,'glow'),(679,26,3,'ink')]:
    tube(m,0,y,0,r,l,1,16,1)
for s in [-1,1]:
    flank('jade',s,43,20,[(284,-46),(315,52),(521,52),(552,14),(534,-48)],4)
    flank('shell',s,59,9,[(305,44),(327,60),(519,60),(541,39),(334,27)],2)
    for i in range(7):
        y=331+27*i
        flank('ink',s,62,3,[(y,-28),(y+16,-28),(y+31,22),(y+15,22)],1)
        flank('glow',s,65,1,[(y+7,-20),(y+11,-20),(y+20,10),(y+16,10)],0)
    for y in [311,529]:
        tube('steel',s*65,y,-26,8,7,0,8)
        tube('ink',s*69,y,-26,4,2,0,6)
    for y in [621,641]:
        box('ink',s*45,y,0,6,10,27,1)
    flank('jade',s,47,19,[(119,-85),(154,45),(286,46),(315,-32),(248,-92)],4)
    flank('shell',s,64,6,[(132,-58),(168,34),(239,34),(190,-56)],2)
    flank('amber',s,65,6,[(202,-58),(250,34),(263,34),(216,-58)],1)
    tube('ink',s*71,170,-29,14,4,0,12)
    tube('edge',s*74,170,-29,8,3,0,6)
    tube('copper',s*54,224,47,10,146,1,12)
    for y in range(165,293,23):
        tube('ink',s*54,y,47,12,7,1,12)
box('steel',0,355,52,52,382,16,3)
for i in range(13):
    box('rubber',0,223+i*25,65,57,15,12,2)
# Continuous open optic, centred on the existing 104 mm eye line.
def hood(m,front,back,width):
    path=[(-44,-17),(-32,-38),(32,-38),(44,-17),(44,24),(28,43),(-28,43),(-44,24)]
    verts = [(x*k,y,104+z*k) for y in (front,back) for k in (1,width) for x,z in path]
    faces=[]
    for i in range(8):
        j=(i+1)%8
        for a,b in [(0,8),(8,24),(24,16),(16,0)]:
            faces.append((a+i,a+j,b+j,b+i))
    part('Reflex hood',m,verts,faces,1)
hood('ink',66,142,1.29)
hood('jade',77,128,1.36)
hood('edge',64,68,1.21)
for s in [-1,1]:
    box('steel',s*44,104,65,21,74,31,3)
    tube('ink',s*56,107,93,17,13,0,12,1)
    tube('copper',s*64,107,93,10,4,0,12)
    box('glow',s*49,62,104,6,4,12,1)
    box('amber',s*53,96,132,10,20,6,1)
box('glow',0,62,62,15,4,5)
joint='Slide'
shell('jade',-22,173,61,-39,54,16,4)
shell('ink',-32,4,55,-38,46,13,2)
shell('steel',-34,-29,48,-32,38,9,1)
shell('ink',-36,-33,41,-26,30,7,1)
box('shell',0,74,49,84,185,11,3)
box('ink',0,72,55,29,171,4,1)
box('glow',0,13,58,7,36,2,0)
for s in [-1,1]:
    box('rubber',s*61,70,7,13,162,53,3)
    for i in range(6):
        y=12+21*i
        flank('steel',s,67,5,[(y,-13),(y+10,-13),(y+21,24),(y+11,24)])
    box('shell',s*56,70,39,20,158,15,3)
    box('amber',s*57,19,48,17,23,4)
    tube('ink',s*63,76,-24,10,181,1,12)
    tube('glow',s*63,-16,-24,6,4)
    for z in [-19,24]:
        tube('edge',s*47,-36,z,5,4,1,8)
        tube('ink',s*47,-39,z,2.8,2,1,6)
joint='Magazine'
shell('rubber',154,262,43,-255,-62,10,3)
shell('steel',150,266,48,-261,-235,9)
shell('amber',151,265,47,-237,-229,3)
for s in [-1,1]:
    box('jade',s*43,211,-175,6,56,101,2)
    for i in range(5):
        box('glow',s*47,211,-212+i*16,2,34,6,0)
    box('ink',s*22,153,-173,10,8,95,1)
# Save editable modifiers before baking. All joint transforms stay at the origin.
bpy.context.view_layer.update()
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        area.spaces.active.region_3d.view_distance=1.05
        area.spaces.active.region_3d.view_location=(0,.3,-.04)
        area.spaces.active.shading.color_type='MATERIAL'
bpy.ops.wm.save_as_mainfile(filepath=str(folder/'Bandrunner.blend'),compress=True)
import runpy
runpy.run_path(str(folder/'export_bandrunner.py'))

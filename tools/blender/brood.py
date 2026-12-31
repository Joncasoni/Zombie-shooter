"""Run blender -b --factory-startup -P tools/blender/brood.py -- hunter siphon warden."""
import bpy, sys, math
from mathutils import Vector, Euler
from pathlib import Path
from math import sin, cos, pi
folder=Path(__file__).resolve().parent
species=['hunter','siphon','warden']
paints=['shell','edge','skin','bone','glow','dark','vein']

def coord(v):
    return (v[0],-v[2],v[1])

def rings(joint,paint,rows):
    verts,faces,ids=data[joint]
    n=len(rows[0])
    start=len(verts)
    for row in rows:
        verts.extend(map(coord,row))
    before=len(faces)
    faces.append(tuple(reversed(range(start,start+n))))
    for row in range(len(rows)-1):
        k=start+row*n
        for i in range(n):
            a=k+i
            b=k+(i+1)%n
            faces.append((a,b,b+n,a+n))
    faces.append(tuple(range(len(verts)-n,len(verts))))
    ids.extend([paints.index(paint)]*(len(faces)-before))

def oval(joint,paint,center,radii,rot=(0,0,0)):
    basis=Euler(rot).to_matrix()
    rows=[]
    for k in range(7):
        lat=(k/6-.5)*(pi-.035)
        rows.append([Vector(center)+basis@Vector((radii[0]*cos(lat)*cos(i*pi/5),radii[1]*cos(lat)*sin(i*pi/5),radii[2]*sin(lat))) for i in range(10)])
    rings(joint,paint,rows)

def tube(joint,paint,points,radii,flat=1.,n=8):
    assert len(points)==len(radii)
    pts=list(map(Vector,points))
    line=[]
    for i in range(len(pts)-1):
        a,b,c,d=pts[max(0,i-1)],pts[i],pts[i+1],pts[min(i+2,len(pts)-1)]
        line.extend([(b,radii[i]),((b+c)*.5625-(a+d)*.0625,(radii[i]+radii[i+1])*.5)])
    line.append((pts[-1],radii[-1]))
    rows=[]
    for k,(p,r) in enumerate(line):
        tangent=(line[min(len(line)-1,k+1)][0]-line[max(0,k-1)][0]).normalized()
        if not k:
            u=Vector((1,0,0)) if abs(tangent.x)<.85 else Vector((0,1,0))
        v=tangent.cross(u).normalized()
        u=v.cross(tangent).normalized()
        rows.append([p+max(r,.00018)*(u*cos(i*2*pi/n)+v*flat*sin(i*2*pi/n)) for i in range(n)])
    rings(joint,paint,rows)

# Local rotations are driven by the game. These pivots also pose the editable model.
rig={'Body':(None,(0,0,0)),'Skull':('Body',(0,1.569,-.18))}
for s,tag in [(-1,'L'),(1,'R')]:
    rig['Jaw'+tag]=('Skull',(.126*s,-.006,-.117))
    rig['Arm'+tag]=('Body',(.304*s,1.352,0))
    rig['Forearm'+tag]=('Arm'+tag,(.166*s,-.26,-.104))
    rig['Leg'+tag]=('Body',(.137*s,.848,.044))
    rig['Shin'+tag]=('Leg'+tag,(.083*s,-.317,-.203))
    rig['Foot'+tag]=('Shin'+tag,(-.019*s,-.448,.163))

def build(name):
    global data
    bpy.ops.wm.read_factory_settings(use_empty=True)
    preview=name.startswith(('boss','runner'))
    needle=name=="needleback"
    joints=rig.copy()
    oracle=name=="oracle"
    if oracle:
        kind,group,concept=2,"boss",0
        joints["Halo"]=("Body",(0,0,0))
    elif needle:
        joints["Tail"]=("Body",(0,.93,.16))
        joints["Arch"]=("Tail",(0,.43,.683))
        joints["Sting"]=("Arch",(0,.727,-1.033))
        kind,group,concept=0,"runner",3
    elif preview:
        concept=int(name[-1])
        group=name[:-1]
        kind=([2,0,1,0,2] if group=='boss' else [1,0,1,0,1])[concept]
    else:
        kind=species.index(name)
    data={j:([],[],[]) for j in joints}
    for module in ['thorax','limbs','skull']:
        script=(folder/(module+'.py')).read_text()
        exec(script,dict(kind=kind,tube=tube,oval=oval,skip_mantle=(preview or needle) and group=="runner"))
    if preview or needle or oracle:
        exec((folder/(group+'_concepts.py')).read_text(),dict(kind=kind,concept=concept,tube=tube,oval=oval,articulated=needle or oracle))
    colors=['3c505b','83959b','632d3e','f6e6bd',['ff6d14','24eaff','ff2da8'][kind],'100d19','bf5335']
    if needle:
        colors=["615478","9791af","341d4f","f6e6bd","ee68ff","100d19","bf53bb"]
    if oracle:
        colors=["514964","9791af","422a4f","f6e6bd","ff45aa","100d19","bf5385"]
    mats=[]
    for label,rgb in zip(paints,colors):
        mat=bpy.data.materials.new(label)
        mat.diffuse_color=tuple((v/255)**2.2 for v in bytes.fromhex(rgb))+(1,)
        mats.append(mat)
    objs={}
    for j,(parent,offset) in joints.items():
        verts,faces,ids=data[j]
        assert verts,j
        mesh=bpy.data.meshes.new(j)
        mesh.from_pydata(verts,[],faces)
        mesh.update()
        ob=bpy.data.objects.new(j,mesh)
        bpy.context.collection.objects.link(ob)
        objs[j]=ob
        if parent: ob.parent=objs[parent]
        ob.location=coord(offset)
        for m in mats: mesh.materials.append(m)
        # Encode the tissue index in U for a single runtime surface per joint.
        uv=mesh.uv_layers.new()
        for poly,index in zip(mesh.polygons,ids):
            poly.use_smooth=True
            poly.material_index=index
            for k in poly.loop_indices: uv.data[k].uv=((index+.5)/8,.5)
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            area.spaces.active.region_3d.view_distance=3.3
            area.spaces.active.region_3d.view_location=(0,0,1)
            area.spaces.active.shading.color_type='MATERIAL'
    bpy.context.preferences.filepaths.save_version=0
    if preview:
        out=folder/'previews'
        out.mkdir(exist_ok=True)
        bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_materials='NONE',export_format='GLB',export_yup=True)
        return
    bpy.ops.wm.save_as_mainfile(filepath=str(folder/(name+'.blend')),compress=True)
    bpy.ops.export_scene.gltf(filepath=str(folder.parent.parent/'art'/'creatures'/(name+'.glb')),export_materials='NONE',export_format='GLB',export_yup=True)
for name in sys.argv[sys.argv.index('--')+1:]:
    build(name)

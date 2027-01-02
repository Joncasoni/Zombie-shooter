"""Blender -b -P tools/blender/waypoints.py. Coordinates in game metres.
One vertex-painted mesh per assembly. UV.x identifies the surface treatment.
"""
import bpy, bmesh, math
from math import pi, sin, cos
from mathutils import Matrix, Vector
from pathlib import Path
folder=Path(__file__).resolve().parents[2]/'art'/'armory'
bpy.ops.wm.read_factory_settings(use_empty=True)
iron='313e49'; seam='111923'; trim='8795a0'; shell='e8dfc8'; oxide='994331'
brass='c4763c'; aqua='3ddcdd'; amber='ffb150'; cloth='76342a'
def begin():
    global bm,uv,col
    bm=bmesh.new()
    uv=bm.loops.layers.uv.new('Finish')
    col=bm.loops.layers.float_color.new('Color')
def part(p,size,tint,angle=0,bev=0.022,finish=0,cylinder=0):
    sub=bmesh.new()
    if cylinder:
        bmesh.ops.create_cone(sub,cap_ends=True,segments=cylinder,radius1=.5,radius2=.5,depth=1)
    else: bmesh.ops.create_cube(sub,size=1)
    x,y,z=size
    sub.transform(Matrix.Diagonal((x,z,y,1)))
    if bev:
        bmesh.ops.bevel(sub,geom=list(sub.edges),offset=min(bev,min(size)*.21),segments=1,affect='EDGES')
    sub.transform(Matrix.Translation((p[0],-p[2],p[1]))@Matrix.Rotation(-angle,4,'Y'))
    verts={v:bm.verts.new(v.co) for v in sub.verts}
    color=tuple((c/255)**2.2 for c in bytes.fromhex(tint))+(1,)
    for face in sub.faces:
        f=bm.faces.new([verts[v] for v in face.verts])
        for loop in f.loops:
            loop[col]=color
            loop[uv].uv=(finish/4,0)
    sub.free()
def save(name):
    mesh=bpy.data.meshes.new(name)
    bm.to_mesh(mesh);bm.free();mesh.update()
    ob=bpy.data.objects.new(name,mesh)
    bpy.context.scene.collection.objects.link(ob)
    bpy.ops.object.select_all(action='DESELECT')
    ob.select_set(True)
    bpy.context.view_layer.objects.active=ob
    bpy.ops.export_scene.gltf(filepath=str(folder/(name+'.glb')),use_selection=True,export_materials='NONE',export_vertex_color='ACTIVE',export_all_vertex_colors=True,export_texcoords=True)
def band(radius,center,depth,thick,z,limit,n,tint,gap=.02,finish=0):
    step=2*limit/n
    for i in range(n):
        a=(i+.5)*step-limit
        part((radius*sin(a),center+radius*cos(a),z),(2*radius*math.tan(step/2)-gap,thick,depth),tint,-a,.018,finish)
# Garrison. Twin overhead rescue packs beneath a ribbed transport cradle.
begin()
part((0,.13,0),(4.18,.26,1.86),iron,bev=.06)
part((0,.12,1),(3.96,.11,.13),amber,finish=1)
for s in (-1,1):
    x=s*.975
    part((x,.73,0),(1.85,1.02,1.56),seam,bev=.18)
    for i in range(5):
        part((x+(i-2)*.345,.81,.05),(.36,.99,1.57),oxide if i!=1 else cloth,bev=.073,finish=2)
    for d in (-1,1):
        a=x+d*.585
        part((a,.82,.854),(.133,.96,.064),iron)
        part((a,1.33,.04),(.137,.05,1.52),iron)
        part((a,.65,.90),(.19,.18,.055),trim)
        part((a,.65,.934),(.1,.074,.023),seam,bev=0)
        part((x+d*.169,.88,.863),(.427,.109,.028),shell,-d*.55,.005)
    part((s*1.99,.97,0),(.16,1.63,1.72),iron)
    part((s*1.99,2.95,0),(.105,4,.156),trim)
    part((s*1.99,1.14,.9),(.17,.58,.08),brass)
    for i in range(3):
        part((s*1.99,.98+i*.15,.95),(.118,.05,.035),seam,bev=0)
part((0,1.53,0),(4.23,.18,1.82),iron)
part((0,1.54,.936),(3.91,.08,.055),shell)
save('cradle')
# Power Hall. Split induction core with ceramic insulators and copper windings.
begin()
band(5.95,.33,.64,.38,0,1.54,21,iron)
band(5.66,.33,.37,.13,0,1.53,21,amber,.044,1)
band(6.28,.33,.39,.21,0,1.54,21,trim)
for i in range(-7,8):
    a=i*.2
    for j in range(-2,3):
        t=a+j*.029
        part((5.97*sin(t),.33+5.97*cos(t),0),(.128,.79,.85),brass,-t,.025)
    part((6*sin(a),.33+6*cos(a),0),(.31,.36,.96),seam,-a)
    part((6*sin(a),.33+6*cos(a),0),(.145,.245,1.0),shell,-a)
save('inductor')
# EVA. Outboard scrubbers and a double segmented pressure seal.
begin()
# +Z faces away from the wall. The frame origin is 0.54 m from
# the bulkhead axis. Return the entire liner past the 0.23 m wall face.
band(2.75,2.22,.42,.59,-.155,1.53,21,seam,-.055)
band(2.76,2.22,.26,.44,0,1.52,15,iron)
band(2.72,2.22,.33,.31,0,1.52,15,shell,.062)
band(2.49,2.22,.22,.067,0,1.53,15,aqua,.04,1)
for s in (-1,1):
    # A continuous jamb, flared shoe and through-bolts on the deck flange.
    part((s*2.75,1.21,-.155),(.59,2.42,.42),seam)
    part((s*2.77,.115,-.057),(.90,.25,.68),iron,bev=.045)
    part((s*2.77,.27,-.064),(.70,.17,.57),trim)
    part((s*2.77,.437,-.065),(.59,.23,.52),iron)
    for dx in (-.37,.37):
        part((s*2.77+dx,.255,.18),(.084,.055,.084),trim,cylinder=6,bev=.005)
    for radius,width,tint in [(2.74,.44,iron),(2.72,.30,shell),(2.49,.067,aqua)]:
        part((s*radius,1.185,0),(width,2.37,.33 if tint==shell else .26),tint,finish=int(tint==aqua))
    for i in range(3):
        part((s*2.72,.39+i*.61,0),(.32,.18,.395),seam)
    # Seat the scrubber in a wall cassette with load-bearing saddles.
    x=s*3.36
    part((x,3.82,-.278),(.99,2.70,.20),seam,bev=.04)
    part((x,3.82,-.205),(.89,2.54,.17),iron,bev=.03)
    for h in (2.71,4.93):
        part((x,h,-.092),(.88,.165,.77),iron)
        part((x,h,.297),(.72,.084,.048),trim)
    for h in (3.24,4.46):
        part((x,h,-.21),(.85,.225,.28),trim)
    part((x,3.82,0),(.65,2.16,.65),iron,cylinder=12)
    part((x,3.87,0),(.70,1.49,.70),shell,cylinder=12)
    for h in (3.24,4.46):
        part((x,h,0),(.75,.135,.75),brass,cylinder=12)
    part((x,3.87,0),(.18,.8,.74),iron)
    part((x,3.87,0),(.055,.58,.78),aqua,finish=1)
    # Tie the rack to the crown with a recessed lintel and terminal lugs.
    part((s*1.82,5.04,-.207),(3.15,.23,.32),iron)
    part((s*1.85,5.055,-.026),(2.67,.071,.056),trim)
    part((s*2.50,4.65,-.155),(.20,1.06,.34),iron,-s*.78)
    part((s*1.91,4.17,-.115),(.42,.245,.38),iron,-s*.78)
part((0,5.08,-.145),(.86,.36,.45),iron)
part((0,5.08,.088),(.55,.115,.043),trim)
save('seal')

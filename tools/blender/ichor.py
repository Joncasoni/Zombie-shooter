"""One low relief mesh. UV.x measures distance to each droplet's center."""
import bpy, math, random
from pathlib import Path
bpy.ops.wm.read_factory_settings(use_empty=True)
rng=random.Random(91)
folder=Path(__file__).resolve().parent
verts,faces,uv=[],[],[]
def bead(x,y,r,ratio,n,warp):
    start=len(verts)
    verts.append((x,y,.012*r))
    uv.append((0,warp))
    for i in range(n):
        a=math.tau*i/n
        scale=r*(1+warp*(math.sin(5*a)+.7*math.cos(9*a)+.45*math.sin(16*a)))
        verts.append((x+math.cos(a)*scale,y+math.sin(a)*scale*ratio,0))
        uv.append((1,warp))
        faces.append((start,start+i+1,start+(i+1)%n+1))
bead(0,0,.33,1.29,64,.16)
for i in range(42):
    a=rng.random()*math.tau
    d=rng.uniform(.37,.83)
    bead(math.sin(a)*d*.82,math.cos(a)*d-.17,rng.uniform(.012,.059),rng.uniform(.85,1.8),10,.06)
mesh=bpy.data.meshes.new('Ichor')
mesh.from_pydata(verts,[],faces)
layer=mesh.uv_layers.new()
for loop in mesh.loops:
    layer.data[loop.index].uv=uv[loop.vertex_index]
mesh.materials.append(bpy.data.materials.new('Bioluminescent film'))
obj=bpy.data.objects.new('Film',mesh)
bpy.context.scene.collection.objects.link(obj)
bpy.ops.wm.save_as_mainfile(filepath=str(folder/'ichor.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(folder.parents[1]/'art/creatures/ichor.glb'),export_format='GLB')

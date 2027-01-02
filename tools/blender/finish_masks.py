"""Bake finish class, exposed bevels and per-part variation into UV0 before joining.
Run in Blender via the armory exporters. Source modifiers stay editable.
"""
import bpy
from zlib import crc32

# Keep these IDs in sync with service.gdshader.
classes = {'ink':0,'rubber':1,'steel':2,'edge':2,'copper':3,'amber':4,
           'pearl':5,'porcelain':5,'jade':6,'shell':6,'glow':7}

def bake():
    view = bpy.context.view_layer
    parts = [o for o in bpy.context.scene.objects if o.type=='MESH']
    for obj in parts:
        # A second slot tags only the faces created by the bevel modifier.
        assert len(obj.data.materials)==1, obj.name
        obj.data.materials.append(obj.active_material)
        for mod in obj.modifiers:
            if mod.type=='BEVEL':
                mod.material=1
    bpy.ops.object.select_all(action='SELECT')
    view.objects.active=parts[0]
    bpy.ops.object.convert(target='MESH')
    for obj in parts:
        mesh=obj.data
        kind=classes[mesh.materials[0].name.split('.')[0]]
        variation=(crc32(obj.name.encode())%251+1)/253
        uv=mesh.uv_layers.new(name='Finish')
        for face in mesh.polygons:
            code=(kind+.25+.5*face.material_index)/8
            for index in face.loop_indices:
                uv.data[index].uv=(code,1-variation)
            face.material_index=0
        mesh.materials.pop(index=1)
        mesh.update()

bake()

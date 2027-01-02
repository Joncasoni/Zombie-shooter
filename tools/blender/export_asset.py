"""Export the open .blend without overwriting the source."""
from pathlib import Path
import bpy

folder = Path(__file__).resolve().parent
if Path(bpy.data.filepath).stem.lower() in ('pip9','bandrunner','bulkhead'):
    import runpy
    runpy.run_path(str(folder/'finish_masks.py'))
for name in ("Frame","Slide","Magazine","Pump"):
    collection = bpy.data.collections[name]
    for mat in list(bpy.data.materials):
        pieces = [obj for obj in collection.objects if obj.active_material==mat]
        if not pieces: continue
        bpy.ops.object.select_all(action='DESELECT')
        for obj in pieces: obj.select_set(True)
        bpy.context.view_layer.objects.active=pieces[0]
        bpy.ops.object.convert(target='MESH')
        if len(pieces)>1: bpy.ops.object.join()
        bpy.context.object.name=collection.name+'_'+mat.name
bpy.ops.export_scene.gltf(filepath=str(folder.parents[1]/"art/armory"/(Path(bpy.data.filepath).stem.lower()+".glb")),
    export_format='GLB', export_yup=True, export_animations=False)

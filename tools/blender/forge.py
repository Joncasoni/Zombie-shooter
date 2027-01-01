"""Build one editable Relay Nine asset or rebuild all new assets."""
import sys
from pathlib import Path
import runpy

weapons = ['pip9','bandrunner','hatchjaw','chattercoil','fartrace','sunmaul','gridhammer','null_choir',
           'longwatch','starfall','arcstring','sundering']
paints = ['36e8ff','68ffa4','ff953f','ff677b','98a4ff','ff7b42','efee68','cc6aff',
          '5fe4ff','ff5929','3bffba','c583ff']
def build_asset(asset):
    folder = Path(__file__).resolve().parent
    if asset == "bandrunner":
        runpy.run_path(str(folder/"bandrunner.py"))
        return
    state = dict(__file__=__file__, asset=asset)
    exec((folder/'kit.py').read_text(),state)
    if asset in weapons:
        gun = weapons.index(asset)
        state['gun'] = gun
        mat = state['paint']['glow']
        rgb = tuple((i/255)**2.2 for i in bytes.fromhex(paints[gun]))+(1,)
        mat.diffuse_color=rgb
        for attr in ('Base Color','Emission Color'):
            mat.node_tree.nodes['Principled BSDF'].inputs[attr].default_value=rgb
        script = ('light','bandrunner','pumps','light','heavy','pumps','heavy','heavy',
                  'arena_rifles','arena_rifles','arcstring','sundering')[gun]
    else:
        script = "melee" if asset in ("sabre","fieldknife") else asset
    exec((folder/(script+'.py')).read_text(),state)
    bpy = state['bpy']
    bpy.context.view_layer.update()
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            area.spaces.active.region_3d.view_distance=1.15 if asset in weapons else 3.0
            area.spaces.active.region_3d.view_location=(0,.3,-.04) if asset in weapons else (0,0,.7)
            area.spaces.active.shading.color_type='MATERIAL'
    bpy.ops.wm.save_as_mainfile(filepath=str(folder/(asset+'.blend')),compress=True)
    runpy.run_path(str(folder/'export_asset.py'))

for target in sys.argv[sys.argv.index('--')+1:]:
    build_asset(target)

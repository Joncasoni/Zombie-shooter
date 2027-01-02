"""Run blender -b -P tools/blender/evolution.py from the project root.
One mesh per receiver kit. Coordinates in the original armory's mm space.
Leave the centre sight channel, lower magazine and support hand clear.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import bpy, box, tube, flank, groups, folder, sin, cos, pi

parts = []


def join(index):
    bpy.ops.object.select_all(action='DESELECT')
    pieces = [p for p in groups['Frame'].objects if p not in parts]
    for p in pieces:
        p.select_set(True)
    bpy.context.view_layer.objects.active = pieces[0]
    bpy.ops.object.convert(target='MESH')
    bpy.ops.object.join()
    mesh = bpy.context.object
    mesh.name = mesh.data.name = 'Evolution%d' % index
    parts.append(mesh)


def saddle(x, y, z, d):
    # Keyed shoulder mounts, bridging the receiver and outboard electronics.
    for offset in (-d/2+11, d/2-11):
        box('steel', -x/2, y+offset, z-12, x, 19, 23, 2)
        box('copper', -x+5, y+offset, z-12, 14, 21, 26, 2)
    box('ink', -x, y, z, 23, d, 29, 2)


def coil(x, y, z, r, d, turns):
    tube('ink', -x, y, z, r, d, n=10, b=1.5)
    tube('glow', -x, y, z, r+1, d-14, n=10)
    for i in range(turns):
        tube('copper', -x, y+(d-21)*(i/(turns-1)-.5), z, r+4, 7, n=10, b=1)
    tube('edge', -x, y-d/2-1, z, r-3, 4, n=10)
    tube('ink', -x, y-d/2-4, z, r-6, 4, n=10)
    tube('glow', -x, y-d/2-7, z, r-9, 3, n=10)


def iris(x, y, z, r, petals):
    # Nested layers with radial retaining teeth.
    for i, m in enumerate(('steel', 'copper', 'glow', 'ink', 'glow')):
        tube(m, -x-4*i, y, z, r*(1-.19*i), 6, axis=0, n=20, b=1 if i==0 else 0)
    for i in range(petals):
        a = 2*pi*i/petals
        flank('edge', -1, x+6, 6, [
            (y+r*t*cos(a+u), z+r*t*sin(a+u))
            for t,u in ((.49,-.09),(.98,0),(.98,.23),(.49,.1))], .5)


# Supernova. A miniature star clamped under a five-point diaphragm.
saddle(74, 162, 30, 96)
iris(88, 162, 30, 45, 5)
join(0)

# Arc Runner. Alternating capacitor lengths on a bifurcated conductor.
saddle(76, 162, 26, 172)
coil(91, 153, 45, 17, 152, 6)
coil(93, 181, 4, 14, 113, 4)
join(1)

# Hellfire. Swept, overlapping ceramic heat sinks open to the rear.
saddle(122, 169, 36, 181)
for i in range(5):
    y = 73+35*i
    h = 64+6*i
    flank('copper', -1, 115, 28, [(y,8),(y+29,8),(y+51,h),(y+22,h)], 2)
    flank('ink', -1, 143, 4, [(y+7,16),(y+26,16),(y+43,h-6),(y+24,h-6)])
    flank('glow', -1, 147, 1, [(y+12,21),(y+20,21),(y+36,h-11),(y+28,h-11)], 0)
    box('glow', -129, y+36, h, 15, 18, 2, .5)
join(2)

# Overdrive. Fast-forward chevrons inset into a compact accelerator.
saddle(104, 127, 32, 147)
box('steel', -117, 127, 32, 13, 144, 58, 2)
box('ink', -123, 127, 32, 8, 134, 49, 2)
for i in range(4):
    y = 65+29*i
    flank('glow', -1, 127, 2, [(y,12),(y+12,12),(y+25,32),(y+12,52),(y,52),(y+13,32)], .5)
    box('copper', -116, y+9, 63, 17, 14, 5)
join(3)

# Railbreaker. Exposed twin linear magnetic rails.
saddle(83, 247, 33, 306)
for z in (20,56):
    box('steel', -97, 261, z, 24, 361, 25, 2)
    box('glow', -110, 261, z, 4, 348, 8)
    box('glow', -98, 261, z+13, 7, 354, 2, .5)
for y in (101,180,332,420):
    box('ink', -98, y, 38, 37, 17, 68, 2)
    box('copper', -117, y, 38, 5, 12, 56)
    for z in (20,56):
        tube('edge', -121, y, z, 4, 4, axis=0, n=6)
join(4)

# Solar Collapse. A pair of linked fusion cells on a common yoke.
saddle(150, 193, 47, 202)
for y in (145,241):
    iris(163, y, 47, 44, 6)
tube('glow', -158, 193, 71, 5, 90, n=8)
join(5)

# Thunder Siege. Three heavy pulse drums with stepped insulators.
saddle(115, 160, 54, 176)
for i in range(3):
    y = 102+58*i
    for j,m in enumerate(('steel','ink','glow','copper','ink','glow')):
        tube(m, -126-j*7, y, 54, (28,24,23,25,20,11)[j], 8, axis=0, n=10, b=1)
join(6)

# Event Horizon. A lightless core ringed by eccentric orbital arcs.
saddle(121, 188, 47, 148)
tube('ink', -135, 188, 47, 45, 21, axis=0, n=24, b=2)
tube('glow', -146, 188, 47, 41, 4, axis=0, n=32)
tube('ink', -152, 188, 47, 34, 10, axis=0, n=32, b=2)
for i in range(3):
    a = i*2*pi/3
    for m,inner,outer,x in (('steel',39,59,134), ('glow',49,53,146)):
        flank(m, -1, x, 12 if m=='steel' else 2, [
            (188+r*cos(a+j*.17),47+r*sin(a+j*.17))
            for r,steps in ((outer,range(11)),(inner,range(10,-1,-1))) for j in steps], 0)
join(7)

bpy.ops.export_scene.gltf(filepath=str(folder.parents[1]/'art/armory/evolutions.glb'),
                          export_format='GLB', export_yup=True, export_cameras=False)

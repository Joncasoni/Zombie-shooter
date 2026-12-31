"""Additive hit motion. Each row follows the joint order in strikes.py."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from strikes import bake, neutral

names = ['hunter', 'siphon', 'warden', 'needleback', 'oracle']
# First the chest absorbs the impact, then the wrists and skull catch up.
poses = [
    # Hunter twists away and lifts a guard.
    [(12,17,-8), (22,-4,-26), (-17,-14,12), (36,12,0), (6,-5,4), (5,12,-7)],
    # Siphon folds low and splays both arms.
    [(-13,-14,12), (-18,22,-38), (-11,-23,42), (25,8,12), (18,-7,-8), (24,16,4)],
    # Warden braces behind its front plates.
    [(5,7,-4), (14,-10,4), (9,9,-3), (29,-4,5), (21,6,-7), (-17,-6,4)],
    # Needleback whips sideways.
    [(9,-21,14), (-17,19,-28), (24,-10,28), (16,-5,9), (23,6,-3), (-11,-19,12)],
    # Oracle stays upright under the floating crown.
    [(3,6,2), (-7,8,-16), (-11,-8,13), (13,9,0), (16,-7,0), (-10,12,5)]
]
clips = []
for pose in poses:
    keys = {1:neutral, 13:neutral}
    for frame,weights in [(2,(.68,.28,.08,.36)), (4,(1,.95,.68,.92)),
                          (6,(.53,.86,1,1)), (9,(-.12,.08,.47,-.09)),
                          (11,(-.03,-.07,.02,-.05))]:
        keys[frame] = [tuple(angle*weights[group] for angle in joint)
                       for joint,group in zip(pose,[0,1,1,2,2,3])]
    clips.append(keys)
bake(names, clips, 'impacts', 13, 48, 'PEAK', 4)

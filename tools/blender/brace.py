"""Upper-body load and release layered over the existing melee contact clips."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from strikes import bake, neutral

names = ['hunter', 'siphon', 'warden', 'needleback', 'oracle']
# Body, left/right arm, left/right forearm, skull. Keep eyes tracking prey.
load = [
    [(6,9,-5),(-12,8,-14),(12,-7,17),(13,-5,0),(18,2,5),(-5,-9,5)],
    [(7,-4,3),(-9,12,-13),(-12,-10,14),(16,4,0),(11,-4,0),(-7,4,-3)],
    [(5,0,-3),(8,5,-12),(13,-6,14),(11,4,0),(15,-4,0),(-4,0,3)],
    [(-16,13,-9),(-31,15,-38),(-22,-10,41),(37,5,-6),(31,-5,7),(19,-13,8)],
    [(8,-6,3),(19,4,-16),(13,-4,13),(21,0,0),(14,0,0),(-8,6,-3)]
]
clips = [{1:neutral, 8:pose, 10:pose, 13:neutral} for pose in load]
bake(names, clips, 'brace', 13, 24, 'LOAD', 8)

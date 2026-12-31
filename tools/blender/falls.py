"""Death poses, in local game degrees. The runtime solves legs and hip travel."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from strikes import bake, neutral

names = ['hunter','siphon','warden','needleback','oracle']
# Chest pitch, yaw, roll, left and right arm lift, spread, elbow curl, head pitch.
def pose(x,y,z,left,right,spread,curl,head):
    return [(x,y,z),(left,12,-spread),(right,-12,spread),
            (curl,7,0),(.82*curl,-7,0),(head,-.47*y,-.24*z)]

clips = [
    # Hunter: shoulder turns first, then tips backwards.
    {1:neutral, 4:pose(14,22,-6,24,-9,32,31,13),
     8:pose(26,35,-17,52,23,51,22,-12),
     13:pose(63,18,-24,41,12,69,11,-23),
     16:pose(83,6,-14,7,-9,72,-8,1),
     18:pose(76,6,-15,13,4,70,9,-12),
     21:pose(81,6,-14,4,-6,72,3,-3)},
    # Siphon: claws shoot out, then fold underneath.
    {1:neutral, 4:pose(-22,-13,6,9,28,26,13,12),
     9:pose(-54,-9,15,80,101,38,16,23),
     13:pose(-77,4,11,109,125,45,18,15),
     16:pose(-89,6,5,141,154,51,17,7),
     18:pose(-83,7,6,137,151,55,12,9),
     21:pose(-87,8,6,143,153,55,9,5)},
    # Warden: knees buckle before the chest drops.
    {1:neutral, 4:pose(6,4,0,-17,-9,15,35,-22),
     8:pose(-13,5,4,7,11,19,20,-18),
     11:pose(-23,2,5,30,29,24,13,-10),
     16:pose(-82,1,4,125,112,53,22,11),
     18:pose(-77,1,4,119,109,55,19,9),
     21:pose(-81,1,4,121,114,56,13,7)},
    # Needleback: lateral tumble onto the outer shoulder.
    {1:neutral, 4:pose(3,-16,21,-14,38,37,12,6),
     9:pose(6,-29,53,-9,51,47,26,-13),
     16:pose(12,-8,89,81,24,5,37,-23),
     18:pose(9,-6,82,72,21,9,25,-19),
     21:pose(10,-5,87,81,17,5,22,-22)},
    # Oracle: open arms hang for a beat before the crown falls back.
    {1:neutral, 5:pose(-7,-6,2,15,17,58,32,-23),
     9:pose(8,-9,-2,19,24,86,22,-21),
     12:pose(36,-7,-4,33,37,88,13,-15),
     16:pose(82,-4,-6,7,6,92,4,-6),
     18:pose(78,-4,-5,16,13,89,7,-13),
     21:pose(81,-4,-5,6,7,90,4,-8)}
]
bake(names, clips, 'falls', 21, 30, 'LAND', 16)

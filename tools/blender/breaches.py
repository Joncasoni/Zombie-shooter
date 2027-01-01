"""Additive entry clips. Frame 9 is the first foot plant."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from strikes import bake, neutral
names=['hunter','siphon','warden','needleback','oracle']

# Chest, shoulders, forearms, head. The runtime keeps the hip over the sill.
def pose(pitch,turn,roll,left,right,spread,curl,head):
    return [(pitch,turn,roll),(left,12,-spread),(right,-12,spread),
            (curl,0,-6),(.72*curl,0,6),(head,-.74*turn,-.65*roll)]

clips=[
    # Alternating grips with the left paw reaching out first.
    {1:pose(-43,-17,12,93,52,22,17,42),5:pose(-38,14,-8,86,109,42,8,33),
     9:pose(-22,24,-13,12,84,33,32,22),13:pose(6,-11,6,-23,9,20,11,-8),19:neutral},
    # Siphon darts low, planting both hands before the spring.
    {1:pose(-38,8,-5,101,93,13,13,44),6:pose(-43,0,3,51,48,36,4,33),
     9:pose(-12,-8,6,-34,-26,18,17,20),12:pose(11,7,-4,-37,-41,12,35,-13),19:neutral},
    # Warden forces both elbows apart.
    {1:pose(-49,3,3,88,91,21,32,39),5:pose(-29,2,3,83,92,54,17,28),
     9:pose(-36,-4,-3,32,36,62,13,32),14:pose(7,2,0,-21,-17,24,29,-11),19:neutral},
    # Needleback leads with one shoulder and rolls under its tail.
    {1:pose(-35,24,-24,79,94,17,12,41),4:pose(-26,30,-26,25,92,31,26,21),
     9:pose(-33,-13,15,-12,39,27,24,29),13:pose(6,-18,9,-26,-18,9,8,-7),19:neutral},
    # Oracle unfolds beneath its eye.
    {1:pose(-45,-3,0,63,69,8,51,33),6:pose(-30,-7,3,89,91,19,15,31),
     9:pose(-21,3,-3,17,22,49,36,17),14:pose(9,0,0,0,3,65,19,-20),19:neutral}
]
bake(names,clips,'breaches',19,30,'PLANT',9)

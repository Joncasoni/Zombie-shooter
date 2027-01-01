"""Counter-direction falls in game degrees. Frame 16 is deck contact."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from strikes import bake, neutral

def pose(x,y,z,left,right,spread,curl,head):
    return [(x,y,z),(left,16,-spread),(right,-9,spread),
            (curl,4,0),(curl*.73,-9,0),(head,-.52*y,-.25*z)]

clips=[
    # Hunter catches itself on one wrist before the elbow folds.
    {1:neutral,4:pose(-19,21,7,36,5,19,32,14),9:pose(-53,28,18,104,40,41,23,26),
     16:pose(-87,8,9,151,103,54,19,5),18:pose(-81,7,8,142,97,51,23,11),21:pose(-86,9,8,150,109,56,13,4)},
    # Siphon arches sharply and splays the arms.
    {1:neutral,4:pose(29,-18,-14,10,46,20,7,-20),8:pose(57,-15,-19,36,76,40,20,-14),
     16:pose(83,4,-8,6,34,74,5,2),18:pose(72,5,-6,11,42,71,18,-11),21:pose(81,6,-7,4,29,78,8,-4)},
    # Warden staggers, then rolls over a dropped shoulder.
    {1:neutral,5:pose(8,18,-8,14,-17,23,39,-21),10:pose(33,27,-27,42,12,38,37,-16),
     16:pose(81,9,-15,19,6,61,12,-2),18:pose(77,9,-13,23,9,64,14,-5),21:pose(80,8,-14,18,4,65,9,-4)},
    # Needleback folds underneath its raised tail.
    {1:neutral,4:pose(-33,9,12,15,55,29,29,10),8:pose(-63,25,19,75,112,40,28,11),
     16:pose(-88,10,9,126,155,44,13,4),18:pose(-78,7,8,119,148,46,17,12),21:pose(-86,8,8,133,154,47,9,4)},
    # Oracle shields the crown before pitching forward.
    {1:neutral,6:pose(-9,-7,2,69,55,54,43,14),10:pose(-30,15,11,99,87,31,46,25),
     16:pose(-81,7,5,142,124,62,17,11),18:pose(-77,7,4,131,118,58,22,16),21:pose(-81,6,4,142,125,61,14,10)}
]
bake(['hunter','siphon','warden','needleback','oracle'],clips,'reversals',21,30,'LAND',16)

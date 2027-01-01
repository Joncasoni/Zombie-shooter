"""Recessed split vent downlight. Wall at Y=0, deck along -Z."""
joint='Frame'
shell('ink',-138,0,812,-58,83,32,5)
shell('steel',-188,-120,747,-45,65,27,6)
for side in (-1,1):
    box('amber',side*755,-82,12,47,151,123,9)
    box('edge',side*704,-164,8,29,87,114,4)
    box('glow',side*347,-174,-55,617,108,32,6)
    box('glow',side*347,-192,-29,615,18,18,3)
    box('steel',side*788,-77,-85,44,94,140,5)
    for i in range(5):
        box('ink',side*(137+106*i),-185,-53,13,120,50,2)
box('rubber',0,-177,-22,64,108,98,4)
box('edge',0,-200,36,1334,14,12,2)

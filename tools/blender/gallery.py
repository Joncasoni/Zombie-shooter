"""Flush twin optical trays for the low ceiling below Long Range."""
joint='Frame'
color('navy','2a4152')
shell('ink',-276,276,1430,-62,0,48,8)
shell('navy',-288,288,1378,-106,-50,45,8)
shell('steel',-239,239,1305,-127,-94,34,5)
for side in (-1,1):
    x=side*662
    box('rubber',x,0,-126,1210,412,40,14)
    for j in (-1,1):
        box('glow',x,j*90,-149,1118,118,18,7)
        box('edge',x,j*183,-161,1190,21,51,4)
        box('amber',side*1353,j*174,-103,118,126,38,8)
        tube('ink',side*1353,j*174,-129,25,20,2,8)
    for k in range(7):
        box('navy',x+(k-3)*158,0,-177,20,362,64,4)
    box('steel',x,0,-176,1178,30,53,5)
    box('glow',x,-290,-75,851,12,16,3)
box('ink',0,0,-132,106,478,74,6)
for k in range(5):
    box('edge',0,(k-2)*52,-173,74,21,14,3)

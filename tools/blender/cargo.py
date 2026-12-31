"""Relay Nine freight module. The hull fits the 2420 x 1640 x 1340 mm blocker."""
joint = 'Frame'

# The rubber gasket, the lid, and the base share the same chamfered corners.
def rim(material, lo, hi, x, y, cut, bevel=0):
    prism('Hull',material,2,lo,hi,[(-x+cut,-y),(x-cut,-y),(x,-y+cut),
        (x,y-cut),(x-cut,y),(-x+cut,y),(-x,y-cut),(-x,-y+cut)],bevel)

rim('steel',90,1194,1154,753,114,2)
rim('ink',27,171,1194,796,115,2)
rim('ink',1118,1239,1175,773,103)
rim('steel',1178,1301,1194,796,115,2)
rim('rubber',1295,1315,819,607,147)
rim('steel',1313,1323,710,530,111)
# Recesses on the loading hatch and a pair of alignment targets.
for y in [-340,340]:
    box('ink',0,y,1324,866,90,8,0)
    box('edge',0,y,1329,760,21,6,0)
for x in [-408,408]:
    box('ink',x,0,1325,64,306,9,0)
    box('glow',x,0,1331,22,177,6,0)

for s in [-1,1]:
    # Unpainted impact rails wrap from the loading face over the top.
    box('ink',941*s,0,665,208,1604,1324,2)
    box('rubber',944*s,0,1330,88,1490,18,0)
    for k in [-1,1]:
        # Feet and keyed stacking sockets project beyond the black bands.
        for z in [90,1248]:
            box('rubber',941*s,683*k,z,264,274,180,2)
            box('steel',941*s,755*k,z,174,115,109,1)
            box('ink',941*s,814*k,z,100,8,58,0)
        box('ink',941*s,681*k,1337,142,112,6,0)
        box('steel',941*s,802*k,675,137,19,890,1)
        box('rubber',941*s,813*k,687,79,5,786,0)
        box('glow',941*s,817*k,724,30,4,559,0)
        box('amber',941*s,815*k,344,129,6,49,0)
        # Gussets brace both edges of each end panel.
        box('ink',1167*s,555*k,668,62,123,1062,1)
        box('edge',1200*s,555*k,681,8,32,718,0)
    # Lock and charge indicator on each long face. The flat lower plate
    # receives the in-game R9 decal at a height of 340 mm.
    shell('rubber',s*750,s*777,788,201,1081,106,2)
    shell('steel',s*776,s*791,726,224,1040,85,2)
    shell('ink',s*790,s*804,623,495,909,77,1)
    shell('rubber',s*803,s*809,572,537,868,47,0)
    for n in range(7):
        u=(n-3)*137
        prism('Telemetry','glow' if n<4 else 'steel',1,s*807,s*816,
              [(u-72,635),(u+5,635),(u+72,773),(u-5,773)],0)
    for k in [-1,1]:
        x=645*k
        box('ink',x,795*s,342,88,15,102,1)
        tube('edge',x,805*s,342,26,8,1,6)
        box('ink',x,794*s,940,107,10,26,0)
        box('rubber',k*453,791*s,1024,191,32,104,1)
        box('amber',k*453,809*s,1026,133,11,37,0)
    # Endcap recesses with tactile diagonal grips and inset carry handles.
    flank('rubber',s,1151,29,[(-366,276),(366,276),(469,382),(469,927),
        (366,1028),(-366,1028),(-469,927),(-469,382)],2)
    box('ink',s*1188,0,885,30,575,149,1)
    box('edge',s*1202,0,932,14,483,31,0)
    for n in [-1,0,1]:
        u=n*180
        flank('steel',s,1177,28,[(u-130,425),(u-34,425),(u+130,741),(u+34,741)],1)
        flank('glow',s,1204,5,[(u-77,501),(u-42,501),(u+55,684),(u+20,684)],0)

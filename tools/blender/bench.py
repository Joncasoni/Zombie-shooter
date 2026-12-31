"""Relay Nine, heavy precision workbench. Projector bed centered at Y=-160."""
joint='Frame'
color('arc','6debff')
color('enamel','31576a')
color('pilot','ffbd50')
# Plinth, recessed price console, corner posts and stacked tool chests.
box('ink',0,0,85,3370,1050,170,32)
box('rubber',0,0,532,3420,1070,800,64)
box('enamel',0,-525,557,2010,84,708,40)
box('steel',0,-558,615,1900,55,402, 30)
box('ink',0,-584,615,1820,34,340,18)
for s in [-1,1]:
    box('arc',s*871,-604,615,12,8,256,2)
    box('steel',s*1700,0,518,134,1180,922,42)
    box('amber',s*1700,-596,488,70,25,270,9)
    for i in range(4):
        h=268+166*i
        box('enamel',s*1320,-547,h,565,92,143,14)
        box('ink',s*1320,-593,h+12,385,22,68,6)
        box('edge',s*1320,-607,h+30,353,21,18,5)
        box('pilot',s*1553,-593,h+9,38,13,19,2)
    for k in range(5):
        x=s*(425+104*k)
        prism('Chevron','amber',1,-578,-566,[(x-49,259),(x+5,259),(x+49,359),(x-5,359)],2)
box('steel',0,0,969,3600,1250,128,32)
box('ink',0,0,1030,3530,1190,36,12)
box('arc',0,-620,973,1950,12,10,2)
# Isolation pads supporting a layered, luminous induction table.
for z,r,h,m in [(1062,409,38,'enamel'),(1084,382,15,'arc'),(1105,357,28,'rubber'),(1120,307,7,'edge'),(1125,292,6,'ink'),(1130,204,6,'arc'),(1134,191,6,'rubber')]:
    tube(m,0,-160,z,r,h,2,32,2)
for s in (-1,1):
    for k in range(6):
        box('arc' if k%3==0 else 'steel',s*(479+k*61),-160,1053,29,474-k*50,11,3)
    box('enamel',s*1652,459,1720,150,250,1480,34)
    box('steel',s*1652,320,1690,74,46,1030,10)
    box('pilot',s*1652,293,1690,18,16,950,4)
# High shelf with underlighting. Open instrument board with slots and tap sockets.
box('rubber',0,537,1695,3250,110,1250,36)
for i in range(12):
    box('steel',0,477,1150+i*94,3090,17,12,4)
box('enamel',0,342,2330,3500,550,152,34)
box('amber',0,62,2332,3120,26,23,4)
box('arc',0,149,2254,2670,91,25,6)
for s in (-1,1):
    for i in range(3):
        x=s*(858+235*i)
        box('steel',x,343,2499,202,347,188,18)
        box('ink',x,167,2484,132,26,67,8)
        box('amber',x,147,2498,79,19,22,4)
# Bench meters and diagnostics on the left.
box('enamel',-1135,389,1769,751,136,586,44)
box('ink',-1135,301,1769,682,61,513,26)
box('arc',-1134,266,1951,544,7,14)
for i,height in enumerate([90,136,112,82,152,231,186,171,110,128,205,251]):
    box('pilot' if i in (5,11) else 'arc',-1396+i*47,267,1600+height/2,27,12,height,3)
for i in range(4):
    x=-670+i*135
    box('rubber',x,419,1952,96,80,80,10)
    tube('edge',x,390,1820,15,337,2,10)
    tube('copper',x,390,1730,29,166,2,10,4)
    tube('ink',x,390,1830,30,26,2,12)
    tube('edge',x,390,2001,42,38,1,8)
    tube('ink',x,366,2001,26,16,1,8)
for i in range(3):
    x=-1480+i*204
    for h,r,d,m in [(1081,80,62,'steel'),(1190,69,165,'copper'),(1243,71,20,'arc'),(1290,55,46,'rubber')]:
        tube(m,x,-91,h,r,d,2,12,5)
# Orange paint on the eccentric fork, graphite jaws and nested bearing caps.
for h,r,d,m in [(1087,230,86,'steel'),(1145,208,38,'ink'),(1176,171,28,'pilot'),(1244,154,115,'enamel')]:
    tube(m,1330,-67,h,r,d,2,16,6)
def fork(a,b,width,m,y):
    dx,dz=b[0]-a[0],b[1]-a[1]
    scale=width/(dx*dx+dz*dz)**.5
    prism('Servo linkage',m,1,y-46,y+46,[(v[0]+sign*scale*dz,v[1]-sign*scale*dx) for v,sign in [(a,1),(a,-1),(b,-1),(b,1)]],12)
pivots=[(1330,1350),(1520,1850),(919,2032),(685,1790)]
for a,b in zip(pivots,pivots[1:]):
    fork(a,b,84,'amber',-39)
    fork(a,b,32,'rubber',-81)
for x,z in pivots:
    for y,r,d,m in [(-54,115,232,'ink'),(-169,96,34,'steel'),(-192,73,24,'amber'),(-212,47,24,'rubber'),(-228,22,11,'arc')]:
        tube(m,x,y,z,r,d,1,12,5)
tube('steel',685,-51,1663,60,170,2,10)
for s in (-1,1):
    fork((685+s*68,1606),(685+s*41,1496),18,'edge',-51)

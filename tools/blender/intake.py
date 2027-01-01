"""Air return, axial impeller and removable seal. Front faces negative Blender Y."""
color('slate','304453')
color('ochre','cc6326')
color('cyan','65ebef')
color('deep','0a1019')

def ring(m,r,inner,y,thick,n=40):
    v=[]
    f=[]
    for k in range(n):
        a=2*pi*k/n
        v.extend([(radius*cos(a),d,1110+radius*sin(a)) for radius,d in
                  [(r,y),(r,y-thick),(inner,y-thick),(inner,y)]])
        for j in range(4):
            i=4*k
            nxt=4*((k+1)%n)
            f.append([i+j,nxt+j,nxt+(j+1)%4,i+(j+1)%4])
    part('Duct',m,v,f)

shell('deep',-17,35,1000,0,2460,125,9)
shell('ink',-33,-16,956,38,2160,150,6)
ring('slate',950,860,-38,110)
ring('edge',868,850,-144,10)
ring('ink',840,794,-32,96)
ring('ochre',810,793,-118,12)
for k in range(24):
    a=k*pi/12
    tube('rubber',903*cos(a),-151,1110+903*sin(a),29,10,1,8)
    tube('edge',903*cos(a),-158,1110+903*sin(a),17,14,1,6)
for s in [-1,1]:
    x=1000*s
    box('steel',x,-106,1120,190,241,2220,18)
    box('rubber',x,-224,1120,112,34,2100,8)
    for k in range(3):
        h=380+670*k
        box('ink',x,-230,h,208,88,357,22)
        box('ochre',x,-282,h,142,56,248,14)
        for o in [-68,68]:
            tube('steel',x,-316,h+o,28,24,1,6)
        box('deep',x,-311,h,99,13,29,3)
    for h in [155,2050]:
        box('slate',s*754,-84,h,330,78,151,11)
        for i in range(5):
            box('deep',s*(652+50*i),-127,h,27,13,103,2)
joint='Pump'
# Retractable grille, relative to the circular intake centre.
for k in range(-5,6):
    h=2*(855**2-(k*152)**2)**.5
    box('rubber',k*152,-166,0,23,36,h,2)
joint='Frame'
shell('steel',-150,0,1108,2145,2520,77,16)
shell('deep',-184,-140,1004,2194,2482,60,8)
for s in [-1,1]:
    for k in range(3):
        x=s*(744+68*k)
        prism('Marker','ochre',1,-190,-184,[(x-38,2265),(x-4,2265),(x+41,2415),(x+7,2415)],1)
box('ink',0,-122,2112,1885,121,94,12)
box('ink',0,-142,36,1922,172,72,8)
# A separate object rotates about the center of the fan.
joint='Slide'
for k in range(9):
    a=k*2*pi/9
    profile=[(108,-42),(380,-95),(704,-32),(774,69),(739,197),(454,120),(162,148)]
    prism('Airfoil','steel',1,-46,-10,[(x*cos(a)-z*sin(a),x*sin(a)+z*cos(a)) for x,z in profile],8)
for m,r,d in [('rubber',236,63),('edge',202,80),('ink',186,95),('ochre',96,110),('steel',58,122)]:
    tube(m,0,-d,0,r,20,1,24,3)
# One repairable segment, repeated at the three gameplay anchor points.
joint='Magazine'
shell('ink',-34,39,915,-286,286,67,14)
shell('steel',-62,-29,885,-255,255,65,11)
shell('deep',-84,-59,691,-174,174,79,5)
for s in [-1,1]:
    box('rubber',s*783,-78,0,129,41,386,9)
    box('glow',s*783,-102,0,48,24,286,4)
    prism('Latch','edge',1,-109,-83,[(s*x,z) for x,z in [(33,-125),(169,-125),(591,39),(558,128),(441,128)]],6)
    for z in [-196,196]:
        tube('ink',s*646,-70,z,28,21,1,8)
for x in [-80,0,80]:
    box('ochre',x,-110,10,44,16,87,5)

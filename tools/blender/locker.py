"""A pressure suit hangs from its shoulder couplers inside a powered airlock."""
joint = 'Frame'
color('polar','81eeff')
color('marine','31526a')
color('visor','16475f')
color('sun','ffb64a')

def loft(tag,mat,x,y,rings,n=12):
    verts=[(x+rx*cos(2*pi*k/n),y+ry*sin(2*pi*k/n),z)
           for z,rx,ry in rings for k in range(n)]
    faces=[list(range(n)),list(range(len(verts)-n,len(verts)))]
    for j in range(len(rings)-1):
        a=j*n
        for k in range(n):
            u=a+k
            v=a+(k+1)%n
            faces.append((u,v,v+n,u+n))
    part(tag,mat,verts,faces,2)

def hose(mat,points,r):
    verts=[]
    for i,p in enumerate(points):
        direction=(Vector(points[min(i+1,len(points)-1)])-Vector(points[max(i-1,0)])).normalized()
        across=direction.cross(Vector((0,1,0))).normalized()
        up=direction.cross(across)
        for k in range(8):
            angle=k*pi/4
            verts.append(Vector(p)+r*(cos(angle)*across+sin(angle)*up))
    faces=[list(range(8)),list(range(len(verts)-8,len(verts)))]
    for i in range(len(points)-1):
        for k in range(8):
            a=8*i+k
            b=8*i+(k+1)%8
            faces.append((a,b,b+8,a+8))
    part('Umbilical',mat,verts,faces)

box('ink',0,466,1325,2240,168,2630,66)
box('marine',0,370,1370,1590,74,2270,44)
for i in range(15):
    box('rubber',0,325,379+i*143,1460,45,67,8)
box('steel',0,0,122,2290,1090,244,47)
box('ink',0,-519,119,1890,55,112,18)
box('polar',0,-546,115,1570,7,14,1)
box('steel',0,0,2522,2300,1080,248,56)
box('marine',0,-484,2525,1740,129,172,24)
box('polar',0,-229,2395,1230,381,22,5)
for s in (-1,1):
    box('marine',s*990,0,1340,290,971,2330,49)
    box('ink',s*981,-479,1320,194,93,2120,14)
    box('polar',s*905,-530,1320,22,18,1950,4)
    for k in range(5):
        box('steel',s*1012,-518,635+k*350,104,48,248,9)
        box('amber',s*1012,-542,718+k*350,83,9,38,2)
    # Isolation rails, overhead oxygen feed and hanging clamps.
    tube('steel',s*701,57,1290,54,2210,2,12)
    for h in (382,1001,1772,2238):
        tube('amber',s*701,57,h,81,97,2,10,6)
    hose('rubber',[(s*473,0,2400),(s*523,-17,2298),(s*563,-32,2070),
                   (s*575,-42,1904),(s*453,-42,1730),(s*320,-12,1707)],28)
    hose('copper',[(s*420,0,2400),(s*440,-8,2315),(s*527,-21,2070),
                   (s*512,-42,1902),(s*430,-42,1790),(s*320,-24,1713)],12)
    tube('rubber',s*703,39,1373,75,722,2,12)
    tube('edge',s*703,39,1373,79,516,2,12)
    tube('sun',s*703,39,1513,80,62,2,12)
# Layered, cinched suit with ribbed bellows and a detachable chest module.
box('rubber',0,157,1450,516,232,571,49)
loft('Soft seals','ink',0,0,[(972,161,104),(1074,206,154),(1200,175,126),(1500,249,156),(1701,240,138),(1794,151,115)])
for k in range(5):
    loft('Bellow','rubber',0,0,[(1151+k*48,180,132),(1173+k*48,208,154),(1193+k*48,181,133)])
loft('Carapace','pearl',0,0,[(1355,156,142),(1432,237,187),(1629,276,195),(1732,217,158),(1780,136,123)])
box('marine',0,-169,1553,321,79,222,28)
box('ink',0,-210,1550,266,34,174,18)
box('polar',0,-230,1592,199,11,31,3)
for i in range(5):
    box('sun' if i<3 else 'steel',-80+i*40,-232,1529,24,9,32,3)
tube('steel',0,0,1122,210,75,2,12,5)
box('amber',0,-198,1126,159,54,89,12)
# Contoured helmet and wraparound smoked visor.
for z,r,m in [(1780,173,'rubber'),(1815,185,'steel'),(1844,175,'amber')]:
    tube(m,0,0,z,r,32,2,16,3)
loft('Helmet','pearl',0,0,[(1850,130,135),(1912,197,187),(2085,207,195),(2162,170,157),(2201,108,96),(2215,29,29)],16)
loft('Visor gasket','ink',0,-78,[(1907,125,104),(1960,199,157),(2060,198,154),(2105,146,118)],16)
loft('Visor','visor',0,-111,[(1933,112,101),(1975,186,139),(2050,179,134),(2085,143,115)],16)
hose('polar',[(-150,-189,2042),(-80,-234,2037),(0,-249,2035),(80,-234,2037),(150,-189,2042)],10)
for s in (-1,1):
    tube('rubber',s*195,-3,1997,90,43,0,12,6)
    tube('amber',s*220,-3,1997,62,22,0,12,4)
    tube('steel',s*233,-3,1997,33,9,0,10,2)
    x=s*325
    loft('Sleeve','rubber',x,0,[(884,63,63),(1134,101,106),(1334,86,84),(1599,117,125),(1695,70,81)])
    loft('Pauldron','pearl',s*302,0,[(1514,109,137),(1647,155,161),(1738,109,125),(1773,52,67)])
    tube('amber',x,0,1471,115,69,2,12,7)
    loft('Gauntlet','marine',x,-12,[(999,74,83),(1050,92,97),(1243,113,109),(1298,89,94)])
    tube('edge',x,-16,989,91,61,2,12,4)
    box('ink',x,-40,890,142,165,164,35)
    for k in range(4):
        box('rubber',x+(k-1.5)*31,-85,816,29,94,104,10)
    x=s*131
    loft('Leg','rubber',x,0,[(412,78,93),(667,105,97),(872,111,138),(1041,123,132),(1098,95,88)])
    loft('Thigh','marine',x,0,[(762,90,116),(812,113,136),(952,121,147),(1008,119,131)])
    loft('Greave','pearl',x,0,[(432,84,98),(494,101,107),(650,106,116),(706,89,90)])
    box('steel',x,-104,713,174,85,195,28)
    box('amber',x,-145,728,118,21,52,6)
    box('ink',x,-52,368,217,328,187,41)
    box('steel',x,-67,302,224,349,66,14)
    box('edge',x,-166,383,190,121,93,24)

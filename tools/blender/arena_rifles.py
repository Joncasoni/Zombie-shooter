"""Longwatch and Starfall. Executed by forge.py with Relay Nine's kit helpers."""
sniper = gun == 8
color('lacquer', '276278' if sniper else 'ac3731')
color('ceramic', 'c9e0df' if sniper else 'eda34e')
color('alloy', '344353')
color('brass', 'ce925c')
color('whitehot', 'e6ffff' if sniper else 'fff0b0')


def ring(m, y, length, z, inner, outer, n=32):
    # Leave an actual hole down the center of each optical and field ring.
    vertices = []
    for start in (y, y+length):
        for r in (inner, outer):
            for i in range(n):
                a = 2*pi*(i+0.5)/n
                vertices.append((r*sin(a), start, z+r*cos(a)))
    faces = []
    for i in range(n):
        j = (i+1)%n
        for p,q in ((0,1),(1,3),(3,2),(2,0)):
            faces.append((p*n+i, p*n+j, q*n+j, q*n+i))
    part('Annulus',m,vertices,faces,0.75)


def fastener(s, x, y, z, r=7):
    tube('ink',s*x,y,z,r+2,5,0,12,1)
    tube('edge',s*(x+3),y,z,r,4,0,6,1)
    tube('ink',s*(x+6),y,z,r*.48,3,0,6)


# Match the existing glove, rear status panel and trigger anchors.
prism('Grip','ink',0,-36,36,[(-20,-43),(63,-61),(18,-207),(-54,-202)],6)
prism('Grip pad','rubber',0,-38,38,[(-22,-80),(36,-94),(3,-192),(-48,-188)],4)
box('steel',0,101,-123,24,126,13,3)
box('ink',0,73,-94,14,16,48,3)
shell('rubber',-15,309,50,-79,33,17,3)
box('rubber',0,433,-76,106,183,75,8)
for i in range(6):
    box('ink',0,368+25*i,-104,109,11,24,3)

joint = 'Slide'
shell('alloy',-32,92,63,-52,52,18,3)
shell('edge',-34,-26,51,-33,39,8,1)
shell('ink',-36,-33,42,-26,30,6,1)
for s in (-1,1):
    for h in (-21,24):
        tube('steel',s*47,-36,h,5,4,1,8)
        tube('ink',s*47,-39,h,2.6,2,1,6)
    box('lacquer',s*59,45,0,26,135,69,5)
    tube('ink',s*63,47,0,14,157,1,12,1)
    tube('brass',s*63,-30,0,11,7,1,12,1)
    tube('glow',s*63,-34,0,7,4,1,12)
    for j in range(5):
        box('ceramic',s*57,2+15*j,35,19,7,8,1)

joint = 'Frame'
shell('alloy',74,558,62,-63,54,19,4)
shell('ink',131,278,55,-109,-53,10,2)
shell('edge',130,279,58,-107,-99,6,1)
if sniper:
    # Twin acceleration rails around a long luminous spine. Forked muzzle brake.
    tube('ink',0,763,2,32,515,1,16,2)
    tube('glow',0,743,2,33,366,1,16)
    for i in range(10):
        tube('alloy',0,565+37*i,2,36,27,1,16,1)
    for y,r,d,m in [(553,51,31,'ink'),(571,48,10,'brass'),(752,47,31,'ink'),
                    (771,47,7,'edge'),(924,49,22,'ink'),(944,44,16,'ceramic'),
                    (959,40,13,'glow'),(990,44,48,'alloy'),(1019,37,15,'steel'),
                    (1028,29,5,'ink'),(1032,21,4,'glow'),(1035,15,4,'ink')]:
        tube(m,0,y,2,r,d,1,16,1)
    for s in (-1,1):
        flank('ceramic',s,56,15,[(88,-25),(88,31),(161,51),(544,51),
              (613,14),(566,-33),(289,-33),(243,-67),(135,-67)],3)
        flank('lacquer',s,70,5,[(92,21),(177,41),(387,41),(310,-21),
              (248,-21),(201,-54),(128,-54)],2)
        flank('ink',s,74,4,[(152,16),(312,16),(276,-10),(146,-10)],1)
        box('glow',s*79,219,3,4,118,6,0)
        for i in range(5):
            y = 339+i*38
            flank('alloy',s,71,3,[(y,-19),(y+20,-19),(y+60,37),(y+40,37)])
        fastener(s,75,117,2)
        fastener(s,72,555,5)
        flank('lacquer',s,35,18,[(538,-20),(578,25),(904,25),(930,2),(888,-19)],2)
        box('ink',s*54,738,5,4,290,15)
        box('glow',s*57,738,5,3,278,4,0)
        tube('edge',s*35,744,34,8,377,1,12,1)
        flank('alloy',s,42,21,[(919,-25),(920,27),(1084,38),(1057,-26)],3)
        for i in range(4):
            box('ink',s*63,963+24*i,3,4,15,38)
        fastener(s,64,934,4,5)
        fastener(s,64,1064,14,5)
    # Large open telescope with independent eye cup, adjustment drums and four
    # cardinal marks at the back. Keep the reticle clear in magnified view.
    box('ink',0,319,56,87,459,15,3)
    for i in range(8):
        box('steel',0,350+24*i,65,75,15,10,2)
    for y in (104,267):
        box('alloy',0,y,76,71,34,48,4)
    for m,y,d,r,R in [
        ('ink',31,343,49,57),('rubber',0,44,53,72),('edge',-3,5,62,68),
        ('brass',5,5,69,74),('glow',8,7,51,55),('ink',45,75,54,65),
        ('lacquer',53,40,62,69),('ceramic',94,23,59,71),
        ('glow',119,5,57,61),('alloy',130,84,55,61),('brass',214,8,54,64),
        ('lacquer',228,68,55,68),('ink',296,14,53,76),('ceramic',310,62,52,81),
        ('glow',372,6,52,77),('ink',378,22,52,79)]:
        ring(m,y,d,145,r,R)
    for i in range(32):
        a = 2*pi*i/32
        x,z = sin(a),cos(a)
        tube('glow' if i%8==0 else 'steel',57*x,-1,145+57*z,3 if i%8==0 else 1.25,4,1,8)
        if i%8==0:
            box('glow',48*x,30,145+48*z,3+12*abs(x),5,3+12*abs(z),0)
        tube('alloy',69*x,74,145+69*z,3,33,1,8)
    for j,m in enumerate(['ink','steel','brass','rubber','edge','alloy']):
        tube(m,0,171,200+j*8,32 if j<5 else 24,8,2,16,1)
        tube(m,-55-j*8,171,145,29 if j<5 else 22,8,0,16,1)
    for i in range(16):
        tube('steel',32*cos(i*pi/8),171+32*sin(i*pi/8),223,3,13,2,6)
    joint = 'Magazine'
    shell('rubber',144,256,37,-209,-61,10,2)
    shell('ceramic',141,259,42,-215,-194,6,2)
    for s in (-1,1):
        box('lacquer',s*37,200,-151,9,75,78,3)
        for k in range(3):
            box('glow',s*42,200,-170+k*19,3,38,6,0)
else:
    # Triple jacket around a suspended plasma chamber with an open crown.
    tube('ink',0,419,9,96,472,1,16,3)
    for y,r,d,m in [(188,86,43,'steel'),(224,105,42,'alloy'),(248,109,9,'brass'),
                    (306,103,104,'lacquer'),(369,112,17,'ink'),(382,106,9,'glow'),
                    (396,113,17,'steel'),(480,99,152,'glow'),(564,114,22,'ink'),
                    (587,109,23,'ceramic'),(605,112,12,'glow'),(637,115,48,'alloy'),
                    (664,102,9,'brass'),(673,86,9,'ink'),(680,74,8,'glow'),
                    (686,56,8,'whitehot')]:
        tube(m,0,y,9,r,d,1,20,2)
    for i in range(12):
        a=2*pi*i/12
        x,z=101*sin(a),101*cos(a)
        tube('alloy',x,479,9+z,14,154,1,10,1)
        tube('brass',x,419,9+z,17,19,1,10,1)
        tube('brass',x,538,9+z,17,19,1,10,1)
    for i in range(4):
        tube('ink',0,441+26*i,9,101,12,1,20,1)
    for s in (-1,1):
        flank('lacquer',s,54,37,[(72,-33),(82,36),(185,85),(358,69),
              (379,24),(349,-66),(234,-81),(139,-81)],5)
        flank('ceramic',s,89,15,[(128,27),(199,63),(336,61),(369,26),(324,-36),
              (219,-50),(159,-27)],3)
        for j in range(4):
            y=181+33*j
            flank('ink',s,103,4,[(y,-17),(y+18,-17),(y+42,41),(y+24,41)])
            flank('glow',s,107,2,[(y+6,-10),(y+14,-10),(y+31,33),(y+23,33)],0)
        fastener(s,104,151,12)
        fastener(s,104,336,23)
        # Dual visible rear capacitors.
        for y,r,d,m in [(168,32,125,'ink'),(122,36,24,'steel'),(102,32,16,'ceramic'),
                        (90,29,10,'ink'),(83,23,7,'glow'),(78,14,6,'alloy'),
                        (73,8,5,'whitehot')]:
            tube(m,s*66,y,56,r,d,1,12,1)
        for side in (-1,1):
            z=side*67
            flank('lacquer',s,75,42,[(555,9+z*.52),(566,9+z*1.09),
                  (760,9+z*1.36),(730,9+z*.70)],4)
            flank('ceramic',s,117,7,[(589,9+z*.67),(595,9+z*.98),
                  (740,9+z*1.19),(722,9+z*.84)],2)
            fastener(s,123,616,9+z*.85,5)
            tube('glow',s*74,694,9+z,9,93,1,12,1)
            tube('steel',s*74,742,9+z,11,10,1,12,1)
        tube('ink',s*124,479,0,20,365,1,12,2)
        for y in (337,373,569,638):
            tube('brass',s*124,y,0,24,17,1,12,1)
        tube('glow',s*124,462,0,21,115,1,12)
    ring('ink',659,67,9,66,89,20)
    ring('brass',687,16,9,85,94,20)
    ring('edge',724,9,9,71,89,20)
    ring('glow',730,4,9,66,71,20)
    # Open horseshoe sight, a low central bead and two post markers.
    box('alloy',0,163,76,78,81,61,7)
    box('steel',0,128,103,153,43,23,4)
    for s in (-1,1):
        box('alloy',s*69,129,141,24,43,83,4)
        box('ceramic',s*68,127,177,31,49,19,3)
        box('glow',s*69,106,155,13,5,8,1)
    box('ink',0,579,130,16,19,35,2)
    box('glow',0,570,145,10,7,6,1)
    joint = 'Magazine'
    tube('ink',0,210,-145,56,163,2,12,3)
    for h,r,d,m in [(-112,60,17,'alloy'),(-128,57,11,'glow'),(-156,59,45,'steel'),
                    (-183,60,10,'brass'),(-196,57,15,'glow'),(-217,63,26,'lacquer'),
                    (-233,51,9,'rubber')]:
        tube(m,0,210,h,r,d,2,12,1)

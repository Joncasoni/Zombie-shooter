"""Fartrace, Gridhammer and Null Choir. Loaded by the armory Blender generator."""


def lens(m, y, depth, inner, outer, sides=24, radius_z=1, angle=0):
    # Hollow tube. All three optical axes coincide with Hands.SIGHT at 128 mm.
    verts = []
    for distance in [y, y+depth]:
        for r in [inner, outer]:
            for k in range(sides):
                a = 2*pi*k/sides+angle
                verts.append((r*cos(a), distance, 128+radius_z*r*sin(a)))
    faces = []
    for k in range(sides):
        j = (k+1) % sides
        for i, l in [(0,1), (1,3), (3,2), (2,0)]:
            a,b = sides*i, sides*l
            faces.append((a+k,a+j,b+j,b+k))
    part('Optic',m,verts,faces,0.8)


def bolts(s, x, y, z):
    tube('ink',s*x,y,z,8,5,0,10,1)
    tube('edge',s*(x+3),y,z,4,2,0,6)


def spur_grip(y, z, w):
    box('rubber',0,y,z,2*w,188,77,9)
    for i in range(6):
        box('ink',0,y+25*i-63,z-32,2*w+3,11,23,3)


# Standard hand placement, common rear display and trigger frame.
joint = 'Frame'
prism('Grip','ink',0,-36,36,[(-20,-43),(63,-61),(18,-207),(-54,-202)],6)
prism('Grip pad','rubber',0,-38,38,[(-22,-80),(36,-94),(3,-192),(-48,-188)],4)
box('steel',0,101,-123,24,126,13,3)
box('ink',0,73,-94,14,16,48,3)
shell('rubber',-15,309,50,-79,33,17,3)

joint = 'Slide'
shell('ink',-32,28,57,-39,46,13,2)
shell('steel',-34,-28,50,-33,39,8,1)
shell('ink',-36,-33,42,-26,30,6,1)
for side in [-1,1]:
    for h in [-21,24]:
        tube('edge',side*47,-36,h,5,4,1,8)
        tube('ink',side*47,-39,h,2.6,2,1,6)

if gun == 4:
    # FARTRACE: pearl ceramic outer shell, two long titanium guides and
    # a stepped tubular scope with luminous registration marks.
    color('slate','53678d')
    color('ice','bccce0')
    joint = 'Frame'
    shell('slate',105,494,61,-62,51,20,4)
    shell('ink',133,269,52,-107,-53,11)
    shell('edge',134,266,54,-107,-96,5)
    spur_grip(402,-80,53)
    tube('ink',0,637,0,34,388,1,20,2)
    tube('steel',0,637,0,37,259,1,16,2)
    for i in range(7):
        tube('glow',0,526+36*i,0,38,7)
    for s in [-1,1]:
        flank('ice',s,57,11,[(105,-43),(116,24),(171,49),(438,49),
                             (509,19),(470,-24),(278,-24),(232,-58)],3)
        flank('slate',s,67,4,[(151,-43),(176,31),(255,31),(217,-43)],1)
        for i in range(6):
            y=276+30*i
            flank('ink',s,68,4,[(y,-9),(y+17,-9),(y+34,33),(y+17,33)],1)
            flank('glow',s,72,1,[(y+6,-2),(y+11,-2),(y+21,23),(y+16,23)],0)
        for y in [184,461]:
            bolts(s,72,y,8)
        flank('steel',s,45,20,[(472,-39),(474,41),(778,30),(797,9),(754,-32)],3)
        flank('ink',s,65,4,[(508,-23),(510,24),(773,19),(754,-18)],1)
        box('glow',s*69,634,7,4,229,5)
        tube('edge',s*54,620,40,7,295,1,10)
        for y in [520,750]:
            box('slate',s*55,y,8,39,16,87,4)
            bolts(s,75,y,4)
    for y,r,d,m in [(780,59,24,'ink'),(802,52,29,'steel'),(822,56,12,'ice'),
                    (832,51,7,'glow'),(847,56,22,'ink'),(866,49,17,'slate'),
                    (876,40,5,'edge'),(879,31,3,'ink')]:
        tube(m,0,y,0,r,d,1,16,1)
    box('rubber',0,272,55,63,393,13,3)
    for y in [92,239]:
        box('steel',0,y,66,76,34,49,4)
    for i in range(7):
        box('ink',0,290+i*25,64,62,14,10,2)
    lens('ink',31,247,50,59)
    for y,w,r,m in [(22,26,70,'slate'),(49,9,68,'edge'),(60,21,64,'rubber'),
                    (83,6,65,'glow'),(91,17,68,'ice'),(134,63,61,'slate'),
                    (219,10,64,'glow'),(232,52,69,'ice'),(282,10,67,'ink')]:
        lens(m,y,w,54,r)
    lens('rubber',18,8,50,65)
    lens('edge',15,4,58,63)
    for i in range(12):
        a=i*pi/6
        tube('glow' if i%3==0 else 'steel',54*cos(a),16,128+54*sin(a),
             3 if i%3==0 else 1.7,5,1,8)
    for j,m in enumerate(['rubber','steel','glow','ink','slate']):
        tube(m,0,165,188+j*8,30 if j<4 else 26,8,2,16,1)
        tube(m,-60-j*8,165,128,27 if j<4 else 23,8,0,16,1)
    joint = 'Slide'
    shell('slate',-22,151,59,-48,53,17,4)
    box('ice',0,46,51,84,134,11,3)
    for s in [-1,1]:
        box('ice',s*58,49,0,23,147,77,5)
        tube('ink',s*61,48,0,13,159,1,12)
        tube('glow',s*61,-33,0,7,4,1,12)
        for y in [1,15,29]:
            box('slate',s*59,y,37,20,6,7)
    joint = 'Magazine'
    shell('rubber',144,256,37,-211,-61,10,2)
    shell('ice',141,259,41,-214,-196,6,2)
    for s in [-1,1]:
        box('slate',s*37,200,-151,8,74,83,3)
        for k in range(4):
            box('glow',s*42,200,-181+k*16,2,33,6,0)

elif gun == 6:
    # GRIDHAMMER: square optic, ribbed thermal sink, segmented box cell,
    # offset feed carrier and a pair of yellow rear status ladders.
    color('olive','7a8158')
    color('drab','424b38')
    color('brass','c19a53')
    joint = 'Frame'
    shell('drab',108,612,94,-86,73,23,4)
    shell('rubber',127,297,106,-121,-69,14,3)
    spur_grip(431,-109,71)
    shell('olive',286,592,97,-49,79,20,3)
    tube('ink',0,681,0,71,176,1,20,2)
    for i in range(8):
        tube('steel' if i%3 else 'glow',0,621+i*17,0,80,10,1,16,1)
    tube('olive',0,757,0,79,30,1,12,3)
    tube('edge',0,774,0,65,7,1,12,1)
    tube('ink',0,779,0,56,6,1,12)
    tube('glow',0,783,0,38,3,1,12)
    tube('ink',0,785,0,32,2,1,12)
    for i in range(8):
        box('rubber',0,304+i*38,79,138,25,18,3)
    for s in [-1,1]:
        box('ink',s*96,429,6,11,236,87,3)
        for i in range(6):
            y=313+i*36
            flank('drab',s,97,14,[(y,-53),(y+19,-53),(y+42,53),(y+23,53)],3)
            box('glow',s*103,y+22,17,5,8,37)
        flank('olive',s,88,15,[(123,-60),(130,55),(233,70),(304,30),(268,-59)],4)
        for k in range(3):
            y=163+30*k
            flank('brass',s,103,3,[(y,-27),(y+16,-27),(y+35,38),(y+19,38)])
        for y in [141,269]:
            bolts(s,105,y,1)
        box('steel',s*62,110,123,25,89,113,5)
        box('ink',s*62,62,125,22,10,107,3)
        box('glow',s*59,55,128,13,5,6)
        box('drab',s*61,114,186,36,97,18,3)
        tube('brass',s*75,111,126,21,9,0,12,1)
        tube('ink',s*81,111,126,12,7,0,8)
    box('olive',0,111,182,143,86,24,5)
    box('rubber',0,64,180,107,12,14,3)
    box('glow',0,56,177,18,5,4)
    box('ink',0,315,94,20,38,30,3)
    box('glow',0,294,107,7,5,8)
    # Curved fan of five capped energy links on the left shoulder.
    box('steel',-118,226,40,92,115,50,6)
    for j in range(5):
        x,z=-112-j*11,-96+j*31
        tube('brass',x,221,z,16,98,1,12,1)
        tube('rubber',x,218,z,19,22,1,12)
        tube('ink',x,170,z,17,7,1,12)
        tube('glow',x,165,z,10,5,1,10)
    joint = 'Slide'
    shell('olive',-22,216,84,-57,65,17,5)
    for s in [-1,1]:
        box('drab',s*79,74,-1,57,193,127,8)
        box('ink',s*80,-23,-3,44,13,104,4)
        box('brass',s*79,76,64,29,150,9,2)
        for i in range(4):
            box('glow',s*80,-31,30-i*21,25,5,7)
        for y in [6,33,60,87]:
            box('rubber',s*105,y,1,11,13,73,2)
    box('rubber',0,42,65,76,105,10,3)
    for i in range(3):
        box('brass',0,11+i*20,72,57,8,5,1)
    joint = 'Magazine'
    shell('rubber',139,287,96,-256,-76,17,4)
    shell('olive',132,294,103,-262,-236,11,2)
    for s in [-1,1]:
        for k in range(4):
            box('olive',s*97,213,-135-k*27,15,127,16,3)
        box('drab',s*69,136,-174,23,13,121,2)
        for k in range(5):
            box('glow',s*69,127,-136-k*18,10,5,8,1)

elif gun == 7:
    # NULL CHOIR: opaline forks rising around a violet resonator,
    # split halo sight and a violet twist-lock cartridge.
    color('opal','bbb4df')
    color('iris','664e96')
    color('void','2b213f')
    color('gold','e0ad66')
    joint = 'Frame'
    shell('void',73,529,55,-59,46,23,3)
    spur_grip(412,-78,56)
    tube('ink',0,397,2,49,481,1,16,2)
    for i in range(8):
        y=185+i*56
        tube('glow',0,y,4,64,17,1,12,2)
        tube('iris',0,y+16,4,67,14,1,12,2)
    for y,r,d,m in [(624,67,39,'void'),(646,58,12,'gold'),(661,53,21,'iris'),
                    (679,41,18,'glow'),(691,34,9,'void')]:
        tube(m,0,y,0,r,d,1,12,2)
    for s in [-1,1]:
        flank('iris',s,51,37,[(62,-31),(110,51),(620,51),(699,13),
                                (667,-22),(214,-58)],4)
        tube('gold',s*82,392,47,8,494,1,10)
        for i in range(5):
            x=77+i*10
            y=96+i*102
            z=33+i*12
            flank('void',s,x,27,[(y,-56),(y+27,z),(y+92,z+40),
                                    (y+159,z+37),(y+112,-22)],3)
            flank('opal',s,x+23,14,[(y+3,-32),(y+32,z+6),(y+97,z+49),
                                      (y+166,z+45),(y+92,z+13),(y+38,-22)],3)
            flank('glow',s,x+38,2,[(y+22,-12),(y+46,z),(y+102,z+35),
                                     (y+55,z-9)],0)
            tube('gold',s*(x+16),y+34,z-2,11,38,1,10,1)
            tube('glow',s*(x+16),y+12,z-2,6,8,1,10)
        flank('gold',s,62,10,[(532,-20),(590,-32),(705,4),(714,18),(607,1)])
        # Prismatic spurs give the sight a broken crown silhouette.
        flank('opal',s,48,19,[(38,59),(63,130),(98,198),(128,207),
                               (109,136),(101,57)],3)
        tube('glow',s*56,61,128,6,12,1,8)
    lens('iris',72,26,55,69,6)
    lens('gold',67,7,55,61,6)
    lens('glow',64,4,54,56,6)
    joint = 'Slide'
    shell('void',-26,199,58,-54,56,17,5)
    box('opal',0,56,55,94,145,14,4)
    box('gold',0,45,63,21,115,5)
    for s in [-1,1]:
        for j in range(3):
            x=s*(67+j*14)
            z=-27+j*34
            y=-19+j*19
            for m,r,start,d in [('opal',21,18,149),('gold',19,11,7),
                                ('void',16,5,8),('glow',9,1,7)]:
                tube(m,x,y+start+d/2,z,r,d,1,12,1)
        box('iris',s*41,89,56,23,204,14,3)
    joint = 'Magazine'
    for z,r,d,m in [(-115,46,118,'void'),(-100,50,22,'opal'),
                    (-151,43,85,'glow'),(-193,53,21,'iris'),
                    (-205,49,8,'gold'),(-214,42,11,'void')]:
        tube(m,0,182,z,r,d,2,12,2)
    for i in range(8):
        a=2*pi*i/8
        tube('opal',46*cos(a),182+46*sin(a),-147,8,81,2,8,1)

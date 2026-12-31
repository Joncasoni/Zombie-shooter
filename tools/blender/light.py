"""Blender construction for the Pip-9 and Chattercoil. Loaded by the armory builder."""


def rear_bezel():
    # Common inset for the live six-segment display. The surround and
    # supporting assembly are specific to each sidearm.
    shell('steel', -34, -27, 48, -32, 36, 8, 1)
    shell('ink', -36, -33, 41, -26, 30, 7, 1)
    for side in (-1, 1):
        for z in (-18, 22):
            tube('edge', side*45, -34, z, 4.3, 3, 1, 8, .45)
            tube('ink', side*45, -35.8, z, 2.4, 1, 1, 6)


def angled_pack(name, mat, x, width, depth, height, d, h, bevel):
    # The Pip's cell follows the swept grip at the same angle as the animated socket.
    outline = []
    for sy, sz in [(-1,-1), (1,-1), (1,1), (-1,1)]:
        y, z = depth + sy*d/2, height + sz*h/2
        outline.append((-30 + cos(.32)*y + sin(.32)*z,
                        -177 - sin(.32)*y + cos(.32)*z))
    prism(name, mat, 0, x-width/2, x+width/2, outline, bevel)


if gun == 0:
    # An ivory service pistol with a split ceramic jacket, flame-orange
    # locking cams and a trapezoidal three-dot sight.
    joint = 'Frame'
    shell('ink', -24, 286, 53, -75, 16, 14, 4)
    prism('Grip', 'rubber', 0, -39, 39,
          [(-41,-48),(65,-65),(0,-222),(-84,-205)], 6)
    box('steel', 0, 99,-131, 36, 131, 15, 4)
    prism('Guard', 'ink', 0, -22, 22, [(137,-127),(162,-131),(193,-56),(160,-56)], 4)
    prism('Trigger', 'copper', 0, -9, 9, [(78,-65),(98,-65),(83,-95),(95,-114),(76,-107),(69,-94)], 2)
    shell('steel', 152, 314, 61, -81, 41, 18, 3)
    shell('ink', 186, 316, 65, -54, 49, 18, 3)
    shell('pearl', 202, 331, 64, -46, 51, 17, 4)
    shell('ink', 326, 362, 61, -53, 50, 19, 3)
    shell('steel', 331, 343, 64, -56, 53, 21, 2)
    for y,r,l,m in [(365,50,13,'copper'),(377,46,11,'rubber'),
                    (385,41,6,'glow'),(400,42,24,'steel'),
                    (414,38,8,'ink'),(419,29,4,'edge'),(421,24,3,'ink')]:
        tube(m, 0,y,0, r,l, 1,16,1)
    for s in (-1,1):
        flank('steel',s,36,7,[(-42,-84),(34,-90),(-6,-201),(-76,-189)],2)
        flank('ink',s,42,4,[(-36,-97),(18,-99),(-12,-185),(-65,-177)],2)
        for i in range(5):
            y,z = -11-i*5,-112-i*13
            flank('rubber',s,46,3,[(y-20,z+3),(y+19,z-3),(y+17,z-8),(y-22,z-2)],.6)
        # A low hooked chin vents toward the front. The shallow channels
        # below the jacket carry the blue pulse around the breech.
        flank('pearl',s,52,11,[(76,-46),(160,-44),(202,-71),(195,-85),(99,-75)],3)
        flank('ink',s,62,5,[(206,-19),(294,-19),(319,13),(231,13)],2)
        flank('glow',s,67,2,[(222,-9),(292,-9),(303,3),(233,3)],.5)
        for i in range(3):
            y = 236 + 26*i
            flank('steel',s,63,5,[(y,19),(y+13,19),(y+22,31),(y+9,31)],1)
        tube('copper',s*54,244,-53,7,122,1,10,1)
        for y in (204,286,304):
            tube('rubber',s*54,y,-53,10,8,1,12,1)
        for y in (210,310):
            tube('steel',s*65,y,19,6,4,0,8,.5)
            tube('ink',s*68,y,19,3,2,0,6)
    box('rubber',0,259,51,49,120,12,2)
    for i in range(5):
        box('steel',0,224+14*i,58,34,7,5,1)
    box('ink',0,311,70,22,29,36,4)
    box('glow',0,296,82,8,4,10,1)

    joint = 'Slide'
    shell('ink',-32,196,57,-43,53,15,3)
    shell('pearl',-25,154,62,-39,59,19,4)
    shell('copper',155,168,64,-45,58,18,2)
    shell('rubber',169,194,62,-44,55,19,2)
    shell('edge',-30,-21,56,-42,51,14,2)
    rear_bezel()
    box('ink',0,71,59,48,158,12,3)
    box('copper',0,79,65,25,122,5,1)
    box('glow',0,79,68,6,111,3,.7)
    for s in (-1,1):
        box('steel',s*38,8,66,24,52,30,4)
        box('ink',s*38,-19,68,24,9,25,3)
        box('glow',s*32,-24,74,6,3,10,.8)
        tube('copper',s*43,-24,65,3.7,3,1,8)
        box('rubber',s*34,93,58,9,105,7,1)
        box('glow',s*34,92,62,3,88,2,.4)
        flank('ink',s,61,4,[(-15,-16),(88,-16),(133,33),(14,33)],2)
        for i in range(5):
            y = -9 + i*21
            flank('steel' if i==0 else 'pearl',s,65,5,
                  [(y,-14),(y+10,-14),(y+42,31),(y+32,31)],1)
        tube('ink',s*63,137,0,15,8,0,12,1)
        tube('copper',s*68,137,0,11,5,0,12,1)
        tube('ink',s*71,137,0,6,2,0,6)
        tube('copper',s*54,63,-34,6,158,1,12,1)
        box('pearl',s*45,-23,-31,23,26,19,3)
        box('glow',s*48,-37,-31,9,3,3,.5)
    joint = 'Magazine'
    angled_pack('Pip cell','steel',0,62,0,0,81,163,5)
    angled_pack('Cushion','rubber',0,74,0,-72,94,24,4)
    angled_pack('Latch','copper',0,72,0,-58,89,7,1)
    for s in (-1,1):
        angled_pack('Window','ink',s*32,5,0,0,47,96,2)
        for i in range(5):
            angled_pack('Charge','glow',s*35,2,0,16*i-32,26,6,.5)

elif gun == 3:
    # Twin rose-coloured recoil pods frame a live copper helix and an open
    # fork sight. The guard below the coil follows the player's support hand.
    color('mulberry','824557')
    color('rose','bc7885')
    joint = 'Frame'
    shell('ink',-12,283,52,-70,21,15,4)
    prism('Handle','rubber',0,-37,37,[(-25,-55),(49,-65),(13,-200),(-65,-193)],6)
    box('steel',0,82,-126,36,110,14,3)
    box('ink',0,77,-92,15,17,45,3)
    shell('mulberry',113,236,54,-127,-53,14,4)
    shell('ink',115,235,56,-127,-111,6,2)
    shell('edge',117,232,57,-120,-114,3,1)
    shell('rubber',227,395,48,-115,-39,18,4)
    for i in range(7):
        box('ink',0,253+i*19,-105,99,12,28,4)
    # The inner current is visible through the gaps between turns.
    tube('ink',0,302,0,62,252,1,20)
    tube('glow',0,303,0,63,194,1,20)
    turns, sections = 8, 128
    verts, faces = [], []
    for k in range(sections+1):
        a = k*turns*2*pi/sections
        for r,shift in [(62,-9),(68,-9),(74,-6),(74,6),(68,9),(62,9)]:
            verts.append((r*cos(a),208+k*184/sections+shift,r*sin(a)))
        if k:
            for j in range(6):
                a0, a1 = k*6+j, k*6+(j+1)%6
                faces.append((a0-6,a1-6,a1,a0))
    faces.extend([list(range(6)),list(range(sections*6,sections*6+6))])
    part('Copper helix','copper',verts,faces)
    for y in (199,399):
        tube('ink',0,y,0,77,21,1,16,2)
        tube('steel',0,y,0,79,8,1,16,1)
    shell('mulberry',403,442,80,-70,71,36,4)
    shell('rose',433,447,77,-67,68,34,2)
    for y,r,l,m in [(453,61,15,'ink'),(464,57,9,'glow'),(480,56,24,'steel'),
                    (500,48,17,'rubber'),(511,43,7,'copper'),(515,32,5,'ink')]:
        tube(m,0,y,0,r,l,1,16,1)
    for s in (-1,1):
        tube('steel',s*66,302,43,9,232,1,12,1)
        tube('ink',s*72,301,-29,8,213,1,12,1)
        for y in (219,382):
            tube('edge',s*66,y,43,12,10,1,12,1)
        flank('rose',s,47,8,[(240,-88),(280,-55),(392,-57),(375,-92)],2)
        for k in range(4):
            y=278+k*23
            flank('ink',s,55,3,[(y,-84),(y+10,-84),(y+23,-63),(y+13,-63)],1)
        tube('ink',s*78,422,0,12,8,0,12,1)
        tube('glow',s*83,422,0,6,4,0,10)
    box('ink',0,420,78,20,30,30,3)
    box('glow',0,404,87,7,3,11,1)

    joint = 'Slide'
    shell('rubber',-33,193,56,-49,54,14,3)
    shell('steel',-23,185,59,-37,61,17,4)
    rear_bezel()
    box('ink',0,97,61,52,163,10,2)
    for i in range(6):
        box('copper' if i%3==0 else 'steel',0,65+i*20,66,37,12,7,1)
    for s in (-1,1):
        # Rear-facing luminous pressure ports recessed inside each buffer.
        tube('mulberry',s*72,80,6,36,212,1,10,3)
        tube('rose',s*72,-18,6,38,14,1,10,2)
        tube('ink',s*72,-29,6,32,12,1,12,1)
        tube('copper',s*72,-35,6,23,5,1,16,1)
        tube('glow',s*72,-38,6,17,4,1,16)
        tube('ink',s*72,-41,6,12,4,1,12)
        tube('steel',s*72,-44,6,6,3,1,6)
        box('mulberry',s*68,83,43,39,197,30,5)
        box('rose',s*68,76,56,30,165,10,3)
        box('ink',s*68,67,60,15,134,7,1)
        box('glow',s*68,53,64,6,96,3,.5)
        for i in range(5):
            y=4+31*i
            flank('rose',s,97,12,[(y,-17),(y+15,-17),(y+39,26),(y+24,26)],2)
        tube('ink',s*73,177,6,37,12,1,12,2)
        tube('edge',s*73,187,6,32,10,1,12,1)
        prism('Fork','ink',1,8,46,[(s*21,50),(s*42,50),(s*62,112),(s*42,112)],3)
        prism('Fork trim','rose',1,5,9,[(s*26,56),(s*36,56),(s*53,106),(s*44,106)],1)
        box('glow',s*48,3,104,14,4,5,1)
    joint = 'Magazine'
    shell('rubber',134,218,40,-261,-61,10,3)
    shell('mulberry',129,223,46,-268,-239,10,4)
    shell('copper',132,220,44,-239,-231,4,1)
    for s in (-1,1):
        box('steel',s*40,176,-178,9,51,96,2)
        box('ink',s*45,176,-178,4,39,82,1)
        for i in range(5):
            box('glow',s*48,176,-208+i*15,2,28,6,.5)

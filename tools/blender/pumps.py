"""Hatchjaw and Sunmaul. Coordinates are in the Blender frame of the armory."""
sun = gun == 5
color('ochre', 'e29c3c' if sun else 'c45432')
color('armor', '673d46' if sun else '70342a')
color('bone', 'efe3bd' if sun else 'c9c4b3')

def port(x, y, z, r):
    # Deeply recessed, concentric charge bank facing the shooter.
    for depth, radius, length, finish in [
            (0, 1, 30, 'ochre'), (-16, .94, 8, 'steel'),
            (-23, .81, 9, 'ink'), (-29, .68, 7, 'copper'),
            (-33, .54, 4, 'glow'), (-36, .39, 6, 'rubber'),
            (-40, .21, 4, 'glow' if sun else 'steel')]:
        tube(finish, x, y+depth, z, r*radius, length, 1, 12, 1)
    for i in range(6):
        a = i*pi/3
        tube('edge', x+r*.83*cos(a), y-21, z+r*.83*sin(a), 3.5, 5, 1, 6)

def heat_sink(x, z):
    # Ribbed axial channels between the body and floating front jacket.
    tube('ink', x, 401, z, 48, 539, 1, 16, 2)
    for i in range(7):
        tube(('copper','steel','glow')[i%3], x, 291+38*i, z, 51, 10, 1, 16, 1)
    end = 713 if sun else 776
    for y,r,d,m in [(end-74,48,126,'steel'),(end-46,52,21,'ink'),
                    (end-28,49,8,'glow'),(end-12,54,20,'rubber'),
                    (end,45,8,'edge'),(end+5,41,6,'ink'),
                    (end+9,27,4,'glow'),(end+12,23,5,'ink')]:
        tube(m,x,y,z,r,d,1,12,1)

joint = 'Frame'
# Recessed handgrip, guard and cell lock.
shell('rubber',-12,250,59,-72,42,18,4)
prism('Grip','ink',0,-37,37,[(-23,-43),(59,-54),(20,-207),(-54,-195)],6)
prism('Grip pad','rubber',0,-39,39,[(-24,-78),(42,-94),(13,-189),(-49,-180)],4)
box('steel',0,95,-125,22,117,14,3)
box('ink',0,69,-90,15,19,56,3)
shell('armor',129,253,70,-114,-38,16,3)
shell('steel',126,254,74,-118,-100,8)
for s in (-1,1):
    box('glow',s*74,203,-109,2,46,5,0)
    tube('steel',s*65,141,-72,13,26,0,8,1)
    tube('ink',s*79,141,-72,7,4,0,6)

if not sun:
    # The lower tie bar holds both forward accelerator banks.
    tube('steel',0,476,-83,30,493,1,16,2)
    tube('ink',0,706,-83,36,32,1,12,2)
    tube('copper',0,720,-83,29,9)
    shell('steel',177,685,22,23,61,8)
    for s in (-1,1):
        x = 56*s
        heat_sink(x,0)
        port(s*86,91,2,38)
        box('ochre',s*61,177,2,113,172,128,14)
        box('steel',s*63,111,2,117,21,130,8)
        flank('armor',s,112,9,[(127,-43),(143,53),(240,53),(264,-22),(237,-43)],3)
        for k in range(4):
            y = 143+22*k
            flank('ink',s,121,3,[(y,-27),(y+12,-27),(y+38,35),(y+26,35)])
            flank('glow',s,124,2,[(y+5,-19),(y+9,-19),(y+22,12),(y+18,12)],0)
        box('ink',x,178,66,55,135,9,3)
        for k in range(5):
            box('steel',x,130+k*24,72,49,12,8,2)
        # Painted sawtooth pattern over the armored split muzzle.
        box('ochre',x,620,0,108,160,119,14)
        flank('ink',s,109,4,[(545,24),(686,24),(690,-39),(566,-39)],2)
        for k in range(4):
            y = 555+k*32
            flank('bone',s,113,2,[(y,19),(y+28,19),(y+24,-16)],.6)
            box('rubber',x,y+14,60,58,15,9,2)
        box('bone',x,683,56,86,12,8)
        tube('copper',x,711,0,54,14,1,16,1)
    # Raised front bead visible through an open, two-post sight.
    box('ink',0,670,74,20,29,33,3)
    box('glow',0,654,86,9,4,6)
else:
    # Three lobes nest around the Sunmaul's central beam.
    heat_sink(0,-71)
    shell('armor',508,604,53,-123,-21,29,4)
    for x in (-42,42):
        tube('copper',x,609,-72,11,92,1,10,1)
    shell('steel',150,609,23,26,64,9)
    for s in (-1,1):
        x = s*74
        heat_sink(x,32)
        port(s*87,102,28,52)
        tube('armor',s*88,216,26,59,224,1,12,3)
        tube('ochre',s*88,140,26,61,25,1,12,2)
        tube('copper',s*88,318,26,60,24,1,12,2)
        flank('ochre',s,116,35,[(127,14),(160,70),(297,67),(338,11),(289,-34),(169,-34)],4)
        flank('armor',s,151,3,[(143,17),(170,58),(290,55),(313,21),(278,-19),(176,-19)])
        for k in range(5):
            y=174+k*23
            flank('glow',s,154,2,[(y,-6),(y+8,-6),(y+29,43),(y+21,43)],.6)
            box('bone',s*89,y+6,84,53,13,14,2)
        tube('steel',s*59,414,62,14,331,1,12,1)
        tube('glow',s*99,423,67,8,222,1,12)
        for k in range(4):
            tube('ochre',x,528+36*k,32,59,19,1,12,2)
            tube('bone',x,540+36*k,32,55,8,1,12,1)
        box('armor',s*129,581,31,20,150,37,4)
        for y in (521,640):
            tube('edge',s*140,y,31,9,5,0,6)
        # Crown lugs rise outboard of the eye line.
        flank('bone',s,110,14,[(105,47),(125,107),(141,110),(202,59)],2)
        box('glow',s*117,127,104,16,8,6)
    port(0,112,-65,38)

joint = 'Pump'
# Travel clearance ends at y=256 mm for Hatchjaw, 273 mm for Sunmaul.
mid = 425 if sun else 430
base = -111 if sun else -94
shell('rubber',mid-78,mid+85,72,base-42,base+38,21,4)
for k in range(6):
    y = mid-66+k*26
    shell('ochre' if sun else 'steel',y-7,y+7,79,base-47,base+40,22)
for s in (-1,1):
    box('ink',s*79,mid,base,8,154,34,3)
    for k in range(3):
        box('glow',s*84,mid-39+k*39,base,2,27,6)

joint = 'Magazine'
shell('armor' if sun else 'steel',142,249,62,-219,-68,16,4)
shell('ink',138,252,67,-224,-201,10,3)
shell('ochre',139,251,65,-205,-191,6)
for s in (-1,1):
    box('rubber',s*62,196,-155,9,59,80,2)
    for k in range(4):
        box('glow',s*67,196,-181+17*k,3,40,7,1)
    box('ink',s*26,141,-157,15,7,66,2)

joint = 'Slide'
shell('ochre',-22,118,61,-43,57,16,4)
shell('ink',-32,6,55,-39,47,13,2)
shell('steel',-34,-29,49,-33,38,8,1)
shell('ink',-36,-33,42,-26,30,7,1)
box('armor',0,48,54,75,119,15,3)
for s in (-1,1):
    for z in (-19,24):
        tube('edge',s*47,-36,z,5,4,1,8)
        tube('ink',s*47,-39,z,2.8,2,1,6)
    box('rubber',s*59,29,0,14,87,38,4)
    for i in range(3):
        box('steel',s*66,7+i*20,0,6,11,32,2)
    if sun:
        tube('ochre',s*40,42,69,18,52,1,8,2)
        tube('ink',s*40,13,69,16,9,1,8)
        tube('glow',s*40,7,69,9,5,1,8)
        box('glow',s*14,30,63,6,55,3)
    else:
        box('ochre',s*42,32,70,30,70,48,5)
        box('ink',s*42,-5,72,26,8,38,3)
        box('glow',s*38,-10,86,12,4,6)
        box('bone',s*42,29,94,16,38,3)

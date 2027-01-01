"""Survival plasma sabre and shared field knife. Fist-centred, millimetres."""
sabre = asset=='sabre'
color('plasma','ad49ff' if sabre else '1ccce2')
color('hot','f4ddff' if sabre else 'bcfeff')
color('glass','422078' if sabre else '154457')
for m,e in [('hot',2.3),('plasma',1.45),('glass',.42)]:
    paint[m].node_tree.nodes['Principled BSDF'].inputs['Emission Strength'].default_value=e

def layer(name,mat,depth,outline,b=1):
    prism(name,mat,1,-depth,depth,outline,b)
tube('ink',0,0,-7,24,190,2,12,2)
for j in range(8):
    tube('rubber',0,0,-81+j*20,26,16,2,12,1)
for z,r,h,m in [(-103,31,18,'steel'),(-92,29,5,'plasma'),(70,28,8,'copper'),(78,30,6,'ink')]:
    tube(m,0,0,z,r,h,2,12,1)
if sabre:
    # Offset swept point with a narrow open return channel.
    layer('Field','glass',7,[(-49,141),(9,141),(8,595),(21,764),(77,950),(-39,757),(-53,621)])
    layer('Outer arc','plasma',8,[(-54,135),(-29,135),(-33,611),(-20,748),(77,950),(-44,752),(-57,625)])
    layer('White filament','hot',9,[(-55,135),(-47,135),(-48,620),(-36,752),(77,950),(-45,752),(-58,621)])
    layer('Capillary','plasma',10,[(-18,254),(-10,274),(-15,600),(-4,711),(-22,614)])
    layer('Return','plasma',8,[(20,130),(42,130),(37,655),(77,950),(18,707)])
    layer('Inner arc','hot',9,[(22,140),(28,140),(24,678),(46,822),(18,707)])
    layer('Spine','ink',15,[(-29,111),(36,109),(32,256),(8,360),(-24,289)],3)
    layer('Spine cap','steel',17,[(-19,124),(28,124),(23,249),(7,330),(-16,279)])
    for i in range(6):
        box('plasma',4,0,167+17*i,24,37,6,1).rotation_euler.y=.39
else:
    layer('Tanto','edge',6,[(-35,96),(26,96),(23,250),(-26,338),(-40,224)])
    layer('Grind','steel',8,[(-24,92),(21,92),(18,250),(-23,319),(-28,212)])
    layer('Power slot','ink',9,[(-14,109),(9,109),(8,213),(-13,267)])
    layer('Inlay','plasma',10,[(-10,116),(-2,116),(-2,210),(-11,250)])
    layer('Cutting edge','plasma',7,[(-41,104),(-32,104),(-35,218),(-26,338),(-45,220)])
    layer('Hot edge','hot',8,[(-44,104),(-41,104),(-42,218),(-26,338),(-46,220)])
    for i in range(5):
        box('ink',19,0,132+15*i,14,18,6,.6).rotation_euler.y=.43
w=96 if sabre else 65
shell('ink',-28,28,w,73,108,10,3)
shell('copper',-23,23,w-6,102,117,6,2)
for s in [-1,1]:
    x=s*(w-24)
    z=151 if sabre else 109
    for m,d,h,y in [('steel',32,125,0),('ink',23,108,27),('plasma',7,78,32)]:
        box(m,x,0,z,d,2*y+6 if y else 50,h if sabre else h*.5,2).rotation_euler.y=s*.24
    for j in range(3):
        tube('edge',x,0,z-18+j*15,3,59,1,8,0)
for m,r,d in [('steel',34,61),('ink',29,68),('copper',23,73),('plasma',18,76),('glass',13,80),('hot',7,83)]:
    tube(m,0,0,101,r,d,1,16,1)

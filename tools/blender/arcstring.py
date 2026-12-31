"""Arcstring. Run with forge.py. Two emerald strands leave a clear sight line."""
color('ceramic','d7e4da')
color('anodized','176859')
color('carbon','172832')
color('filament','d2fff0')
paint['filament'].node_tree.nodes['Principled BSDF'].inputs['Emission Strength'].default_value=2.5

def cable(name,m,a,b,r):
    # Both ends sit in the same joint. All geometry shares the origin.
    a,b = Vector(a),Vector(b)
    direction = (b-a).normalized()
    v = direction.cross(Vector((1,0,0))).normalized()*r
    u = direction.cross(v)
    verts = [p+v*cos(i*pi/4)+u*sin(i*pi/4) for p in [a,b] for i in range(8)]
    faces = [list(range(8)),list(range(8,16))]
    faces += [(i,(i+1)%8,(i+1)%8+8,i+8) for i in range(8)]
    part(name,m,verts,faces)

# Battery handpiece on the draw hand and a deeply ribbed forward grip.
joint='Frame'
for y in (0,400):
    prism('Handle','rubber',0,-30,30,[(y-43,-183),(y-23,-34),(y+42,-34),(y+14,-183)],6)
    for i in range(5):
        box('ink',0,y+1-4*i,-64-23*i,64,67,8,2)
    box('steel',0,y-11,-184,73,74,26,5)
    box('glow',0,y-11,-182,74,75,5)
    shell('ink',y-42,y+55,39,-59,-24,10,3)
    for s in [-1,1]:
        tube('copper',s*40,y,-42,10,5,0,8,1)
        tube('ink',s*43,y,-42,5,3,0,6)

# Support the draw handpiece below the bolt. Keep the string path open.
for s in (-1,1):
    flank('carbon',s,27,12,[(31,-29),(73,-52),(295,-52),(382,-18),
        (382,-45),(302,-77),(68,-77),(28,-56)],3)
    flank('anodized',s,39,4,[(39,-40),(79,-57),(295,-57),(363,-33),
        (363,-45),(298,-72),(71,-72),(39,-54)],1)
    flank('glow',s,43,2,[(91,-62),(266,-62),(285,-66),(85,-66)],0.4)
    for y in (80,294):
        tube('copper',s*44,y,-63,8,4,0,8,1)
        tube('ink',s*47,y,-63,4,3,0,6)
    box('anodized',s*23,3,-18,11,33,35,3)
    box('glow',s*23,-14,-16,5,3,19,1)

# Front riser with an arrow shelf and open optical aperture at 104 mm.
for s in [-1,1]:
    prism('Riser','anodized',1,368,441,[(s*x,z) for x,z in
        [(21,-54),(65,-31),(77,51),(74,131),(38,195),(16,171),(51,118),(47,36),(21,-17)]],5)
    prism('Cheek','ceramic',1,359,371,[(s*x,z) for x,z in
        [(34,-35),(59,-23),(70,47),(48,29)]],3)
    box('glow',s*56,354,3,6,6,34,1)
    box('ink',s*45,397,-14,26,91,31,5)
    tube('edge',s*45,350,-14,9,6,1,8,1)
    tube('ink',s*45,346,-14,5,4,1,6)
    box('copper',s*52,399,99,25,36,19,3)
    for z in (79,101,123):
        box('glow',s*63,365,z,8,10,10,2)
for y,r,width,m in [(398,44,11,'ink'),(381,43,7,'steel'),(370,42,4,'glow')]:
    for i in range(12):
        a,b = i*pi/6,(i+1)*pi/6
        prism('Lens bezel',m,1,y,y+width*1.6,[(rad*cos(t),104+rad*sin(t))
            for rad,t in [(r,a),(r,b),(r-width,b),(r-width,a)]],0.35)
for s in (-1,1):
    box('glow',s*33,389,104,11,5,3,0.5)

# Opposed recurved carbon springs. Exposed conductors run through the gaps.
for sign in (-1,1):
    def profile(coords):
        return [(y,sign*z) for y,z in coords]
    shell('ink',340,467,53,sign*184-32,sign*184+32,12,5)
    for s in (-1,1):
        flank('steel',s,8,36,profile([(350,182),(437,184),(426,261),(380,370),
            (251,482),(202,509),(220,463),(343,339),(371,259)]),4)
        flank('carbon',s,10,37,profile([(342,224),(363,237),(349,316),(218,447),
            (216,423),(324,308)]),3)
        flank('glow',s,20,15,profile([(352,239),(363,247),(352,323),(227,450),
            (233,430),(341,316)]),2)
        flank('anodized',s,42,9,profile([(366,194),(422,200),(411,260),(373,355),
            (249,471),(275,426),(356,338),(383,254)]),2)
        flank('ceramic',s,50,8,profile([(379,206),(423,197),(412,251),(378,334),
            (364,322),(393,246)]),2)
        flank('glow',s,51,4,profile([(365,338),(373,345),(259,456),(278,423)]),1)
        for y,z in [(400,228),(381,296),(340,348)]:
            tube('ink',s*55,y,sign*z,8,8,0,10,1)
            tube('edge',s*60,y,sign*z,4,3,0,6)
        # Concentric idler cams and eccentric copper contacts.
        for x,r,depth,m in [(33,52,25,'ink'), (46,49,8,'ceramic'), (52,41,8,'anodized'),
                             (57,34,5,'glow'), (61,29,7,'carbon'),(66,15,7,'copper'),(72,9,6,'glow')]:
            tube(m,s*x,210,sign*500,r,depth,0,20,1)
        for i in range(6):
            tube('steel',s*65,210+22*cos(i*pi/3),sign*500+22*sin(i*pi/3),4,5,0,6)
        # Narrow back-facing illuminated strips read even when aiming.
        cable('Filament','glow',(s*24,331,sign*198),(s*24,314,sign*305),4)
        cable('Filament','glow',(s*24,314,sign*305),(s*24,207,sign*420),4)
    tube('steel',0,210,sign*500,17,68,0,14,2)
    tube('glow',0,210,sign*500,21,18,0,14,1)
    box('anodized',0,340,sign*185,96,36,54,6)
    for x in (-27,0,27):
        box('glow',x,321,sign*185,13,4,27,1)
    joint='Slide'
    for s in [-1,1]:
        cable('Ion tendon','glow',(s*6,0,0),(s*23,27,sign*65),1.6)
        cable('Sight split','glow',(s*23,27,sign*65),(s*19,210,sign*500),1.6)
    joint='Frame'

# Plasma bolt and broadhead move together on the Magazine joint.
joint='Magazine'
tube('glow',0,279,0,8,558,1,12)
tube('filament',0,279,0,5,560,1,12)
for y,r,d,m in [(6,18,21,'ink'),(12,19,5,'glow'),(29,14,22,'edge'),
                (56,13,31,'anodized'),(81,14,10,'glow'),(524,15,30,'ink'),(548,17,9,'copper')]:
    tube(m,0,y,0,r,d,1,12,1)
tube('glow',0,-6,0,12,5,1,12)
tube('filament',0,-10,0,6,5,1,12)
for side in (-1,1):
    prism('Fletching','glow',2,-2,2,[(side*x,y) for x,y in [(5,39),(41,16),(37,52),(5,112)]])
    prism('Broadhead','glow',2,-4,4,[(side*x,y) for x,y in [(0,620),(48,525),(15,551),(0,542)]])
    prism('Broadhead core','filament',2,-5,5,[(side*x,y) for x,y in [(0,619),(23,554),(0,560)]])

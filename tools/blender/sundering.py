"""Sundering, the final arena blade. Coordinates in mm around the fist socket."""
color('porcelain','d8d6ce')
color('amethyst','563185')
color('enamel','302449')
color('edge_light','faeaff')
paint['edge_light'].node_tree.nodes['Principled BSDF'].inputs['Emission Strength'].default_value=2.0
joint='Frame'

def blade(name,material,depth,profile,bevel=1):
    prism(name,material,1,-depth,depth,profile,bevel)

# Insulated grip, segmented copper pommel and vented power collar.
tube('ink',0,0,-10,28,260,2,12,3)
for i in range(9):
    tube('rubber',0,0,-99+i*21,31,16,2,12,2)
for z,r,h,m in [(-136,37,24,'steel'),(-148,28,10,'copper'),(-157,21,9,'glow'),
                (-119,35,7,'glow'),(-110,34,9,'copper'),(77,34,11,'steel'),
                (87,38,10,'copper'),(101,45,21,'ink'),(111,47,6,'glow')]:
    tube(m,0,0,z,r,h,2,12,1)

# A split plasma edge with a hollow channel and a hot, swept tip.
blade('Back edge','amethyst',7,[(-48,166),(41,160),(41,676),(62,950),
      (-21,810),(-43,711)])
blade('Main plasma ribbon','glow',9,[(-48,166),(-30,166),(-29,674),(-15,751),
      (62,950),(-30,803),(-50,705)])
blade('Hot edge','edge_light',10,[(-50,174),(-42,174),(-42,704),(-24,799),
      (62,950),(-35,808),(-55,711)])
blade('Field gap','enamel',10,[(-23,192),(25,172),(26,657),(47,885),
      (-10,747),(-22,667)])
blade('Filament','glow',11,[(-10,270),(2,301),(2,671),(35,836),
      (-10,704)])
blade('Secondary plasma ribbon','glow',12,[(15,196),(41,151),(41,676),(62,950),
      (24,759),(15,661)])
blade('Rear filament','edge_light',13,[(31,210),(35,184),(38,683),(56,910),
      (30,694)])

# Black and ivory field guides enclose the base. Three broken stripes on the spine.
blade('Ricasso','ink',15,[(-36,117),(41,114),(42,386),(25,432),
      (4,322),(-23,279)])
blade('Armor','steel',16,[(5,149),(33,178),(32,375),(24,405),(14,313)])
blade('Flute','enamel',17,[(13,205),(25,193),(25,356),(20,332)])
for i in range(3):
    z=231+20*i
    blade('Charge marker','glow',17,[(-17,z),(3,z+9),(3,z+18),(-17,z+9)])
for i in range(3):
    z=457+i*21
    blade('Arc marker','edge_light',13,[(18,z),(38,z+11),(38,z+16),(18,z+5)])

# Asymmetric crossguard with open gaps between the energy rails and blade.
blade('Crossguard','ink',31,[(-114,172),(-88,101),(-38,83),(49,87),
      (107,135),(74,159),(35,141),(-32,146),(-82,158)],4)
for s in (-1,1):
    def face(name,m,t,profile,b=1):
        blade(name,m,t,[(s*x,z) for x,z in profile],b)
    top=249 if s<0 else 217
    face('Emitter vane','steel',24,[(33,116),(94,117),(120,top),
         (76,top-46),(57,161),(38,155)],3)
    face('Enamel plate','porcelain',26,[(59,151),(99,154),(117,top-7),
         (81,top-46)],2)
    face('Coil','amethyst',28,[(76,157),(95,159),(110,top-21),
         (90,top-44)])
    face('Edge trace','glow',29,[(82,163),(91,164),(106,top-27),
         (94,top-44)])
    face('Contact','copper',33,[(27,110),(68,105),(85,115),(48,128)])
    face('Field rail','glow',13,[(55,132),(62,140),(55,193),(48,216),(49,151)])
    for y in (-33,33):
        tube('ink',s*72,y,134,12,8,1,8,1)
        tube('edge',s*72,y*1.13,134,6,4,1,6)

# Layered circular emitter on both faces. Small clock marks alternate with rivets.
for s in (-1,1):
    for y,r,d,m in [(30,53,19,'ink'),(40,46,8,'porcelain'),(46,40,6,'copper'),
                    (50,34,6,'enamel'),(54,29,5,'glow'),(57,23,5,'amethyst'),
                    (61,16,6,'ink'),(64,11,6,'edge_light')]:
        tube(m,0,s*y,135,r,d,1,16,1)
    for i in range(8):
        a = i*pi/4
        tube('ink',40*cos(a),s*49,135+40*sin(a),3.6,4,1,8)
        tube('glow' if i%2==0 else 'steel',40*cos(a),s*52,135+40*sin(a),2.1,3,1,8)

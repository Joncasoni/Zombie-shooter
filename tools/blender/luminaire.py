"""Relay Nine twin diffuser. +Z is the suspension side, -Z lights the deck."""
joint = 'Frame'
warm = tuple((v/255)**2.2 for v in (255,238,200)) + (1,)
paint['glow'].diffuse_color = warm
lamp_bs = paint['glow'].node_tree.nodes['Principled BSDF']
for socket in ('Base Color','Emission Color'):
    lamp_bs.inputs[socket].default_value = warm

# Recessed pan with a beveled ballast cover and two continuous diffuser tubes.
shell('ink',-213,213,1285,-18,86,34,7)
shell('steel',-164,164,1155,66,143,32,6)
box('edge',0,0,-17,2264,366,14,2)
for s in (-1,1):
    tube('glow',0,s*85,-34,56,2256,0,12)
    box('steel',0,s*204,-45,2290,42,83,7)
    box('edge',0,s*209,-89,2290,25,13,2)
    box('ink',0,s*221,31,2020,22,49,2)
    for i in range(7):
        box('steel',(i-3)*48,s*235,31,23,10,40,0)
    for end in (-1,1):
        box('amber',end*779,s*234,31,297,9,15,0)

# Cage ribs wrap the sides of both tubes with clearance underneath.
for x in (-780,-267,267,780):
    prism('Bridge','ink',0,x-13,x+13,
          [(-233,15),(-233,-73),(-190,-116),(190,-116),(233,-73),(233,15),
           (215,15),(215,-64),(181,-99),(-181,-99),(-215,-64),(-215,15)],2)
box('ink',0,0,-62,2290,35,96,4)

# End shoes, hazard bands, underside fasteners and adjustable suspension rods.
shoe = [(-248,-59),(-199,-108),(199,-108),(248,-59),
        (248,59),(190,117),(-190,117),(-248,59)]
band = [(-259,-63),(-207,-117),(207,-117),(259,-63),
        (259,63),(194,128),(-194,128),(-259,63)]
for s in (-1,1):
    flank('steel',s,1118,182,shoe,8)
    flank('amber',s,1140,59,band,5)
    for y in (-124,124):
        tube('ink',s*1246,y,-108,30,12,2,8)
        tube('edge',s*1246,y,-114,17,9,2,6)
    x=s*943
    box('ink',x,0,149,176,248,44,6)
    tube('amber',x,0,193,57,62,2,12)
    tube('steel',x,0,316,28,218,2,12)
    tube('ink',x,0,411,53,56,2,12)
    box('steel',x,0,435,213,182,30,4)

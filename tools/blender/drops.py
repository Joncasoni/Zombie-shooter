"""Isolate a collection in Blender to edit one reward at the common spin origin."""
color('lamp','fff4e4')
color('ceramic','d9e3df')
# Frame: stacked reactor with two protective hoops and a luminous core.
for x in [-112,0,112]:
    h = 398 if x==0 else 306
    tube('ink',x,0,0,58,h,2,12,4)
    tube('glow',x,0,0,62,h-97,2,12,2)
    for side in [-1,1]:
        z = side*h/2
        tube('edge',x,0,z,48,19,2,12,3)
        tube('steel',x,0,z-side*31,69,43,2,12,4)
        tube('glow',x,0,z-side*24,71,8,2,12)
        for y in [-1,1]:
            box('ink',x,62*y,side*89,22,13,92,3)
            box('lamp',x,68*y,side*92,7,6,47)
for side in [-1,1]:
    box('steel',0,0,side*54,384,151,34,7)
    box('ink',0,0,side*52,399,155,19,4)
    for y in [-1,1]:
        box('glow',0,80*y,side*52,305,7,8)
# Slide: forked plasma edge around a dark ceramic spine.
joint='Slide'
tube('rubber',0,0,-244,28,198,2,12,3)
for z in range(-327,-168,24):
    tube('steel',0,0,z,31,9,2,12,2)
tube('glow',0,0,-345,33,14,2,12,2)
tube('edge',0,0,-360,30,16,2,8,3)
shell('steel',-33,33,65,-180,-70,24,5)
shell('ink',-38,38,50,-162,-47,17,4)
for s in [-1,1]:
    prism('Quillon','edge',1,-22,22,[(s*x,z) for x,z in [(25,-145),(129,-107),(150,-49),(67,-80),(21,-63)]],4)
    prism('Edge','glow',1,-14,14,[(s*x,z) for x,z in [(12,-77),(60,-40),(57,204),(0,409),(12,181)]],3)
    prism('Spine','steel',1,-18,18,[(0,-96),(s*17,-77),(0,227)],1)
    tube('glow',0,s*39,-109,33,9,1,10,1)
    tube('lamp',0,s*45,-109,16,6,1,10)
    box('lamp',s*31,0,51,6,33,218)
# Magazine: clamped ammunition chest with visible cartridge crowns.
joint='Magazine'
shell('ink',-148,148,263,-146,110,39,6)
shell('steel',-151,151,249,-123,98,22,6)
for i in range(-2,3):
    x = i*79
    tube('copper',x,0,140,34,105,2,12,3)
    tube('glow',x,0,169,36,18,2,12,1)
    tube('edge',x,0,196,26,18,2,12,2)
for s in [-1,1]:
    box('amber',s*220,0,0,62,334,274,12)
    box('ink',s*220,0,0,33,340,284,6)
    box('glow',s*220,0,0,14,344,283,3)
    box('ink',0,s*154,-11,342,13,170,6)
    for z in [-102,80]:
        box('glow',0,s*160,z,357,10,14,2)
    for x in [-66,0,66]:
        prism('Cartridge','glow',1,s*160,s*166,[(x+a,z) for a,z in [(-21,-51),(21,-51),(21,19),(0,52),(-21,19)]],2)
        box('lamp',x,s*163,-68,41,9,11)
    for y in [-86,0,86]:
        box('glow',s*264,y,-15,6,42,94)
# Pump: segmented floor projection with cardinal pointers.
joint='Pump'
for i in range(12):
    a = i*pi/6
    def xy(r,offset):
        return (r*cos(a+offset),r*sin(a+offset))
    arc = [xy(r,j*.047) for r,d in [(334,1),(315,-1)] for j in range(-5*d,6*d,d)]
    prism('Arc','glow',2,0,5,arc,0)
    if i%3==0:
        prism('Locator','glow',2,0,5,[xy(297,-.10),xy(252,0),xy(297,.10)],0)

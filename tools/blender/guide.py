"""Armored approach lamp and a separate shaft card, in the shared millimeter kit."""
color('enamel','364859')
# A wall-mounted split housing, back plate at y=0, lenses facing -Y.
shell('ink',-74,0,159,-512,512,75,12)
shell('steel',-104,-63,147,-469,469,56,10)
shell('rubber',-112,-103,121,-422,422,42,3)
for s in [-1,1]:
    box('enamel',s*109,-123,0,38,66,674,7)
    box('edge',s*116,-160,0,8,10,518,2)
    tube('steel',s*74,-127,s*385,21,32,1,6)
    for d in [-1,1]:
        box('amber',s*127,-106,d*228,41,101,28,4)
# Bezel, louvers, twin vertical light pipes, side windows.
shell('glow',-151,-121,76,-323,323,19,4)
box('ink',0,-166,0,14,38,676,3)
for z in [-324,-165,0,165,324]:
    box('steel',0,-158,z,193,41,19,3)
for s in [-1,1]:
    box('glow',s*139,-73,0,12,46,153,3)
    box('ink',s*139,-75,0,19,54,13,2)
# The second joint is a normalized profile used for camera-facing light scatter.
joint='Slide'
part('Light profile','glow',[(-1000,0,0),(1000,0,0),(1000,0,-1000),(-1000,0,-1000)],[(0,1,2,3)])

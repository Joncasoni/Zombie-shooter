"""Recessed heat exchanger over the Watch Floor's cross-axis exits."""
color('glow','8adaff')
color('navy','203344')
shell('ink',-128,0,5500,-1190,1190,450,34)
shell('steel',-170,-130,5250,-1040,1040,340,13)
shell('rubber',-205,-176,5140,-930,930,260,12)
for s in [-1,1]:
    x=s*3120
    # A line of inclined fins under a protective steel rail.
    box('ink',x,-255,0,3200,125,1320,39)
    for i in range(16):
        xx=x-1425+i*190
        prism('Fin','steel',1,-422,-320,[(xx-165,-537),(xx-80,-537),(xx+165,537),(xx+80,537)],10)
    for t in [-1,1]:
        tube('steel',x,-369,t*740,66,3200,0,12)
        tube('copper',x,-380,t*916,49,2850,0,10)
        box('ink',x,-449,t*530,3240,115,140,15)
        box('glow',x,-512,t*530,2480,12,24,3)
    for k in [-1,0,1]:
        box('navy',x+k*1440,-502,0,201,207,1820,17)
        box('amber',x+k*1440,-619,0,95,45,813,7)
        for y in [-720,720]:
            tube('edge',x+k*1440,-611,y,57,35,1,8)
    # Tapered returns, with the number illuminated in the center.
    prism('Shoulder','edge',1,-273,-216,[(s*x,z) for x,z in [(4450,955),(5290,955),(5620,584),(5620,-584),(5290,-955),(4450,-955),(4800,-578),(4800,578)]],17)
    for i in range(4):
        box('rubber',5300*s,-287,(i-1.5)*175,412,45,63,7)
    for k in range(3):
        box('glow',s*914,-421,(k-1)*178,158,17,51,6)
shell('navy',-324,-200,1307,-1067,1067,252,21)
shell('steel',-363,-325,1176,-982,982,248,12)
shell('ink',-396,-366,1093,-893,893,258,8)

"""Watch Floor orbital tracker with a suspended blue lens and segmented bearing."""
color('glow','51c8ff')
color('blue','214157')
color('lamp','ffc477')
def sector(m,a,span,r1,r2,z,h,n=10):
    arc=[a+span*(i/n-.5) for i in range(n+1)]
    profile=[(r2*cos(v),r2*sin(v)) for v in arc]+[(r1*cos(v),r1*sin(v)) for v in reversed(arc)]
    prism('Annulus',m,2,z-h/2,z+h/2,profile,0)
def radial(m,a,r,w,d,z,h,b=0):
    pts=[((r+x)*cos(a)-y*sin(a),(r+x)*sin(a)+y*cos(a)) for x,y in [(-d/2,-w/2),(d/2,-w/2),(d/2,w/2),(-d/2,w/2)]]
    prism('Radial',m,2,z-h/2,z+h/2,pts,b)
tube('ink',0,0,85,1100,170,2,64,8)
for i in range(12):
    a=pi*i/6
    sector('rubber',a,.526,1440,2190,85,338)
    sector('steel',a,.49,1780,2160,-127,110)
    sector('blue',a,.46,1830,2100,-197,33)
    sector('glow',a,.484,1630,1690,-98,41)
    sector('edge',a,.50,1480,1540,-105,58)
    sector('ink',a,.51,2010,2250,337,224)
    radial('steel',a,1260,216,725,77,225,14)
    radial('amber',a,1290,94,366,-42,30)
    radial('edge',a,2190,121,156,-18,355,7)
    for k in range(-3,4):
        radial('lamp' if k==0 else 'steel',a+k*.049,1960,34,212 if not k else 110,-220,24)
    if i%3==0:
        radial('ink',a,2211,511,345,712,1080,32)
        radial('amber',a,2220,535,360,419,214,11)
        radial('steel',a,2610,310,1153,885,276,28)
for z,r,h,m in [(-68,985,147,'steel'),(-148,899,52,'blue'),(-198,770,81,'glow'),(-254,748,66,'rubber'),(-303,651,77,'edge'),(-359,547,59,'ink'),(-412,422,115,'blue'),(-478,361,29,'glow'),(-521,275,76,'ink'),(-566,157,35,'glow')]:
    tube(m,0,0,z,r,h,2,48,5)
for i in range(24):
    radial('amber' if i%3==0 else 'steel',i*pi/12,711,56,198,-266,58,4)

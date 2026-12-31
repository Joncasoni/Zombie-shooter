"""Relay Nine pressure lock. Outer hinge at X=0, inner seam at X=2000.
Rotate the second leaf 180 degrees around the vertical axis to meet the first.
"""
joint='Frame'
color('porcelain','bcc2bb')
color('glow','ff922d')
# Full-height backing and edge compression seals.
box('ink',1000,0,1830,2000,197,3660,12)
box('steel',145,0,1830,219,266,3624,24)
box('rubber',1937,0,1830,119,289,3648,10)
box('steel',1032,0,1830,1664,244,3600,38)

for s in (-1,1):
    def face(name,mat,back,front,profile,bev=0):
        prism(name,mat,1,min(s*back,s*front),max(s*back,s*front),profile,bev)
    # Upper/lower panels fall away from the illuminated price strip.
    for v in (-1,1):
        def plate(name,mat,back,front,profile,bev=0):
            face(name,mat,back,front,[(x,1750+v*z) for x,z in profile],bev)
        plate('Floating shield','ink',120,145,[(236,305),(1304,305),(1550,540),(1865,540),(1865,1630),(241,1630)],12)
        plate('Outboard armor','porcelain',143,175,[(277,340),(577,340),(717,480),(717,1322),(504,1574),(277,1574)],15)
        plate('Strake','amber',175,180,[(281,340),(358,340),(358,1574),(281,1574)])
        plate('Center armor','porcelain',143,171,[(613,340),(1283,340),(1550,602),(1550,1334),(1230,1334),(1021,1574),(558,1574),(747,1344),(747,474)],12)
        plate('Spine','ink',170,178,[(809,618),(876,551),(876,1199),(809,1265)],4)
        plate('Inset','steel',178,181,[(818,633),(838,613),(838,1214),(818,1234)])
        plate('Inboard armor','rubber',144,171,[(1600,607),(1825,607),(1825,1574),(1098,1574),(1264,1380),(1600,1380)],14)
        plate('Tapered strike','amber',171,179,[(1601,608),(1820,608),(1820,1574),(1597,1574),(1597,1464),(1745,1320),(1745,749)],3)
        for k in range(5):
            d=777+100*k
            plate('Exhaust','steel',171,180,[(1589,d),(1717,d-51),(1717,d-8),(1589,d+43)],2)
        for k in range(5):
            x=964+k*103
            plate('Warning slash','ink',171,177,[(x,1254),(x+53,1254),(x+120,1100),(x+67,1100)])
        for x,h in [(437,459),(438,1457),(1176,494),(1458,1273)]:
            tube('ink',x,s*177,1750+v*h,26,15,1,8)
            tube('steel',x,s*186,1750+v*h,15,5,1,6)
        # Illuminated lock polarity and a sliding latch housing.
        plate('Jaw','steel',122,187,[(1268,261),(1553,261),(1708,411),(1966,411),(1966,547),(1558,547)],11)
        plate('Latch','copper',187,195,[(1440,330),(1564,330),(1718,486),(1604,486)],2)
        plate('Light pipe','glow',187,191,[(1726,465),(1926,465),(1926,494),(1726,494)])
        box('ink',151,s*137,1750+v*884,124,15,1090,0)
        box('edge',152,s*147,1750+v*884,26,11,1028,0)
        for d in (432,918,1345):
            box('rubber',152,s*161,1750+v*d,174,48,82,2)
            box('amber',151,s*186,1750+v*d,95,5,37,0)

    # Price and action text are live Label3Ds in station.gd.
    box('steel',976,s*151,1750,1550,56,541,30)
    box('ink',976,s*178,1750,1516,54,488,23)
    for v in (-1,1):
        box('amber',973,s*204,1750+227*v,1345,6,10,0)
    for k in range(3):
        box('glow',271,s*207,1670+80*k,24,7,48,0)
    # Machined half-dial. No piece crosses the separation plane.
    def arc(name,mat,inner,outer,back,front,angle=0,span=1.52,steps=16):
        a=[angle+span*(k*2/steps-1) for k in range(steps+1)]
        profile=[(2000-r*cos(t),1750+r*sin(t)) for r,sweep in [(outer,a),(inner,reversed(a))] for t in sweep]
        face(name,mat,back,front,profile)
    arc('Recess','ink',9,268,143,207)
    arc('Bezel','edge',220,265,207,212)
    arc('Rotary bolt','copper',70,165,207,215)
    arc('Status','glow',174,196,207,215)
    for k in range(-4,5):
        arc('Detent','ink',224,248,212,216,k*.314,.046,2)
    for k in range(6):
        box('steel',988,s*123,3370+k*38,1517,25,19,0)
    box('ink',998,s*119,79,1680,36,115,8)
    for k in range(9):
        x=245+177*k
        face('Sill stripe','amber',137,142,[(x,39),(x+89,39),(x+155,118),(x+66,118)])

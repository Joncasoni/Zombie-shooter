"""Relay Nine rescue armor. Origin at belt line for chest and pack, eye line for helmet."""
color('ivory','b9c3c0')
color('slate','344655')
color('navy','102135')
color('lens','09526a')
color('rim','288398')
color('lamp','ff8d33')
color('orange','fb672b')

def loft(tag,m,rows,n=16,b=2):
    vs=[(x*sin(i*2*pi/n),off+y*cos(i*2*pi/n),z) for z,x,y,off in rows for i in range(n)]
    fs=[list(range(n)),list(range(len(vs)-n,len(vs)))]
    for k in range(len(rows)-1):
        for i in range(n):
            a=k*n+i
            c=k*n+(i+1)%n
            fs.append((a,c,c+n,a+n))
    return part(tag,m,vs,fs,b)

# Split breastplate over flexible sealed ribs.
loft('Seal','slate',[(115,173,154,0),(243,235,195,0),(340,236,162,0),(418,144,130,0)])
for s in [-1,1]:
    def panel(m,start,end,poly,b=2):
        prism('Breastplate',m,1,start,end,[(x*s,z) for x,z in poly],b)
    panel('ivory',102,188,[(9,240),(82,194),(191,223),(218,317),(151,382),(98,326),(9,317)],6)
    panel('slate',182,198,[(18,254),(91,211),(176,237),(194,304),(45,298)],4)
    panel('glow',197,200,[(58,277),(161,282),(159,293),(58,288)],1)
    panel('orange',189,195,[(137,362),(152,375),(215,316),(207,286)],2)
    for i in range(3):
        box('steel',s*(84+i*25),199,253,15,6,6)
    for x,z in [(185,314),(43,305)]:
        tube('ink',s*x,190,z,7,8,1,6)
    box('slate',s*155,118,88,92,101,142,8)
    box('steel',s*155,174,111,94,22,62,4)
    box('ink',s*155,188,90,30,10,44,2)
    box('amber',s*155,194,91,22,5,16)
shell('ink',176,213,44,209,316,18,4)
tube('steel',0,213,265,32,18,1,8,2)
tube('glow',0,224,265,21,5,1,8)
tube('ink',0,227,265,12,5,1,8)
for z,r,m,h in [(399,174,'ink',31),(416,176,'edge',14),(428,166,'rubber',14)]:
    tube(m,0,0,z,r,h,2,16,2)
# Wraparound ceramic crown and curved visor with embedded optics.
joint='Slide'
loft('Shell','ink',[(-165,94,110,19),(-99,145,166,12),(51,160,179,0),(132,132,146,-7),(175,75,89,-11)])
loft('Crown','ivory',[(54,177,216,9),(101,168,183,-5),(161,118,132,-16),(187,72,86,-17)],16,4)
loft('Brow','slate',[(39,177,208,10),(59,180,219,10),(64,176,213,8)])
loft('Glass','navy',[(-76,123,160,27),(-30,166,201,13),(41,170,202,12)],24)
def band(m,limit,z0,z1,rx,ry,off=10):
    steps=16
    vs=[]
    for r,z in [(0,z0),(0,z1),(-5,z1),(-5,z0)]:
        for k in range(steps+1):
            a=limit*(k*2/steps-1)
            vs.append(((rx+r)*sin(a),(ry+r)*cos(a)+off,z+14*abs(sin(a))))
    fs=[]
    for j in range(4):
        a=j*(steps+1)
        c=((j+1)%4)*(steps+1)
        fs.extend((a+k,a+k+1,c+k+1,c+k) for k in range(steps))
    for k in [0,steps]:
        fs.append([k+j*(steps+1) for j in range(4)])
    part('Visor',m,vs,fs)
band('lens',1.22,-34,27,170,210)
band('rim',1.19,7,23,172,212)
band('glow',1.09,-13,-1,173,215)
band('slate',1.28,-65,-45,165,199)
shell('slate',107,197,107,-143,-68,31,5)
shell('ink',191,221,69,-133,-58,20,3)
for z in [-117,-99,-81]:
    box('steel',0,221,z,94,8,6)
for s in [-1,1]:
    for r,x,w,m in [(81,148,42,'ink'),(72,171,21,'ivory'),(55,184,12,'slate'),(36,191,7,'orange'),(22,196,6,'ink')]:
        tube(m,s*x,-7,-16,r,w,0,12,2)
    box('glow',s*200,-7,-16,6,19,11)
    flank('ivory',s,106,35,[(-35,-67),(51,-13),(172,-78),(142,-124),(42,-145)],4)
    for i in range(3):
        box('ink',s*142,77+i*21,-94,5,10,26)
    box('orange',s*86,22,166,18,130,11,2)
    box('slate',s*60,-163,17,37,34,102,4)
    box('glow',s*60,-183,15,12,8,59)
# Common shoulder cup mounts at either shoulder pivot.
joint='Magazine'
loft('Shoulder','slate',[(-126,115,119,0),(-18,150,141,0),(54,128,121,0),(103,80,78,0)],12,4)
loft('Armor','ivory',[(-44,154,145,0),(19,151,145,0),(86,116,110,0),(113,75,66,0)],12,4)
loft('Stripe','orange',[(-69,147,142,0),(-45,155,146,0)],12)
for s in [-1,1]:
    box('ink',s*147,0,2,16,107,53,4)
    for i in [-1,0,1]:
        box('glow',s*156,i*25,2,6,12,23)
# Twin pressure tanks flank a central regulator. Only equipped outdoors-capable suits.
joint='Pump'
shell('ink',-270,-122,184,13,402,36,7)
shell('steel',-295,-255,95,31,373,27,6)
shell('slate',-313,-287,77,54,353,20,4)
tube('ink',0,-319,269,64,25,1,12,3)
tube('glow',0,-335,269,48,9,1,12,1)
tube('steel',0,-342,269,35,9,1,12,1)
for i in range(5):
    box('glow' if i<3 else 'steel',0,-316,90+21*i,83,11,10)
for s in [-1,1]:
    x=s*143
    tube('ivory',x,-244,206,62,291,2,12,6)
    for z in [74,340]:
        tube('ink',x,-244,z,66,54,2,12,3)
        tube('orange',x,-244,z,68,19,2,12,1)
    tube('steel',x,-244,382,38,40,2,10,2)
    box('slate',x,-306,206,40,12,170,3)
    box('glow',x,-314,206,13,5,137)
# Accordion gasket overlaps the rotating head at full extension.
joint='Frame'
tube('rubber',0,9,462,118,156,2,16,3)
for z in [441,461,481,501]:
    tube('slate',0,9,z,129,10,2,16,1)
joint='Slide'
# Crown rail wraps over the brow to terminate at the rear light array.
flank('slate',1,-34,68,[(-154,31),(-171,66),(-108,170),(-63,195),(83,194),(164,131),(235,70),(228,46),(168,50),(52,132),(-71,131)],3)
flank('orange',1,-12,24,[(45,190),(65,201),(176,133),(239,74),(234,60),(132,131)],1)
for s in [-1,1]:
    box('ink',s*86,145,111,37,55,27,4)
    box('glow',s*86,175,111,21,6,9,1)
    box('steel',s*40,-172,-49,58,32,50,4)
    for i in range(3):
        box('ink',s*40,-189,-64+14*i,41,6,7,1)
    tube('steel',s*79,181,-103,27,49,1,10,2)
    tube('ink',s*79,208,-103,19,9,1,10,1)
    tube('amber',s*79,214,-103,10,5,1,10,1)
joint='Magazine'
for s in [-1,1]:
    box('slate',0,139*s,4,99,17,48,6)
    box('orange',0,149*s,3,79,7,14,1)

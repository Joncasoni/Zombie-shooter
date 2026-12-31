"""Five optional anatomy studies for the brood rig. Concept indices start at zero."""
from math import sin, cos, pi

def runner(which):
    if which == 0:
        # Single fin with a trailing luminous ridge.
        tube('Skull','shell',[(0,.055,-.23),(0,.216,-.07),(0,.338,.22),(0,.402,.61),(0,.367,.94)],[.01,.083,.097,.065,.001],1.88,12)
        tube('Skull','glow',[(0,.077,-.235),(0,.277,-.153),(0,.499,.15),(0,.503,.53),(0,.379,.886)],[.002,.026,.02,.012,.001])
    elif which == 3:
        # Telson arches from pelvis to a point above the brow.
        arch=[(0,.93,.16),(0,1.02,.59),(0,1.36,.843),(0,1.79,.76),(0,2.041,.48),(0,2.106,.13),(0,2.087,-.19)]
        # Split at the overlapping armored joints for the playable variant.
        def segment(index):
            return ('Tail','Arch','Sting')[index] if articulated else 'Body'
        def local(index,p):
            base=arch[(0,2,6)[index]] if articulated else (0,0,0)
            return tuple(a-b for a,b in zip(p,base))
        radii=[.121,.11,.095,.086,.084,.076,.074]
        for index,part in enumerate([slice(0,3),slice(2,7)]):
            tube(segment(index),'skin',[local(index,p) for p in arch[part]],radii[part],1.,10)
        for i,p in enumerate(arch[1:]):
            index=0 if i<1 else (1 if i<5 else 2)
            oval(segment(index),'shell',local(index,p),(.145-i*.007,.134,.145))
            oval(segment(index),'vein',local(index,(0,p[1]+.029,p[2])),(.151-i*.007,.049,.128))
        oval(segment(2),'dark',local(2,(0,2.058,-.229)),(.137,.138,.182))
        oval(segment(2),'glow',local(2,(0,2.072,-.299)),(.111,.112,.143))
        hook=[(0,2.058,-.25),(0,2.041,-.426),(0,1.95,-.543),(0,1.771,-.603)]
        tube(segment(2),'bone',[local(2,p) for p in hook],[.089,.072,.041,.001],.83,10)

    for s,suffix in [(-1,'L'),(1,'R')]:
        def sweep(m,p,r,f=1.,j='Body',n=8):
            tube(j,m,[(s*x,y,z) for x,y,z in p],r,f,n)
        def pod(m,x,y,z,r,j='Body',rot=(0,0,0)):
            oval(j,m,(s*x,y,z),r,rot)
        if which==0:
            for i in range(3):
                h=1.443-i*.082
                x=.296+i*.068
                sweep('shell',[(x-.143,h-.069,.018),(x,h,.037),(x+.059,h+.114,.29),(x+.069,h+.204,.711),(x+.028,h+.198,1.083-i*.119)],[.03,.105,.091,.055,.001],.84)
                sweep('edge',[(x-.04,h+.03,-.049),(x+.073,h+.078,.054),(x+.131,h+.154,.277),(x+.112,h+.204,.69)],[.001,.037,.019,.001])
                pod('dark',x,h,-.055,(.068,.046,.025),rot=(0,0,-s*.44))
                pod('glow',x,h,-.077,(.052,.017,.012),rot=(0,0,-s*.44))
            sweep('edge',[(.071,.054,-.137),(.216,.1,.046),(.309,.171,.367),(.312,.186,.78)],[.047,.079,.052,.001],.58,'Skull')
            sweep('glow',[(.133,.047,-.145),(.238,.067,-.01),(.319,.142,.294)],[.001,.019,.001],1.,'Skull')
        elif which==1:
            # Ram horns flaring beyond a heavy frontal shield.
            sweep('shell',[(.067,.079,-.022),(.253,.187,.074),(.474,.182,.119),(.63,.137,.039)],[.101,.152,.125,.079],1.,'Skull',12)
            sweep('bone',[(.46,.185,.114),(.667,.153,.027),(.83,.206,-.163),(.882,.341,-.261),(.847,.541,-.315)],[.113,.092,.067,.037,.001],1.,'Skull',12)
            for i in range(3):
                x=.248+i*.091
                sweep('glow',[(x-.04,.088,-.014),(x,.17,-.081+i*.023),(x+.018,.26,-.024+i*.022)],[.002,.014,.001],1.,'Skull')
            pod('shell',.36,1.392,.063,(.251,.204,.293))
            fore='Forearm'+suffix
            sweep('shell',[(.047,.021,.06),(.088,.102,-.141),(.033,.156,-.367),(-.073,.174,-.505)],[.107,.165,.174,.108],.93,fore,12)
            for i in range(3):
                x=.065-i*.078
                sweep('bone',[(x,.204,-.357),(x,.254,-.472),(x,.211,-.57),(x,.157,-.635)],[.056,.061,.048,.003],1.,fore)
        elif which==2:
            # Two hollow dragonfly vanes per side with branching capillaries.
            for i in range(2):
                h=1.425-i*.2
                a=.723-i*.85
                def wing(u,v=0):
                    return (.214+u*cos(a)-v*sin(a),h+u*sin(a)+v*cos(a),.108+.83*u+.21*v)
                sweep('dark',[wing(0),wing(.148),wing(.388),wing(.655),wing(.778)],[.066,.082,.135,.109,.001],.32)
                for sign in (-1,1):
                    rail=[wing(0),wing(.21,.111*sign),wing(.543,.159*sign),wing(.709,.093*sign),wing(.778)]
                    sweep('edge',rail,[.051,.029,.018,.012,.002])
                    sweep('glow',[(x,y,z-.016) for x,y,z in rail],[.006,.014,.011,.009,.001])
                    for k in range(3):
                        u=.178+k*.126
                        sweep('vein',[(x,y,z-.045) for x,y,z in [wing(u),wing(u+.09,.079*sign),wing(u+.157,.145*sign)]],[.008,.011,.004],1.,n=6)
                sweep('glow',[(x,y,z-.051) for x,y,z in [wing(0),wing(.38),wing(.76)]],[.007,.017,.001])
            pod('dark',.158,.073,-.129,(.087,.097,.093),'Skull')
            for k in range(6):
                ang=k*pi/3
                pod('glow',.169+.048*cos(ang),.078+.05*sin(ang),-.207,(.022,.024,.019),'Skull')
            sweep('edge',[(.085,.101,-.009),(.143,.243,-.052),(.245,.391,-.194),(.319,.496,-.29)],[.041,.022,.012,.004],1.,'Skull')
            pod('glow',.319,.496,-.29,(.024,.032,.026),'Skull')
        elif which==3:
            # Pincers face inward, framing the smaller natural hand.
            for i in range(3):
                h=1.465-i*.114
                sweep('shell',[(.148,h-.061,.092),(.33,h,.034),(.456,h+.04,.101),(.521,h+.108,.275)],[.055,.106,.077,.002])
            fore='Forearm'+suffix
            for d in (-1,1):
                sweep('shell',[(-.036,.1,-.254),(-.094+d*.119,.153,-.39),(-.094+d*.17,.17,-.536),(-.098+d*.148,.152,-.657)],[.063,.083,.072,.038],.83,fore)
                sweep('bone',[(-.094+d*.17,.169,-.582),(-.098+d*.142,.15,-.677),(-.11+d*.042,.125,-.765)],[.041,.033,.001],1.,fore)
                sweep('vein',[(-.094+d*.14,.216,-.416),(-.094+d*.17,.234,-.536),(-.098+d*.148,.181,-.656)],[.002,.016,.001],1.,fore)
        else:
            # Paired raptorial limbs fold around an open central silhouette.
            for i in range(2):
                root=(.147,1.361-i*.198,.179)
                elbow=(.542+i*.257,2.107-i*.667,.146)
                wrist=(.765+i*.167,1.73-i*.584,-.178)
                tip=(.521+i*.156,1.32-i*.654,-.649)
                sweep('skin',[root,elbow,wrist],[.092,.062,.047])
                sweep('shell',[root,(.375+i*.072,1.606-i*.34,.19),elbow],[.08,.091,.053],.84)
                pod('dark',*elbow,(.094,.093,.095))
                pod('glow',elbow[0],elbow[1],.065,(.051,.042,.023))
                sweep('shell',[elbow,(elbow[0]+.105,elbow[1]-.081,-.064),wrist],[.057,.086,.061],.71)
                sweep('bone',[wrist,(wrist[0]-.03,wrist[1]-.204,-.403),tip],[.068,.055,.001],.61)
                sweep('glow',[(elbow[0]+.075,elbow[1]-.035,-.122),(wrist[0]-.012,wrist[1]+.109,-.184),wrist],[.001,.018,.003])
                for k in range(3):
                    x=wrist[0]-.021*k
                    y=wrist[1]-.082*k
                    z=-.19-.088*k
                    sweep('bone',[(x,y,z),(x-.061,y+.01,z-.055),(x-.111,y+.066,z-.08)],[.023,.014,.001],1.,n=6)

runner(concept)

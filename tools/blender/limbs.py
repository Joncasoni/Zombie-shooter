"""Relay Nine articulated limbs. Coordinates below in mm on the outward side.
Each articulated segment is drawn in its own socket space. Scaling the tissue
instead of the skeleton keeps the strike and footfall anchors shared.
"""

def sculpt_limbs(side, suffix, species):
    swift, heavy = species == 1, species == 2
    bulk = (1.0, 0.80, 1.20)[species]
    arm, wrist, thigh, calf, foot = [name+suffix for name in ('Arm','Forearm','Leg','Shin','Foot')]

    def point(p):
        return (p[0]*side*.001, p[1]*.001, p[2]*.001)

    def sweep(joint, material, path, fat=1., flat=1., n=7):
        tube(joint,material,[point(p) for p in path],[p[3]*fat*.001 for p in path],flat,n)

    def bulb(joint, material, center, radii, tilt=0.):
        oval(joint,material,point(center),tuple(d*.001 for d in radii),(tilt,0.,0.))

    # Scapular shell wraps a flexing dark biceps. Its leading bevel forks
    # around a slit of light, leaving a recessed shadow at the inner seam.
    sweep(arm,'skin',[(-40,28,22,78),(10,0,0,129),(104,-153,-70,111),(166,-260,-104,72)],bulk)
    sweep(arm,'shell',[(-48,84,56,45),(25,47,14,145),(92,-40,-45,118),(118,-144,-120,9)],bulk,1.08,10)
    sweep(arm,'edge',[(31,67,-13,63),(104,42,-44,69),(178,34,-12,43),(245 if heavy else 211,89,15,1)],bulk,.73)
    sweep(arm,'shell',[(74,-35,10,64),(149,-119,-8,71),(192,-191,18,31),(226,-212,62,1)],bulk)
    sweep(arm,'dark',[(34,11,-124*bulk,9),(94,-32,-155*bulk,21),(136,-69,-116*bulk,4)],1.,.76)
    sweep(arm,'vein',[(40,8,-129*bulk,2),(92,-34,-171*bulk,9),(132,-61,-133*bulk,1)],1.,.8,6)
    for i in range(2):
        sweep(arm,'skin',[(47+i*57,-75,-81,28),(80+i*69,-161,-139*bulk,37),(161,-264,-121,13)],bulk)
    bulb(arm,'dark',(166,-260,-104),(80*bulk,83*bulk,81*bulk))

    # The elbow spine and layered dorsal blade bracket the exposed flexors.
    # Palm in shoulder coordinates (57,-84,-538), elbow (166,-260,-104).
    sweep(wrist,'skin',[(0,0,0,69),(-28,39,-112,92),(-80,113,-308,58),(-109,176,-434,51)],bulk)
    sweep(wrist,'shell',[(114,46,145,1),(57,15,41,68),(8,47,-86,112),(-19,124,-237,91),(-68,178,-369,43),(-85,206,-422,3)],bulk,.83,9)
    sweep(wrist,'edge',[(142,82,171,1),(97,68,45,43),(72,93,-77,49),(32,147,-193,9)],bulk,.72)
    for offset in (-1,1):
        sweep(wrist,'skin',[(offset*29,-27,5,18),(offset*83*bulk-12,-12,-141,25),(-64+offset*50*bulk,85,-311,16),(-108+offset*28,151,-417,9)],bulk)
    if heavy:
        # Interlocking gauntlet scales carry a slashing diagonal highlight.
        for i in range(3):
            y, z, x = 32+i*42,-88-i*81,34-i*20
            sweep(wrist,'shell',[(x-91,y+15,z-43,32),(x,y+44,z-12,101),(x+70,y+42,z+39,78),(x+139,y+83,z+76,3)],1.,.82)
            sweep(wrist,'vein',[(x-31,y+102,z-72,3),(x+10,y+105,z-73,12),(x+101,y+80,z-19,2)])
    elif swift:
        # Swept sabres identify the Siphon from the side.
        sweep(wrist,'shell',[(-48,149,-305,34),(52,136,-185,56),(127,165,-6,30),(171,247,150,1)],1.,.67)
        sweep(wrist,'glow',[(0,146,-268,2),(94,159,-142,9),(154,191,42,6),(171,245,146,1)],1.,.8,6)
    else:
        for i in range(3):
            y, z, x = 77+i*37,-117-i*79,31-i*22
            sweep(wrist,'edge',[(x,y,z,43),(x+32,y+49,z+28,39),(x+65,y+91,z+115,1)],1.,.76)

    # Three raking fingers and an opposable short hook. The digit fan is
    # narrow on a runner and blunt on a Warden.
    bulb(wrist,'skin',(-109,176,-434),(91*bulk,68*bulk,91*bulk),.38)
    sweep(wrist,'shell',[(-196*bulk+109*(bulk-1),174,-446,10),(-111,201,-440,73),(-109+87*bulk,186,-425,14)],bulk)
    for j in (-1,0,1):
        length = (1.,1.26,.80)[species]*(1.-abs(j)*.19)
        x = -109+j*81*bulk
        y = 219-abs(j)*22
        z = -434-138*length
        tip = z-54*length
        sweep(wrist,'shell',[(-109+j*32*bulk,177,-431,42),(x-j*15,y-6,z+65*length,43),(x,y,z,36),(x+j*8,y-37,tip,25)],bulk,.95)
        sweep(wrist,'dark',[(x,y-11,z-19,26),(x+j*7,y-32,tip+7,32),(x+j*9,y-51,tip-12,18)],bulk,.9,6)
        sweep(wrist,'bone',[(x+j*7,y-35,tip,26),(x+j*11,y-82*length,tip-25,23),(x+j*8,y-144*length,tip-23,13),(x-j*11,y-188*length,tip+14,1)],bulk,.78)
    sweep(wrist,'shell',[(-149,174,-405,38),(-206,118,-442,38),(-213,83,-493,24)],bulk)
    sweep(wrist,'bone',[(-213,83,-493,24),(-192,77,-543,16),(-146,88,-562,1)],bulk)

    # Quadriceps divide around the pale knee ridge. The hip and knee
    # centers remain (0,0,0) and (83,-317,-203) regardless of bulk.
    sweep(thigh,'skin',[(0,10,14,111),(37,-125,-67,134),(49,-226,-135,98),(83,-317,-203,75)],bulk,.92)
    sweep(thigh,'shell',[(39,39,-9,32),(92,-75,-97,118),(124,-183,-173,103),(100,-293,-244,42)],bulk,.95,9)
    sweep(thigh,'edge',[(91,44,25,2),(156,-67,0,56),(174,-155,-62,66),(169,-229,-136,15)],bulk,.72)
    sweep(thigh,'skin',[(-18,-33,-62,36),(-16,-143,-143,51),(25,-287,-188,22)],bulk)
    sweep(thigh,'dark',[(50,-109,-182*bulk,3),(87,-161,-252*bulk,16),(154,-207,-255*bulk,3)],1.,.76)
    sweep(thigh,'vein',[(54,-110,-186*bulk,2),(84,-161,-266*bulk,8),(142,-198,-259*bulk,1)],1.,.9,6)
    bulb(thigh,'dark',(83,-317,-203),(88*bulk,89*bulk,87*bulk))

    # Shin, backward hock and long flexing metatarsal. The ankle ends
    # precisely at the pivot of the separate foot.
    sweep(calf,'shell',[(0,6,0,86),(-17,-91,114,112),(-50,-267,340,61),(-38,-230,489,1)],bulk,.93,9)
    sweep(calf,'edge',[(8,100,-48,15),(8,18,-56,87),(7,-50,-37,67),(6,-123,-37,2)],bulk,.78)
    sweep(calf,'skin',[(-50,-267,340,62),(-36,-331,296,52),(-31,-399,230,39),(-19,-448,163,57)],bulk)
    sweep(calf,'shell',[(-31,-216,278,29),(-32,-260,290,65),(-18,-328,247,48),(-18,-408,159,16)],bulk,.8)
    for sign in (-1,1):
        sweep(calf,'skin',[(sign*51,-11,25,21),(-24+sign*89*bulk,-131,138,33),(-50+sign*59*bulk,-266,339,19),(-19+sign*36,-431,175,9)],bulk)
    sweep(calf,'edge',[(-39,-256,340,54),(4,-299,383,37),(45,-349,448,1)],bulk)
    if heavy:
        sweep(calf,'shell',[(110,55,102,9),(69,-6,29,72),(25,-74,-4,47),(0,-147,6,1)],1.,.74)

    # Heel is 83 mm above the floor in bind pose. The central talon
    # reaches farther than its neighbours and curls nearly flush.
    bulb(foot,'dark',(0,-20,-29),(79*bulk,53,96))
    for j in (-1,0,1):
        x, z = j*88*bulk, -163+abs(j)*44
        sweep(foot,'shell',[(j*19,-9,-20,48),(x*.77,-31,z*.64,43),(x,-38,z,32)],1.,.96)
        sweep(foot,'bone',[(x,-38,z+10,28),(x+j*7,-45,z-35,22),(x+j*15,-77,z-63,1)],1.,.9)
    sweep(foot,'edge',[(0,-12,3,35),(0,-33,68,28),(0,-73,93,1)])

for limb_sign, limb_suffix in ((-1,'L'),(1,'R')):
    sculpt_limbs(limb_sign,limb_suffix,kind)

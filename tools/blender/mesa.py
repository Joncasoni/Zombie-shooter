"""A wind-cut butte, leaning basalt spears, scree and a remote refinery.
The four export collections are separate scenery modules instanced in Godot.
"""
from random import Random
rng = Random(309)
color('basalt','503644')
color('dust','ba6746')
color('shale','86505a')
color('rift','ea6741')
color('sand','874a3b')
color('beacon','ff873e')
paint['beacon'].node_tree.nodes['Principled BSDF'].inputs['Emission Strength'].default_value=5.0

def outcrop(x,y,w,d,h,m,profile,lean=0,n=11):
    verts,faces=[],[]
    offsets=[rng.uniform(.77,1.15) for _ in range(n)]
    crown=[rng.uniform(-.032,.032) for _ in range(n)]
    for k,(level,r) in enumerate(profile):
        for i in range(n):
            t=2*pi*i/n
            s=r*offsets[i]*rng.uniform(.95,1.04)
            verts.append((x+cos(t)*w*s+lean*level,y+sin(t)*d*s,
                          h*(level+crown[i]+.019*cos(t))))
            if k:
                a=(k-1)*n+i
                b=(k-1)*n+(i+1)%n
                faces.extend([(a,b,a+n),(a+n,b,b+n)])
    faces.extend([list(range(n)),list(range(len(verts)-n,len(verts)))])
    part('Outcrop',m,verts,faces)

joint='Frame'
butte=[(-.15,1.07),(.23,.83),(.46,.61),(.51,.67),(.57,.66),(.6,.55),(.9,.52),(.98,.56),(1,.47)]
outcrop(0,0,1000,820,1000,'shale',butte,-90,18)
outcrop(0,0,1040,840,1000,'dust',[(.888,.495),(.922,.548),(.962,.545),(.974,.48)],-90,18)
for i in range(12):
    t=i*pi/6
    outcrop(592*cos(t),460*sin(t),290,248,rng.uniform(375,872),rng.choice(('basalt','dust','shale')),butte,-78,7)
joint='Slide'
# Blades reduced to a thin edge at the crest.
for i in range(5):
    x=(i-2)*275
    y=rng.uniform(-220,220)
    h=(.48,.91,1,.7,.33)[i]*1000
    outcrop(x,y,310,390,h,'basalt' if i%2 else 'shale',
            [(-.22,1.35),(.28,.98),(.76,.63),(.97,.27),(1,.06)],h*.38,7)
    outcrop(x-127,y,204,311,h*.63,'dust',[(-.2,1.27),(.36,.87),(.84,.39),(.96,.1)],h*.21,6)
joint='Magazine'
for i in range(4):
    outcrop(0 if not i else rng.uniform(-800,800),rng.uniform(-270,270),
            765 if not i else 287,628 if not i else 305,612 if not i else 330,
            ('basalt','shale','dust','basalt')[i],[(-.25,1.05),(.27,1),(.78,.72),(1,.34)],100,7)
joint='Pump'
# Communications stacks with aerials, transfer trusses and lit service decks.
for j,(x,h,r) in enumerate([(-476,468,84),(-209,976,124),(134,648,95),(375,383,69)]):
    y=124*(-1)**j
    tube('ink',x,y,h*.39,r,h,2,8)
    for z in (.22,.36,.72,.88):
        tube('steel',x,y,z*h,r*1.22,32,2,8)
        tube('beacon',x,y,z*h-21,r*1.16,7,2,8)
    tube('ink',x,y,h*.97,r*.58,h*.18,2,8)
    tube('ink',x,y,h*1.18,8,h*.34,2,6)
    tube('beacon',x,y,h*1.35,13,22,2,6)
    for i in (-1,1):
        box('ink',x+i*r*.93,y,h*.42,23,34,h*.91,0)
box('ink',0,0,141,1300,468,328,0)
box('steel',0,0,315,1280,464,22,0)
for s in [-1,1]:
    box('beacon',0,s*237,238,1164,5,14,0)
    for i in range(8):
        box('ink',-585+i*167,s*241,126,34,30,305,0)

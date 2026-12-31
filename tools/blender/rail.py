"""Four metre boundary segment. The handrail stays below the standing eye line."""
joint = 'Frame'

# Straight ends butt together with the next module. A shallow steel toe board
# covers the deck seam, with inset anti-slip striping on either side.
box('ink',0,0,78,4000,108,156,0)
box('steel',0,0,161,4000,124,30,0)
box('steel',0,0,1010,4000,98,73,2)
box('amber',0,0,1050,4000,82,19,0)
box('ink',0,0,608,4000,43,54,1)
for s in [-1,1]:
    for k in [-1,1]:
        for i in range(3):
            x=s*(333+109*i)
            prism('Warning','amber',1,k*54,k*60,
                  [(x-63,33),(x+5,33),(x+63,126),(x-5,126)],0)
        box('edge',s*1300,k*54,82,480,11,18,0)
    # Lower diagonal braces run only beneath the horizontal sight gap.
    prism('Crossbrace','steel',1,-28,28,[(s*81,146),(s*250,146),
          (s*1460,585),(s*1291,585)],1)
    box('rubber',s*1574,0,546,117,115,1025,2)
    box('steel',s*1574,0,116,213,216,232,2)
    box('ink',s*1574,0,998,173,134,126,2)
    box('amber',s*1574,0,832,128,128,65,0)
    box('edge',s*1574,0,935,128,128,19,0)

# One illuminated post per module, with a stepped mounting boot and lens cage.
box('steel',0,0,538,159,147,1076,2)
box('rubber',0,0,1026,229,194,152,2)
box('rubber',0,0,143,244,236,286,2)
for s in [-1,1]:
    box('ink',0,s*76,634,86,11,519,0)
    box('glow',0,s*84,634,24,9,373,0)
    box('steel',0,s*119,133,157,13,132,1)
    tube('ink',0,s*124,135,43,9,1,8)
    tube('edge',0,s*128,135,22,2,1,6)
    box('glow',0,s*99,1024,122,8,22,0)
tube('steel',0,0,1117,96,61,2,10,1)
tube('ink',0,0,1152,78,21,2,10)
tube('glow',0,0,1206,57,96,2,10)
for s in [-1,1]:
    box('ink',s*59,0,1206,19,36,108,1)
tube('ink',0,0,1263,78,25,2,10)
tube('amber',0,0,1283,60,17,2,10)

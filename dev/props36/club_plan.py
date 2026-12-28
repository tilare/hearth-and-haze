# Measures of the Squeakeasy, for its models (make_club.py) and for its walls, seats and lamps (../club74.py) alike.
# Middle of the dance floor at the origin, meters; one tenth of a room for people. The DJ is at -Z, the bar at +X.
X,Z,H=1.60,1.35,1.05                       # half the hall, and its height
DOOR=.97                                   # where along z the way out is, in the wall at -X
PASS=DOOR+.155                             # middle of the dark passage behind it, at x -X-.07
FX,FZ,PITCH=13,9,.118                      # buttons of the dance floor
GY,GT,GW,GS,GN,GE=.44,.032,-1.12,.87,-.76,.80   # gallery: floor, thickness, inner edge of its west and south arm, north and east end
SX0,SX1,SZ0,SZ1=.80,1.46,.985,1.235        # stairs: top and foot along x, and their width
STAGE,RISER,SW,SF=.09,.15,.80,-.82         # stage and the box on it: heights; half width and front of the stage
RW,RB,RF=.46,-1.27,-.90                    # the box: half width, back, front
BZ=-.985                                   # middle of the DJ's desk
DJ=(0,.215,-1.115,.172)                    # DJ: place and size
WALL=(0,.530,-1.305); COLS,ROWS=32,13      # wall of sequins
SPK=(1.205,-1.02,20)                       # speakers: +-x, z, turned inward by so much
BAR=.30; BL=.608                           # the bar is so much further out than it was first built; half its length
STOOLS=(-.50,-.33,-.10,.225,.50); STX=1.150
JZ,JA,JF=-.62,.25,.115                     # jar: z, height of its axis, of its floor
JX0,JX1,JX2=-1.585,-1.80,-2.42             # its mouth, where it is as wide as it gets, its bottom
JN,JR=.165,.30                             # radius of mouth and body
W0,W1,WN,WS,WH=-2.26,-1.70,-.06,.62,.38    # washroom: x, z, height
WD=(.10,.43)                               # its two doors
SOFAS=(-.42,.26); SZ=1.212
BEANS=((-.66,.985),(-.02,.985)); CUPS=((-1.43,-.34),(-1.43,.28))
CUSHIONS=((-2.27,JZ,90),(-2.07,JZ-.170,0),(-2.07,JZ+.170,180))
CHEESE=(-1.392,-.228)                      # clear of the lid that leans on the wall
CLOAK=(-1.14,1.135)
COLUMNS=((GW,GN+.03),(GW,-.17),(GW,.32),(GW,GS),(-.52,GS),(.13,GS),(GE-.03,GS))
RIGS=(-.55,.45); RIGY=.92                  # needles with lamps
BALL=(0,.80,0)
POD=(.46,.02); PR,PT,PH=.168,.118,.048     # podium: middle, radius at the floor and of what turns, height (also in club_mouse.gd, club_podium.gd, club_fog.gdshader)
FOG=(-1.045,-.735,70); POP=(1.02,-.715,-50); AIM=42  # fog machine and cannon: x, z, where they point; how steeply the cannon does
# birthday candles, burnt down to stubs: foot (x, y, z), radius, height. One on each table, three in the jar
CANDLES=[(x,y+.0572,z,.0040,h) for (x,y,z),h in zip(((-1.265,GY,-.34),(-1.265,GY,.28),(-.34,GY,1.02),(SOFAS[0]+.02,0,1.040),(SOFAS[1]+.02,0,1.040)),(.0200,.0155,.0185,.0170,.0215))]+[(-2.108,JF+.0318,JZ-.005,.0042,.0225),(-2.092,JF+.0318,JZ+.004,.0040,.0150),(-2.105,JF+.0318,JZ+.0125,.0038,.0105)]
# three more under the tin of the fog machine, in its own measures
FOG_CANDLES=[(0,.0290,-.0190,.0034,.0090),(.002,.0290,.0010,.0034,.0105),(-.001,.0290,.0205,.0034,.0080)]

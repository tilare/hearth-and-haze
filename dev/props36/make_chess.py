# The two trays on the sides of the chess table: what was taken stands in them, two rows of eight.
# Level with the table top, so that the robes of those who sit there stay below. Origin on the floor,
# .31 from the middle of the table, front to +X. props/chessboard.gd knows where the pieces go (TRAY).
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
exec(open(os.path.join(D,'dye.py'),encoding='utf8').read())
T=Hero('chess_tray'); W=.213; UP=.047
grain=lambda k:lambda p:.92+.16*noise3(p*V(8,40,40)+k,k)
T.put('wood',block((.134,.010,.40)),(.001,.195+UP,0),tint=grain(1))
for z in(-1,1): T.put('wood',block((.134,.040,.012)),(.001,.210+UP,z*(W-.012)),tint=grain(2+z))
# lined with felt that is a little thicker in the corners
T.put('plum',sheet(24,60,lambda u,v:((u-.5)*.126+.001,.2015+UP+.0022*(abs(2*u-1)**6+abs(2*v-1)**12)+.0004*math.sin(u*23+v*31),(v-.5)*.386),(0,1,0)),tint=lambda p:.95+.2*noise3(p*60,3))
# the front: a board with a raised frame, a moon between two crescents
T.put('wood_dark',block((.016,.050,.432)),(.070,.209+UP,0),tint=grain(5))
for y in(-.018,.018): T.put('wood_dark',rope([(.079,.209+UP+y,-.200),(.080,.209+UP+y*1.03,0),(.079,.209+UP+y,.200)],.0036,20),tint=1.25)
for z in(-1,1): T.put('wood_dark',rope([(.079,.191+UP,z*.200),(.079,.227+UP,z*.200)],.0036,6),tint=1.25)
T.put('brass',lathe([(0,.007),(.006,.0062),(.0100,.0035),(.0112,0),(0,0)],14,28),(.077,.209+UP,0),(0,0,-90))
for z in(-1,1): T.put('brass',plate([(x*z,y) for x,y in crescent(.0115)][::z],.0035,.001),(.0765,.209+UP,z*.095),(0,90,0))
# two curved brackets carry it
for z in(-1,1): T.put('brass',rope([(-.098,.200,z*.125),(-.070,.207,z*.125),(-.030,.226,z*.125),(.030,.2345,z*.125),(.056,.2355,z*.125)],lambda t:.0062-.002*t,24)); T.put('brass',ball(.0075,(1,1,1),16,10),(.056,.2355,z*.125))
for z in(-1,1): place('props/chessboard','Visual/Tray'+('White' if z>0 else 'Black'),'chess_tray',stay=True)
finish('chess')

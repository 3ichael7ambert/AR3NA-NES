"""Generate room and UI data for the NESmaker base script. Run inside Routines/AR3NA."""
from pathlib import Path
import collections
names=['FIRST LIGHT','SWITCHYARD','SIDE POCKET','THE GATE','LOW TIDE','DIVIDE','BACK ALLEY','BREAKWATER','OFFSET','NEEDLES','COMPASS','SPILLWAY','LOCKSTEP','THE WORKS','COURTYARD','THE CROWN']
blocks=[
 [],
 [(5,7,2,1),(9,9,2,1)],
 [(4,6,1,4),(11,7,1,4),(7,8,2,1)],
 [(3,7,3,1),(10,7,3,1),(6,10,4,1)],
 [(3,6,4,1),(9,10,4,1),(10,7,2,1),(4,9,2,1)],
 [(7,5,2,3),(7,10,2,2),(3,8,2,1),(11,8,2,1)],
 [(3,6,1,5),(6,8,1,4),(9,5,1,4),(12,6,1,5)],
 [(4,6,2,2),(10,6,2,2),(4,10,2,1),(10,10,2,1)],
 [(2,6,7,1),(7,10,7,1),(5,8,6,1)],
 [(4,5,1,5),(7,7,1,5),(10,6,1,5),(13,8,1,2)],
 [(7,6,2,1),(5,8,1,2),(10,8,1,2),(7,11,2,1)],
 [(1,6,5,1),(10,6,5,1),(4,8,8,1),(2,10,3,1),(11,10,3,1)],
 [(3,6,2,2),(7,6,2,1),(11,6,2,2),(3,10,2,2),(7,10,2,1),(11,10,2,2)],
 [(2,7,4,1),(5,8,1,3),(10,6,1,4),(10,10,4,1),(7,8,2,1)],
 [(3,6,3,1),(10,6,3,1),(3,7,1,3),(12,7,1,3),(3,10,3,1),(10,10,3,1),(7,8,2,1)],
 [(2,7,3,1),(11,7,3,1),(5,9,1,2),(10,9,1,2),(7,6,2,1)]]
def db(ns):return ' .db '+','.join('$%02x'%v for v in ns)+'\n'
def txt(s):return [192+'                0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ. :?!,   -'.index(a) if a!=' ' else 192 for a in s]
def label(x,y,s):
 if x<0:x=(32-len(s))//2
 a=0x2000+y*32+x
 return db([a>>8,a&255,len(s)]+txt(s))
def rect(y,x,w,k):return db([0x20+y//8,32*(y%8)+x,w]+[k]*w)
def center(y,s):return label(-1,y,s)
logo=['01110 11110 11110 10001 01110','10001 10001 00001 11001 10001','11111 11110 01110 10101 11111','10001 10100 00001 10011 10001','10001 10010 11110 10001 10001']
from arena_art import stage,palettes
def banner():
 return ''.join(db([32+(6+i)//8,32*((6+i)%8)+2,29]+[112 if c=='1' else 192 for c in row]) for i,row in enumerate(logo))
mark=''.join(db([32,32*(i+1)+4,4]+list(range(116+4*i,120+4*i))) for i in range(4))
out='TitleText:\n'+mark+label(10,3,'DRUNK KITTY STUDIO')+banner()+center(12,'C I R C U I T')+center(15,'16 RINGS    4 WARDENS')+center(18,'D PAD  MOVE AND AIM')+center(20,'A  FIRE     B  PULSE')+center(22,'START  PAUSE OR RESUME')+center(26,'PRESS START')+db([0])
out+='LostText:\n'+center(9,'OUT OF HEARTS')+center(13,'DODGE THE RED SPARKS')+center(15,'USE B TO CLEAR THE AIR')+center(20,'START  RETRY THIS RING')+center(23,'SELECT  TITLE')+db([0])
out+='WinText:\n'+banner()+center(12,'CIRCUIT CHAMPION')+center(16,'16 RINGS CLEARED')+center(18,'4 WARDENS DEFEATED')+center(20,'PERFECT RINGS  00')+center(24,'START  TITLE')+db([0])
out+='HudText:\n'+label(2,2,'RING')+label(12,2,'HP')+label(22,2,'PULSE')+label(2,4,'LEFT')+db([0])
out+='NormalText:\n'+db(txt('SELECT  NORMAL'))+'ExpertText:\n'+db(txt('SELECT  EXPERT'))
out+='Paused:\n'+db(txt('   PAUSED   '))+'ClearText:\n'+db(txt(' RING CLEAR '))+'PerfectText:\n'+db(txt('  PERFECT!  '))+'BossText:\n'+db(txt('   WARDEN   '))
out+='Names:\n'+''.join(db(txt(s.center(12))) for s in names)
out+='GridLo:\n .db '+','.join('<Grid'+str(i) for i in range(16))+'\nGridHi:\n .db '+','.join('>Grid'+str(i) for i in range(16))+'\n'
out+='ZoneColors:\n'+''.join(db(a) for a in palettes())
out+='CardAttr:\n'+db([0xa5,0xaa,0xaa,0xaa,0xaa,0xaa,0xaa,0xaa,0x50,0x5a,0x55,0x55,0x55,0x55,0x55,0x55]+[0x55]*8+[0xff]*8+[0x00]*24+[0x55]*8)
out+='ArtLo:\n .db '+','.join('<Art'+str(i) for i in range(16))+'\nArtHi:\n .db '+','.join('>Art'+str(i) for i in range(16))+'\n'
for i,rs in enumerate(blocks):
 grid=[1 if x in (0,15) or y in (3,13) else 0 for y in range(3,14) for x in range(16)]
 for x,y,w,h in rs:
  for j in range(y,y+h):
   for k in range(x,x+w):grid[(j-3)*16+k]=2
 free={j+48 for j,v in enumerate(grid) if not v}
 for origin in [0xc7,0x47,0x42,0x4d,0x81,0x8e]:assert origin in free,(i,origin)
 reach=[0xc7]
 for pt in reach:
  for q in (pt+16,pt-16,pt+1,pt-1):
   if q in free and q not in reach:reach.append(q)
 assert set(reach)==free
 for j,v in enumerate(grid):
  if v==1:
   x=j%16
   grid[j]=(4 if x in (0,15) else 1) if j//16 in (0,10) else 3
 plane=stage(i,grid)
 assert len(plane)==240
 out+=f'Art{i}:\n'+''.join(db(plane[j:j+16]) for j in range(0,240,16))
 out+=f'Grid{i}:\n'+''.join(db(grid[j:j+16]) for j in range(0,len(grid),16))
Path('Rings.asm').write_text(out,encoding='ascii')
print('All 16 rings connected. Player and 5 possible spawns clear in each.')

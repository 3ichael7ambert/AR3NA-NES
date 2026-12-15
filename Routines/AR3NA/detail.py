# Patterns 96..191, replacing only the unused second background set in this build.
from pathlib import Path
def tile(fn):
 return bytes(sum(((fn(x,y)>>k)&1)<<(7-x) for x in range(8)) for k in range(2) for y in range(8))
def block(x,y):
 if min(x,y,15-x,15-y)==0:return 0
 if y==1 or x==1:return 3
 if y>=13:return 2
 if y==12 or x==14:return 0
 if 4<=x<=11 and 4<=y<=9:return 2 if (x+y)%6>1 else 1
 return 1
def trim(x,y):
 if y in (0,1):return 1
 if y in (2,12,15):return 0
 if y==3:return 3
 if y==13:return 2
 return 1 if (x+y)%9<4 else 2
def post(x,y):
 return trim(y,x)
def stitch(x,y):
 if min(x,y,15-x,15-y)<2:return 0
 if x in (2,13) or y in (2,13):return 1
 if 5<=x<=10 and 5<=y<=10:return 3
 return 2
tiles=b''
for fn in [block,trim,post,stitch]:
 for y in [0,8]:
  for x in [0,8]:
   tiles+=tile(lambda a,b:fn(a+x,b+y))
tiles+=tile(lambda x,y:3 if y==0 or x==0 else 2 if y==7 or x==7 else 1)
tiles+=tile(lambda x,y:1 if (x,y) in [(1,1),(2,1),(1,2)] else 2)
tiles+=tile(lambda x,y:3 if (x,y)==(5,6) else 2)
tiles+=tile(lambda x,y:2 if (x+y)%8 else 1)
tiles+=bytes(96*16-len(tiles))
Path('Pattern.asm').write_text('; CHR tiles for the HUD, bumpers and perimeter.\n'+'\n'.join(' .db '+','.join('$%02x'%v for v in tiles[i:i+16]) for i in range(0,len(tiles),16))+'\n')

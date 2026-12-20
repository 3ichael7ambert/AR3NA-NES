# Patterns 96..191, replacing only the unused second background set in this build.
from pathlib import Path
def tile(fn):
 return bytes(sum(((fn(x,y)>>k)&1)<<(7-x) for x in range(8)) for k in range(2) for y in range(8))
from arena_art import rail,hub,extras
tiles=b''
for fn in (lambda x,y:rail(x,y,2),lambda x,y:rail(x,y,0),lambda x,y:rail(x,y,1),hub):
 for y in [0,8]:
  for x in [0,8]:
   tiles+=tile(lambda a,b:fn(a+x,b+y))
tiles+=tile(lambda x,y:3 if y==0 or x==0 else 2 if y==7 or x==7 else 1)
tiles+=tile(lambda x,y:1 if (x,y) in [(1,1),(2,1),(1,2)] else 2)
tiles+=tile(lambda x,y:3 if (x,y)==(5,6) else 2)
tiles+=tile(lambda x,y:2 if (x+y)%8 else 1)
tiles+=extras(tile)
assert len(tiles)==96*16
Path('Pattern.asm').write_text('; CHR tiles for the HUD, bumpers and perimeter.\n'+'\n'.join(' .db '+','.join('$%02x'%v for v in tiles[i:i+16]) for i in range(0,len(tiles),16))+'\n')

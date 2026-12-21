"""Generate the visual plane separately from the 16 original collision maps."""
def wall(x,y,z):
 a,b=min(x,15-x),min(y,15-y)
 if not min(a,b) or y==13:return 0
 if y==1 or x==1 and y<12:return 3
 if y>=12 or x==14:return 1
 if (a,b)==(2,2):return 0
 if a<3 or b<3:return 2
 dx=abs(2*x-15);dy=abs(2*y-13)
 if z==0:return 3 if dx+dy in (6,8) else 1
 if z==1:return 3 if y in (4,8) and 4<=x<12 else 2 if y in (5,9) else 1
 if z==2:return 3 if dx==dy or (x+y==14 and a>5) else 1
 return 3 if min(dx,dy)<2 else 1 if max(dx,dy)>5 else 2
def rail(x,y,kind):
 if kind==1:x,y=y,x
 if y in (0,15):return 0
 if y==1:return 3
 if y in (2,12,14):return 1
 if y in (3,11):return 2
 if y==13:return 3 if 2<=x<=6 else 2
 if kind==2:return 2 if (x+y)%8<4 else 1
 if x in (0,15):return 0
 if x in (1,14):return 2
 if y==6 and 3<=x<=12:return 3
 if y==7 and 3<=x<=12:return 2
 return 1
def hub(x,y):
 d=abs(2*x-15)+abs(2*y-15)
 return 0 if d>23 else 2 if d>16 else 1 if d>10 else 3 if d>5 else 2
def floor(x,y,k):
 a,b=min(x,15-x),min(y,15-y)
 if min(a,b)==0:return 0 if max(a,b)<2 else 1
 if k==0:return 2 if (x,y) in [(4,11),(11,4),(4,12),(10,4)] else 0 if (a,b)==(1,1) else 1
 if k==1:return 2 if (x==3 or y==3) and a+b<=8 and x<7 and y<7 else 1
 if k==2:return 2 if x==y and 4<=x<=11 or x+y==15 and 4<=x<=11 else 1
 if k==3:return 2 if (x+y)%5==0 and abs(x-y)<5 else 1
 if k==4:return 2 if y in (6,9) or a==b==3 else 0 if y in (7,8) else 1
 if k==5:return 2 if x in (6,9) or a==b==3 else 0 if x in (7,8) else 1
 if k==6:return 2 if a+b in (8,12) else 1
 if k==7:return 3 if a==b==6 else 2 if a==b==5 else 1
 if k==8:return 0 if y<4 or x<3 else 1
 if k==9:return 0 if y<4 else 2 if y==4 and x in (5,10) else 1
 return 0 if x<3 else 1
def extras(tile):
 # 116..131. The studio emblem is four tiles wide.
 emblem=[
  '00000000000000000000000000000000',
  '00000000000000000000000000000000',
  '00000000000000000000000000000000',
  '00001100000001213100000000000000',
  '00122210000023333333100000000000',
  '00212221001233333333110011000000',
  '00211120033333333333332122200000',
  '00212211333333333333333221110000',
  '00121103333322333233333221211000',
  '00010023333222222222333222121000',
  '00000033332222222222233322210000',
  '00000133322200122012233333000000',
  '00000233322220021012223333200000',
  '00000333322210122002223333300000',
  '00002333322211222222223333310000',
  '00033333322222101222223333320000',
  '00233333322222222232223333331000',
  '00013333222222222222222333331000',
  '00023333222222222222222333332000',
  '00033333322222222222223333333000',
  '10033333322222222222223333331001',
  '21023333332222222222233333330012',
  '22001333333322222222333333310022',
  '22001333333333222333333333300221',
  '22001333333333333333333333201221',
  '21210333333333333333333333102222',
  '12222211333333333333333333012102',
  '22012000333333333333331230222000',
  '22122220133302333233330012210000',
  '22222220013100332023310022212100',
  '00000000000000000000000000000000',
  '00000000000000000000000000000000',
 ]
 def yeti(x,y):return int(emblem[y][x])
 art=bytearray()
 for j in range(4):
  for i in range(4):art+=tile(lambda x,y:yeti(8*i+x,8*j+y))
 # 132..147 bumpers, 148..191 flooring and shadows.
 for fn,n in ((wall,4),(floor,11)):
  for k in range(n):
   for b in (0,8):
    for a in (0,8):art+=tile(lambda x,y:fn(x+a,y+b,k))
 return art
def stage(i,grid):
 z=i//4
 art=[]
 colors=[[3 if r==1 and (7<=x<=9 or x>=11) else 2 if r==2 and x<5 else 1 for x in range(16)] for r in range(16)]
 for j,v in enumerate(grid):
  x,y=j%16,j//16
  if v:
   t={1:96 if (x+i)%4==0 else 100,2:132+4*z,3:104,4:108}[v]
   group=1 if v==2 else 3 if v==4 or (v==1 and t==96) else 2
  else:
   dx,dy=min(x,15-x),min(y,10-y)
   k=0
   if z==0:k=4 if y==5 else 5 if x in (7,8) else 1 if (x+2*y+i)%4==0 else 0
   elif z==1:k=6 if dy==dx else 3 if (dx+y+i)%5==1 else 1
   elif z==2:k=2 if (x+y+i)%4==0 else 5 if dx in (3,6) else 0
   else:k=6 if (dx==3 or dy==3) else 3 if (dx+dy)%4==1 else 0
   if (dx,dy) in [(2,2),(7,5)]:k=7
   if grid[j-16]:k=8 if grid[j-1] else 9
   elif grid[j-1]:k=10
   t,group=148+4*k,0
  colors[3+y][x]=group
  art.append(t)
 attr=[sum(colors[r+dy][x+dx]<<(dx*2+dy*4) for dy in range(2) for dx in range(2)) for r in range(0,16,2) for x in range(0,16,2)]
 return art+attr
def palettes():
 return [
 [0x0f,0x0c,0x01,0x21, 0x0f,0x11,0x2c,0x30, 0x0f,0x03,0x13,0x31, 0x0f,0x16,0x26,0x38],
 [0x0f,0x0b,0x0a,0x2a, 0x0f,0x09,0x2a,0x30, 0x0f,0x0c,0x1c,0x3c, 0x0f,0x16,0x27,0x38],
 [0x0f,0x03,0x04,0x23, 0x0f,0x13,0x24,0x30, 0x0f,0x02,0x12,0x31, 0x0f,0x16,0x25,0x38],
 [0x0f,0x07,0x06,0x18, 0x0f,0x17,0x28,0x30, 0x0f,0x04,0x15,0x35, 0x0f,0x1c,0x2c,0x3c]]

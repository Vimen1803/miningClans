from PIL import Image,ImageDraw,ImageFont,ImageFilter
import random, math
from pathlib import Path
random.seed(8)
W,H=1280,720
im=Image.new('RGB',(W,H))
d=ImageDraw.Draw(im)
for y in range(H):
 t=y/H
 d.line((0,y,W,y),fill=tuple(int(a*(1-t)+b*t) for a,b in zip((28,32,89),(106,40,113))))
def poly(p,c,edge=None,w=1):
 d.polygon(p,fill=c)
 if edge:d.line(p+[p[0]],fill=edge,width=w,joint='curve')
def font(n):
 return ImageFont.truetype(r'C:\Windows\Fonts\arialbd.ttf',n)
for i in range(160):
 x=random.randrange(W);y=random.randrange(H);r=random.choice([1,1,2,3])
 d.ellipse((x-r,y-r,x+r,y+r),fill=random.choice(['#ad79db','#72d9ed','#ffe8aa']))
def cube(x,y,s,colors):
 a=s*.83;b=s*.44
 poly([(x-a,y),(x,y-b),(x+a,y),(x,y+b)],colors[0],'#291d49',5)
 poly([(x-a,y),(x,y+b),(x,y+b+s),(x-a,y+s)],colors[1],'#291d49',5)
 poly([(x,y+b),(x+a,y),(x+a,y+s),(x,y+b+s)],colors[2],'#291d49',5)
for x,y,s in [(100,510,130),(290,550,110),(1070,525,170),(1210,440,110),(730,640,150),(420,650,160)]:
 cube(x,y,s,('#f6b35c','#a65446','#6e3759'))
def crystal(x,y,s,colors):
 pts=[(x-s*.35,y),(x-s*.5,y-s*.61),(x,y-s),(x+s*.45,y-s*.65),(x+s*.3,y)]
 poly(pts,colors[0],'#43204c',4)
 poly([(x,y-s),(x-s*.18,y-s*.57),(x-s*.12,y),(x+s*.3,y),(x+s*.45,y-s*.65)],colors[1])
 poly([(x,y-s),(x-s*.5,y-s*.61),(x-s*.18,y-s*.57)],colors[2])
for x,y,s in [(70,530,220),(180,520,135),(1150,480,250),(1240,490,150),(980,590,115)]:
 crystal(x,y,s,('#ff74ba','#c3378c','#ffc8e7'))
# Large crystalline fox companion
d.ellipse((750,475,1140,610),fill='#482451')
poly([(1030,485),(1175,390),(1150,512),(1080,554)],'#f36caf','#4c2255',7)
poly([(1140,430),(1175,390),(1150,475)],'#ffd5e9')
d.rounded_rectangle((785,305,1080,535),radius=72,fill='#f766a7',outline='#512252',width=9)
poly([(790,340),(780,213),(875,288)],'#ff88bc','#512252',8)
poly([(975,292),(1064,210),(1062,355)],'#ff88bc','#512252',8)
poly([(801,312),(797,244),(854,296)],'#ffd9e8')
poly([(999,297),(1050,243),(1045,321)],'#ffd9e8')
d.rounded_rectangle((809,390,1052,494),radius=48,fill='#ffd2e6')
for x in [851,989]:
 d.ellipse((x,352,x+40,404),fill='#302044')
 d.ellipse((x+7,357,x+20,371),fill='#ffffff')
poly([(923,412),(944,412),(934,424)],'#713052')
d.arc((915,420,953,447),0,180,fill='#92365c',width=4)
for x,y in [(809,413),(1010,413)]:
 d.ellipse((x,y,x+29,y+11),fill='#ef72a5')
poly([(840,318),(875,290),(997,290),(1035,318)],'#ffe078','#602d52',5)
poly([(915,295),(934,272),(953,295),(934,315)],'#ff59af','#6c305c',4)
# Crossed pickaxe
for angle in [-39,39]:
 layer=Image.new('RGBA',(360,390))
 q=ImageDraw.Draw(layer)
 q.rounded_rectangle((164,100,193,360),12,fill='#b86b32',outline='#4c2548',width=6)
 q.polygon([(49,119),(84,64),(180,42),(271,65),(310,119),(219,91),(145,92)],fill='#63ddf5',outline='#392451',width=6)
 q.line([(85,73),(180,54),(268,74)],fill='#d5ffff',width=7)
 layer=layer.rotate(angle,resample=Image.Resampling.BICUBIC,expand=True)
 im.paste(layer,(365-layer.width//2,374-layer.height//2),layer)
d=ImageDraw.Draw(im)
def label(x,y,t,n,fill):
 f=font(n)
 d.text((x+4,y+7),t,font=f,fill='#24173d',stroke_width=8,stroke_fill='#24173d')
 d.text((x,y),t,font=f,fill=fill,stroke_width=4,stroke_fill='#50234d')
label(55,35,'MINING CLANS',82,'#ffe45b')
label(60,125,'& PETS',54,'#88f6f0')
d.rounded_rectangle((59,625,590,686),18,fill='#562a83',outline='#ffcf55',width=4)
d.text((80,636),'MINE • HATCH • EXPLORE',font=font(31),fill='#fff5c3')
Path('assets').mkdir(exist_ok=True)
im.save('assets/MiningClans_Thumbnail.png')

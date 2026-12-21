"""Generate the editable model. No asset downloads."""
from math import sin,cos,pi,atan2
from random import Random
from xml.etree import ElementTree as X
from pathlib import Path
rng=Random(87)
root=X.Element('roblox',version='4')
def prop(p,t,k,v):
 n=X.SubElement(p,t,name=k)
 if type(v)==dict:
  for a,b in v.items():X.SubElement(n,a).text=str(round(b,6))
 else:n.text=str(v)
serial=0
def obj(parent,kind,name):
 global serial
 serial+=1
 o=X.SubElement(parent,'Item',{'class':kind,'referent':'RBX'+str(serial)})
 p=X.SubElement(o,'Properties')
 prop(p,'string','Name',name)
 return o,p
hub,_=obj(root,'Model','Plaza')
def group(n):
 global g
 g,_=obj(hub,'Model',n)
def part(n,x,y,z,w,h,d,c,mat=256,r=0,a=0,solid=True,fade=0,kind='Part'):
 o,p=obj(g,kind,n)
 prop(p,'bool','Anchored','true')
 if g.find('Properties/string').text.startswith(('Mercado_','Portal','Fuente')):
  for face in ['TopSurface','BottomSurface']:prop(p,'token',face,0)
 prop(p,'bool','CanCollide',str(solid).lower())
 prop(p,'bool','CanQuery',str(solid).lower())
 prop(p,'bool','CanTouch','false')
 prop(p,'float','Transparency',fade)
 prop(p,'Vector3','size',dict(zip('XYZ',[w,h,d])))
 prop(p,'Color3uint8','Color3uint8',4278190080+int(c,16))
 prop(p,'token','Material',mat)
 prop(p,'CoordinateFrame','CFrame',dict(zip(['X','Y','Z']+['R%d%d'%(i,j) for i in range(3) for j in range(3)],[x,y,z,cos(a)*cos(r),-cos(a)*sin(r),sin(a),sin(r),cos(r),0,-sin(a)*cos(r),sin(a)*sin(r),cos(a)])))
 return o
wood='935337';dark='462f3a';gold='f9b843';rock='635877';glow='ffcf72'
def lamp(x,z):
 part('Poste',x,2,z,.65,4,.65,wood,512)
 for y,s,h,c in [(4,1.5,.4,dark),(4.9,1,1.5,glow),(5.7,1.6,.4,dark),(6,1,.3,gold)]:
  o=part('Luz',x,y,z,s,h,s,c,288 if c==glow else 256)
  if c==glow:
   _,p=obj(o,'PointLight','Brasa');prop(p,'float','Range',13);prop(p,'float','Brightness',1.25);prop(p,'Color3','Color',dict(R=1,G=.63,B=.28))
def crystal(x,y,z,c,h=5):
 for i in [-1,0,1]:
  size=h*(1-.35*abs(i))
  part('Prisma',x+i*h*.34,y+size*.43,z+abs(i),size*.42,size,size*.42,c,528,-i*.38,.55,False)
  part('Punta',x+i*h*.48,y+size*.93,z+abs(i),size*.3,size*.3,size*.3,c,288,.785,.55,False)
group('Valle de los mineros')
part('Pradera',0,-3,0,740,6,720,'75C250',1280)
part('Plaza mayor',0,.02,3,121,.26,124,'d9b786',800)
part('Paseo',0,.05,89,28,.25,62,'eccb97',800)
for i in [-1,1]:
 part('Muro',i*289,21,0,2,70,548,rock,256,fade=1)
 part('Muro',0,21,i*271,584,70,2,rock,256,fade=1)
 part('Paseo',i*89,.05,15,58,.28,24,'eac992',800)
 part('Sendero',i*82,.03,-26,14,.26,94,'dab182',800)
for x in range(-5,6):
 for z in range(-5,6):
  col=rng.choice(['f4d8ac','efd2a7','e9c99b','f2d5a5']) if x*x+z*z<23 or abs(x)<2 else rng.choice(['e8be90','e2b37e','efca96'])
  part('Adoquín',x*10.9,.13,z*11+3,10.84,.22,10.93,col,800)
for i in range(32):
 a=i*pi/16
 for rad,c in [(14,'bb7855'),(13.2,'fff2be')]:
  part('Rosa de los vientos',rad*cos(a),.253,12+rad*sin(a),.68,.04,rad*.197,c,256,0,-a,False)
for j in range(4):
 part('Brújula',0,.27,12,2,.07,17 if j%2==0 else 13,'EAA341',256,0,j*pi/4,False)
part('Centro',0,.32,12,5,.05,5,'ffe79b',256,0,.785,False)
part('Inicio',0,.32,19,10,.16,8,gold,fade=1,kind='SpawnLocation')
def tree(x,z,h,s):
 part('Cedro',x,h*.37,z,s*.34,h*.74,s*.33,wood,512)
 for j in range(3):
  part('Follaje',x,h*.58+j*h*.23,z,s*(2.1-.44*j),h*.39,s*(2.1-.44*j),['247756','41AB57','99DB4B'][j],256,0,.45*j)
group('Sierra escalonada')
for side in [-1,1]:
 for j in range(-12,13):
  for axis in [0,1]:
   x,z=(j*24,side*268) if axis==0 else (side*286,j*22)
   h=rng.randint(27,65)
   for ring in range(3):
    size=h+ring*13
    xx=x+(side*ring*17 if axis else 0)
    zz=z+(0 if axis else side*ring*17)
    part('Acantilado',xx,size/2-5,zz,32,size,32,['986858','745770','625779'][ring],832,0,.1*sin(j))
    part('Cornisa',xx,size-5,zz,33,3,33,['74c543','4baa56','388c68'][ring],1280,0,.1*sin(j))
   if j%3==0:tree(x,h*0+z,49,9)
for i in range(46):
 a=i*pi/23
 r=rng.randint(135,226)
 x,z=r*cos(a)*1.12,r*sin(a)
 if abs(z-15)<18 or abs(x)<20 or abs(z)>126 or abs(abs(x)-112)<19:continue
 tree(x,z,rng.randint(14,32),rng.randint(5,9))
 if i%2==0:crystal(x-6,0,z+4,rng.choice(['5FF7E0','FF7ACF','A473FF']),7)
group('Cascadas de turquesa')
for side in [-1,1]:
 x=side*69
 part('Peña',x,13,-95,46,26,38,'86647D',832)
 part('Cima',x,26,-95,47,3,39,'74CD46',1280)
 for j in [-1,0,1]:
  part('Cascada',x+j*5,14,-75.5+j%2,5.1,28,2,['51CBFF','39B5FA','80E2FF'][j+1],256,fade=.12,solid=False)
  part('Reflejo',x+j*5+1,19,-73.3,.5,16,1,'BEFAFF',288,solid=False)
 part('Estanque',x,.26,-70,34,.5,17,'42CEFC',256,solid=False)
 for j in range(14):part('Espuma',x+rng.uniform(-9,9),1,-73+rng.random()*4,3,1.8,3,'CCFAFF',256,.21,j,False)
 tree(x+side*25,-73,28,8)
 crystal(x-side*14,0,-64,'57f2ff',8)
for i in range(-3,4):
 x=i*22
 h=10+2*abs(i)
 part('Afloramiento',x,h/2,-86,26,h,22,'765873',832,0,i*.06)
 part('Hierba',x,h,-86,26.8,2,23,'78c849',1280,0,i*.06)
 if abs(i)>1:crystal(x,h,-83,['FFB645','BB76FF','55e7ed'][i%3],7)
from landmarks import landmarks
landmarks(group, part, obj, prop)
# All buildings face the central square. Coordinates are local to the counter.
def localpart(n,x,y,z,w,h,d,c,mat=256,r=0,a=0,solid=True,fade=0):
 return part(n,bx+x*cos(yaw)+z*sin(yaw),y,bz-x*sin(yaw)+z*cos(yaw),w,h,d,c,mat,r,yaw+a,solid,fade)
B=localpart
def disc(n,x,y,z,r,c,depth=.5):
 for j in range(4): B(n,x,y,z,r*1.86,r*.76,depth,c,256,pi*j/4,solid=False)
def pick(x,y,z,s,c,flip=1):
 B('Mango',x,y,z,.42*s,3.8*s,.38*s,'9b5126',512,-.69*flip,solid=False)
 B('Empuñadura',x-.75*s*flip,y-.92*s,z,.55*s,1.31*s,.48*s,'593648',256,-.69*flip,solid=False)
 for side in [-1,1]:
  B('Hoja',x+(.91+side*.77)*s*flip,y+(1-side*.66)*s,z+.13*s,2.1*s,.54*s,.6*s,c,256,(-.7-side*.24)*flip,solid=False)
 B('Engarce',x+.94*s*flip,y+1.05*s,z+.28*s,.76*s,.8*s,.73*s,'fff4ac',256,-.75*flip,solid=False)
def egg(x,y,z,s,c):
 for j,w in enumerate([1.54,2.1,2.37,2.17,1.78,1.16,.65]):
  for a in [0,.785]:B('Huevo',x,y+s*(j*.48+.24),z,s*w,s*.5,s*w,'FFDB45' if j==2 else c,256,0,a,False)
 B('Gema',x,y+1.26*s,z+s*1.26,.68*s,.68*s,.21*s,'FFF6C1',288,.785,solid=False)
for name,bx,bz,c,trim in [
 ('Sell',36,17,'265EBB','FFB424'),('Shop',59,7,'099A82','17DEEF'),
 ('Egg',-36,17,'AF40DA','FF9CD9'),('Fuse',-59,7,'692ADB','BC82FF'),
 ('Party',-49,49,'188E72','59ECAF'),('Map',49,49,'305B9C','58CDFF'),
 ('Rebirth',-25,78,'8E37BA','FF7CCC'),('Gallery',25,78,'B65626','FFE950')]:
 group('Mercado_'+name)
 yaw=atan2(-bx,(34 if name in ["Sell","Egg"] else 13)-bz)
 B('Tarima',0,.46,0,23,.64,13,'B06E43',512)
 B('Escalón',0,.32,7,18,.48,2,'D39353',512)
 if name not in ['Egg','Sell']:B('Fondo',0,5.56,-4,20,10,1,'654044',512)
 for j in [-1,1]:
  B('Columna',j*9.5,6,3,1.23,11,1.35,dark,512)
  for y in [1.3,9.5]:B('Remate',j*9.5,y,3,1.65,1.2,1.65,trim)
  if name not in ['Egg','Sell']:B('Pared',j*9.5,5,-.9,1.1,10,7,wood,512)
  B('Lámpara',j*8,7.65,3,1,1.8,1,'fff1ac',288)
  B('Cadena',j*8,9.1,3,.18,2,.18,dark,512)
 B('Mostrador',0,2,3.8,17,3.1,2.9,c)
 for j in range(-4,5):B('Listón',j*1.86,2,5.28,1.76,2.6,.18,wood if j%2 else 'AA6540',512)
 B('Encimera',0,3.6,3.8,18,.52,3.3,'FCBD73',512)
 if name!='Egg':B('Cornisa',0,10.4,.15,22,1,12,dark,512)
 if name=='Egg':
  for j in range(16):
   a=j*pi/8
   color='BA55E8' if j%2==0 else 'FFF0CA'
   for k in range(5):
    r=10.6-k*2.32
    B('Lona',r*cos(a),10.85+k*.95,r*sin(a),2.65,.53,r*.403+.59,color,256,-.39,-a,False)
   B('Fleco',11.68*cos(a),9.83,11.68*sin(a),.44,1.02,4.52,color,256,0,-a,False)
  B('Aguja',0,15.9,0,.4,3,.4,gold)
  B('Veleta',1.72,16.75,0,3.2,1.56,.29,trim)
 elif name in ['Shop','Sell']:
  for j in range(-5,6):
   stripe=c if j%2==0 else 'FFF2CF'
   B('Toldo',j*2,11,.25,2,.76,12,stripe)
   B('Faldón',j*2,10.1,6.25,2,1.65,.42,stripe)
   B('Pestaña',j*2,9.36,6.25,1.43,.57,.45,stripe)
 else:
  for j in range(4):B('Tejado',0,11+j*.95,0,23-j*2.7,1.02,13-j*2,trim if j==0 else c)
 if name in ['Egg','Sell']:
  B('Marco',0,2,5.51,10.6,2.46,.33,dark,512)
  B('Sign_'+name,0,2,5.76,10,2,.19,c,256,solid=False)
  for side in [-1,1]:
   for y in (6.6,8.7):B('Forja',side*8,y,3,1.63,.32,1.63,dark)
   for j in (-1,1):B('Arista',side*8+j*.61,7.65,3.6,.15,2,.15,dark)
   B('Viga',side*9.5,5.6,-3,1,10,1,wood,512)
 else:
  B('Marco',0,12.95,4,17.4,3.94,1,dark,512)
  B('Sign_'+name,0,12.95,4.59,16.7,3.32,.3,c,256,solid=False)
  for side in [-1,1]:
   B('Tachuela',side*7.7,12.95,4.83,.5,.5,.22,'FFFF9B',288,.785,solid=False)
 if name=='Shop':
  B('Panel',0,6.5,-3.3,16,7,.6,'1B335D')
  for j,col in enumerate(['F1F6FF','FFCC32','E780FF','39F9FF']):
   x=-6+j*4
   B('Vitrina',x,6.45,-2.62,3.8,5.4,.6,'354F8C')
   pick(x-.35,6.2,-2.1,.95,col)
   B('Luz',x,4.22,-1.7,3,.23,1.14,col,288)
  for j,col in [(-5,'F18D35'),(5,'89C9FF')]:
   B('Mochila',j,5.3,3.9,2.54,2.94,1.7,col)
   B('Bolsillo',j,4.93,4.87,2,.99,.42,dark)
   B('Hebilla',j,5.64,5,.69,.66,.28,gold)
  pick(-1.3,18.75,2,2.42,'53EBFF')
  pick(1.3,18.75,2.2,2.42,'F2BB3D',-1)
 elif name=='Sell':
  for j,col in enumerate(['FFBF28','39DFFF','BD68FF','FF454F']):
   x=(j-1.5)*4.12
   B('Caja',x,4.18,3.85,3.92,.76,3,wood,512)
   for side in (-1,1):
    B('Refuerzo',x+side*1.67,4.18,5.39,.27,.87,.19,trim)
   for k in range(6):
    B('Pepita',x+(k%3-1)*1.03,4.94+.34*(k%3==1),3.29+k//3,1.08,1.38,1.07,col,528,.65+k*.08,.5,False)
  B('Vagoneta',11,2.4,8,6,2.54,4,wood,512)
  for y in (1.3,3.7):B('Acero',11,y,8,6.35,.37,4.34,'52516D',1088)
  for side in (-1,1):
   disc('Rueda',11+side*1.8,1.3,10.3,1.15,dark)
   disc('Eje',11+side*1.8,1.3,10.6,.55,'B9CFDD')
  for k in range(7):
   B('Turquesa',11+(k-3)*.65,4.15+sin(k*2)*.44,8+cos(k),1.25,2.4,1.23,'46DFFF',528,(3-k)*.25,.4,False)
  for j in range(16):
   a=j*pi/8
   B('Zona de venta',5*cos(a),.34,10+5*sin(a),.45,.16,2.06,'FFDF31',288,0,-a,False)
 elif name=='Egg':
  for j in range(3):
   B('Pedestal',0,2+j*.82,-.28,6-j*.45,1.3,6-j*.45,trim if j==2 else c,288 if j==2 else 256,0,.73)
  egg(0,4.53,1.3,1.65,'FF94C7')
  for j,col in enumerate(['8BD5FF','FC70BA','FFB128','A178FC']):egg((j-1.5)*4,3.88,4.2,.72,col)
  for side in [-1,1]:
   B('Mástil',side*15,4,2,.38,8,.38,wood,512)
   B('Cuerda',side*12.5,8.43,2,6,.16,.16,dark,512,-side*.24)
   for j in range(3):
    B('Banderín',side*(10.8+j*1.6),7.83-j*.39,2,1.24,2.1,.19,c if j%2 else trim,256,solid=False)
 elif name=='Fuse':
  for j in [-1,1]:
   B('Vasija',j*5,6,3,3.65,4.5,3.65,'B8FFFF',256,0,.785,False,.45)
   for y in [4.1,8.35]:B('Bobina',j*5,y,3,4,.65,4,trim,256,0,.785)
   B('Núcleo',j*5,6,3,2,2,2,'EF59FF',288,.785,0,False)
   B('Conductor',j*2.2,6,3,4,.5,.5,'B0FFFF',288,solid=False)
  B('Resultado',0,18,1,5,5,5,'CA76FF',256,.785)
 elif name=='Gallery':
  for j,h in [(-1,2.4),(0,4),(1,1.8)]:
   B('Podio',j*4,3.9+h/2,4,3,h,2,trim)
  for y,w in [(15,6),(16,2),(17,2),(18,5),(19,7),(20,8)]:B('Copa',0,y,1,w,1.1,w*.5,gold)
 elif name=='Map':
  B('Cartografía',0,6.6,3,12,5,.52,'FFE3A0')
  for j in range(6):B('Ruta',j*1.4-4,6.5+sin(j),3.7,1.1,.42,.3,c,256,.46*cos(j),solid=False)
  disc('Brújula',0,18,1,3.5,'F9DEAA')
  B('Aguja',0,18,1.5,.9,5,.65,'FF5242',256,.52)
 elif name=='Rebirth':
  for i in range(12):
   a=i*pi/6
   B('Aura',4*cos(a),18+4*sin(a),1,.7,2.2,.5,trim,288,a,solid=False)
  B('Ópalo',0,18,1,3.5,3.5,3.5,'FF78D2',256,.785)
  for j in [-1,0,1]:B('Ópalo',j*4,5.8,3,2.4,2.4,2.4,'ED99FF',256,.785)
 else:
  for j in [-1,0,1]:
   B('Estandarte',j*5,7,1,3.5,6,.45,trim)
   B('Escudo',j*5,7,1.4,1.8,1.8,.4,gold,256,.785)
   disc('Cabeza',j*3.4,18-abs(j),1,1.7,'FFD664')
   B('Equipo',j*3.4,15-abs(j),1,3,2,1,trim)
 B(name,0,3,7,2,3,2,c,solid=False,fade=1)
group('Jardines y paseo')
for side in [-1,1]:
 for x,z in [(31,-31),(52,-18),(70,13),(68,36),(25,40),(15,68),(88,72)]:
  x*=side
  part('Jardinera',x,.97,z,9,1.65,7,'A47960',512)
  part('Seto',x,2,z,9.4,1.7,7.5,'57BB50',1280)
  for j in range(6):part('Flor',x+rng.uniform(-4,4),3,z+rng.uniform(-3,3),.86,.8,.86,rng.choice(['FFF669','FF6EAE','FFF4DF']),256,.4,j,False)
  lamp(x+side*6,z)
 for x,z in [(80,-38),(75,-17),(69,55),(67,32),(39,75),(85,33)]:tree(side*x,z,19,6)
 for x,z in [(16,48),(42,37),(70,23),(95,23),(28,-39),(38,-30)]:
  x*=side
  part('Banco',x,1.6,z,7,.5,2.5,wood,512)
  part('Respaldo',x,2.65,z+1,7,2,.5,'b3744f',512)
  for j in [-1,1]:part('Pata',x+2.6*j,.8,z,.56,1.6,2,dark,512)
 for j in range(3):crystal(side*(25+j*4),0,54+j*1.5,['60DFFF','EB7BFF','FFA23A'][j],4+j)
# The eight inhabited galleries are inserted by Sessions behind these frames.
for side in [-1,1]:
 group('Avenida norte' if side<0 else 'Avenida sur')
 part('Paseo de los mineros',0,.04,side*145,424,.25,26,'e6c087',800)
 for x in [-112,112]:
  part('Avenida',x,.08,side*72,24,.24,144,'e8c690',800)
  for z in [46,95,124]:
   lamp(x+15,side*z)
   tree(x-18,side*z,20,7)
 for k,x in enumerate([-156,-52,52,156]):
  i=k+(1 if side<0 else 5)
  group('Mirador '+str(i))
  z=side*205
  c=['FFBF37','D984FF','FF6E40','57E6FF'][k]
  part('Terraza',x,.15,side*165,68,.4,22,'A97B65',512)
  part('Andén',x,.41,side*166,21,.14,18,'e3b274',512)
  part('Marquesina',x,25,side*174,66,5,6,dark,512)
  part('Franja',x,22.4,side*174,67,.7,6.4,c,288,solid=False)
  part('Cartel'+str(i),x,25,side*170.8,46,5.6,1,'203350',256,a=pi if side>0 else 0,solid=False)
  part('Base',x,-.29,z,60,.55,60,'736179',832)
  part('Fondo',x,12,z+side*32,68,26,4,'52425e',832)
  for j in [-1,1]:
   part('Machón',x+j*31,12,side*174,5,25,6,wood,512)
   part('Franja',x+j*30,11,side*170.8,.6,19,.4,c,288,solid=False)
   part('Roca',x+j*35,12,z,9,25,60,'84667a',832)
   part('Hierba',x+j*35,25,z,10,2,61,'66BB45',1280)
   crystal(x+j*35,26,side*181,c,8)
   lamp(x+j*20,side*160)
   tree(x+j*42,side*163,24,7)
  for t in range(4):
   part('Banda',x,.51,side*(159+4*t),15,.06,.22,c,288,solid=False)
for side in [-1,1]:
 group('Bosque de geodas')
 part('Camino',side*168,.02,15,114,.25,23,'ebc48a',800)
 for z in range(-130,131,32):
  tree(side*rng.randint(212,250),z,34,10)
  crystal(side*rng.randint(219,245),0,z+8,rng.choice(['55D5FF','EB78FF','FFE066']),10)
 for j in [-1,1]:
  part('Lago',side*185,.08,j*73,67,.25,58,'40CDF4',256,solid=False)
  for i in range(9):part('Pasarela',side*185,.35,j*(45+7*i),12,.6,6.9,'D79862',512)
Path('world').mkdir(exist_ok=True)
X.ElementTree(root).write('world/Plaza.rbxmx',encoding='utf-8')

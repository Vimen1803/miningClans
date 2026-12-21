"""Hand-built focal points for the valley, in editable Studio parts."""
from math import sin, cos, atan2, hypot, pi
from random import Random


def landmarks(group, part, obj, prop):
    rng = Random(541)
    wood, iron, gold = '9B5835', '453342', 'FFB633'
    cream, grass, slate = 'FFF2BB', '84C343', '656181'
    stone = ['B5A694','938998','847F8F','A89A94']
    def block(n,x,y,z,w,h,d,c,mat=256,r=0,a=0,solid=False,fade=0):
        return part(n,x,y,z,w,h,d,c,mat,r,a,solid,fade)
    def glow(o, reach=13, power=1.1, color=(1,.59,.22)):
        _,p=obj(o,'PointLight','Brasa')
        prop(p,'float','Range',reach)
        prop(p,'float','Brightness',power)
        prop(p,'Color3','Color',dict(zip('RGB',color)))
    def beam(name,x,y,u,v,z,w,d,c,m=512):
        block(name,(x+u)/2,(y+v)/2,z,hypot(u-x,v-y)+.06,w,d,c,m,atan2(v-y,u-x))
    def lamp(x,y,z,s=1):
        for dy,w,h,c in [(0,2,.48,iron),(1.2,1.55,2,'FFE18D'),(2.33,2.18,.4,iron),(2.65,1.35,.4,wood),(3,.54,.42,gold)]:
            o=block('Farol',x,y+s*dy,z,w*s,h*s,w*s,c,288 if dy==1.2 else 256)
            if dy==1.2:glow(o)
        for side in (-1,1):
            block('Forja',x+side*.82*s,y+1.2*s,z+.74*s,.15*s,2.2*s,.18*s,iron)
    def shard(x,y,z,h,c,tilt=0,shine='FFD6FF'):
        # Diamond cross section, lit edge and a pointed cut.
        def at(u,v):
            return x+u*cos(tilt)-v*sin(tilt),y+u*sin(tilt)+v*cos(tilt)
        for u,v,w,l,d,col,ang in [(0,.38,.35,.72,.35,c,0),(0,.75,.256,.256,.256,c,pi/4),
                                    (-.13,.45,.028,.54,.04,shine,0),(0,.78,.19,.19,.19,shine,pi/4)]:
            a,b=at(u*h,v*h)
            block('Cuarzo',a,b,z+(.202*h if w==.028 else .069*h if w==.19 else 0),
                  w*h,l*h,d*h,col,288 if w==.028 else 528,tilt+ang,.2)
    def cluster(x,y,z,h,c,shine):
        for j in [-1,1,0]:
            shard(x+j*h*.23,y,z+abs(j)*.7,h*(1-abs(j)*.35),c,-.45*j,shine)
    def pine(x,y,z,h):
        block('Tronco',x,y+h*.24,z,h*.12,h*.52,h*.12,wood,512)
        for j in range(4):
            w=h*(.44-.103*j)
            block('Pino',x,y+h*(.38+.17*j),z,w,h*.23,w,['24614F','368153','63A33E','94C845'][j],1280,0,.7+j*.55)
    group('Fuente de cristal')
    z0=-7
    for i in range(28):
        t=i*pi/14
        for rad,y,w,h,d,col,mat in [(12,1,1.75,1.8,2.74,slate,800),(12,2,2,.5,2.81,stone[i%4],800),(5.5,1.47,11.3,.28,2.53,'26BCF6',256)]:
            block('Pileta',rad*cos(t),y,z0+rad*sin(t),w,h,d,col,mat,0,-t,rad==12)
        if i%7 not in (0,1,6):
            block('Seto',15*cos(t),1,z0+15*sin(t),2.6,1.7+rng.random(),3.4,'78B735' if i%2 else '90C741',1280,0,-t,True)
        if i%7 in (2,5):
            x,z=15*cos(t),z0+15*sin(t)
            block('Pedestal',x,1.9,z,2.4,3.8,2.4,'79718B',800,solid=True)
            block('Capitel',x,3.8,z,2.9,.55,2.9,'C0ADA2',800)
            lamp(x,4.2,z,.79)
    for i in range(10):
        t=i*pi/5
        block('Basalto',4*cos(t),3,z0+4*sin(t),4.6,5+rng.random(),4,stone[(i+2)%4],832,.08*sin(t),-t,True)
        if i%2==0:
            for j in [-1,0,1]:
                r=6.4+.22*cos(j+t)
                block('Cascada',r*cos(t)-j*sin(t),3.7,z0+r*sin(t)+j*cos(t),.67,4.48,1.1,['35ACFC','71DBFF','32BFFF'][j+1],256,0,-t,False,.13)
                block('Espuma',7.1*cos(t)-j*sin(t),1.75,z0+7.1*sin(t)+j*cos(t),1.54,.56,1.34,'AAFAFF',256,.3,j)
    block('Manantial',0,5.63,z0,10,.4,10,'50D7FF',256,0,.68)
    for i in range(13):
        t=i*2.4
        block('Pepita',3.3*cos(t),6.1+rng.random(),z0+3*sin(t),2.1,2.7,2,['FFC434','FFE466','EE902A'][i%3],528,.7,t)
    # Monument. Handle points up and right. The forged blade bends at both ends.
    beam('Mango',-3.4,6,3,17,z0,1.29,1.5,wood)
    beam('Empuñadura',-3.5,5.9,-1.7,9,z0,1.64,1.72,'51333B')
    for f in [0,.28,.84,1.05]:
        block('Abrazadera',-3.4+6.4*f,6+11*f,z0,1.97,.79,1.95,gold,528,-.53)
    for j in range(-5,6):
        def blade(k):
            return 3+1.24*k-.054*k*k,17-.68*k-.097*k*k
        beam('Acero',*blade(j-.5),*blade(j+.5),z0,2.1-abs(j)*.32,1.72,'E3F4FF',1088)
        beam('Filo',*blade(j-.5),*blade(j+.5),z0+.91,.42, .22,'B6CCEA',528)
    block('Engarce',3,17,z0,2.8,3.2,2.52,gold,528,-.5)
    block('Remache',3,17,z0+1.37,1.02,1.02,.36,cream,528,.26)
    cluster(0,1.7,z0+10,3.5,'A457FF','FFE4FF')
    for j in [-1,1]:
        for x0,x1,z in [(25,33,-36),(53,60,-27),(6,12,-40)]:
            for x in [x0,x1]:
                block('Poste',j*x,1.8,z,.8,3.6,.8,wood,512,solid=True)
            for y in (1.1,2.7):block('Cerca',j*(x0+x1)/2,y,z,x1-x0,.55,.57,wood,512)
        for x,z,h in [(28,-39,10),(61,-30,19),(66,-48,26),(70,-42,13),(69,-8,24),(25,32,12)]:
            pine(x*j,0,z,h)
    for i,(x,z,c,base,light) in enumerate([
            (-48,-46,'6EDCFF','706875','D2FBFF'),(-17,-59,'C466FF','5A357F','FFD6FF'),
            (17,-59,'FF6018','532F3D','FFD852'),(48,-46,'616FFF','302657','7DEEFF')]):
        group('Portal'+str(i+1))
        # Radial flagstone paths, with low flowerbeds in between.
        dx,dz=x*.73,z+23
        length=hypot(dx,dz)
        angle=atan2(dx,dz)
        for k in range(7):
            for side in (-1,0,1):
                u=side*4.05
                block('Senda',x-dx*k/7+u*cos(angle),.27,z+10-dz*k/7-u*sin(angle),4,.07,length/7-.08,
                      ['E9CCAC','FFE3BC','F6D3AB'][(k+side)%3],800,0,angle)

        # The threshold opens into a walkable gallery with its own silhouette.
        block('Fondo',x,8,z-10,17,17,.6,base,800,solid=True)
        for j in range(6):
            block('Horizonte',x,1.25+j*2.35,z-9.57,15,2.4,.15,c,288,fade=.21+j*.135)
        for j in range(3):
            depth=z-1-j*3.1
            for side in (-1,1):
                block('Galería',x+side*7.9,4,depth,2,8,3.3,base,800,solid=True)
                if j==1:lamp(x+side*6.37,3.3,depth,.63)
            for k in range(9):
                t=k*pi/8
                block('Bóveda',x+8*cos(t),8+8*sin(t),depth,2.4,3.25,3.3,base,800,t,solid=True)
        for j in range(-9,10):
            block('Paso',x,.26,z+j,14,.21,1.06,stone[j%4] if j>1 else base,800)
            for side in (-1,1):
                block('Guía',x+side*(4+.09*j),.39,z+j,.29,.12,1.06,c,288,0,side*.09)
        glow(block('Umbral',x,.42,z-8,11,.16,.63,light,288),16,2,tuple(int(c[j:j+2],16)/255 for j in [0,2,4]))
        for j in range(15):
            a=pi*j/14
            col=stone[j%4] if i==0 else [base,'8051A7' if i==1 else '56374B' if i==2 else '493A79'][j%2]
            block('Dovela',x+9.4*cos(a),8.1+9.4*sin(a),z+1,4.2,2.15,6,col,800,a,solid=True)
            block('Arco interior',x+7.3*cos(a),8.1+7.3*sin(a),z+4.03,.29,1.72,.38,c,288,a)
        for side in [-1,1]:
            for j in range(4):
                block('Pilar',x+side*9.5,1+j*2,z+1,4.2,1.98,6,stone[j] if i==0 else base,800,solid=True)
            for j in range(3):
                block('Contrafuerte',x+side*10.4,.85+1.7*j,z+5.4,6-j*.66,1.65,5-j*.37,stone[j] if i==0 else base,800,solid=True)
            if i==0:
                lamp(x+side*10,5.3,z+5.8,1.32)
                pine(x+side*12.7,1,z+2,12)
            else:
                cluster(x+side*10,5.21,z+5.6,6.7,'4DE3FF' if i==3 else c,light)
            for j in range(5):
                h=11+j*1.5+rng.random()*4
                block('Risco',x+side*(14-j*.87),h/2,z-3-j,6,h,8,base,832,side*.1,j*.17,True)
                if i==0:block('Musgo',x+side*(14-j*.87),h,z-3-j,6.4,1.3,8.2,grass,1280,side*.1,j*.17)
        for j in range(3):
            block("Luz de fondo",x,1.3+j*1.35,z-9.3+j*.024,14.4-j*3.1,2.7,.3,light,288,fade=.45+.16*j)
        for side in (-1,1):
            for j in range(4):
                block("Estalagmita",x+side*(6-j*1.24),1.2,z-8,1.4,9-j*2,1,c,528,side*.17,.7)
        for j in range(16):
            block('Chispa',x+rng.uniform(-6,6),rng.uniform(1,11),z+rng.uniform(-7,1),.16,.22,.16,light,288,.7)
        block('Mine'+str(i+1),x,4,z+6,3,5,3,c,256,fade=1)
        if i==0:
            # Wooden trestle and ore cart silhouetted over the stone entrance.
            for j in range(7):
                a=x-24+j*6
                h=19-max(0,3-j)**2
                block('Viga',a,(h+17)/2 if 2<j<6 else h/2,z-2,1,h-17 if 2<j<6 else h,1,wood,512)
                beam('Tornapunta',a,h-8,a+6,h-1,z-2,.66,.76,wood) if j not in (3,4,5) else None
                beam('Carril',a,h,a+6,19-max(0,2-j)**2,z-2,1,4,wood)
            for side in [-1,1]:
                block('Torre',x-8+side*4,24,z-2,1.1,12,1.1,wood,512)
                beam('Aspa',x-8+side*4,19,x-8-side*4,28,z-2,.7,.7,wood)
                block('Eje',x+3+side*1.9,20,z,1.7,1.7,1.5,iron,1088,.72)
            block('Tejado',x-8,30,z-2,12,1.7,8,wood,512)
            block('Vagoneta',x+3,22,z-1,7,3,4,wood,512)
            block('Acero',x+3,23.5,z-1,7.6,.6,4.6,iron,1088)
            for j in range(5):block('Oro',x+1+j,24+rng.random(),z-1,1.6,1.3,1.7,gold,528,.6)
        elif i==1:
            for j in range(-3,4):
                shard(x+j*3,18-abs(j)*1.95,z+2,14-abs(j)*1.68,c,-j*.21,light)
        elif i==2:
            for j in range(7):
                r=18-j*1.9
                for k in range(8):
                    a=pi*k/4
                    block('Volcán',x+r*cos(a),3+j*5.45,z-29+r*.55*sin(a),r*.69,7,r*.83,'4D3948' if k%2 else '653B46',832,0,-a,True)
                for side in [-1,1]:
                    block('Lava',x+side*(r+.6+sin(j)*1.22),3+j*5.45,z+2-j*4.5,1.45,7.55,3.8,'FF5B0A',288,side*.35)
            block('Cráter',x,39,z-29,13,1.8,12,'FF7311',288)
            for j in range(6):
                block('Humo',x+sin(j)*2+j*.64,42+j*2,z-29,6+j,4+j*.48,6+j,'584254',256,.35*j,.7,False,.21+.095*j)
            for side in [-1,1]:
                for j in range(6):
                    block('Colada',x+side*(11-j*1.3),.38,z+7+j*2,1.47,.15,2.6,'FF7825',288,0,-side*.56)
        else:
            for arm in range(3):
                for j in range(19):
                    t=.28*j+arm*2*pi/3
                    r=.33+j*.36
                    block('Galaxia',x+r*cos(t),7.3+r*sin(t),z-6.64,.68,.39+r*.28,.23,light if j<8 else '945FFF',288,t-.21)
            for j in range(30):
                t=j*pi/15
                block('Órbita',x+14*cos(t),15+3*sin(t)+3*cos(t),z+1+4*sin(t),3.1,.35,.39,gold,528,.2+.21*cos(t),-.28*cos(t))
            for j in range(4):
                block('Estrella',x,19,z+4,1.28,12 if j%2==0 else 8,1,gold,528,j*pi/4)
            block('Norte',x,19,z+4.8,3,3,1,cream,288,pi/4)
        # Broken ledges, coloured glints and a luminous throat.
        for side in (-1,1):
            for k in range(4):
                block('Gema',x+side*(11.7-k*.77),6.8+3*k,z+4.23,1.25,1.58,.95,light if k%2 else c,528,pi/4)
            if i==2:
                for k in range(9):
                    block('Magma',x+side*(12-k*.82+sin(k*.94)),13+k*2.7,z+3.1-k*3.2,.74,3.43,2.68,'FF701C',288,side*.36)
    group('Cumbres suspendidas')
    for x,y,z in [(-92,48,-90),(-34,44,-112),(0,56,-145),(63,52,-125),(108,39,-60)]:
        for i in range(4):
            block('Islote',x,y-i*3,z,16-i*4,4,16-i*4,slate if i else grass,832 if i else 1280,0,.7+i*.23)
        pine(x-2,y+2,z,12)
        shard(x+4,y+1,z,6,'B480FF')

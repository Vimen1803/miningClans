// Render the shop family from layered vectors inspired by src/client/Icons.luau.
// From repo root: npm install --prefix .bin/shop-art @fontsource/fredoka@5.3.1 @resvg/resvg-js@2.6.2 opentype.js@1.3.4
// node tools/shop-icons.cjs
const fs = require('node:fs')
const path = require('node:path')
const root = path.join(__dirname,'..')
const deps = path.join(root,'.bin','shop-art','node_modules')
const {Resvg} = require(path.join(deps,'@resvg/resvg-js'))
const font = require(path.join(deps,'opentype.js')).loadSync(path.join(deps,'@fontsource/fredoka/files/fredoka-latin-700-normal.woff'))
const out = path.join(root,'assets','shop')
fs.mkdirSync(out,{recursive:true})
const ink='#160f38', white='#fff', gold='url(#gold)', ice='url(#ice)', metal='url(#metal)', amber='#ff9f13'
const g=(t,body,attrs='')=>'<g transform="'+t+'" '+attrs+'>'+body+'</g>'
const at=(x,y,s,a,b)=>g('translate('+x+' '+y+') rotate('+a+') scale('+s+')',b)
const shape=(d,fill=white,sw=0,st=ink)=>'<path d="'+d+'" fill="'+fill+'" stroke="'+st+'" stroke-width="'+sw+'"/>'
const line=(d,sw=8,c=white)=>shape(d,'none',sw,c)
const ellipse=(x,y,w,h,c,sw=0,st=ink)=>'<ellipse cx="'+x+'" cy="'+y+'" rx="'+w+'" ry="'+h+'" fill="'+c+'" stroke="'+st+'" stroke-width="'+sw+'"/>'
const dot=(x,y,r,c=white,sw=0,st=ink)=>ellipse(x,y,r,r,c,sw,st)
const box=(x,y,w,h,r,c,sw=0)=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+r+'" fill="'+c+'" stroke="'+ink+'" stroke-width="'+sw+'"/>'
const many=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join('')
const pair=b=>b+g('scale(-1 1)',b)
function grad(id,colors,radial=false){
 const tag=radial?'radialGradient':'linearGradient'
 return '<'+tag+' id="'+id+'" '+(radial?'cx=".5" cy=".43" r=".65"':'x1=".2" y1="0" x2=".32" y2="1"')+'>'+colors.split(' ').map((c,i,a)=>'<stop offset="'+i/(a.length-1)+'" stop-color="#'+c+'"/>').join('')+'</'+tag+'>'
}
const sparkle=(x,y,r,c=white)=>at(x,y,r/25,8,shape('M0 -29 Q4 -5 22 0 Q4 4 0 29 Q-4 4 -22 0 Q-4 -5 0 -29',c))
const star=(x,y,s,c=gold)=>at(x,y,s,0,shape('M0 -44 L13 -16 44 -12 21 9 27 39 0 24 -27 39 -21 9 -44 -12 -13 -16Z',c,7))
const crystal=(x,y,s,a=0,c=ice)=>at(x,y,s,a,shape('M0 -64 L29 -20 23 32 0 59 -26 29 -30 -19Z',c,7)+shape('M0 -64 L2 -12 -30 -19Z','#fff9')+shape('M2 -12 L29 -20 23 32 0 59Z','#44046855')+line('M-29 -19 L2 -12 29 -20 M2 -12 L0 50',3,'#fff9'))
const hues={
 sun:'fff281 ffab16 e3480c 8c1248',blue:'acffff 19dfff 006bed 17189c',aqua:'d7ffec 00eec8 038198 112562',
 pink:'ffe9b6 ff8bd6 fc259e 7413bc',violet:'ffc7ff c483ff 8431f5 331289',fire:'ffeb7f ff8114 e9293d 75023c',
 night:'8ffffd 6088ff 4831d7 180e61',lime:'ffff90 b4fb1c 12b964 04535a',plum:'ffaaff f04cc4 9025c1 370b72',
 royal:'fff198 ffcc25 ff734a c32183'
}
const gradients=grad('gold','ffffeb fff676 ffc011 ff8502 e45208')+grad('metal','ffffff d3f7ff 77b3fe 40518e')+
 grad('ice','ffffff 90ffff 17d9ff 0670ff')+grad('rose','fff8fa ffaccf ff58ae c2207c')+grad('amethyst','ffeaff d587ff 9e48fa 5305af')+
 grad('lava','fffd69 ff9846 ff3615 9d0051')+grad('mint','e3fff4 41ffd2 00e6af 008986')+grad('mid','5d6fa9 303067 180e41')+grad('text','ffffff ffffff e4ffff 86dafa')
const gemColor='url(#amethyst)',pink='url(#rose)',lava='url(#lava)',dark='url(#mid)'
function badge(bg,body){
 const beams=many(18,i=>g('rotate('+(20*i+8)+' 256 234)',shape('M256 234 L204 -179 284 -175Z','#ffffff30')))
 const specks=many(32,i=>at(256,256,1,137*i,box(0,-(150+(i*29)%90),5+i%10,5+i%10,2,'#ffffff8a')))
 return '<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512" stroke-linecap="round" stroke-linejoin="round"><defs>'+
 gradients+grad('bg',hues[bg],true)+'<clipPath id="crop"><circle cx="256" cy="256" r="248"/></clipPath></defs>'+
 box(0,0,512,512,0,'url(#bg)')+beams+specks+dot(256,256,248,'none',16,ink)+dot(256,256,236,'none',8,'#fff9')+
 '<g clip-path="url(#crop)">'+g('translate(0 11)',body,'opacity=".32"')+body+sparkle(87,143,17)+sparkle(400,110,23)+sparkle(432,150,9)+sparkle(84,358,16)+sparkle(421,358,11)+'</g></svg>'
}
// Convert the game's rounded display type to paths so numerals cannot substitute fonts.
function caption(str,x=256,y=386,w=299,h=92,c='url(#text)'){
 const p=font.getPath(str,0,0,120), b=p.getBoundingBox()
 const sy=Math.min(h/(b.y2-b.y1), w/(b.x2-b.x1)*1.12),sx=Math.min(sy,w/(b.x2-b.x1))
 const d=p.toPathData(2)
 return at(x,y,1,-4,g('scale('+sx+' '+sy+') translate('+(-(b.x1+b.x2)/2)+' '+(-(b.y1+b.y2)/2)+')',
 g('translate(0 '+(9/sy)+')',shape(d,ink,23/sy))+shape(d,ink,23/sy)+shape(d,c)))
}
function coin(x,y,s=1,a=0){
 return at(x,y,s,a,ellipse(0,8,92,98,'#dc5c09',10)+many(6,i=>line('M'+(-62+i*24)+' 59v31',6,'#ffb517'))+
 dot(0,-5,92,gold,9)+dot(0,-5,70,'#dd6600',4,'#fff684')+dot(0,0,66,'#ffb508')+
 shape('M-61 20 Q-65 -60 8 -64 L43 -46Z','#ffd227')+shape('M0 -53 L44 -5 0 45 -44 -5Z','#fff68a',6,'#ee8000')+
 shape('M0 -53 L0 -5 -44 -5Z',white)+shape('M0 45 L0 -5 44 -5Z','#ffde2a')+
 line('M-76 -29 Q-63 -70 -21 -78',8)+sparkle(-56,-64,21))
}
function stack(x,y,n,s){
 return at(x,y,s,0,many(n,i=>at(0,-26*i,1,0,shape('M-76 -8 V11 C-69 49 69 49 76 11 V-8Z',gold,7)+ellipse(0,-9,76,26,'#ffef49',7)+ellipse(0,-8,56,17,'#ffac00')+line('M-49 14v10M-35 18v10',5,'#fffaca'))))
}
const chest=at(256,300,1,0,box(-151,-155,302,152,42,dark,12)+box(-132,-134,264,111,30,'#490c46',7)+box(-153,-55,306,134,25,'#b44914',12)+box(-155,-51,310,39,12,gold,9)+pair(box(102,-51,32,126,9,gold,7)+dot(118,-31,6,ink))+box(-34,-43,68,64,10,gold,8)+dot(0,-16,11,ink)+box(-6,-15,12,22,4,ink))
function gem(x,y,s,a){
 return at(x,y,s,a,shape('M-107 -24 L-60 -78 62 -78 107 -24 0 96Z',gemColor,11)+
 shape('M-107 -24 H107 L0 96Z','#8422e3')+shape('M-55 -24 H55 L0 96Z','#da54ff')+
 shape('M0 96 L0 -24 55 -24Z','#aa27ff')+shape('M-107 -24 L-60 -78 -55 -24Z','#ffe3ff')+
 shape('M-55 -24 L0 -78 55 -24Z','#fff5ff')+shape('M0 -78 L62 -78 55 -24Z','#f78eff')+
 shape('M-107 -24 L-55 -24 0 96Z','#ef93ff')+line('M-100 -24H101 M-60 -75L-55 -24 0 89 55 -24 62 -75',4,'#ffffffb0')+sparkle(-55,-26,20))
}
function ticket(x,y,s,a){
 const cut='M-121 -75H121 Q134 -75 134 -62V-24 C104 -24 104 24 134 24 V62 Q134 75 121 75H-121 Q-134 75 -134 62V24 C-104 24 -104 -24 -134 -24 V-62Q-134 -75 -121 -75Z'
 return at(x,y,s,a,shape(cut,'url(#mint)',10)+g('scale(.82 .73)',shape(cut,'#067679',6,'#cdfff4'))+
 shape('M-105 -49H38L-48 49H-88L-100 31Q-80 0 -105 -22Z','#09958f')+
 pair(many(5,i=>line('M78 '+(-50+22*i)+'v10',5,'#85fff4')))+
 shape('M0 -45 L49 0 0 45 -49 0Z',gold,6)+shape('M0 -41V0H-44Z',white)+sparkle(-78,-49,17))
}
const icons={}
function add(key,bg,art){icons[key]=badge(bg,art)}
add('Coins500','blue',coin(256,214,1.42,-12)+caption('500'))
add('Coins5000','aqua',coin(188,190,1.12,-24)+coin(320,238,1.18,13)+caption('5K'))
add('Coins50000','violet',stack(184,282,5,1.21)+coin(323,247,1.17,14)+sparkle(173,112,22)+caption('50K'))
add('Coins500000','plum',stack(143,304,5,.9)+stack(279,291,8,1)+stack(370,311,5,.85)+coin(235,267,1,-18)+sparkle(309,96,23)+caption('500K'))
add('Coins5000000','fire',chest+stack(177,239,3,.78)+coin(258,167,.95,-10)+coin(345,211,.71,10)+coin(152,245,.76,-27)+box(99,262,314,37,8,gold,10)+star(256,285,.96)+caption('5M',256,386,290,98,gold))
add('Gems25','aqua',gem(256,204,1.54,-8)+caption('25'))
add('Gems100','night',gem(158,181,.86,-25)+gem(347,170,.86,23)+gem(260,240,1.22,-7)+caption('100'))
add('Gems400','royal',chest+crystal(191,160,1.46,-34,gemColor)+crystal(314,142,1.42,30,gemColor)+gem(164,210,.67,-25)+gem(360,216,.71,25)+gem(251,218,1.05,-6)+caption('400'))
add('Tickets2','night',ticket(239,178,1.03,5)+ticket(268,236,1.05,-20)+caption('2'))
add('Tickets10','plum',ticket(215,195,.99,-43)+ticket(295,188,1,31)+ticket(252,237,1.09,-7)+caption('10'))
add('Tickets30','sun',chest+ticket(199,180,.82,-48)+ticket(312,176,.85,42)+ticket(258,226,.96,-9)+box(102,278,308,31,7,gold,10)+star(256,287,.72)+caption('30'))

function wing(snow){
 return pair(shape('M55 8 Q138 -94 213 -121 Q229 -69 174 -24 L202 -34 Q203 12 144 32 L177 32 Q148 83 63 67Z',snow?ice:gold,10)+
 shape('M98 8 Q147 -67 204 -101 Q177 -28 98 8Z',white)+shape('M116 25L183 -14Q161 18 116 25Z',snow?'#d7ffff':'#ffff9a')+
 shape('M115 53L153 41Q132 63 115 53Z',white)+line('M88 7L114 -23 169 -48',5,snow?'#408deb':'#ff8811'))
}
function crown(solar){
 let rays=solar?many(7,i=>g('rotate('+(i*26-78)+')',shape('M-16 -104L0 -176 18 -104Z',gold,7))):''
 return rays+shape('M-122 -82L-58 -39 0 -115 58 -39 122 -82 94 32H-94Z',gold,11)+
 shape('M0 -98L-40 -9H40Z','#ffb309')+pair(shape('M-113 -67L-88 -10 -72 -39Z','#ffffae'))+
 box(-102,6,204,44,13,gold,10)+line('M-87 18H86',5,'#fffaae')+
 pair(dot(119,-82,15,gold,7)+dot(68,27,9,'#ff3159',4))+dot(0,-111,15,gold,7)+
 shape('M0 -53L38 -7 0 34 -38 -7Z',pink,8)+shape('M0 -43L0 -8 -29 -8Z',white)+sparkle(25,-27,15)
}
function face(kind){
 let body={rose:pink,dragon:gemColor,fire:lava,titan:ice,dog:gold,blue:ice}[kind]
 let ears=pair(shape('M-105 -27L-116 -135Q-115 -157 -95 -147L-9 -83Z',body,11)+shape('M-93 -71L-98 -121 -49 -87Z','#fff2c6'))
 if(kind=='dog') ears=pair(box(-147,-75,57,132,27,'#ab5032',11))
 if(kind=='dragon') ears=pair(shape('M-107 -45Q-154 -71 -125 -163Q-112 -101 -46 -99L-62 -54Z',gold,11)+shape('M-97 -20L-165 -53 -139 34 -82 50Z',body,10))
 if(kind=='fire')ears=shape('M-103 -42Q-136 -105 -78 -144L-61 -104Q-22 -131 -36 -182Q29 -161 39 -110L89 -143Q125 -82 82 -49Z',lava,12)+shape('M-44 -84L-3 -141 29 -89Z','#ffde2e')
 if(kind=='titan') ears=pair(box(94,-60,52,124,13,metal,12)+box(109,-33,34,72,8,amber,6)+crystal(79,-104,.93,21,ice))
 const eyes=pair(ellipse(50,13,19,29,ink)+dot(44,0,9)+dot(56,24,4,'#7bdcff')+ellipse(76,45,17,8,'#ff417688'))
 const mouth=kind=='fire'?shape('M-27 35L0 19 27 35 0 62Z',gold,8):
 kind=='titan'?line('M-19 50H19',9,ink):line('M-23 42Q-15 58 0 45Q14 58 23 42',8,ink)
 return ears+box(-113,-85,226,201,48,body,12)+shape('M-100 -48Q-87 -77 -63 -75H53Q-9 -22 -100 8Z','#ffffff39')+
 line('M-92 59Q-92 90 -58 94H60Q87 93 93 67',10,'#42138535')+
 eyes+mouth+box(-112,-81,224,29,12,kind=='titan'?dark:gold,9)+
 shape('M0 -138L52 -79 0 -29 -52 -79Z',gold,10)+shape('M0 -116 L30 -80 0 -51 -30 -80Z',body,5)+
 shape('M-26 -80L0 -110V-80Z',white)+sparkle(36,-114,21)
}
function pet(k,x,y,s,a){return at(x,y,s,a,face(k))}
const paws=c=>pair(box(42,91,52,44,19,c,9)+line('M55 104h14',5))
add('PetLumi','plum',at(255,259,1.31,-7,face('rose')+paws(pink))+crystal(105,343,.72,-20,pink)+crystal(417,315,.65,27,pink)+sparkle(155,99,20))
add('PetDragon','night',at(256,279,.995,-5,wing(false)+face('dragon')+paws(gemColor))+crystal(387,355,.83,26,gemColor)+sparkle(118,134,25))
add('PetPhoenix','fire',at(256,275,1,0,wing(false)+face('fire')+paws(gold))+sparkle(315,120,21))
add('PetTitan','blue',at(256,267,1.16,4,face('titan')+paws(metal))+star(255,415,.77,ice))
add('PetWings','night',at(256,254,1,0,wing(true)+at(0,20,.65,0,face('blue')))+crystal(257,354,.95)+sparkle(182,140,21))
add('PetCrown','royal',at(257,256,1.17,-8,at(0,68,.79,0,face('rose'))+crown(true))+sparkle(165,188,28))
add('ExtraPets','blue',pet('rose',148,258,.76,-13)+pet('blue',356,250,.76,12)+pet('dog',255,179,.83,0)+caption('+3',256,377,266,108,gold))
add('AutoBest','lime',at(244,214,1.02,-7,face('dog'))+at(357,286,.88,0,dot(0,0,81,'#58ed30',12)+line('M-42 -3L-9 31 48 -34',37,ink)+line('M-42 -3L-9 31 48 -34',21))+caption('AUTO',249,389,295,72))

function pickaxe(x,y,s,a){
 return at(x,y,s,a,box(-20,-111,40,287,8,'#a13e12',10)+box(-9,-94,14,250,6,'#ffb342')+
 box(-29,126,58,50,12,gold,9)+box(-26,-156,52,48,9,gold,10)+
 shape('M-174 -17 Q-137 -127 0 -130 Q140 -130 174 -17 Q99 -79 0 -75 Q-86 -76 -174 -17Z',metal,10)+
 shape('M-145 -55Q-29 -180 141 -62Q-4 -126 -145 -55Z',white)+
 box(-40,-132,80,66,9,gold,9)+box(-28,-74,56,22,6,gold,8)+dot(0,-100,13,ice,6)+sparkle(87,-99,23))
}
function backpack(x,y,s,a){
 return at(x,y,s,a,box(-49,-138,98,71,22,amber,11)+box(-26,-118,52,30,10,ink)+
 pair(box(64,-22,64,129,19,'#9b480e',10))+
 box(-102,-102,204,228,42,'#ab4911',11)+box(-96,-98,192,201,36,gold,5)+
 box(-82,13,164,92,18,'#ff7b00',8)+box(-77,16,154,31,9,gold,6)+box(-18,37,36,23,5,metal,5)+
 shape('M-95 -70Q-94 -96 -65 -96H68Q96 -96 96 -66V-31Q0 24 -95 -31Z',gold,9)+
 pair(box(56,-94,25,93,9,'#984019',7)+box(52,-40,32,28,5,metal,6))+
 star(0,-53,.67,ice)+line('M-38 -82H21',7))
}
const bolt=shape('M18 -123L-68 7 -6 3 -32 122 73 -33 15 -26 62 -123Z',gold,11)+shape('M25 -109L-35 -13 1 -21 44 -109Z','#ffffb4')
add('Speed','sun',g('skewX(-18)',many(4,i=>box(127-i*10,136+i*46,167,18,8,'#fff78b')))+pickaxe(229,219,.98,39)+at(347,233,.88,11,bolt)+caption('15 MIN',256,386,300,75))
add('Capacity','lime',backpack(256,209,1.12,-9)+caption('×2',257,381,280,112))
add('Party','aqua',pickaxe(241,209,.88,-44)+pickaxe(271,209,.88,44)+at(256,242,.79,0,
 shape('M-103 -65L0 -107 103 -65Q104 55 0 116Q-103 52 -103 -65Z',gold,12)+
 shape('M-81 -51L0 -81 82 -51Q78 39 0 89Q-77 40 -81 -51Z',dark,6)+star(0,-8,1.25))+caption('+25%',256,391,289,88))
add('VIP','violet',pickaxe(226,220,.94,-42)+pickaxe(286,220,.94,42)+at(256,202,.93,0,crown(false))+caption('VIP',256,335,295,135,gold)+sparkle(173,282,24))
const tail=['#ff328e','#ff9225','#fff541','#46ffbb','#1dd2ff','#9552ff'].map((c,i)=>line('M354 '+(172+i*13)+'Q186 '+(110+i*34)+' 102 '+(354+i*9),19,c)).join('')
add('Trail','night',g('rotate(-10 256 256)',tail)+backpack(317,194,.91,25)+sparkle(155,284,32)+star(230,351,.81)+sparkle(160,401,25))
if(Object.keys(icons).length!==24)throw Error('Missing shop icon')

let sheet=''
const keys=Object.keys(icons)
for (const [i,key] of keys.entries()){
 const svg=icons[key]
 const png=new Resvg(svg).render().asPng()
 fs.writeFileSync(path.join(out,key+'.png'),png)
 sheet+='<image x="'+(i%6*166+5)+'" y="'+(Math.floor(i/6)*166+5)+'" width="156" height="156" href="data:image/png;base64,'+png.toString('base64')+'" clip-path="url(#c'+i+')"/>'
}
const circles=keys.map((k,i)=>'<clipPath id="c'+i+'">'+dot(i%6*166+83,Math.floor(i/6)*166+83,78)+'</clipPath>').join('')
const cover='<svg xmlns="http://www.w3.org/2000/svg" width="996" height="'+Math.ceil(keys.length/6)*166+'"><defs>'+circles+'</defs><rect width="100%" height="100%" fill="#151727"/>'+sheet+'</svg>'
fs.writeFileSync(path.join(root,'.bin','ShopPreview.png'),new Resvg(cover).render().asPng())
console.log('Rendered',keys.length,'icons')

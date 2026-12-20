import bpy, math, random, os
from mathutils import Vector
random.seed(24)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
scene=bpy.context.scene
scene.render.engine='BLENDER_WORKBENCH'
scene.display.shading.light='STUDIO'
scene.display.shading.color_type='MATERIAL'
scene.display.shading.show_shadows=True
scene.display.shading.show_cavity=True
scene.display.shading.cavity_type='BOTH'
scene.display.shading.show_specular_highlight=True
scene.display.shading.background_type='WORLD'
scene.world.color=(0.045,0.07,0.12)
scene.render.resolution_x=800
scene.render.resolution_y=450
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.frame_start=1
scene.frame_end=96
mats={}
def mat(name,c):
    if name not in mats:
        m=bpy.data.materials.new(name)
        m.diffuse_color=(*c,1)
        mats[name]=m
    return mats[name]
rock=[mat('rock'+str(i),c) for i,c in enumerate([(0.19,.17,.26),(.24,.22,.32),(.29,.25,.36),(.15,.16,.23)])]
purple=mat('amethyst',(.52,.14,.85))
cyan=mat('cyan',(.07,.75,.9))
gold=mat('gold',(.95,.58,.09))
skin=mat('skin',(.95,.66,.42))
blue=mat('blue',(.06,.32,.7))
red=mat('red',(.8,.19,.09))
dark=mat('dark',(.065,.08,.13))
wood=mat('wood',(.34,.17,.07))
def cube(name,loc,scale,material,bevel=0,parent=None):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc)
    o=bpy.context.object
    o.name=name
    o.scale=scale
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    o.data.materials.append(material)
    if bevel:
        mod=o.modifiers.new('Edges','BEVEL'); mod.width=bevel; mod.segments=1
        o.modifiers.new('Normals','WEIGHTED_NORMAL')
    if parent:
        o.parent=parent
    return o
def empty(name,loc):
    o=bpy.data.objects.new(name,None); bpy.context.collection.objects.link(o); o.location=loc
    return o
cube('floor',(0,0,-.3),(18,13,.5),rock[1],.12)
for x in range(-8,9):
    for y in range(-5,5):
        cube('tile',(x,y,-.015),(0.96,.96,.08),random.choice(rock),.025)
for x in range(-8,9):
    for z in range(7):
        cube('wall',(x,5,z+.5),(0.98,1,0.98),random.choice(rock),.04)
for x in (-7,7):
    cube('post',(x,3,2.4),(.45,.45,4.8),wood,.06)
cube('beam',(0,3,4.8),(15,.45,.45),wood,.05)
for i in range(25):
    x=random.uniform(-7.5,7.5); z=random.uniform(.5,5.8)
    o=cube('crystal',(x,4.42,z),(.22,.2,.55),purple if i%2 else cyan,.02)
    o.rotation_euler[1]=random.uniform(-.6,.6)
def miner(name,loc,shirt):
    root=empty(name,loc)
    def part(n,p,s,m,b=.04,par=root): return cube(n,p,s,m,b,par)
    for x in (-.22,.22):
        part('boot',(x,0,.24),(.35,.55,.42),dark)
        part('leg',(x,0,.65),(.34,.43,.55),blue)
    part('torso',(0,0,1.22),(.85,.5,.75),shirt)
    part('backpack',(0,-.32,1.22),(.65,.32,.65),wood)
    part('head',(0,0,1.92),(.72,.65,.65),skin,.08)
    part('helmet',(0,0,2.25),(.86,.78,.26),gold,.08)
    part('lamp',(0,.39,2.22),(.23,.14,.2),cyan)
    for x in (-.57,.57):
        part('arm',(x,0,1.2),(.27,.4,.7),shirt)
    arm=empty('swing',(.57,0,1.52)); arm.parent=root
    part('hand',(0,.08,-.57),(.27,.3,.28),skin,.03,arm)
    part('handle',(0,.35,-.3),(.13,.13,1.2),wood,.02,arm)
    part('pick',(0,.35,.27),(.9,.2,.2),gold,.035,arm)
    for f in range(1,98,12):
        arm.rotation_euler[0]=-.5; arm.keyframe_insert(data_path='rotation_euler',frame=f)
        arm.rotation_euler[0]=1.05; arm.keyframe_insert(data_path='rotation_euler',frame=f+5)
        arm.rotation_euler[0]=-.5; arm.keyframe_insert(data_path='rotation_euler',frame=f+10)
    return root
miner('Miner A',(-1.65,-.4,0),red)
miner('Miner B',(1.7,-.15,0),blue)
ore=cube('Ore',(0,1,.75),(1.6,1.6,1.5),rock[2],.12)
for i in range(12):
    x=random.uniform(-.65,.65); z=random.uniform(.2,1.3)
    o=cube('vein',(x,.18,z),(.22,.16,.24),purple,.03)
for side in (-1,1):
    pet=empty('Pet', (side*2.7,-.35,1))
    cube('pet body',(0,0,0),(.46,.43,.42),cyan if side<0 else purple,.07,pet)
    for x in (-.12,.12):
        cube('eye',(x,-.22,.04),(.08,.05,.11),dark,.01,pet)
    for f in range(1,98,8):
        pet.location.z=1.1+.14*math.sin(f*.22)
        pet.keyframe_insert(data_path='location',frame=f)
for i in range(20):
    o=cube('spark',(0,1,1),(.09,.09,.09),gold if i%2 else cyan)
    for f in range(6,97,12):
        o.location=(0,1,1); o.scale=(.01,.01,.01); o.keyframe_insert(data_path='location',frame=f-1); o.keyframe_insert(data_path='scale',frame=f-1)
        o.scale=(1,1,1); o.location=(random.uniform(-1,1),random.uniform(0,1.5),random.uniform(1,2.2)); o.keyframe_insert(data_path='location',frame=f+2); o.keyframe_insert(data_path='scale',frame=f+2)
        o.scale=(.01,.01,.01); o.keyframe_insert(data_path='scale',frame=f+6)
bpy.ops.object.camera_add(location=(7,-11,7))
cam=bpy.context.object
cam.rotation_euler=(Vector((0,.6,1.3))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO'; cam.data.ortho_scale=9
scene.camera=cam
scene.render.filepath=os.path.abspath('trabajo_video/frames/frame_')
os.makedirs('trabajo_video/frames',exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('trabajo_video/escena.blend'))
bpy.ops.render.render(animation=True)

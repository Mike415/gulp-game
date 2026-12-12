"""Build low-poly backyard props procedurally, export each as GLB for Godot.
Run: blender --background --factory-startup --python build_props.py
Origin of each prop = bottom-center, so Godot places at y=0.
"""
import bpy, math, os, sys

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "project", "assets")
os.makedirs(OUT, exist_ok=True)

def clear():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()
    for coll in (bpy.data.meshes, bpy.data.materials, bpy.data.curves):
        pass

def mat(name, rgb, rough=0.85):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (*[c**2.2 for c in rgb], 1.0)  # sRGB->linear
    bsdf.inputs["Roughness"].default_value = rough
    return m

RED=mat("red",(0.75,0.12,0.10)); GREEN=mat("green",(0.16,0.45,0.18))
DGREEN=mat("dgreen",(0.08,0.32,0.12)); BROWN=mat("brown",(0.42,0.26,0.13))
LBROWN=mat("lbrown",(0.62,0.42,0.22)); WHITE=mat("white",(0.92,0.92,0.90))
BLACK=mat("black",(0.08,0.08,0.09)); GREY=mat("grey",(0.45,0.47,0.50))
LGREY=mat("lgrey",(0.70,0.72,0.75)); BLUE=mat("blue",(0.12,0.35,0.75))
YELLOW=mat("yellow",(0.95,0.75,0.15)); ORANGE=mat("orange",(0.90,0.45,0.10))
PINK=mat("pink",(0.92,0.55,0.65)); TEAL=mat("teal",(0.10,0.55,0.55))
CREAM=mat("cream",(0.93,0.85,0.68)); TERRA=mat("terra",(0.72,0.32,0.18))

def box(name, loc, scale, material, rot=(0,0,0)):
    bpy.ops.mesh.primitive_cube_add(location=loc, rotation=rot)
    o=bpy.context.object; o.name=name; o.dimensions=scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if material: o.data.materials.append(material)
    return o

def cyl(name, loc, radius, depth, material, rot=(0,0,0), verts=20):
    bpy.ops.mesh.primitive_cylinder_add(location=loc, radius=radius, depth=depth, rotation=rot, vertices=verts)
    o=bpy.context.object; o.name=name
    if material: o.data.materials.append(material)
    return o

def cone(name, loc, r1, r2, depth, material, rot=(0,0,0), verts=20):
    bpy.ops.mesh.primitive_cone_add(location=loc, radius1=r1, radius2=r2, depth=depth, rotation=rot, vertices=verts)
    o=bpy.context.object; o.name=name
    if material: o.data.materials.append(material)
    return o

def sphere(name, loc, radius, material, scale=(1,1,1)):
    bpy.ops.mesh.primitive_uv_sphere_add(location=loc, radius=radius, segments=20, ring_count=14)
    o=bpy.context.object; o.name=name; o.scale=scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    bpy.ops.object.shade_smooth()
    if material: o.data.materials.append(material)
    return o

def export(name):
    bpy.ops.object.select_all(action='SELECT')
    path=os.path.join(OUT, name+".glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', export_yup=True, export_apply=True)
    print("EXPORTED", path)
    clear()

# ---- props (sizes in meters) ----
def apple():
    sphere("body",(0,0,0.11),0.11,RED,scale=(1,1,0.92))
    cyl("stem",(0,0,0.24),0.015,0.09,BROWN,rot=(0.25,0,0))
    sphere("leaf",(0.06,0,0.26),0.05,GREEN,scale=(1.4,0.5,0.25))
    export("apple")

def ball():
    sphere("ball",(0,0,0.22),0.22,ORANGE)
    export("ball")

def gnome():
    cone("hat",(0,0,0.42),0.13,0.01,0.34,RED)
    sphere("nose",(0,0.10,0.24),0.05,PINK)
    cone("beard",(0,0.03,0.16),0.11,0.02,0.26,WHITE)
    cyl("body",(0,0,0.10),0.12,0.20,BLUE)
    export("gnome")

def pot():
    cone("pot",(0,0,0.20),0.20,0.30,0.40,TERRA)  # radius1 bottom? cone r1=bottom
    cyl("soil",(0,0,0.40),0.27,0.04,BROWN)
    sphere("bush",(0,0,0.62),0.30,GREEN,scale=(1,1,0.85))
    for i,(x,y) in enumerate([(0.18,0.1),(-0.15,0.16),(0.05,-0.2),(-0.2,-0.08)]):
        sphere(f"flower{i}",(x,y,0.78),0.055,[PINK,YELLOW,RED,WHITE][i])
    export("pot")

def crate():
    box("crate",(0,0,0.30),(0.6,0.6,0.6),LBROWN)
    for z in (0.08,0.30,0.52):
        box("slat",(0,0.305,z),(0.62,0.03,0.09),BROWN)
        box("slat",(0,-0.305,z),(0.62,0.03,0.09),BROWN)
    export("crate")

def rock():
    sphere("rock",(0,0,0.22),0.34,GREY,scale=(1.15,0.9,0.7))
    export("rock")

def trashcan():
    cyl("can",(0,0,0.42),0.30,0.84,LGREY)
    cyl("lid",(0,0,0.88),0.33,0.08,GREY)
    sphere("knob",(0,0,0.96),0.06,BLACK)
    export("trashcan")

def chair():
    box("seat",(0,0,0.45),(0.55,0.52,0.06),TEAL)
    box("back",(0,-0.26,0.82),(0.55,0.06,0.72),TEAL,rot=(-0.10,0,0))
    for x in (-0.24,0.24):
        for y in (-0.22,0.22):
            cyl("leg",(x,y,0.22),0.028,0.45,GREY)
    export("chair")

def birdhouse():
    box("house",(0,0,0.25),(0.42,0.38,0.5),YELLOW)
    cone("roof",(0,0,0.62),0.38,0.02,0.26,RED,verts=4,rot=(0,0,math.radians(45)))
    cyl("hole",(0,0.20,0.34),0.075,0.04,BLACK,rot=(math.radians(90),0,0))
    cyl("perch",(0,0.24,0.18),0.02,0.14,BROWN,rot=(math.radians(90),0,0))
    export("birdhouse")

def grill():
    sphere("bowl",(0,0,0.72),0.36,BLACK,scale=(1,1,0.62))
    sphere("lid",(0,0,0.92),0.37,RED,scale=(1,1,0.55))
    cyl("handle",(0,0,1.16),0.03,0.30,BROWN,rot=(0,math.radians(90),0))
    for a in (0,2.09,4.19):
        cyl("leg",(0.24*math.cos(a),0.24*math.sin(a),0.30),0.025,0.62,GREY,
            rot=(0.18*math.sin(a),-0.18*math.cos(a),0))
    export("grill")

def bench():
    for i,y in enumerate((-0.16,0,0.16)):
        box("slat",(0,y,0.46),(1.5,0.13,0.05),LBROWN)
    for i,z in enumerate((0.72,0.92)):
        box("backslat",(0,-0.26,z),(1.5,0.05,0.15),LBROWN,rot=(-0.12,0,0))
    for x in (-0.62,0.62):
        box("side",(x,0,0.23),(0.07,0.5,0.46),BLACK)
    export("bench")

def picnic_table():
    box("top",(0,0,0.78),(1.9,1.0,0.08),LBROWN)
    for y in (-0.78,0.78):
        box("benchseat",(0,y,0.46),(1.9,0.32,0.06),LBROWN)
    for x in (-0.75,0.75):
        box("leg",(x,0,0.39),(0.09,1.7,0.78),BROWN)
    # umbrella
    cyl("pole",(0,0,1.5),0.035,1.6,GREY)
    cone("umbrella",(0,0,2.25),1.25,0.05,0.45,RED,verts=10)
    export("picnic_table")

def tree():
    cyl("trunk",(0,0,0.8),0.16,1.6,BROWN)
    sphere("canopy",(0,0,2.25),1.05,GREEN)
    sphere("canopy2",(0.55,0.25,1.85),0.7,DGREEN)
    sphere("canopy3",(-0.55,-0.2,1.9),0.65,GREEN)
    for i,(x,y,z) in enumerate([(0.7,0.5,2.1),(-0.6,0.55,2.4),(0.2,-0.85,2.2),(-0.85,-0.3,2.0),(0.45,-0.6,2.65)]):
        sphere(f"apple{i}",(x,y,z),0.09,RED)
    export("tree")

def shed():
    box("walls",(0,0,1.05),(2.2,1.7,2.1),TEAL)
    box("roofL",(-0.58,0,2.32),(1.35,1.95,0.09),BROWN,rot=(0,0.42,0))
    box("roofR",(0.58,0,2.32),(1.35,1.95,0.09),BROWN,rot=(0,-0.42,0))
    box("door",(0,0.86,0.85),(0.8,0.05,1.7),CREAM)
    sphere("knob",(0.3,0.90,0.85),0.045,BLACK)
    box("window",(-0.7,0.86,1.45),(0.45,0.05,0.45),WHITE)
    export("shed")

def car():
    box("body",(0,0,0.55),(3.6,1.7,0.65),BLUE)
    box("cabin",(-0.15,0,1.12),(1.9,1.55,0.6),LGREY)
    box("roof",(-0.15,0,1.45),(2.0,1.6,0.07),BLUE)
    for x in (-1.25,1.25):
        for y in (-0.82,0.82):
            cyl("wheel",(x,y,0.34),0.34,0.22,BLACK,rot=(math.radians(90),0,0))
            cyl("hub",(x,y*1.01,0.34),0.15,0.24,LGREY,rot=(math.radians(90),0,0))
    for y in (-0.55,0.55):
        sphere("light",(1.81,y,0.62),0.11,YELLOW,scale=(0.4,1,1))
    export("car")

def fence_panel():
    for i in range(5):
        x=-0.8+i*0.4
        box("picket",(x,0,0.55),(0.30,0.06,1.1),CREAM)
        cone("tip",(x,0,1.16),0.21,0.01,0.14,CREAM,verts=4,rot=(0,0,math.radians(45)))
    for z in (0.32,0.82):
        box("rail",(0,-0.05,z),(2.0,0.05,0.12),LBROWN)
    export("fence_panel")

def target_switch():
    cyl("post",(0,0,0.55),0.06,1.1,GREY)
    cyl("disc",(0,0,1.35),0.42,0.10,RED,rot=(math.radians(90),0,0))
    cyl("inner",(0,0.06,1.35),0.26,0.10,WHITE,rot=(math.radians(90),0,0))
    cyl("bull",(0,0.12,1.35),0.12,0.10,RED,rot=(math.radians(90),0,0))
    export("target_switch")

clear()
for fn in (apple,ball,gnome,pot,crate,rock,trashcan,chair,birdhouse,grill,bench,picnic_table,tree,shed,car,fence_panel,target_switch):
    fn()
print("ALL PROPS DONE")

exec(open('/home/hatch/workspace/hole-game/blender/build_props.py').read().split('clear()\nfor fn in')[0])
def barrel():
    cyl("body",(0,0,0.45),0.34,0.9,BROWN)
    for z in (0.15,0.45,0.75):
        cyl("band",(0,0,z),0.355,0.07,BLACK)
    cyl("top",(0,0,0.91),0.30,0.03,LBROWN)
    export("barrel")
def mailbox():
    cyl("post",(0,0,0.45),0.05,0.9,BROWN)
    box("box",(0,0,1.05),(0.65,0.35,0.35),BLUE)
    cyl("roof",(0,0,1.22),0.18,0.65,BLUE,rot=(0,math.radians(90),0))
    box("flag",(0.36,0.1,1.25),(0.04,0.04,0.3),RED)
    export("mailbox")
def hydrant():
    cyl("body",(0,0,0.32),0.20,0.64,RED)
    sphere("dome",(0,0,0.68),0.20,RED,scale=(1,1,0.7))
    cyl("cap",(0,0,0.85),0.07,0.12,YELLOW)
    for a in (0,2.09,4.19):
        cyl("port",(0.22*math.cos(a),0.22*math.sin(a),0.42),0.08,0.16,YELLOW,rot=(math.radians(90)*math.sin(a),math.radians(90)*math.cos(a),0))
    export("hydrant")
def campfire():
    for a in range(6):
        ang=a*1.047
        sphere(f"stone{a}",(0.55*math.cos(ang),0.55*math.sin(ang),0.12),0.16,GREY,scale=(1,1,0.7))
    for a in (0.4,2.5,4.6):
        cyl("log",(0.15*math.cos(a),0.15*math.sin(a),0.14),0.07,0.8,BROWN,rot=(math.radians(80),0,a))
    cone("flame",(0,0,0.55),0.28,0.02,0.7,ORANGE)
    cone("flame2",(0.08,0.05,0.45),0.17,0.02,0.5,YELLOW)
    export("campfire")
def boat():
    box("hull",(0,0,0.45),(3.4,1.5,0.7),RED)
    cone("bow",(2.05,0,0.45),0.75,0.05,0.9,RED,verts=4,rot=(0,math.radians(90),math.radians(45)))
    box("deck",(0,0,0.82),(3.2,1.3,0.08),CREAM)
    cyl("mast",(0.2,0,1.9),0.05,2.2,BROWN)
    box("sail",(0.75,0,1.9),(1.1,0.04,1.7),WHITE)
    box("cabin",(-1.0,0,1.05),(1.0,0.9,0.5),TEAL)
    export("boat")
def lamppost():
    cyl("pole",(0,0,1.4),0.06,2.8,BLACK)
    sphere("lamp",(0,0,2.95),0.22,YELLOW)
    cone("cap",(0,0,3.2),0.3,0.05,0.25,BLACK)
    cyl("base",(0,0,0.15),0.18,0.3,BLACK)
    export("lamppost")
clear()
for fn in (barrel,mailbox,hydrant,campfire,boat,lamppost):
    fn()
print("PROPS3 DONE")

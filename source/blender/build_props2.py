exec(open('/home/hatch/workspace/hole-game/blender/build_props.py').read().split('clear()\nfor fn in')[0])
def mug():
    cyl("cup",(0,0,0.14),0.11,0.28,TEAL)
    cyl("coffee",(0,0,0.285),0.095,0.02,BROWN)
    box("handle",(0.14,0,0.14),(0.05,0.04,0.16),TEAL)
    export("mug")
def bottle():
    cyl("body",(0,0,0.22),0.11,0.44,GREEN)
    cone("neck",(0,0,0.52),0.11,0.035,0.16,GREEN)
    cyl("cap",(0,0,0.62),0.04,0.05,RED)
    box("label",(0,0.105,0.22),(0.14,0.02,0.18),CREAM)
    export("bottle")
def toaster():
    box("body",(0,0,0.20),(0.52,0.34,0.40),LGREY)
    box("slot",(0,0,0.41),(0.36,0.08,0.03),BLACK)
    box("toast",(-0.08,0,0.52),(0.24,0.05,0.24),CREAM)
    cyl("knob",(0.18,0.18,0.18),0.045,0.05,RED,rot=(math.radians(90),0,0))
    export("toaster")
def melon():
    sphere("melon",(0,0,0.26),0.30,DGREEN,scale=(1.25,0.9,0.85))
    for x in (-0.18,0,0.18):
        sphere("stripe",(x,0,0.27),0.29,GREEN,scale=(0.25,0.92,0.87))
    export("melon")
def fridge():
    box("body",(0,0,1.05),(1.15,0.95,2.1),LGREY)
    box("door",(0,0.49,1.45),(1.05,0.04,1.15),WHITE)
    box("freezer",(0,0.49,0.45),(1.05,0.04,0.75),WHITE)
    cyl("handle",(0.42,0.54,1.25),0.03,0.55,GREY)
    for i,(x,z,c) in enumerate([(-0.3,1.7,RED),(0.05,1.55,YELLOW),(-0.15,1.3,TEAL),(0.28,1.85,PINK)]):
        cyl(f"magnet{i}",(x,0.52,z),0.05,0.03,c,rot=(math.radians(90),0,0))
    export("fridge")
def bucket():
    cone("bucket",(0,0,0.22),0.20,0.27,0.44,RED)
    cyl("sand",(0,0,0.45),0.24,0.04,CREAM)
    box("handle",(0,0,0.55),(0.5,0.04,0.04),YELLOW)
    export("bucket")
def umbrella():
    cyl("pole",(0,0,0.85),0.035,1.7,GREY)
    cone("canopy",(0,0,1.85),1.15,0.05,0.42,TEAL,verts=10)
    sphere("tip",(0,0,2.1),0.06,YELLOW)
    export("umbrella")
def cooler():
    box("body",(0,0,0.30),(0.95,0.60,0.60),BLUE)
    box("lid",(0,0,0.65),(1.0,0.65,0.12),WHITE)
    box("handle",(0,0,0.78),(0.5,0.06,0.05),GREY)
    export("cooler")
def surfboard():
    sphere("board",(0,0,1.05),0.5,YELLOW,scale=(0.62,0.10,2.1))
    sphere("stripe",(0,0.04,1.05),0.5,TEAL,scale=(0.30,0.06,2.05))
    export("surfboard")
def tent():
    box("left",(-0.75,0,0.75),(1.7,2.2,0.08),ORANGE,rot=(0,0.72,0))
    box("right",(0.75,0,0.75),(1.7,2.2,0.08),ORANGE,rot=(0,-0.72,0))
    box("door",(0,1.05,0.55),(0.8,0.05,1.1),BROWN)
    cyl("pole",(0,0,1.55),0.04,2.3,GREY,rot=(math.radians(90),0,0))
    export("tent")
clear()
for fn in (mug,bottle,toaster,melon,fridge,bucket,umbrella,cooler,surfboard,tent):
    fn()
print("NEW PROPS DONE")

extends Node3D
## GULP! - puzzly hole prototype. Eat small -> grow -> catapult snacks to solve.
## All geometry: Blender-built GLB props in res://assets. Scene built in code.

const YARD := Rect2(-10, -7, 20, 14)        # x,z bounds of play area
const DIVIDER_X := 2.5                       # fence line between zones
const GATE_HALF := 1.6                       # gate gap half-width in z

# prop type: [eat_radius, growth, collision_size(Vector3), mass]
const TYPES := {
	"apple":   [0.14, 0.020, Vector3(0.22,0.22,0.22), 0.3],
	"ball":    [0.24, 0.030, Vector3(0.44,0.44,0.44), 0.5],
	"gnome":   [0.20, 0.035, Vector3(0.30,0.60,0.30), 0.6],
	"pot":     [0.34, 0.060, Vector3(0.62,0.95,0.62), 1.2],
	"crate":   [0.42, 0.070, Vector3(0.62,0.62,0.62), 1.5],
	"rock":    [0.40, 0.060, Vector3(0.78,0.50,0.62), 2.5],
	"trashcan":[0.36, 0.090, Vector3(0.66,0.98,0.66), 1.8],
	"chair":   [0.42, 0.090, Vector3(0.58,1.15,0.58), 1.4],
	"birdhouse":[0.34,0.080, Vector3(0.46,0.78,0.42), 1.0],
	"grill":   [0.46, 0.120, Vector3(0.78,1.20,0.78), 2.5],
	"bench":   [0.85, 0.220, Vector3(1.55,1.00,0.60), 4.0],
	"picnic_table":[1.05,0.300,Vector3(1.95,1.10,1.95),6.0],
	"tree":    [0.95, 0.450, Vector3(1.10,3.10,1.10), 8.0],
	"shed":    [1.35, 0.650, Vector3(2.25,2.60,1.80), 14.0],
	"car":     [1.40, 0.550, Vector3(3.20,1.55,1.80), 20.0],
	"mug":     [0.16, 0.025, Vector3(0.30,0.30,0.24), 0.4],
	"bottle":  [0.18, 0.030, Vector3(0.24,0.65,0.24), 0.5],
	"toaster": [0.34, 0.070, Vector3(0.55,0.55,0.38), 1.2],
	"melon":   [0.38, 0.080, Vector3(0.78,0.55,0.58), 2.0],
	"fridge":  [1.05, 0.500, Vector3(1.20,2.15,1.00), 16.0],
	"bucket":  [0.32, 0.060, Vector3(0.55,0.55,0.55), 1.0],
	"umbrella":[0.45, 0.140, Vector3(0.55,2.10,0.55), 2.5],
	"cooler":  [0.55, 0.130, Vector3(1.00,0.85,0.65), 4.5],
	"surfboard":[0.60,0.150, Vector3(0.65,2.15,0.25), 2.0],
	"tent":    [1.25, 0.500, Vector3(2.10,1.50,2.05), 10.0],
	"barrel":  [0.42, 0.090, Vector3(0.72,0.95,0.72), 3.0],
	"mailbox": [0.42, 0.090, Vector3(0.70,0.90,0.40), 1.5],
	"hydrant": [0.34, 0.070, Vector3(0.55,0.95,0.55), 2.5],
	"campfire":[0.62, 0.160, Vector3(1.25,0.95,1.25), 3.0],
	"boat":    [1.35, 0.600, Vector3(3.00,2.20,1.40), 18.0],
	"lamppost":[0.50, 0.120, Vector3(0.45,3.35,0.45), 4.0],
	"duck":    [0.34, 0.080, Vector3(0.70,0.70,0.55), 1.0],
}

const BIRDHOUSE_POS := Vector3(0.8, 0, -4.6)   # on a pole, knock it down!


# Footprints: each level is a union of rectangles - no more square yards.
# shape = play area, surround = the world beyond the edge (pond, bay, void...)
# divider = [x, z_min, z_max, gate_z] fence segment with a locked gate
const LEVELS := [
	{"name":"1 - Backyard", "sub":"An L-shaped yard with a pond notch",
	 "shape":[Rect2(-10,-7,13,14), Rect2(3,-7,7,8)],
	 "ground":Color(0.16,0.42,0.12), "stripe":Color(0.20,0.48,0.14), "zoneb":Color(0.62,0.52,0.40),
	 "surround":Color(0.25,0.55,0.65), "sky":Color(0.55,0.78,0.92), "edge":Color(0.45,0.32,0.18),
	 "switch":Vector2(-9.2,-5.9), "plate":null, "birdhouse":true,
	 "divider":[2.5,-7.0,7.0,-2.0], "walls":[[-5.5,-3.5,0.8,4.0]], "wall_color":Color(0.14,0.38,0.16),
	 "par":[150,4], "intro":"Eat small things to grow! Stick / WASD / drag to move.",
	 "layout":[
		["apple",-8.6,4.6,0],["apple",-8.1,5.3,0],["apple",-7.4,4.4,0],
		["apple",-3.2,-5.6,0],["apple",-2.5,-5.0,0],["apple",0.6,5.6,0],
		["ball",-6.8,1.8,0],["ball",-1.6,3.4,0],["ball",1.2,-2.2,0],
		["gnome",-8.8,-1.4,30],["gnome",0.2,1.6,-20],
		["pot",-7.6,-4.6,0],["pot",-5.4,5.4,0],["pot",-0.8,-5.8,0],["pot",1.5,4.2,0],
		["crate",-6.2,-1.5,15],["crate",-5.5,-1.6,-10],["crate",-5.85,-1.55,5],
		["rock",-3.8,0.6,40],["rock",1.4,6.0,10],
		["trashcan",-8.9,6.0,0],["trashcan",-2.2,-1.8,0],
		["chair",-4.6,3.2,160],["chair",-3.7,3.3,200],["chair",0.9,-5.4,90],
		["grill",-6.6,4.0,20],["bench",-1.8,6.1,0],
		["chair",4.6,-0.2,180],["pot",3.8,-5.8,0],["crate",4.2,-3.4,25],
		["bench",5.2,-5.6,90],["picnic_table",7.6,-0.6,0],
		["tree",9.2,-6.0,0],["shed",8.6,-3.4,-90],["car",6.2,-4.6,90],
	]},
	{"name":"2 - Kitchen Pantry", "sub":"A T-shaped kitchen, fridges in the alcove",
	 "shape":[Rect2(-10,-4,20,8), Rect2(-3,4,9,4), Rect2(3,-8,7,4)],
	 "ground":Color(0.82,0.74,0.62), "stripe":Color(0.88,0.80,0.68), "zoneb":Color(0.62,0.50,0.40),
	 "surround":Color(0.38,0.30,0.24), "sky":Color(0.92,0.85,0.72), "edge":Color(0.55,0.42,0.30),
	 "switch":Vector2(-9.2,3.2), "plate":null, "birdhouse":false,
	 "divider":[3.0,-4.0,4.0,0.0], "walls":[[-5.5,-1.8,6.0,0.9],[-5.5,2.2,6.0,0.9],[0.5,5.8,0.9,3.4]],
	 "wall_color":Color(0.55,0.42,0.30), "par":[170,4],
	 "intro":"Breakfast first. The pantry gate target hides in the corner...",
	 "layout":[
		["mug",-8.6,2.8,0],["mug",-8.0,3.4,40],["mug",-2.0,6.8,0],["mug",4.6,6.6,0],["mug",-1.8,3.2,0],
		["apple",-7.2,2.6,0],["apple",-2.4,-3.2,0],["apple",1.2,-2.0,0],["apple",2.8,7.0,0],
		["bottle",-6.8,0.4,0],["bottle",-1.4,3.4,0],["bottle",0.4,-3.4,0],["bottle",-8.8,-2.6,0],
		["toaster",-4.6,3.2,15],["toaster",-0.6,-2.8,-20],["toaster",-1.6,5.2,30],
		["melon",-6.4,-3.0,0],["melon",1.8,2.8,0],["melon",-3.8,0.2,30],
		["crate",-8.8,-3.2,10],["crate",0.2,0.8,-15],["crate",4.8,5.0,20],
		["chair",-4.4,1.2,160],["chair",-3.5,1.3,200],["chair",1.6,-3.2,90],
		["trashcan",-9.2,-3.2,0],["bench",-0.5,7.2,0],
		["chair",5.2,2.8,180],["mug",4.2,-2.8,0],["bottle",4.4,-1.6,0],
		["crate",5.6,0.6,25],["crate",8.8,2.6,-10],["melon",7.4,-2.8,0],
		["bench",8.6,0.4,90],["picnic_table",7.2,2.4,0],
		["fridge",8.8,-6.6,-90],["fridge",5.2,-6.8,180],
	]},
	{"name":"3 - Beach Day", "sub":"A crescent cove around the bay",
	 "shape":[Rect2(-11,-7,22,5), Rect2(-11,-2,6,9), Rect2(5,-2,6,9)],
	 "ground":Color(0.90,0.80,0.55), "stripe":Color(0.94,0.85,0.62), "zoneb":Color(0.85,0.74,0.50),
	 "surround":Color(0.20,0.62,0.78), "sky":Color(0.60,0.85,0.95), "edge":Color(0.62,0.48,0.32),
	 "switch":null, "plate":Vector2(-9.4,5.6), "birdhouse":false,
	 "start":Vector3(-8,0,-4.5), "divider":[5.0,-7.0,-2.0,-4.5], "walls":[[-8.0,0.5,0.9,5.0]],
	 "wall_color":Color(0.62,0.48,0.32), "par":[180,3],
	 "intro":"The pier gate needs weight: catapult something heavy onto the plate!",
	 "layout":[
		["apple",-9.6,-3.4,0],["apple",-8.8,-4.4,0],["apple",-2.8,-5.8,0],["apple",-6.4,5.8,0],
		["ball",-6.8,-4.6,0],["ball",-1.6,-3.4,0],["ball",2.2,-5.6,0],["ball",-9.4,1.2,0],
		["bucket",-7.0,-5.8,0],["bucket",-0.8,-6.0,0],["bucket",-6.2,3.4,0],["bucket",3.4,-3.6,0],
		["bottle",-5.4,-3.2,0],["bottle",-9.6,3.6,0],
		["cooler",-4.4,-5.6,10],["cooler",-6.6,0.6,-15],
		["chair",-3.2,-4.4,160],["chair",0.9,-5.8,90],["chair",-9.2,-1.0,200],
		["umbrella",-10.0,-5.6,0],["umbrella",-6.0,6.0,0],
		["surfboard",4.2,-5.8,20],["bench",-6.4,-3.4,0],
		["bucket",6.2,5.8,0],["ball",9.6,-5.6,0],["cooler",7.0,3.6,25],
		["chair",9.4,0.6,180],["umbrella",6.4,6.0,0],["surfboard",10.0,3.4,-15],
		["picnic_table",8.0,0.8,0],["tent",8.6,-5.2,90],["tent",8.2,5.4,-90],
	]},
	{"name":"4 - Farmers Market", "sub":"A plus-shaped market square",
	 "shape":[Rect2(-11,-4,22,8), Rect2(-4,-8,8,16)],
	 "ground":Color(0.35,0.55,0.25), "stripe":Color(0.40,0.60,0.28), "zoneb":Color(0.70,0.58,0.42),
	 "surround":Color(0.28,0.48,0.30), "sky":Color(0.58,0.80,0.90), "edge":Color(0.75,0.35,0.25),
	 "switch":Vector2(-10.2,-3.2), "plate":null, "birdhouse":true,
	 "divider":[4.0,-4.0,4.0,0.0], "walls":[[-7.0,-1.6,5.0,0.9],[-7.0,1.8,5.0,0.9],[0.0,5.6,5.0,0.9]],
	 "wall_color":Color(0.75,0.35,0.25), "par":[190,4],
	 "intro":"Market day! Hit the target, then clear the stalls.",
	 "layout":[
		["apple",-9.6,2.8,0],["apple",-9.0,3.4,0],["apple",-8.2,2.6,0],["apple",-2.8,-6.8,0],["apple",2.6,6.8,0],
		["melon",-6.6,0.2,0],["melon",-1.6,3.2,0],["melon",2.2,-3.0,0],["melon",-2.6,-4.8,20],
		["pot",-9.4,-2.8,0],["pot",-5.4,3.2,0],["pot",0.4,-6.8,0],["pot",3.0,3.0,0],
		["crate",-6.2,-3.0,15],["crate",-5.5,-3.1,-10],["crate",-5.85,-3.05,5],["crate",0.4,0.6,30],
		["bottle",-2.2,-1.8,0],["bottle",-9.8,0.6,0],["bottle",-3.2,6.6,0],
		["chair",-4.6,3.0,160],["chair",1.4,-5.6,90],
		["bench",0.0,7.2,0],["umbrella",-2.8,5.2,0],["umbrella",2.8,-6.6,0],
		["crate",5.6,2.6,25],["melon",6.2,-2.8,0],["pot",5.2,-3.2,0],
		["bench",7.4,3.0,90],["picnic_table",8.6,0.4,0],["umbrella",9.8,3.0,0],
		["tree",10.2,-3.2,0],["shed",9.6,2.8,-90],["car",7.6,-1.8,90],
	]},
	{"name":"5 - Campsite Loop", "sub":"A ring trail around the lake",
	 "shape":[Rect2(-13,-9,26,5), Rect2(-13,4,26,5), Rect2(-13,-4,6,8), Rect2(7,-4,6,8)],
	 "ground":Color(0.22,0.45,0.22), "stripe":Color(0.26,0.50,0.25), "zoneb":Color(0.35,0.55,0.30),
	 "surround":Color(0.22,0.58,0.72), "sky":Color(0.62,0.82,0.88), "edge":Color(0.40,0.28,0.16),
	 "switch":Vector2(-11.8,-7.8), "plate":null, "birdhouse":false,
	 "start":Vector3(-11,0,7), "divider":[7.0,4.0,9.0,6.5], "walls":[],
	 "wall_color":Color(0.25,0.55,0.75), "par":[210,4],
	 "intro":"Around the lake! The target hides on the far shore.",
	 "layout":[
		["apple",-11.5,5.5,0],["apple",-10.8,6.2,0],["apple",-6,7.5,0],["apple",3,7.8,0],["apple",-11,-7.5,0],
		["ball",-8,5,0],["ball",0,-7.8,0],["ball",-3,7,0],
		["bucket",-11,2,0],["bucket",5,-7.5,0],["bucket",-6,-7.8,0],
		["bottle",-9,7.8,0],["bottle",2,6.2,0],
		["campfire",-8.5,-7,0],["campfire",4.5,7.5,0],
		["cooler",-11.5,-3,15],["cooler",1,-6,0],
		["chair",-7,4.8,160],["chair",-2,-7.5,90],["chair",5.5,5.2,180],
		["barrel",-11,0.5,0],["barrel",-4,-8,0],
		["umbrella",-6.5,5.8,0],["surfboard",3.5,-7.8,20],
		["bench",0,8,0],["bench",-8,-8,90],
		["tent",-10.8,7.6,30],["duck",-5,6,0],["duck",10,-6,0],
		["crate",8.2,6.8,20],["cooler",9,4.8,0],["chair",11,7.6,180],["barrel",12,5,0],
		["picnic_table",10,0.5,90],["tent",10.5,-6.8,-60],["tree",12,-7.8,0],
	]},
	{"name":"6 - Main Street", "sub":"A corridor with plaza bulges",
	 "shape":[Rect2(-17,-3,34,6), Rect2(-14,-6,8,3), Rect2(-2,3,9,3), Rect2(8,-6,8,3)],
	 "ground":Color(0.45,0.45,0.48), "stripe":Color(0.50,0.50,0.53), "zoneb":Color(0.55,0.52,0.48),
	 "surround":Color(0.32,0.34,0.38), "sky":Color(0.70,0.78,0.88), "edge":Color(0.72,0.45,0.35),
	 "switch":Vector2(-16.2,-2.2), "plate":null, "birdhouse":false,
	 "start":Vector3(-15,0,1.5), "divider":[4.0,-3.0,6.0,0.0],
	 "walls":[[-10,-4.6,6.0,1.6],[2.5,4.6,6.0,1.6],[12,-4.6,6.0,1.6]],
	 "wall_color":Color(0.72,0.45,0.35), "par":[200,4],
	 "intro":"Downtown! Shops, hydrants, lampposts - and traffic at the end.",
	 "layout":[
		["apple",-15.5,0.5,0],["apple",-14.8,1.2,0],["apple",-8,1.8,0],["apple",1,-1.8,0],
		["mug",-13,-1,0],["mug",-5,2.2,0],["mug",2.5,1,0],["mug",0,5.2,0],
		["hydrant",-12,-2.2,0],["hydrant",-4,2.2,0],["hydrant",2,-2.2,0],
		["mailbox",-9,2.3,0],["mailbox",3.2,2.3,0],["mailbox",5,5.2,0],
		["crate",-7,-1.4,15],["crate",-6.3,-1.5,-10],["crate",3,1.8,25],
		["barrel",-11,-0.5,0],["barrel",-2,-1.5,0],
		["lamppost",-13.5,-2.3,0],["lamppost",-5.5,2.3,0],["lamppost",1.5,-2.3,0],
		["bench",-8.5,0.4,0],["bench",0.5,0.5,90],["duck",-6,0.6,0],
		["pot",-14,2.2,0],["pot",-1,5.2,0],["umbrella",-1.5,-2.0,0],
		["crate",6,1.8,20],["hydrant",7,-1,0],["mailbox",8,2.3,0],["lamppost",10,2.3,0],
		["bench",11,0.4,0],["barrel",12,-1.6,0],["picnic_table",14.5,0.8,90],
		["car",15.2,-1.2,0],["car",6.8,-1.5,180],
	]},
	{"name":"7 - The Harbor", "sub":"Islands and bridges over the water",
	 "shape":[Rect2(-13,-8,11,10), Rect2(-2,-4,5,3), Rect2(3,-8,10,8), Rect2(6,0,3,4), Rect2(3,4,10,5)],
	 "ground":Color(0.62,0.55,0.42), "stripe":Color(0.68,0.60,0.47), "zoneb":Color(0.72,0.58,0.40),
	 "surround":Color(0.16,0.50,0.68), "sky":Color(0.58,0.80,0.90), "edge":Color(0.45,0.32,0.20),
	 "switch":null, "plate":Vector2(-11.4,0.8), "birdhouse":false,
	 "start":Vector3(-11,0,-6), "divider":[0.5,-4.0,-1.0,-2.5], "walls":[],
	 "wall_color":Color(0.30,0.60,0.72), "par":[220,3],
	 "intro":"Island-hop the harbor. Heavy cargo on the plate opens the bridge gate.",
	 "layout":[
		["apple",-11.5,-5.5,0],["apple",-10.8,-4.8,0],["apple",-6,-6.8,0],["apple",-3.4,-1.4,0],
		["ball",-8,-5,0],["ball",-4,-3.4,0],
		["bucket",-11,-2,0],["bucket",-3,-6.4,0],["bucket",-6,-1.2,0],
		["bottle",-9,-6.8,0],["bottle",-3.2,0.8,0],
		["barrel",-11,-0.6,0],["barrel",-10.2,-0.4,0],["barrel",-5,-6.8,0],["barrel",-7.5,-2.6,0],
		["crate",-8.6,-1.6,15],["crate",-7.9,-1.7,-10],["crate",-4.6,-5.2,25],
		["cooler",-9.4,-3.4,10],["cooler",-5.6,-4.2,0],
		["chair",-6.4,-5.8,160],["chair",-3.6,-2.8,90],
		["lamppost",-12.2,-7.2,0],["lamppost",-3.2,-7.2,0],
		["bench",-8,-7.0,0],["duck",-7,-3.6,0],["duck",8,-5,0],
		["crate",4.2,-6.8,20],["barrel",5,-3,0],["cooler",6.6,-6.4,0],["chair",11,-2,180],
		["picnic_table",9.5,-4.5,90],["tent",11,6.8,45],["boat",7.5,6.2,90],
		["crate",4.4,7.6,15],["barrel",11.8,4.8,0],
	]},
	{"name":"8 - Garden Spiral", "sub":"Spiral in to the target, then feast",
	 "shape":[Rect2(-13,5,26,4), Rect2(-13,-9,4,14), Rect2(-13,-9,22,4), Rect2(5,-9,4,13),
		Rect2(-6,1,15,4), Rect2(-6,-5,4,6), Rect2(-6,-5,9,4), Rect2(9,1,4,8)],
	 "ground":Color(0.24,0.55,0.24), "stripe":Color(0.29,0.60,0.28), "zoneb":Color(0.85,0.75,0.55),
	 "surround":Color(0.14,0.36,0.17), "sky":Color(0.56,0.80,0.90), "edge":Color(0.18,0.42,0.18),
	 "switch":Vector2(-1.5,-3.0), "plate":null, "birdhouse":false,
	 "start":Vector3(-11.5,0,7), "divider":[9.0,1.0,9.0,5.0], "walls":[],
	 "wall_color":Color(0.18,0.42,0.18), "par":[240,4],
	 "intro":"Spiral in to the target at the center - it opens the patio gate!",
	 "layout":[
		["apple",-11,6.2,0],["apple",-11.8,7.2,0],["apple",-5,7.4,0],["apple",5,7.4,0],
		["duck",-8,7,0],["duck",-11,-6,0],
		["ball",-11,-2,0],["ball",-7,-7.4,0],
		["pot",-11.2,0.5,0],["pot",-4,6.2,0],["pot",6,-7.4,0],
		["bucket",-11,-4.6,0],["bucket",0,6.4,0],
		["chair",-11,2.8,90],["chair",3,7.4,180],
		["bench",-5,-7.6,0],["crate",-11,-7.6,15],
		["bottle",-4,2.6,0],["mug",-3.4,3.4,0],["apple",1,-7.2,0],
		["cooler",-1.5,2.8,0],["barrel",6.8,2.8,0],
		["umbrella",2.5,3.0,0],["campfire",-4.2,-3.0,0],
		["crate",10.2,2.2,20],["cooler",11,4.2,0],["chair",11.4,6.6,180],
		["picnic_table",11,7.6,90],["tent",11,3.2,0],["barrel",10.2,5.6,0],["tree",6.8,-7.4,0],
	]},
]
var level_idx := 0
var plate_node: MeshInstance3D
func L() -> Dictionary: return LEVELS[level_idx]

var hole_pos := Vector3(-5, 0, 0)
var hole_r := 0.35
var hole_target_r := 0.35
var facing := Vector3(1, 0, 0)
var hole_vel := Vector3.ZERO
var aim_target := Vector3(4, 0, 0)   # where the catapult will land the snack
var aim_ring: MeshInstance3D
var ground_mats: Array = []
var touch_t := 0.0
var touch_pos := Vector2.ZERO
var props: Array = []            # dicts: body, type, state, t
var stored: Array = []           # eaten prop dicts (catapult ammo, LIFO)
var gate_open := false
var eaten_count := 0
var eject_count := 0
var elapsed := 0.0
var won := false
var dragging := false
var drag_target := Vector3.ZERO
var hint_stage := 0

var hole_node: Node3D
var hole_disc: MeshInstance3D
var hole_rim: MeshInstance3D
var ground_slabs: Array = []  # moving ground collision with a real hole in it
var gate_node: Node3D
var switch_node: Node3D
var camera: Camera3D
var hud_count: Label
var hud_hint: Label
var hud_size: ProgressBar
var win_panel: PanelContainer
var win_label: Label
var audio: Array = []
var music_player: AudioStreamPlayer
var music_btn: Button
var music_started := false
var music_muted := false
var rng := RandomNumberGenerator.new()
var saved_stars: Dictionary = {}
func _load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://gulp_save.cfg") == OK:
		for i in range(LEVELS.size()):
			saved_stars[i] = int(cfg.get_value("stars", "level_%d" % i, 0))
		music_muted = bool(cfg.get_value("prefs", "music_muted", false))
func _save_stars(stars: int) -> void:
	if stars > int(saved_stars.get(level_idx, 0)):
		saved_stars[level_idx] = stars
	var cfg := ConfigFile.new()
	for i in range(LEVELS.size()):
		cfg.set_value("stars", "level_%d" % i, int(saved_stars.get(i, 0)))
	cfg.set_value("prefs", "music_muted", music_muted)
	cfg.save("user://gulp_save.cfg")

func _ready() -> void:
	rng.randomize()
	_load_save()
	if Engine.has_meta("gulp_level"):
		level_idx = clampi(int(Engine.get_meta("gulp_level")), 0, LEVELS.size() - 1)
	var args0 := OS.get_cmdline_user_args()
	var li := args0.find("--level")
	if li >= 0 and li + 1 < args0.size():
		level_idx = clampi(int(args0[li + 1]) - 1, 0, LEVELS.size() - 1)
	hole_pos = L().get("start", Vector3(-5, 0, 0))
	if not in_shape(hole_pos.x, hole_pos.z, 0.3):
		var q0: Rect2 = L().shape[0]
		hole_pos = Vector3(q0.position.x + q0.size.x / 2.0, 0, q0.position.y + q0.size.y / 2.0)
	aim_target = hole_pos + Vector3(4, 0, 0)
	_build_environment()
	_build_yard()
	_build_hole()
	for entry in L().layout:
		_spawn_prop(entry[0], Vector3(entry[1], 0, entry[2]), deg_to_rad(entry[3]))
	if level_idx == 0:
		props[17].body.position.y = 0.62  # stacked crate
	if L().birdhouse:
		_build_birdhouse()
	if L().switch != null:
		_build_switch()
	if L().plate != null:
		_build_plate()
	_build_hud()
	_build_audio()
	_update_hud()
	var args := OS.get_cmdline_user_args()
	if "--test" in args:
		_run_test()
	elif "--chokepoints" in args:
		_run_chokepoints()
	elif "--screenshot" in args:
		_run_screenshot(args)

# ---------------------------------------------------------------- building
func _mat(c: Color, rough := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m

const PATTERNS := [0, 1, 2, 0, 0, 3, 4, 0]  # grass, tile, sand, pavement, planks
func _ground_mat(c: Color, pattern_override := -1, surround := false) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
uniform vec4 albedo : source_color;
uniform vec3 hole_pos;
uniform float hole_r;
uniform int pattern;
uniform float surround_flag;
varying vec3 wp;
varying vec3 wn;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	// only up-facing island ground gets the hole cut - skirt sides and
	// everything outside the footprint stay intact
	if (surround_flag < 0.5 && wn.y > 0.5 && distance(wp.xz, hole_pos.xz) < hole_r) discard;
	vec3 col = albedo.rgb;
	vec2 g = wp.xz;
	float n = hash(floor(g * 7.0));
	float n2 = hash(floor(g * 23.0));
	if (pattern == 0) {            // grass: two-tone speckle + blade flecks
		col *= 0.90 + n * 0.18;
		if (n2 > 0.86) col *= 1.22;
		if (n2 < 0.10) col *= 0.78;
	} else if (pattern == 1) {     // kitchen tile checker + grout
		float chk = mod(floor(g.x) + floor(g.y), 2.0);
		col *= 0.92 + chk * 0.13;
		vec2 f = fract(g);
		if (f.x < 0.045 || f.y < 0.045) col *= 0.72;
		col *= 0.97 + n2 * 0.05;
	} else if (pattern == 2) {     // sand: fine grain + ripple bands
		col *= 0.94 + n2 * 0.11;
		col *= 1.0 + sin(g.x * 2.4 + sin(g.y * 1.7) * 1.6) * 0.035;
		if (n > 0.93) col *= 0.82;
	} else if (pattern == 3) {     // pavement slabs + asphalt speckle
		vec2 f = fract(g * 0.5);
		if (f.x < 0.03 || f.y < 0.03) col *= 0.68;
		col *= 0.92 + n2 * 0.14;
	} else if (pattern == 5) {     // water: drifting wave bands + sparkle
		float w = sin(g.x * 1.4 + TIME * 0.7 + sin(g.y * 1.1 - TIME * 0.5) * 2.0);
		col *= 0.94 + w * 0.07;
		if (hash(floor(g * 3.0) + floor(TIME * 1.5)) > 0.965) col *= 1.35;
	} else if (pattern == 4) {     // dock planks: boards, gaps, grain
		float board = floor(g.y * 1.6);
		col *= 0.90 + hash(vec2(board, 3.7)) * 0.20;
		float f = fract(g.y * 1.6);
		if (f < 0.07) col *= 0.55;
		col *= 0.96 + sin(g.x * 14.0 + board * 9.0) * 0.045;
		float joint = fract(g.x * 0.34 + hash(vec2(board, 1.3)));
		if (joint < 0.02) col *= 0.70;
	}
	// soft darkening right at the hole rim sells the depth (top faces only)
	if (surround_flag < 0.5 && wn.y > 0.5) {
		float d = distance(wp.xz, hole_pos.xz);
		col *= mix(0.55, 1.0, smoothstep(hole_r, hole_r + 0.55, d));
	}
	ALBEDO = col;
	ROUGHNESS = 0.95;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("albedo", c)
	m.set_shader_parameter("hole_pos", hole_pos)
	m.set_shader_parameter("hole_r", hole_r)
	m.set_shader_parameter("pattern", pattern_override if pattern_override >= 0 else PATTERNS[level_idx])
	m.set_shader_parameter("surround_flag", 1.0 if surround else 0.0)
	ground_mats.append(m)
	return m

func _box(parent: Node, pos: Vector3, size: Vector3, c: Color, shadow := true, ground := false, pattern := -1, surround := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = _ground_mat(c, pattern, surround) if ground else _mat(c)
	mi.mesh = bm
	mi.position = pos
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _static_box(pos: Vector3, size: Vector3) -> StaticBody3D:
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	sb.add_child(cs)
	sb.position = pos
	add_child(sb)
	return sb

func _build_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = L().sky.darkened(0.25)
	sky_mat.sky_horizon_color = L().sky.lightened(0.35)
	sky_mat.ground_bottom_color = L().surround.darkened(0.3)
	sky_mat.ground_horizon_color = L().sky.lightened(0.2)
	sky.sky_material = sky_mat
	env.sky = sky
	env.fog_enabled = true
	env.fog_light_color = L().sky.lightened(0.3)
	env.fog_density = 0.0022
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.82, 0.95)
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.25
	env.adjustment_contrast = 1.06
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -35, 0)
	sun.light_energy = 1.25
	sun.light_color = Color(1.0, 0.96, 0.88)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)
	camera = Camera3D.new()
	camera.fov = 47.0
	add_child(camera)
	_update_camera(1.0)

func yard() -> Rect2:
	var r: Rect2 = L().shape[0]
	for q in L().shape:
		r = r.merge(q)
	return r

func _in_shape_raw(x: float, z: float) -> bool:
	for q in L().shape:
		if x >= q.position.x and x <= q.end.x and z >= q.position.y and z <= q.end.y:
			return true
	return false

func in_shape(x: float, z: float, margin := 0.0) -> bool:
	if margin <= 0.0:
		for q in L().shape:
			if x >= q.position.x + margin and x <= q.end.x - margin and z >= q.position.y + margin and z <= q.end.y - margin:
				return true
		return false
	# Margin shrinks only the exposed boundary. Shape rects often touch
	# edge-to-edge (alcove seams, bridges); shrinking each rect separately
	# made the seam itself impassable. Instead require the point and its
	# margin-offset neighbours to all be inside the union.
	if not _in_shape_raw(x, z):
		return false
	return _in_shape_raw(x + margin, z) and _in_shape_raw(x - margin, z) \
		and _in_shape_raw(x, z + margin) and _in_shape_raw(x, z - margin)

func _build_yard() -> void:
	var yd := yard()
	var cx := yd.position.x + yd.size.x / 2.0
	var cz := yd.position.y + yd.size.y / 2.0
	# the world beyond the edge: pond / bay / harbor water / dark floor
	_box(self, Vector3(cx, -0.85, cz), Vector3(90, 0.5, 70), L().surround, false, true, 5 if level_idx in [0, 2, 4, 6] else 0, true)
	# footprint ground: one slab per shape rect, with a darker skirt so the
	# level reads as a raised diorama island, whatever its outline
	for q in L().shape:
		var qcx: float = q.position.x + q.size.x / 2.0
		var qcz: float = q.position.y + q.size.y / 2.0
		_box(self, Vector3(qcx, -0.38, qcz), Vector3(q.size.x + 0.35, 0.62, q.size.y + 0.35), L().edge.darkened(0.15), false, true)
		_box(self, Vector3(qcx, -0.13, qcz), Vector3(q.size.x, 0.26, q.size.y), L().ground, false, true)
		# mow / plank stripes clipped to this rect
		var n := int(q.size.x / 3.5)
		for i in range(n):
			_box(self, Vector3(q.position.x + 1.25 + i * 3.5, 0.004, qcz), Vector3(1.75, 0.012, q.size.y - 0.15), L().stripe, false, true)
	# zone B tint: everything past the divider
	var div: Array = L().divider
	for q in L().shape:
		if q.end.x > div[0]:
			var zx0: float = maxf(q.position.x, div[0])
			_box(self, Vector3((zx0 + q.end.x) / 2.0, 0.008, q.position.y + q.size.y / 2.0),
				Vector3(q.end.x - zx0, 0.014, q.size.y - 0.3), L().zoneb, false, true)
	# ground collision: 4 slabs + 4 corner fillers that track the hole,
	# leaving a real opening props can tip, bridge and fall into
	for i in range(8):
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3.ONE
		cs.shape = shape
		sb.add_child(cs)
		add_child(sb)
		ground_slabs.append(sb)
	_update_ground_slabs()
	_build_boundary()
	_build_divider()
	# interior walls: counters / piers / stalls / hedges
	var wall_h: float = L().get("wall_h", 1.1)
	var stall_i := 0
	for w in L().get("walls", []):
		_box(self, Vector3(w[0], wall_h / 2.0, w[1]), Vector3(w[2], wall_h, w[3]), L().get("wall_color", Color(0.5,0.4,0.3)))
		_box(self, Vector3(w[0], wall_h + 0.05, w[1]), Vector3(w[2] + 0.15, 0.1, w[3] + 0.15), L().get("wall_color", Color(0.5,0.4,0.3)).lightened(0.18))
		_static_box(Vector3(w[0], 0.55, w[1]), Vector3(w[2], 1.1, w[3]))
		if level_idx == 3:
			# market stall dressing: striped canopy on posts + produce crates
			var canopy_cols := [Color(0.85, 0.25, 0.20), Color(0.15, 0.55, 0.50), Color(0.95, 0.60, 0.15)]
			var cc: Color = canopy_cols[stall_i % canopy_cols.size()]
			var horiz: bool = w[2] >= w[3]
			var length: float = maxf(w[2], w[3])
			var nseg := int(length / 0.85)
			for i in range(nseg):
				var t := -length / 2.0 + (i + 0.5) * (length / nseg)
				var seg_col := cc if i % 2 == 0 else Color(0.96, 0.93, 0.85)
				var pos := Vector3(w[0] + t, wall_h + 0.85, w[1]) if horiz else Vector3(w[0], wall_h + 0.85, w[1] + t)
				var seg := _box(self, pos, Vector3(length / nseg + 0.02, 0.07, w[3] + 0.7) if horiz else Vector3(w[2] + 0.7, 0.07, length / nseg + 0.02), seg_col)
				seg.rotation.x = 0.10 if horiz else 0.0
				seg.rotation.z = 0.0 if horiz else 0.10
			for sx in [-1.0, 1.0]:
				for sz in [-1.0, 1.0]:
					_box(self, Vector3(w[0] + sx * (w[2] / 2.0 - 0.08), wall_h + 0.42, w[1] + sz * (w[3] / 2.0 + 0.22)), Vector3(0.09, 0.85, 0.09), Color(0.42, 0.28, 0.16))
			var produce := [Color(0.85, 0.20, 0.15), Color(0.95, 0.55, 0.10), Color(0.30, 0.65, 0.25), Color(0.95, 0.80, 0.20)]
			for i in range(4):
				var t2 := -length / 2.0 + (i + 0.5) * (length / 4.0)
				var cpos := Vector3(w[0] + t2, wall_h + 0.22, w[1]) if horiz else Vector3(w[0], wall_h + 0.22, w[1] + t2)
				_box(self, cpos, Vector3(0.72, 0.26, 0.62) if horiz else Vector3(0.62, 0.26, 0.72), Color(0.62, 0.42, 0.22))
				for j in range(3):
					var sm2 := MeshInstance3D.new()
					var sph := SphereMesh.new()
					sph.radius = 0.13
					sph.height = 0.26
					sph.material = _mat(produce[(stall_i + i + j) % produce.size()])
					sm2.mesh = sph
					sm2.position = cpos + Vector3((j - 1) * 0.2, 0.20, 0.0)
					add_child(sm2)
		stall_i += 1
	_build_decor()

func _build_boundary() -> void:
	# curb + fence posts along every exposed footprint edge (1m cells)
	var cells := {}
	for q in L().shape:
		var x0 := int(floor(q.position.x))
		var x1 := int(ceil(q.end.x))
		var z0 := int(floor(q.position.y))
		var z1 := int(ceil(q.end.y))
		for ix in range(x0, x1):
			for iz in range(z0, z1):
				if in_shape(ix + 0.5, iz + 0.5):
					cells[Vector2i(ix, iz)] = true
	var fence_scene: PackedScene = load("res://assets/fence_panel.glb")
	var post_every := 0
	for c in cells:
		var dirs := [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]
		for d in dirs:
			if cells.has(c + d):
				continue
			var ex: float = c.x + 0.5 + d.x * 0.5
			var ez: float = c.y + 0.5 + d.y * 0.5
			var horiz: bool = d.y != 0
			_box(self, Vector3(ex, 0.14, ez), Vector3(1.04, 0.28, 0.22) if horiz else Vector3(0.22, 0.28, 1.04), L().edge)
			post_every += 1
			if post_every % 3 == 0:
				var f: Node3D = fence_scene.instantiate()
				f.position = Vector3(ex, 0, ez)
				f.rotation.y = 0.0 if horiz else PI / 2
				f.scale = Vector3(0.55, 0.8, 0.55)
				add_child(f)

func _build_divider() -> void:
	var div: Array = L().divider
	var dx: float = div[0]
	var gz: float = div[3]
	var fence_scene: PackedScene = load("res://assets/fence_panel.glb")
	var z := float(div[1]) + 0.5
	while z < float(div[2]):
		if absf(z - gz) > GATE_HALF + 0.45:
			var f: Node3D = fence_scene.instantiate()
			f.position = Vector3(dx, 0, z)
			f.rotation.y = PI / 2
			add_child(f)
			_static_box(Vector3(dx, 0.55, z), Vector3(0.25, 1.1, 1.05))
		z += 1.0
	gate_node = Node3D.new()
	gate_node.position = Vector3(dx, 0, gz - GATE_HALF)
	add_child(gate_node)
	var gate_panel: Node3D = fence_scene.instantiate()
	gate_panel.scale = Vector3(1.55, 1.0, 1.0)
	gate_panel.position = Vector3(0, 0, GATE_HALF)
	gate_panel.rotation.y = PI / 2
	gate_node.add_child(gate_panel)
	# gate posts with gold caps so the locked gate reads at a glance
	for sgn in [-1.0, 1.0]:
		_box(self, Vector3(dx, 0.75, gz + sgn * (GATE_HALF + 0.12)), Vector3(0.3, 1.5, 0.3), L().edge.darkened(0.1))
		var cap := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.22
		sm.height = 0.44
		sm.material = _mat(Color(1.0, 0.78, 0.25), 0.35)
		cap.mesh = sm
		cap.position = Vector3(dx, 1.62, gz + sgn * (GATE_HALF + 0.12))
		add_child(cap)

var clouds: Array = []
func _build_decor() -> void:
	# deterministic scatter: flowers / tufts / pebbles inside, trees outside
	var drng := RandomNumberGenerator.new()
	drng.seed = 1234 + level_idx * 777
	var yd := yard()
	# (no ground scatter: pebbles/tufts read as edible props - texture only)
	# backdrop trees / bushes beyond the edge + drifting clouds
	for i in range(14):
		var ang := drng.randf() * TAU
		var rad := drng.randf_range(0.62, 0.85)
		var px: float = yd.position.x + yd.size.x / 2.0 + cos(ang) * yd.size.x * rad
		var pz: float = yd.position.y + yd.size.y / 2.0 + sin(ang) * yd.size.y * rad
		if in_shape(px, pz, -1.5):
			continue
		var trunk := MeshInstance3D.new()
		var tm := CylinderMesh.new()
		tm.top_radius = 0.16
		tm.bottom_radius = 0.22
		tm.height = 1.6
		tm.material = _mat(Color(0.42, 0.28, 0.16))
		trunk.mesh = tm
		trunk.position = Vector3(px, 0.2, pz)
		add_child(trunk)
		var canopy := MeshInstance3D.new()
		var cm2 := SphereMesh.new()
		cm2.radius = drng.randf_range(0.8, 1.3)
		cm2.height = cm2.radius * 1.7
		cm2.material = _mat(Color(0.16, 0.44, 0.20))
		canopy.mesh = cm2
		canopy.position = Vector3(px, 1.9, pz)
		add_child(canopy)
	for i in range(7):
		var cloud := Node3D.new()
		for j in range(3):
			var puff := MeshInstance3D.new()
			var pm := SphereMesh.new()
			pm.radius = drng.randf_range(1.2, 2.2)
			pm.height = pm.radius * 0.9
			var pmat := StandardMaterial3D.new()
			pmat.albedo_color = Color(1, 1, 1, 0.85)
			pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			pm.material = pmat
			puff.mesh = pm
			puff.position = Vector3(j * 1.6 - 1.6, drng.randf_range(-0.2, 0.3), drng.randf_range(-0.5, 0.5))
			puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cloud.add_child(puff)
		cloud.position = Vector3(drng.randf_range(yd.position.x - 6, yd.end.x + 6), drng.randf_range(11, 15), drng.randf_range(yd.position.y - 8, yd.position.y + 2))
		add_child(cloud)
		clouds.append(cloud)


func _hole_mask_mat(c: Color) -> ShaderMaterial:
	# Discard hole fragments outside the island footprint so the black
	# disc / rim never renders over the water at the edges.
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
uniform vec4 albedo : source_color;
uniform vec4 rects[8];
uniform int rect_count;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	bool inside = false;
	for (int i = 0; i < rect_count; i++) {
		vec4 r = rects[i];
		if (wp.x >= r.x && wp.x <= r.x + r.z && wp.z >= r.y && wp.z <= r.y + r.w) inside = true;
	}
	if (!inside) discard;
	ALBEDO = albedo.rgb;
	ROUGHNESS = 1.0;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("albedo", c)
	var rects: Array = []
	for q in L().shape:
		rects.append(Vector4(q.position.x, q.position.y, q.size.x, q.size.y))
	while rects.size() < 8:
		rects.append(Vector4(0, 0, -1, -1))
	m.set_shader_parameter("rects", rects)
	m.set_shader_parameter("rect_count", L().shape.size())
	return m

func _build_hole() -> void:
	hole_node = Node3D.new()
	add_child(hole_node)
	hole_disc = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.0
	cm.bottom_radius = 0.82
	cm.height = 0.10
	cm.radial_segments = 40
	cm.material = _hole_mask_mat(Color(0.02, 0.02, 0.03))
	hole_disc.mesh = cm
	hole_disc.position.y = -0.45  # below ground: objects sink IN FRONT of the black, not under a lid
	hole_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hole_node.add_child(hole_disc)
	# funnel interior so objects visibly sink deep before vanishing
	var funnel := MeshInstance3D.new()
	var fm := CylinderMesh.new()
	fm.top_radius = 1.0
	fm.bottom_radius = 0.80
	fm.height = 2.6
	fm.radial_segments = 40
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.02, 0.02, 0.03)
	fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fmat.roughness = 1.0
	fmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	fm.material = fmat
	funnel.mesh = fm
	funnel.name = "funnel"
	funnel.position.y = -1.3
	funnel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	funnel.visible = false
	hole_node.add_child(funnel)
	hole_rim = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.94
	tm.outer_radius = 1.10
	tm.rings = 40
	tm.ring_segments = 10
	tm.material = _hole_mask_mat(Color(0.45, 0.32, 0.18))
	hole_rim.mesh = tm
	hole_rim.position.y = 0.03
	hole_rim.scale.y = 0.35
	hole_rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hole_node.add_child(hole_rim)
	# subtle landing ring only (no arrow)
	aim_ring = MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = 0.30
	rm.outer_radius = 0.38
	rm.rings = 24
	rm.ring_segments = 8
	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = Color(1.0, 0.85, 0.4, 0.55)
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.material = ring_mat
	aim_ring.mesh = rm
	aim_ring.scale.y = 0.25
	aim_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(aim_ring)
	_apply_hole_transform()

func _apply_hole_transform() -> void:
	hole_node.position = hole_pos
	for gm in ground_mats:
		gm.set_shader_parameter("hole_pos", hole_pos)
		gm.set_shader_parameter("hole_r", hole_r * 0.98)
	hole_disc.scale = Vector3(hole_r, 1, hole_r)
	var funnel := hole_node.get_node_or_null("funnel")
	if funnel:
		funnel.scale = Vector3(hole_r, 1, hole_r)
	hole_rim.scale = Vector3(hole_r, 0.35, hole_r)
	_update_ground_slabs()

func _set_slab(i: int, cx: float, cz: float, sx: float, sz: float, rot := 0.0) -> void:
	var sb: StaticBody3D = ground_slabs[i]
	sb.position = Vector3(cx, -0.5, cz)
	sb.rotation.y = rot
	sb.scale = Vector3(maxf(sx, 0.01), 1.0, maxf(sz, 0.01))

func _update_ground_slabs() -> void:
	if ground_slabs.size() < 8:
		return
	var r := hole_r * 0.98
	var hx := hole_pos.x
	var hz := hole_pos.z
	# left / right slabs (full depth), top / bottom strips between them
	_set_slab(0, (-16.0 + hx - r) / 2.0, 0, (hx - r) + 16.0, 24.0)
	_set_slab(1, (16.0 + hx + r) / 2.0, 0, 16.0 - (hx + r), 24.0)
	_set_slab(2, hx, (-12.0 + hz - r) / 2.0, r * 2.0, (hz - r) + 12.0)
	_set_slab(3, hx, (12.0 + hz + r) / 2.0, r * 2.0, 12.0 - (hz + r))
	# corner fillers so the opening reads round, not square
	var c := r * 0.86
	var cs := r * 0.46
	_set_slab(4, hx - c, hz - c, cs, cs, PI / 4)
	_set_slab(5, hx + c, hz - c, cs, cs, PI / 4)
	_set_slab(6, hx - c, hz + c, cs, cs, PI / 4)
	_set_slab(7, hx + c, hz + c, cs, cs, PI / 4)

func _spawn_prop(type: String, pos: Vector3, rot_y: float) -> Dictionary:
	var body := RigidBody3D.new()
	body.mass = TYPES[type][3]
	body.collision_layer = 2
	body.collision_mask = 1 | 2
	body.contact_monitor = true
	body.max_contacts_reported = 4
	body.position = pos + Vector3(0, TYPES[type][2].y / 2.0 + 0.02, 0)
	body.rotation.y = rot_y
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = TYPES[type][2]
	cs.shape = shape
	body.add_child(cs)
	var mesh: Node3D = (load("res://assets/%s.glb" % type) as PackedScene).instantiate()
	mesh.position.y = -TYPES[type][2].y / 2.0
	body.add_child(mesh)
	add_child(body)
	var p := {"body": body, "type": type, "state": "idle", "t": 0.0, "home_y": body.position.y, "home_xz": Vector2(pos.x, pos.z), "seed": randf() * 10.0}
	body.set_meta("prop", p)
	props.append(p)
	return p

func _build_birdhouse() -> void:
	# pole (static) + birdhouse rigid body resting on top
	var pole := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.05
	cm.bottom_radius = 0.05
	cm.height = 2.3
	cm.material = _mat(Color(0.42, 0.26, 0.13))
	pole.mesh = cm
	pole.position = BIRDHOUSE_POS + Vector3(0, 1.15, 0)
	add_child(pole)
	_static_box(BIRDHOUSE_POS + Vector3(0, 1.15, 0), Vector3(0.12, 2.3, 0.12))
	var p := _spawn_prop("birdhouse", BIRDHOUSE_POS, 0.4)
	p.body.position.y = 2.3 + TYPES["birdhouse"][2].y / 2.0
	p.state = "perched"

func _build_switch() -> void:
	switch_node = (load("res://assets/target_switch.glb") as PackedScene).instantiate()
	switch_node.position = Vector3(L().switch.x, 0, L().switch.y)
	switch_node.rotation.y = deg_to_rad(35)
	add_child(switch_node)
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var cs := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.15
	cs.shape = shape
	cs.position = Vector3(0, 1.35, 0)
	area.add_child(cs)
	switch_node.add_child(area)
	area.body_entered.connect(_on_switch_body)

func _build_plate() -> void:
	plate_node = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.85
	cm.bottom_radius = 0.95
	cm.height = 0.12
	cm.radial_segments = 28
	cm.material = _mat(Color(0.85, 0.30, 0.25), 0.5)
	plate_node.mesh = cm
	plate_node.position = Vector3(L().plate.x, 0.06, L().plate.y)
	add_child(plate_node)

func _open_gate(msg: String) -> void:
	if gate_open:
		return
	gate_open = true
	_play("ding")
	_play("sparkle")
	_burst(gate_node.position + Vector3(0, 1.2, GATE_HALF), 42, 3.6)
	_set_hint(msg)
	hint_stage = 4
	var tw := create_tween()
	tw.tween_property(gate_node, "rotation:y", deg_to_rad(-105), 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

var hud_time: Label
func _style_btn(b: Button, bg: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.corner_radius_top_left = 12
	sb.corner_radius_top_right = 12
	sb.corner_radius_bottom_left = 12
	sb.corner_radius_bottom_right = 12
	sb.content_margin_left = 9
	sb.content_margin_right = 9
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	b.add_theme_stylebox_override("normal", sb)
	var hov := sb.duplicate()
	hov.bg_color = bg.lightened(0.15)
	b.add_theme_stylebox_override("hover", hov)
	b.add_theme_stylebox_override("pressed", hov)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)


func _icon_tex(kind: String, count := 1) -> ImageTexture:
	# Drawn icons: the web font lacks star/music/reset glyphs (tofu boxes)
	var w := 54 if kind == "stars" else 36
	var img := Image.create(w, 36, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var gold := Color(1.0, 0.80, 0.25)
	var white := Color.WHITE
	for y in range(36):
		for x in range(w):
			var on := false
			var col := white
			if kind == "stars":
				for i in range(count):
					var cx := 9.0 + i * 18.0
					var dx := absf(x - cx)
					var dy := y - 18.0
					# 5-point star approx: diamond + side points
					if (dx < 3.0 and dy > -11.0 and dy < 9.0) or (absf(dy + 2.0) < 3.0 and dx < 11.0) or (dy > 2.0 and dy < 11.0 and absf(dx - (dy - 2.0) * 0.7) < 3.0):
						on = true
						col = gold
			elif kind == "music" or kind == "music_off":
				# eighth note: head ellipse + stem + flag
				var hx := (x - 13.0) / 7.0
				var hy := (y - 27.0) / 5.0
				if hx * hx + hy * hy < 1.0: on = true
				if x >= 18 and x <= 21 and y >= 6 and y <= 27: on = true
				if y >= 6 and y <= 12 and x >= 21 and x <= 21 + (12 - y): on = true
				if kind == "music_off" and absf(x + y - 36.0) < 2.2: on = true; col = Color(1.0, 0.45, 0.35)
			elif kind == "reset":
				var dx2 := x - 18.0
				var dy2 := y - 18.0
				var r := sqrt(dx2 * dx2 + dy2 * dy2)
				if r > 9.0 and r < 13.0 and not (dx2 > 2.0 and dy2 < -2.0): on = true
				if x >= 22 and x <= 31 and y >= 3 and y <= 12 and (x - 22) + (y - 3) < 11: on = true
			elif kind == "eject":
				if x >= 15 and x <= 21 and y >= 14 and y <= 32: on = true
				if y >= 4 and y < 16 and absf(x - 18.0) < (y - 3) * 0.85: on = true
			if on:
				img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var bar := PanelContainer.new()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = 12
	bar.offset_top = 10
	bar.offset_right = -12
	var bar_sb := StyleBoxFlat.new()
	bar_sb.bg_color = Color(0.08, 0.10, 0.14, 0.55)
	bar_sb.corner_radius_top_left = 16
	bar_sb.corner_radius_top_right = 16
	bar_sb.corner_radius_bottom_left = 16
	bar_sb.corner_radius_bottom_right = 16
	bar_sb.content_margin_left = 16
	bar_sb.content_margin_right = 16
	bar_sb.content_margin_top = 8
	bar_sb.content_margin_bottom = 8
	bar.add_theme_stylebox_override("panel", bar_sb)
	layer.add_child(bar)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	bar.add_child(top)
	var title := Label.new()
	title.text = "GULP!"
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	top.add_child(title)
	var lvl := Label.new()
	lvl.text = L().name + "\n" + L().sub
	lvl.add_theme_font_size_override("font_size", 13)
	lvl.add_theme_color_override("font_color", Color.WHITE)
	top.add_child(lvl)
	for i in range(LEVELS.size()):
		var lb := Button.new()
		var st: int = int(saved_stars.get(i, 0))
		lb.text = str(i + 1)
		if st > 0:
			lb.icon = _icon_tex("stars", st)
			lb.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			lb.add_theme_constant_override("icon_max_width", 40)
		lb.tooltip_text = LEVELS[i].name
		lb.add_theme_font_size_override("font_size", 14)
		_style_btn(lb, Color(0.95, 0.55, 0.15) if i == level_idx else Color(0.25, 0.32, 0.42, 0.9))
		lb.pressed.connect(func() -> void:
			Engine.set_meta("gulp_level", i)
			get_tree().reload_current_scene())
		top.add_child(lb)
	hud_count = Label.new()
	hud_count.add_theme_font_size_override("font_size", 20)
	hud_count.add_theme_color_override("font_color", Color.WHITE)
	top.add_child(hud_count)
	var size_vb := VBoxContainer.new()
	var size_cap := Label.new()
	size_cap.text = "HOLE SIZE"
	size_cap.add_theme_font_size_override("font_size", 12)
	size_cap.add_theme_color_override("font_color", Color(1, 1, 1, 0.75))
	size_vb.add_child(size_cap)
	hud_size = ProgressBar.new()
	hud_size.custom_minimum_size = Vector2(90, 16)
	hud_size.max_value = 2.3
	hud_size.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(1.0, 0.72, 0.20)
	fill.corner_radius_top_left = 8
	fill.corner_radius_top_right = 8
	fill.corner_radius_bottom_left = 8
	fill.corner_radius_bottom_right = 8
	hud_size.add_theme_stylebox_override("fill", fill)
	size_vb.add_child(hud_size)
	top.add_child(size_vb)
	hud_time = Label.new()
	hud_time.add_theme_font_size_override("font_size", 17)
	hud_time.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
	top.add_child(hud_time)
	var spacer := Control.new()
	top.add_child(spacer)
	music_btn = Button.new()
	music_btn.icon = _icon_tex("music_off" if music_muted else "music")
	music_btn.tooltip_text = "Background music (M)"
	music_btn.add_theme_font_size_override("font_size", 20)
	_style_btn(music_btn, Color(0.25, 0.32, 0.42, 0.9))
	music_btn.pressed.connect(_toggle_music)
	top.add_child(music_btn)
	var reset := Button.new()
	reset.icon = _icon_tex("reset")
	reset.add_theme_font_size_override("font_size", 20)
	reset.tooltip_text = "Reset level (R)"
	_style_btn(reset, Color(0.25, 0.32, 0.42, 0.9))
	reset.pressed.connect(func() -> void: get_tree().reload_current_scene())
	top.add_child(reset)
	var hint_pill := PanelContainer.new()
	hint_pill.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint_pill.offset_left = -400
	hint_pill.offset_right = 400
	hint_pill.offset_top = -78
	hint_pill.offset_bottom = -22
	hint_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hint_sb := StyleBoxFlat.new()
	hint_sb.bg_color = Color(0.08, 0.10, 0.14, 0.62)
	hint_sb.corner_radius_top_left = 26
	hint_sb.corner_radius_top_right = 26
	hint_sb.corner_radius_bottom_left = 26
	hint_sb.corner_radius_bottom_right = 26
	hint_sb.content_margin_left = 24
	hint_sb.content_margin_right = 24
	hint_sb.content_margin_top = 8
	hint_sb.content_margin_bottom = 8
	hint_pill.add_theme_stylebox_override("panel", hint_sb)
	layer.add_child(hint_pill)
	hud_hint = Label.new()
	hud_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hud_hint.add_theme_font_size_override("font_size", 25)
	hud_hint.add_theme_color_override("font_color", Color.WHITE)
	hint_pill.add_child(hud_hint)
	var eject := Button.new()
	eject.text = "EJECT"
	eject.icon = _icon_tex("eject")
	eject.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	eject.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	eject.offset_left = -230
	eject.offset_right = -24
	eject.offset_top = -116
	eject.offset_bottom = -30
	eject.add_theme_font_size_override("font_size", 32)
	_style_btn(eject, Color(0.90, 0.35, 0.20))
	eject.pressed.connect(_eject)
	layer.add_child(eject)
	# intro title card that fades away
	var card := PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.offset_left = -330
	card.offset_right = 330
	card.offset_top = -165
	card.offset_bottom = -55
	var card_sb := StyleBoxFlat.new()
	card_sb.bg_color = Color(0.08, 0.10, 0.14, 0.72)
	card_sb.corner_radius_top_left = 22
	card_sb.corner_radius_top_right = 22
	card_sb.corner_radius_bottom_left = 22
	card_sb.corner_radius_bottom_right = 22
	card_sb.content_margin_top = 18
	card_sb.content_margin_bottom = 18
	card.add_theme_stylebox_override("panel", card_sb)
	layer.add_child(card)
	var card_label := Label.new()
	card_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card_label.add_theme_font_size_override("font_size", 34)
	card_label.add_theme_color_override("font_color", Color.WHITE)
	card_label.text = L().name + "\n" + L().sub
	card.add_child(card_label)
	var fade := create_tween()
	fade.tween_interval(1.7)
	fade.tween_property(card, "modulate:a", 0.0, 0.8)
	fade.tween_callback(card.queue_free)
	# win panel
	win_panel = PanelContainer.new()
	win_panel.set_anchors_preset(Control.PRESET_CENTER)
	win_panel.offset_left = -280
	win_panel.offset_right = 280
	win_panel.offset_top = -190
	win_panel.offset_bottom = 190
	win_panel.visible = false
	var win_sb := StyleBoxFlat.new()
	win_sb.bg_color = Color(0.08, 0.10, 0.14, 0.88)
	win_sb.corner_radius_top_left = 24
	win_sb.corner_radius_top_right = 24
	win_sb.corner_radius_bottom_left = 24
	win_sb.corner_radius_bottom_right = 24
	win_sb.content_margin_left = 28
	win_sb.content_margin_right = 28
	win_sb.content_margin_top = 24
	win_sb.content_margin_bottom = 24
	win_panel.add_theme_stylebox_override("panel", win_sb)
	layer.add_child(win_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	win_panel.add_child(vb)
	win_label = Label.new()
	win_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	win_label.add_theme_font_size_override("font_size", 34)
	win_label.add_theme_color_override("font_color", Color.WHITE)
	vb.add_child(win_label)
	if level_idx < LEVELS.size() - 1:
		var nxt := Button.new()
		nxt.text = "Next level >"
		nxt.add_theme_font_size_override("font_size", 34)
		_style_btn(nxt, Color(0.20, 0.65, 0.30))
		nxt.pressed.connect(func() -> void:
			Engine.set_meta("gulp_level", level_idx + 1)
			get_tree().reload_current_scene())
		vb.add_child(nxt)
	var again := Button.new()
	again.text = "Play again"
	again.add_theme_font_size_override("font_size", 28)
	_style_btn(again, Color(0.25, 0.32, 0.42))
	again.pressed.connect(func() -> void: get_tree().reload_current_scene())
	vb.add_child(again)

func _build_audio() -> void:
	for i in range(6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		audio.append(p)
	music_player = AudioStreamPlayer.new()
	var stream: AudioStreamWAV = load("res://assets/music.wav")
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(stream.get_length() * stream.mix_rate)
	music_player.stream = stream
	music_player.volume_db = -19.0
	add_child(music_player)

func _start_music() -> void:
	# web autoplay rules: only start after a user gesture
	if music_started or music_muted or music_player == null:
		return
	music_started = true
	music_player.play()

func _toggle_music() -> void:
	music_muted = not music_muted
	if music_btn:
		music_btn.icon = _icon_tex("music_off" if music_muted else "music")
	if music_muted:
		music_player.stop()
		music_started = false
	else:
		_start_music()
	_save_stars(int(saved_stars.get(level_idx, 0)))

func _play(name: String, pitch := 1.0) -> void:
	for p in audio:
		if not p.playing:
			p.stream = load("res://assets/%s.wav" % name)
			p.pitch_scale = pitch * rng.randf_range(0.92, 1.08)
			p.play()
			return

# ---------------------------------------------------------------- aim
func _ground_point(screen_pos: Vector2) -> Vector3:
	var from := camera.project_ray_origin(screen_pos)
	var dir := camera.project_ray_normal(screen_pos)
	if dir.y < -0.01:
		return from + dir * (-from.y / dir.y)
	return aim_target

func _clamp_aim() -> void:
	var d := aim_target - hole_pos
	d.y = 0
	var len := d.length()
	if len > 9.0:
		d = d.normalized() * 9.0
	elif len < 1.2:
		d = (d.normalized() if len > 0.01 else facing) * 1.2
	aim_target = hole_pos + d
	aim_target.y = 0

func aim_velocity() -> Vector3:
	_clamp_aim()
	var d := aim_target - hole_pos
	d.y = 0
	var flight := 0.55 + d.length() * 0.09
	var v := d / flight
	v.y = 4.9 * flight + 0.4
	return v

func _update_aim(_delta: float) -> void:
	# right stick aims on controller
	var rs := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if rs.length() > 0.25:
		aim_target = hole_pos + Vector3(rs.x, 0, rs.y) * (2.0 + rs.length() * 6.5)
	_clamp_aim()
	var show := not stored.is_empty() and not won
	aim_ring.visible = show
	if not show:
		return
	var pulse := 1.0 + sin(elapsed * 4.0) * 0.08
	aim_ring.position = aim_target + Vector3(0, 0.06, 0)
	aim_ring.scale = Vector3(pulse, 0.25, pulse)

# ---------------------------------------------------------------- gameplay
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventKey or event is InputEventJoypadButton:
		_start_music()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed
		if dragging:
			_update_drag_target(event.position)
	elif event is InputEventMouseMotion:
		if dragging:
			_update_drag_target(event.position)
		else:
			aim_target = _ground_point(event.position)  # mouse aims
	elif event is InputEventScreenTouch:
		if event.pressed:
			dragging = true
			touch_t = elapsed
			touch_pos = event.position
			_update_drag_target(event.position)
		else:
			dragging = false
			# a quick tap (not a drag) sets the aim target
			if elapsed - touch_t < 0.28 and event.position.distance_to(touch_pos) < 24.0:
				aim_target = _ground_point(event.position)
				drag_target = hole_pos
	elif event is InputEventScreenDrag:
		_update_drag_target(event.position)
	elif event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_A:
			_eject()
		elif event.button_index == JOY_BUTTON_Y:
			get_tree().reload_current_scene()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE, KEY_E]:
			_eject()
		elif event.keycode == KEY_R:
			get_tree().reload_current_scene()
		elif event.keycode == KEY_M:
			_toggle_music()

func _update_drag_target(screen_pos: Vector2) -> void:
	var from := camera.project_ray_origin(screen_pos)
	var dir := camera.project_ray_normal(screen_pos)
	if dir.y < -0.01:
		var t := -from.y / dir.y
		drag_target = from + dir * t

func _physics_process(delta: float) -> void:
	if won:
		return
	elapsed += delta
	for c in clouds:
		c.position.x += delta * 0.35
		if c.position.x > yard().end.x + 14:
			c.position.x = yard().position.x - 14
	_move_hole(delta)
	hole_r = lerpf(hole_r, hole_target_r, minf(1.0, delta * 5.0))
	_apply_hole_transform()
	_update_aim(delta)
	if hud_time:
		hud_time.text = "%d:%02d" % [int(elapsed) / 60, int(elapsed) % 60]
	_update_props(delta)
	_update_camera(delta)

func _move_hole(delta: float) -> void:
	var input := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): input.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): input.x += 1
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): input.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): input.y += 1
	# gamepad: left stick + dpad (Xbox controller via browser Gamepad API)
	var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if stick.length() > 0.18:
		input += stick
	if Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_LEFT): input.x -= 1
	if Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_RIGHT): input.x += 1
	if Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_UP): input.y -= 1
	if Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_DOWN): input.y += 1
	var vel := Vector3.ZERO
	var speed := clampf(5.2 - hole_r * 0.55, 3.0, 5.2)
	if input.length() > 0.01:
		vel = Vector3(input.x, 0, input.y).limit_length(1.0) * speed
	elif dragging:
		var to := drag_target - hole_pos
		to.y = 0
		if to.length() > 0.25:
			vel = to.normalized() * minf(speed, to.length() * 4.0)
	vel = hole_vel.lerp(vel, minf(1.0, delta * 9.0))
	hole_vel = vel
	if vel.length() > 0.1:
		facing = vel.normalized()
	var prev := hole_pos
	hole_pos += vel * delta
	# footprint bounds: slide along edges instead of sticking
	var m := hole_r * 0.38
	if not in_shape(hole_pos.x, hole_pos.z, m):
		if in_shape(hole_pos.x, prev.z, m):
			hole_pos.z = prev.z
		elif in_shape(prev.x, hole_pos.z, m):
			hole_pos.x = prev.x
		else:
			hole_pos = prev
	# divider fence / gate (segment only)
	var div: Array = L().divider
	var dx2: float = div[0]
	var gz2: float = div[3]
	if hole_pos.z > float(div[1]) - 0.2 and hole_pos.z < float(div[2]) + 0.2:
		if gate_open and absf(hole_pos.x - dx2) < 1.6 and absf(hole_pos.z - gz2) < GATE_HALF + 0.9:
			# gentle funnel: a big hole slides through the gate instead of
			# sticking on the fence beside it
			hole_pos.z = lerpf(hole_pos.z, gz2, minf(1.0, delta * 2.2))
		if (prev.x - dx2) * (hole_pos.x - dx2) < 0.0:
			if not gate_open or absf(hole_pos.z - gz2) > GATE_HALF - minf(m, 0.45) * 0.35:
				hole_pos.x = dx2 + signf(prev.x - dx2) * 0.01
				if not gate_open and hint_stage < 3:
					_set_hint("Gate's locked - catapult a snack at the target!" if L().switch != null else "Gate's locked - something heavy on the red plate!")
					hint_stage = 3
	# interior walls block the hole (circle vs box push-out)
	for w in L().get("walls", []):
		var hx: float = float(w[2]) / 2.0 + m
		var hz: float = float(w[3]) / 2.0 + m
		var ddx: float = hole_pos.x - float(w[0])
		var ddz: float = hole_pos.z - float(w[1])
		if absf(ddx) < hx and absf(ddz) < hz:
			if hx - absf(ddx) < hz - absf(ddz):
				hole_pos.x = float(w[0]) + signf(ddx if ddx != 0 else 1.0) * hx
			else:
				hole_pos.z = float(w[1]) + signf(ddz if ddz != 0 else 1.0) * hz

func _update_props(delta: float) -> void:
	if not gate_open and L().plate != null:
		for p in props:
			if p.state in ["idle", "projectile"] and TYPES[p.type][3] >= 4.0:
				var bp: Vector3 = p.body.position
				if Vector2(bp.x - L().plate.x, bp.z - L().plate.y).length() < 0.9 and bp.y < 1.2:
					_open_gate("The plate sinks... pier gate open!")
					break
	for p in props:
		var body: RigidBody3D = p.body
		if p.state in ["idle", "projectile"] and body.position.y > -0.4:
			var outside: bool = not in_shape(body.position.x, body.position.z, -0.15)
			if outside and body.collision_mask != 2:
				body.collision_mask = 2  # over the void: no floor
				body.sleeping = false
			elif not outside and body.collision_mask == 2 and p.state == "idle":
				body.collision_mask = 1 | 2
		if p.state == "idle" and body.position.y < -3.0:
			# splashed into the surround: wash back to its home spot
			body.position = Vector3(p.home_xz.x, p.home_y + 0.4, p.home_xz.y)
			body.linear_velocity = Vector3.ZERO
			body.angular_velocity = Vector3.ZERO
			body.collision_mask = 1 | 2
			_play("pop", 0.7)
			_set_hint("Splash! It washed back ashore.")
		if p.type == "duck" and p.state == "idle" and body.position.y > -0.2:
			var away := body.position - hole_pos
			away.y = 0
			var caught: bool = TYPES[p.type][0] <= hole_r and away.length() < hole_r * 0.75
			# hysteresis so flee/wander doesn't flip every frame
			if away.length() < 3.0:
				p.fleeing = true
			elif away.length() > 3.8:
				p.fleeing = false
			var want_dir: Vector3
			var spd := 0.0
			if caught:
				want_dir = Vector3.ZERO
			elif p.get("fleeing", false):
				want_dir = away.normalized()
				spd = 2.4
			else:
				want_dir = Vector3(sin(elapsed * 0.35 + p.seed), 0, cos(elapsed * 0.27 + p.seed))
				spd = 0.9
			# steer smoothly toward the wanted heading instead of snapping
			var cur := Vector3(body.linear_velocity.x, 0, body.linear_velocity.z)
			var target := want_dir * spd
			var steered := cur.lerp(target, minf(1.0, delta * 3.0))
			body.linear_velocity.x = steered.x
			body.linear_velocity.z = steered.z
			if caught:
				body.linear_velocity.y = minf(body.linear_velocity.y, -2.0)
			if steered.length() > 0.25:
				var want_yaw := atan2(-steered.z, steered.x)
				body.rotation.y = lerp_angle(body.rotation.y, want_yaw, minf(1.0, delta * 4.0))
			body.angular_velocity = Vector3.ZERO
			# ducks respect the footprint edge and walls
			if not in_shape(body.position.x, body.position.z, 0.45):
				body.linear_velocity.x = -body.linear_velocity.x * 0.6
				body.linear_velocity.z = -body.linear_velocity.z * 0.6
				var to_c := (yard().get_center() - Vector2(body.position.x, body.position.z)).normalized()
				body.position.x += to_c.x * 0.12
				body.position.z += to_c.y * 0.12
			for w in L().get("walls", []):
				var hx: float = float(w[2]) / 2.0 + 0.45
				var hz: float = float(w[3]) / 2.0 + 0.45
				var ddx: float = body.position.x - float(w[0])
				var ddz: float = body.position.z - float(w[1])
				if absf(ddx) < hx and absf(ddz) < hz:
					if hx - absf(ddx) < hz - absf(ddz):
						body.position.x = float(w[0]) + signf(ddx if ddx != 0 else 1.0) * hx
					else:
						body.position.z = float(w[1]) + signf(ddz if ddz != 0 else 1.0) * hz
		match p.state:
			"idle", "perched":
				# pure physics: the ground has a real hole; corners tip in,
				# long things bridge and get stuck, gravity decides
				if body.position.y < -0.55:
					_finish_eat(p)
				elif TYPES[p.type][0] <= hole_r * 1.0 and Vector2(body.position.x - hole_pos.x, body.position.z - hole_pos.z).length() < hole_r * 0.95 and body.position.y < p.home_y + 0.35:
					# fits and centered but bridging (long things): nose it in
					body.sleeping = false
					var cs: Vector3 = TYPES[p.type][2]
					if maxf(cs.x, cs.z) > hole_r * 2.0 or cs.y > hole_r * 2.0:
						# long prop bridging the hole: shove one end down
						# (offset force along its long axis) so it tips in
						var long_axis: Vector3 = body.global_transform.basis.y
						if cs.x >= cs.y and cs.x >= cs.z:
							long_axis = body.global_transform.basis.x
						elif cs.z >= cs.y:
							long_axis = body.global_transform.basis.z
						var half_len: float = maxf(cs.x, maxf(cs.y, cs.z)) * 0.38
						body.apply_force(Vector3(0, -body.mass * 40.0, 0), long_axis * half_len)
						body.apply_force(Vector3(0, body.mass * 30.0, 0), -long_axis * half_len)
						# velocity assist: rotate the long axis down into the hole
						var la := long_axis
						la.y = 0
						if la.length() > 0.2:
							var tip_axis := Vector3(la.z, 0, -la.x).normalized()
							body.angular_velocity = body.angular_velocity.lerp(tip_axis * 2.2, 0.25)
						body.linear_velocity.y = minf(body.linear_velocity.y, -1.6)
					body.apply_central_force(Vector3(0, -body.mass * 26.0, 0))
				elif body.position.y < p.home_y + 0.05 and Vector2(body.position.x - hole_pos.x, body.position.z - hole_pos.z).length() < hole_r + maxf(TYPES[p.type][2].x, TYPES[p.type][2].z) * 0.5:
					# edge tipping: hole edge under part of the prop (a table
					# leg, a ball's curve) - that side loses support and drops
					var to_hole := hole_pos - body.position
					to_hole.y = 0
					var d := to_hole.length()
					var pr: float = maxf(TYPES[p.type][2].x, TYPES[p.type][2].z) * 0.5
					var overlap := clampf((hole_r + pr - d) / maxf(pr, 0.2), 0.0, 1.0)
					if overlap > 0.05 and d > 0.05:
						body.sleeping = false
						var dir := to_hole / d
						body.apply_central_force(dir * body.mass * 9.0 * overlap + Vector3(0, -body.mass * 14.0 * overlap, 0))
						# tip toward the hole: torque axis perpendicular to dir
						var axis := Vector3(dir.z, 0, -dir.x)
						body.apply_torque(axis * body.mass * 3.2 * overlap)
				elif body.position.y < p.home_y - 0.12 and Vector2(body.position.x - hole_pos.x, body.position.z - hole_pos.z).length() < hole_r * 0.9:
					# actually sunk into the opening (center below ground and
					# over the hole): throat funnel finishes the job. Distance
					# check matters - a tipped-over object also sits low, and
					# without it the funnel drags things across the yard.
					var dir := (hole_pos - body.position)
					dir.y = 0
					body.sleeping = false
					body.apply_central_force(dir * body.mass * 6.0 + Vector3(0, -body.mass * 7.0, 0))
			"eating":
				p.t += delta
				var k := clampf(p.t / 0.8, 0.0, 1.0)
				var y := lerpf(p.sink_y, -3.1, k * k)
				# keep the offset it fell in with - no snap to center;
				# it rides with the hole so the ground mask can't cover it
				body.position = Vector3(hole_pos.x + p.sink_off.x, y, hole_pos.z + p.sink_off.y)
				body.rotation.x += delta * 1.6
				for sm in p.get("sink_mats", []):
					sm.set_shader_parameter("hole_pos", hole_pos)
					sm.set_shader_parameter("hole_r", hole_r * 0.98)
				if k >= 1.0:
					_finish_eat(p)
			"projectile":
				p.t += delta
				if p.t > 0.35 and body.collision_mask == 0:
					body.collision_mask = 1 | 2
				if p.t > 0.5 and body.position.y < -0.55 and in_shape(body.position.x, body.position.z, -0.15):
					_finish_eat(p)
				elif body.position.y < -3.0:
					body.freeze = true
					body.visible = false
					body.position = Vector3(0, -50, 0)
					p.state = "stored"
					stored.append(p)
					_set_hint("Splash! Snack returned to your belly.")
				elif p.t > 5.0 and body.linear_velocity.length() < 0.6:
					# poof back into storage so you can never soft-lock
					body.freeze = true
					body.visible = false
					body.position = Vector3(0, -50, 0)
					p.state = "stored"
					stored.append(p)
					_set_hint("Snack returned to your belly.")

func _start_eat(p: Dictionary) -> void:
	p.state = "eating"
	p.t = 0.0
	p.sink_y = p.body.position.y
	p.sink_off = Vector2(p.body.position.x - hole_pos.x, p.body.position.z - hole_pos.z)
	# stencil trick: while sinking, render only the part of the object
	# inside the hole's circle (discard outside it), so it reads as
	# below ground, not floating on top of it
	p.sink_mats = []
	for mi in p.body.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = mi.mesh
		for i in range(mesh.get_surface_count()):
			var mat: Material = mi.get_surface_override_material(i)
			if mat == null:
				mat = mesh.surface_get_material(i)
			var col := Color(0.8, 0.8, 0.8)
			if mat is BaseMaterial3D:
				col = mat.albedo_color
			var sh := Shader.new()
			sh.code = "shader_type spatial;\nuniform vec4 albedo : source_color;\nuniform vec3 hole_pos;\nuniform float hole_r;\nvarying vec3 wp;\nvoid vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }\nvoid fragment() {\n if (wp.y < 0.02 && distance(wp.xz, hole_pos.xz) > hole_r) discard;\n ALBEDO = albedo.rgb;\n ROUGHNESS = 0.85;\n}"
			var sm := ShaderMaterial.new()
			sm.shader = sh
			sm.set_shader_parameter("albedo", col)
			sm.set_shader_parameter("hole_pos", hole_pos)
			sm.set_shader_parameter("hole_r", hole_r * 0.98)
			mi.set_surface_override_material(i, sm)
			p.sink_mats.append(sm)

func _finish_eat(p: Dictionary) -> void:
	for mi in p.body.find_children("*", "MeshInstance3D", true, false):
		for i in range(mi.mesh.get_surface_count()):
			mi.set_surface_override_material(i, null)
	p.state = "stored"
	p.body.freeze = true
	p.body.linear_velocity = Vector3.ZERO
	p.body.angular_velocity = Vector3.ZERO
	p.body.visible = false
	p.body.position = Vector3(0, -50, 0)
	stored.append(p)
	eaten_count += 1
	hole_target_r += TYPES[p.type][1] * 0.46  # Jordan mode: slower growth
	var big: float = clampf(TYPES[p.type][0], 0.1, 1.6)
	_play("gulp", clampf(1.5 - big * 0.55, 0.55, 1.45))
	if big > 0.7:
		cam_shake = 0.10 + big * 0.08
		_play("thud", 0.9)
	_burst(hole_pos + Vector3(0, 0.25, 0), int(10 + big * 22), 1.6 + big * 2.2)
	_popup(hole_pos + Vector3(0, 1.0, 0), "+%.2f" % (TYPES[p.type][1] * 0.46))
	var rim_tw := create_tween()
	rim_tw.tween_property(hole_rim, "scale", Vector3(hole_r * 1.18, 0.55, hole_r * 1.18), 0.10)
	rim_tw.tween_property(hole_rim, "scale", Vector3(hole_r, 0.35, hole_r), 0.28).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if hint_stage == 0:
		_set_hint("Aim with mouse / right stick / tap, then EJECT!")
		hint_stage = 1
	elif not gate_open and hint_stage < 2 and eaten_count >= 6:
		_set_hint("That target in the corner looks hittable..." if L().switch != null else "Heavy snack + red plate = open gate.")
		hint_stage = 2
	_update_hud()
	var left := props.size() - eaten_count
	if left == 3:
		_set_hint("Almost there - 3 to go. The big stuff needs a big hole!")
	elif left == 1:
		_set_hint("One left! Get your center right under it.")
	if props.all(func(q): return q.state == "stored"):
		eaten_count = props.size()
		_win()

func _burst(pos: Vector3, amount: int, speed: float) -> void:
	var fx := CPUParticles3D.new()
	fx.amount = amount
	fx.lifetime = 0.65
	fx.one_shot = true
	fx.explosiveness = 0.92
	fx.direction = Vector3(0, 1, 0)
	fx.spread = 55.0
	fx.initial_velocity_min = speed * 0.6
	fx.initial_velocity_max = speed
	fx.gravity = Vector3(0, -7.5, 0)
	fx.scale_amount_min = 0.05
	fx.scale_amount_max = 0.11
	fx.color = Color(1.0, 0.80, 0.35)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.14, 0.14)
	var qm := StandardMaterial3D.new()
	qm.albedo_color = Color(1.0, 0.80, 0.35)
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	quad.material = qm
	fx.mesh = quad
	fx.position = pos
	add_child(fx)
	fx.emitting = true
	get_tree().create_timer(1.2).timeout.connect(fx.queue_free)

func _popup(pos: Vector3, text: String) -> void:
	var lb := Label3D.new()
	lb.text = text
	lb.font_size = 64
	lb.pixel_size = 0.006
	lb.modulate = Color(1.0, 0.88, 0.40)
	lb.outline_size = 10
	lb.outline_modulate = Color(0, 0, 0, 0.55)
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lb.no_depth_test = true
	lb.position = pos
	add_child(lb)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(lb, "position:y", pos.y + 1.1, 0.85).set_ease(Tween.EASE_OUT)
	tw.tween_property(lb, "modulate:a", 0.0, 0.85).set_delay(0.15)
	tw.chain().tween_callback(lb.queue_free)

func _eject() -> void:
	if won:
		return
	if stored.is_empty():
		_set_hint("Belly's empty - eat something first, then catapult it!")
		_play("pop", 0.5)
		return
	var p: Dictionary = stored.pop_back()
	var body: RigidBody3D = p.body
	p.state = "projectile"
	p.t = 0.0
	eject_count += 1
	eaten_count = maxi(0, eaten_count - 1)
	body.visible = true
	body.scale = Vector3.ONE
	body.collision_layer = 2
	body.collision_mask = 0  # grace: don't collide with the rim on the way out
	# teleport via physics server: plain position= gets overridden by the
	# body's stored physics state (it was parked at y=-50)
	body.freeze = false
	body.position = hole_pos + Vector3(0, 0.9, 0)
	body.rotation = Vector3.ZERO
	body.reset_physics_interpolation()
	body.sleeping = false
	body.linear_velocity = aim_velocity()
	body.angular_velocity = Vector3(rng.randf_range(-6, 6), rng.randf_range(-3, 3), rng.randf_range(-6, 6))
	_play("boing")
	_update_hud()

func _on_switch_body(body: Node3D) -> void:
	if gate_open or not body.has_meta("prop"):
		return
	var p: Dictionary = body.get_meta("prop")
	if p.state == "projectile":
		_open_gate("Gate open! The big stuff awaits...")
		var tw2 := create_tween()
		tw2.tween_property(switch_node, "scale", Vector3(1.25, 1.25, 1.25), 0.15)
		tw2.tween_property(switch_node, "scale", Vector3.ONE, 0.3)

func _win() -> void:
	won = true
	_play("win")
	_play("sparkle", 0.9)
	var par: Array = L().par
	var stars := 3
	if elapsed > par[0] * 1.7 or eject_count > par[1] + 5: stars = 2
	if elapsed > par[0] * 2.6 or eject_count > par[1] + 11: stars = 1
	_save_stars(stars)
	for i in range(4):
		_burst(hole_pos + Vector3(rng.randf_range(-2.5, 2.5), 1.5 + i * 0.4, rng.randf_range(-2.5, 2.5)), 36, 4.2)
	win_label.text = "LEVEL CLEARED!\n%s\n%s\nTime %d:%02d (par %d:%02d) - Ejects %d" % [
		"Stars: %d / 3" % stars, L().name,
		int(elapsed) / 60, int(elapsed) % 60, int(par[0]) / 60, int(par[0]) % 60, eject_count]
	win_panel.visible = true
	win_panel.scale = Vector2(0.7, 0.7)
	win_panel.pivot_offset = Vector2(280, 190)
	var tw := create_tween()
	tw.tween_property(win_panel, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _set_hint(t: String) -> void:
	hud_hint.text = t

func _update_hud() -> void:
	hud_count.text = "%d/%d" % [eaten_count, props.size()]
	hud_size.value = hole_target_r
	if hud_hint.text == "":
		_set_hint(L().intro)

var cam_shake := 0.0
func _update_camera(delta: float) -> void:
	var yd := yard()
	var center := Vector3(yd.position.x + yd.size.x / 2.0, 0, yd.position.y + yd.size.y / 2.0)
	var follow := clampf(maxf(yd.size.x, yd.size.y) / 34.0, 0.42, 0.85)
	var target := center.lerp(hole_pos, follow)
	var zoom := clampf(maxf(yd.size.x, yd.size.y) / 21.0, 1.02, 1.55) + clampf((hole_r - 0.35) * 0.10, 0.0, 0.22)
	var want := target + Vector3(0, 16.5, 11.5) * zoom
	if cam_shake > 0.001:
		want += Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.5, 0.5), rng.randf_range(-1, 1)) * cam_shake
		cam_shake = lerpf(cam_shake, 0.0, minf(1.0, delta * 7.0))
	if delta >= 1.0:
		camera.position = want
	else:
		camera.position = camera.position.lerp(want, minf(1.0, delta * 3.0))
	camera.look_at(Vector3(target.x, 0, target.z - 0.6), Vector3.UP)

# ---------------------------------------------------------------- dev modes
func _run_test() -> void:
	# Simulate: eat everything in size order (growth must always suffice),
	# verify catapult opens gate, verify win triggers.
	await get_tree().create_timer(0.5).timeout
	var order := props.duplicate()
	order.sort_custom(func(a, b): return TYPES[a.type][0] < TYPES[b.type][0])
	# catapult test first: eat an apple, eject at switch
	var apple: Dictionary = order[0]
	hole_pos = Vector3(apple.body.position.x, 0, apple.body.position.z)
	await get_tree().create_timer(1.2).timeout
	assert(apple.state == "stored", "apple should be eaten")
	if L().switch != null:
		var sp := Vector3(L().switch.x, 0, L().switch.y)
		hole_pos = sp + Vector3(3.4, 0, 2.4)
		facing = (sp - hole_pos).normalized()
		facing.y = 0
		facing = facing.normalized()
		aim_target = sp
		_eject()
		await get_tree().create_timer(2.5).timeout
	else:
		# plate level: drop a heavy prop on the plate
		for p in props:
			if TYPES[p.type][3] >= 4.0 and p.state == "idle":
				p.body.position = Vector3(L().plate.x, 0.6, L().plate.y)
				break
		await get_tree().create_timer(1.0).timeout
	assert(gate_open, "catapult should open gate")
	print("TEST gate OK")
	# eat the rest in size order, teleporting the hole
	for p in order:
		if p.state == "stored":
			# ejected snack: put it back in the yard to be re-eaten
			p.body.visible = true
			p.body.freeze = false
			p.body.collision_layer = 2
			p.body.collision_mask = 1 | 2
			p.body.position = Vector3(-6, p.home_y, 0)
			p.body.linear_velocity = Vector3.ZERO
			p.state = "idle"
			await get_tree().create_timer(0.4).timeout
		if p.state == "eating":
			continue
		if p.state == "perched":
			p.body.position.y = TYPES[p.type][2].y / 2.0 + 0.05
			p.state = "idle"
		var guard := 0
		while p.state not in ["stored", "eating"] and guard < 100:
			var ang := guard * 0.9
			var orb := 0.0 if guard < 20 else (0.35 if guard < 45 else (0.65 if guard < 70 else 0.95))
			hole_pos = Vector3(p.body.position.x + cos(ang) * orb, 0, p.body.position.z + sin(ang) * orb)
			hole_vel = Vector3.ZERO
			await get_tree().create_timer(0.25).timeout
			guard += 1
		if p.state not in ["stored", "eating"]:
			print("TEST FAIL could not eat %s pos=%s hole_r=%.2f eaten=%d state=%s freeze=%s sleep=%s mask=%d vel=%s hole=%s" % [p.type, str(p.body.position), hole_r, eaten_count, p.state, p.body.freeze, p.body.sleeping, p.body.collision_mask, str(p.body.linear_velocity), str(hole_pos)])
			get_tree().quit(1)
			return
		await get_tree().create_timer(0.6).timeout
	await get_tree().create_timer(1.0).timeout
	print("TEST eaten=%d/%d hole_r=%.2f won=%s" % [eaten_count, props.size(), hole_target_r, won])
	if not won:
		print("TEST FAIL should have won")
		get_tree().quit(1)
		return
	print("TEST PASS")
	get_tree().quit()


func _run_chokepoints() -> void:
	# Drive a big hole (r=1.15, bigger than any pre-gate size) through every
	# gate / seam / bridge / alcove entrance using real movement code.
	var routes := {
		0: [Vector2(-5, 0), Vector2(0.5, -2), Vector2(6, -2), Vector2(6, -5.5)],
		1: [Vector2(-5, 0), Vector2(-1.5, 2), Vector2(-1.5, 6), Vector2(1.8, 0), Vector2(6, 0), Vector2(6.5, -6)],
		2: [Vector2(-8, -4.5), Vector2(-6.3, 0), Vector2(-6.3, 4), Vector2(-6.3, -4.5), Vector2(8, -4.5), Vector2(8, 4)],
		3: [Vector2(-8, 0), Vector2(8, 0), Vector2(8, -2.5)],
		4: [Vector2(-11, 7), Vector2(11, 7), Vector2(11, -7), Vector2(-11, -7)],
		5: [Vector2(-15, 1.5), Vector2(-6.5, -4.5), Vector2(-6.5, 0), Vector2(15, 0)],
		6: [Vector2(-11, -6), Vector2(-6, -2.5), Vector2(8, -2.5), Vector2(7.5, 2), Vector2(7.5, 6.5)],
		7: [Vector2(-11, 7), Vector2(-11, -7), Vector2(0, -7), Vector2(7, -7), Vector2(7, 2.8), Vector2(7, 6), Vector2(11, 6)],
	}
	await get_tree().create_timer(0.4).timeout
	gate_open = true
	hole_r = 1.15
	hole_target_r = 1.15
	var route: Array = routes[level_idx]
	# spawn must be inside the footprint and match the route start (no teleport)
	if not in_shape(hole_pos.x, hole_pos.z, 0.3):
		print("CHOKE FAIL level %d spawn %s outside footprint" % [level_idx + 1, str(hole_pos)])
		get_tree().quit(1)
		return
	print("CHOKE level %d spawn %s OK" % [level_idx + 1, str(hole_pos)])
	for wi in range(1, route.size()):
		var wp: Vector2 = route[wi]
		dragging = true
		drag_target = Vector3(wp.x, 0, wp.y)
		var t := 0.0
		while Vector2(hole_pos.x, hole_pos.z).distance_to(wp) > 0.55 and t < 14.0:
			await get_tree().physics_frame
			t += 1.0 / 60.0
		var d := Vector2(hole_pos.x, hole_pos.z).distance_to(wp)
		print("CHOKE level %d waypoint %s dist %.2f hole %s" % [level_idx + 1, str(wp), d, str(hole_pos)])
		if d > 0.9:
			print("CHOKE FAIL level %d stuck before %s at %s" % [level_idx + 1, str(wp), str(hole_pos)])
			get_tree().quit(1)
			return
	dragging = false
	print("CHOKE PASS level %d" % (level_idx + 1))
	get_tree().quit()

func _run_screenshot(args: Array) -> void:
	var path := "res://screenshot.png"
	var idx := args.find("--screenshot")
	if idx + 1 < args.size():
		path = args[idx + 1]
	await get_tree().create_timer(0.6).timeout
	# stage a lively mid-game moment: hole grown, near grill, some props gone
	hole_target_r = 0.85
	hole_r = 0.85
	if "--edge" in args:
		hole_target_r = 1.3
		hole_r = 1.3
	hole_pos = L().get("start", Vector3(-5, 0, 0))
	if not in_shape(hole_pos.x, hole_pos.z, 0.3):
		var q0: Rect2 = L().shape[0]
		hole_pos = Vector3(q0.position.x + q0.size.x / 2.0, 0, q0.position.y + q0.size.y / 2.0) + Vector3(2.2, 0, -1.2)
	if not in_shape(hole_pos.x, hole_pos.z, 0.4):
		hole_pos = L().get("start", Vector3(-5, 0, 0))
	if "--edge" in args:
		var q0: Rect2 = L().shape[0]
		hole_pos = Vector3(q0.position.x + 0.35, 0, q0.position.y + q0.size.y / 2.0)
	if not in_shape(hole_pos.x, hole_pos.z, 0.3):
		var q0: Rect2 = L().shape[0]
		hole_pos = Vector3(q0.position.x + q0.size.x / 2.0, 0, q0.position.y + q0.size.y / 2.0)
	facing = Vector3(0.7, 0, -0.7).normalized()
	eaten_count = 0
	_update_hud()
	_set_hint(L().intro)
	await get_tree().create_timer(1.2).timeout
	_update_camera(1.0)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(path)
	print("SCREENSHOT SAVED ", path)
	get_tree().quit()

extends Node3D
## GULP! — puzzly hole prototype. Eat small -> grow -> catapult snacks to solve.
## All geometry: Blender-built GLB props in res://assets. Scene built in code.

const YARD := Rect2(-10, -7, 20, 14)        # x,z bounds of play area
const DIVIDER_X := 2.5                       # fence line between zones
const GATE_HALF := 1.1                       # gate gap half-width in z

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
	"car":     [1.50, 0.550, Vector3(3.65,1.55,1.80), 20.0],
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

# level layout: [type, x, z, rot_y_deg]
const LAYOUT := [
	# --- Zone A: front yard (small -> medium) ---
	["apple",-8.6,4.6,0],["apple",-8.1,5.3,0],["apple",-7.4,4.4,0],
	["apple",-3.2,-5.6,0],["apple",-2.5,-5.0,0],["apple",0.6,5.6,0],
	["ball",-6.8,1.8,0],["ball",-1.6,3.4,0],["ball",1.2,-2.2,0],
	["gnome",-8.8,-1.4,30],["gnome",0.2,1.6,-20],
	["pot",-7.6,-4.6,0],["pot",-5.4,5.4,0],["pot",-0.8,-5.8,0],["pot",1.5,4.2,0],
	["crate",-6.2,-1.5,15],["crate",-5.5,-1.6,-10],["crate",-5.85,-1.55,5],
	["rock",-3.8,0.6,40],["rock",1.4,6.0,10],
	["trashcan",-8.9,6.0,0],["trashcan",-2.2,-1.8,0],
	["chair",-4.6,3.2,160],["chair",-3.7,3.3,200],["chair",0.9,-5.4,90],
	["grill",-6.6,4.0,20],
	["bench",-1.8,6.1,0],
	# --- Zone B: patio (big finish) ---
	["chair",4.6,4.8,180],["pot",3.8,-5.8,0],["crate",4.2,1.9,25],
	["bench",5.2,-4.4,90],["picnic_table",6.4,3.4,0],
	["tree",8.9,-5.4,0],["shed",8.2,5.2,-90],["car",6.8,-1.6,90],
]
const BIRDHOUSE_POS := Vector3(0.8, 0, -4.6)   # on a pole, knock it down!
const SWITCH_POS := Vector3(-9.2, 0, -5.9)    # catapult target -> opens gate


# level: name, theme colors, layout, switch (null=none), plate (null=none), birdhouse, intro
const LEVELS := [
	{"name":"1 · Backyard", "ground":Color(0.16,0.42,0.12), "stripe":Color(0.20,0.48,0.14),
	 "zoneb":Color(0.55,0.48,0.38), "layout":LAYOUT, "switch":Vector2(-9.2,-5.9),
	 "plate":null, "birdhouse":true, "divider_x":2.5, "gate_z":0.0, "walls":[[-5.5,-3.5,0.8,4.0]], "wall_color":Color(0.14,0.38,0.16), "intro":"Eat small things to grow! Stick / WASD / drag to move."},
	{"name":"2 · Kitchen Pantry", "ground":Color(0.82,0.74,0.62), "stripe":Color(0.88,0.80,0.68),
	 "zoneb":Color(0.62,0.50,0.40), "switch":Vector2(-9.2,5.9), "plate":null, "birdhouse":false, "divider_x":1.0, "gate_z":-3.0, "walls":[[-4.5,-1.8,7.0,0.9],[-4.5,2.8,7.0,0.9],[5.5,0.5,0.9,6.0]], "wall_color":Color(0.55,0.42,0.30),
	 "intro":"Breakfast first. The pantry gate target hides in the corner…",
	 "layout":[
		["mug",-8.6,4.4,0],["mug",-8.0,5.2,40],["mug",-3.0,-5.4,0],["mug",0.8,5.4,0],["mug",-1.8,4.6,0],
		["apple",-7.2,4.2,0],["apple",-2.4,-4.8,0],["apple",1.2,-2.0,0],
		["bottle",-6.8,1.6,0],["bottle",-1.4,3.6,0],["bottle",0.4,-5.6,0],["bottle",-8.8,-1.2,0],
		["toaster",-5.6,5.2,15],["toaster",-0.6,-3.4,-20],
		["melon",-6.4,-3.2,0],["melon",1.4,4.0,0],["melon",-3.8,0.6,30],
		["crate",-5.8,-5.6,10],["crate",0.2,1.4,-15],
		["chair",-4.4,3.0,160],["chair",-3.5,3.1,200],["chair",1.0,-5.2,90],
		["trashcan",-8.9,-5.8,0],
		["bench",-1.6,6.1,0],
		["chair",4.6,4.8,180],["mug",3.8,-5.6,0],["bottle",4.4,-4.6,0],
		["crate",4.2,1.9,25],["crate",5.4,-2.6,-10],["melon",6.2,5.6,0],
		["bench",5.2,-4.6,90],["picnic_table",6.6,3.2,0],
		["fridge",8.8,-5.2,-90],["fridge",8.6,5.4,180],
	]},
	{"name":"3 · Beach Day", "ground":Color(0.90,0.80,0.55), "stripe":Color(0.94,0.85,0.62),
	 "zoneb":Color(0.45,0.70,0.78), "switch":null, "plate":Vector2(-8.6,-5.4), "birdhouse":false, "divider_x":0.5, "gate_z":3.5, "walls":[[-3.5,0.0,0.9,7.0],[5.5,-2.5,6.0,0.9]], "wall_color":Color(0.62,0.48,0.32),
	 "intro":"The pier gate needs weight: catapult something heavy onto the plate!",
	 "layout":[
		["apple",-8.4,4.6,0],["apple",-7.6,5.3,0],["apple",-2.8,-5.4,0],["apple",0.8,5.5,0],
		["ball",-6.8,1.8,0],["ball",-1.6,3.4,0],["ball",1.2,-2.4,0],["ball",-4.6,-1.4,0],
		["bucket",-7.8,-3.4,0],["bucket",-0.8,-5.6,0],["bucket",1.5,4.2,0],["bucket",-3.4,5.6,0],
		["bottle",-5.4,3.2,0],["bottle",0.2,1.6,0],
		["cooler",-6.2,-5.8,10],["cooler",-1.8,-2.2,-15],
		["chair",-4.6,0.6,160],["chair",0.9,-4.2,90],
		["umbrella",-8.6,0.8,0],["umbrella",-2.2,6.0,0],
		["surfboard",1.6,-5.8,20],
		["bench",-4.8,-6.0,0],
		["bucket",4.0,5.4,0],["ball",4.4,-5.4,0],["cooler",4.6,2.2,25],
		["chair",5.4,-3.4,180],["umbrella",6.4,5.2,0],["surfboard",8.8,-1.8,-15],
		["picnic_table",6.6,1.6,0],["tent",8.2,-5.0,90],["tent",7.8,4.6,-90],
	]},
	{"name":"4 · Farmers Market", "ground":Color(0.35,0.55,0.25), "stripe":Color(0.40,0.60,0.28),
	 "zoneb":Color(0.70,0.58,0.42), "switch":Vector2(-9.2,-5.9), "plate":null, "birdhouse":true, "divider_x":2.5, "gate_z":2.5, "walls":[[-5.0,-3.0,6.0,0.9],[-5.0,1.8,6.0,0.9],[6.0,-0.5,0.9,6.5]], "wall_color":Color(0.75,0.35,0.25),
	 "intro":"Market day! Hit the target, then clear the stalls.",
	 "layout":[
		["apple",-8.6,4.6,0],["apple",-8.1,5.3,0],["apple",-7.4,4.4,0],["apple",-3.2,-5.6,0],["apple",0.6,5.6,0],
		["melon",-6.8,1.8,0],["melon",-1.6,3.4,0],["melon",1.2,-2.2,0],["melon",-4.8,-3.4,20],
		["pot",-7.6,-4.6,0],["pot",-5.4,5.4,0],["pot",-0.8,-5.8,0],["pot",1.5,4.2,0],
		["crate",-6.2,-1.5,15],["crate",-5.5,-1.6,-10],["crate",-5.85,-1.55,5],["crate",0.4,0.8,30],
		["bottle",-2.2,-1.8,0],["bottle",-8.8,-1.4,0],
		["chair",-4.6,3.2,160],["chair",0.9,-5.4,90],
		["bench",-1.8,6.1,0],["umbrella",-8.4,-5.6,0],
		["crate",4.2,1.9,25],["melon",4.6,4.8,0],["pot",3.8,-5.8,0],
		["bench",5.2,-4.4,90],["picnic_table",6.4,3.4,0],["umbrella",5.6,6.0,0],
		["tree",8.9,-5.4,0],["shed",8.2,5.2,-90],["car",6.8,-1.6,90],
	]},

	{"name":"5 · Campsite Loop", "ground":Color(0.22,0.45,0.22), "stripe":Color(0.26,0.50,0.25),
	 "zoneb":Color(0.35,0.55,0.30), "switch":Vector2(11.5,-7.5), "plate":null, "birdhouse":false,
	 "yard":Rect2(-13,-9,26,18), "start":Vector3(-11,0,7), "divider_x":6.0, "gate_z":0.0,
	 "walls":[[0,0,10.0,7.0]], "wall_color":Color(0.25,0.55,0.75), "wall_h":0.12,
	 "intro":"Around the lake! The target hides on the far shore.",
	 "layout":[
		["apple",-11.5,5.5,0],["apple",-10.8,6.2,0],["apple",-6,7.5,0],["apple",3,7.8,0],["apple",-11,-7.5,0],
		["ball",-8,5,0],["ball",0,-7.8,0],["ball",-3,7,0],
		["bucket",-11,2,0],["bucket",5,-7.5,0],["bucket",-6,-7.8,0],
		["bottle",-9,7.8,0],["bottle",2,6.2,0],
		["campfire",-8.5,-7,0],["campfire",4.5,7.5,0],
		["cooler",-11.5,-3,15],["cooler",1,-6,0],
		["chair",-7,4.2,160],["chair",-2,-7.5,90],["chair",5.5,4.5,180],
		["barrel",-11,0.5,0],["barrel",-4,-8,0],
		["umbrella",-6.5,5.8,0],["surfboard",3.5,-7.8,20],
		["bench",0,8,0],["bench",-8,-8,90],
		["tent",-10.5,7.8,30],["duck",-5,6,0],["duck",6,-6,0],
		["crate",7.5,-7,20],["cooler",8,3,0],["chair",10,-4,180],["barrel",11,6,0],
		["picnic_table",9.5,0.5,90],["tent",10.5,-7.5,-60],["tree",12,7.5,0],
	]},
	{"name":"6 · Main Street", "ground":Color(0.45,0.45,0.48), "stripe":Color(0.50,0.50,0.53),
	 "zoneb":Color(0.55,0.52,0.48), "switch":Vector2(-15.5,-3.5), "plate":null, "birdhouse":false,
	 "yard":Rect2(-17,-5,34,10), "start":Vector3(-15,0,2.5), "divider_x":4.0, "gate_z":0.0,
	 "walls":[[-10,-3.8,7.0,2.0],[-1,3.8,7.0,2.0],[9,-3.8,7.0,2.0],[13,3.8,5.0,2.0]],
	 "wall_color":Color(0.72,0.45,0.35),
	 "intro":"Downtown! Shops, hydrants, lampposts — and traffic at the end.",
	 "layout":[
		["apple",-15.5,0.5,0],["apple",-14.8,1.2,0],["apple",-8,2.5,0],["apple",1,-2.5,0],
		["mug",-13,-1,0],["mug",-5,3.5,0],["mug",2.5,1,0],
		["hydrant",-12,3.8,0],["hydrant",-4,-3.8,0],["hydrant",2,-3.5,0],
		["mailbox",-9,3.9,0],["mailbox",3.2,3.9,0],
		["crate",-7,-2,15],["crate",-6.3,-2.1,-10],["crate",3,3,25],
		["barrel",-11,-0.5,0],["barrel",-2,-1.5,0],
		["lamppost",-13.5,-3.8,0],["lamppost",-5.5,3.8,0],["lamppost",1.5,-3.8,0],
		["bench",-8.5,0,0],["bench",0.5,0.5,90],["duck",-6,0,0],
		["pot",-14,3.8,0],["pot",-5.5,3.9,0],["umbrella",-1.5,-3.5,0],
		["crate",6,2.5,20],["hydrant",7,-1,0],["mailbox",8,3.9,0],["lamppost",10,3.8,0],
		["bench",11,0,0],["barrel",12,-2,0],["picnic_table",13.5,-1,90],
		["car",14.5,0.5,0],["car",8.5,-1.2,180],
	]},
	{"name":"7 · The Harbor", "ground":Color(0.62,0.55,0.42), "stripe":Color(0.68,0.60,0.47),
	 "zoneb":Color(0.72,0.58,0.40), "switch":null, "plate":Vector2(-11,7), "birdhouse":false,
	 "yard":Rect2(-13,-9,26,18), "start":Vector3(-11,0,-7), "divider_x":5.0, "gate_z":-4.0,
	 "walls":[[-4,4.5,12.0,8.0]], "wall_color":Color(0.30,0.60,0.72), "wall_h":0.12,
	 "intro":"L-shaped dock. Heavy cargo on the plate opens the pier gate.",
	 "layout":[
		["apple",-11.5,-5.5,0],["apple",-10.8,-4.8,0],["apple",-6,-7.5,0],["apple",2,-7.8,0],
		["ball",-8,-5,0],["ball",0,-5.5,0],
		["bucket",-11,-2,0],["bucket",4,-7,0],["bucket",-3,-3,0],
		["bottle",-9,-7.8,0],["bottle",3,-3.5,0],
		["barrel",-11,0,0],["barrel",-10.2,0.2,0],["barrel",-2,-7.8,0],["barrel",1,-2,0],
		["crate",-7,-2.5,15],["crate",-6.3,-2.6,-10],["crate",2.5,-6,25],
		["cooler",-8.5,-3.5,10],["cooler",0.5,-7.5,0],
		["chair",-5,-5.5,160],["chair",4,-2,90],
		["lamppost",-12,-8,0],["lamppost",4.5,-8,0],
		["bench",-4,-8.2,0],["duck",-6,-4,0],["duck",3,-5,0],
		["crate",7,-7,20],["barrel",8,-3,0],["cooler",9.5,-6.5,0],["chair",11,-2,180],
		["picnic_table",8.5,0,90],["tent",11.5,6.5,45],["boat",9,-5.5,90],
	]},

	{"name":"8 · Garden Spiral", "ground":Color(0.30,0.62,0.30), "stripe":Color(0.36,0.68,0.34),
	 "zoneb":Color(0.85,0.75,0.55), "switch":Vector2(0,0), "plate":null, "birdhouse":false,
	 "yard":Rect2(-13,-9,26,18), "start":Vector3(-11.5,0,7.5), "divider_x":8.0, "gate_z":6.0,
	 "walls":[[-2,-6,16.0,0.9],[-9,0,0.9,11.0],[-2,5.5,13.0,0.9],[4,0.5,0.9,9.0],[-1,-2.5,9.0,0.9]],
	 "wall_color":Color(0.18,0.42,0.18),
	 "intro":"Spiral in to the target at the center, then out to the patio!",
	 "layout":[
		["apple",-11,5,0],["apple",-11.8,5.8,0],["apple",-5,7.8,0],["apple",5,7.8,0],
		["duck",-8,7,0],["duck",2,-7.8,0],
		["ball",-11,-2,0],["ball",-7,-7.8,0],
		["pot",-11.5,0,0],["pot",-4,7.8,0],["pot",6,-7.8,0],
		["bucket",-11,-5,0],["bucket",0,7.5,0],
		["chair",-11,2.5,90],["chair",3,7.8,180],
		["bench",-6,-7.8,0],["crate",-11,-7.5,15],
		["bottle",-7,3,0],["mug",-6.5,3.2,0],
		["cooler",-7.5,1,0],["barrel",5.5,3,0],
		["umbrella",2.5,2.5,0],["campfire",-4,-0.5,0],
		["crate",9.5,-6,20],["cooler",10,-2,0],["chair",11.5,2,180],
		["picnic_table",10.5,-4,90],["tent",10.5,5.5,0],["barrel",11.5,0.5,0],["tree",11.5,-7.5,0],
	]},
]
var level_idx := 0
var plate_node: MeshInstance3D
func L() -> Dictionary: return LEVELS[level_idx]

var hole_pos := Vector3(-5, 0, 0)
var hole_r := 0.35
var hole_target_r := 0.35
var facing := Vector3(1, 0, 0)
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
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	if Engine.has_meta("gulp_level"):
		level_idx = clampi(int(Engine.get_meta("gulp_level")), 0, LEVELS.size() - 1)
	var args0 := OS.get_cmdline_user_args()
	var li := args0.find("--level")
	if li >= 0 and li + 1 < args0.size():
		level_idx = clampi(int(args0[li + 1]) - 1, 0, LEVELS.size() - 1)
	hole_pos = L().get("start", Vector3(-5, 0, 0))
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
	elif "--screenshot" in args:
		_run_screenshot(args)

# ---------------------------------------------------------------- building
func _mat(c: Color, rough := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m

func _ground_mat(c: Color) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = "shader_type spatial;\nuniform vec4 albedo : source_color;\nuniform vec3 hole_pos;\nuniform float hole_r;\nvarying vec3 wp;\nvoid vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }\nvoid fragment() {\n if (distance(wp.xz, hole_pos.xz) < hole_r) discard;\n ALBEDO = albedo.rgb;\n ROUGHNESS = 0.95;\n}"
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("albedo", c)
	m.set_shader_parameter("hole_pos", hole_pos)
	m.set_shader_parameter("hole_r", hole_r)
	ground_mats.append(m)
	return m

func _box(parent: Node, pos: Vector3, size: Vector3, c: Color, shadow := true, ground := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = _ground_mat(c) if ground else _mat(c)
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
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.78, 0.92)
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
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)
	camera = Camera3D.new()
	camera.fov = 47.0
	add_child(camera)
	_update_camera(1.0)

func yard() -> Rect2:
	return L().get("yard", YARD)

func _build_yard() -> void:
	var yd := yard()
	var cx := yd.position.x + yd.size.x / 2.0
	var cz := yd.position.y + yd.size.y / 2.0
	_box(self, Vector3(cx, -0.26, cz), Vector3(yd.size.x + 3, 0.5, yd.size.y + 3), L().ground, false, true)
	var dx0: float = L().get("divider_x", DIVIDER_X)
	_box(self, Vector3((dx0 + yd.end.x) / 2.0, -0.005, cz), Vector3(yd.end.x - dx0, 0.03, yd.size.y - 1.4), L().zoneb, false, true)
	# checker mow stripes
	var stripes := int(yd.size.x / 3.5)
	for i in range(stripes):
		_box(self, Vector3(yd.position.x + 1.25 + i * 3.5, -0.008, cz), Vector3(1.75, 0.02, yd.size.y + 0.4), L().stripe, false, true)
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
	# perimeter + divider fences from Blender panels
	var fence_scene: PackedScene = load("res://assets/fence_panel.glb")
	var place := func(x: float, z: float, rot: float) -> void:
		var f: Node3D = fence_scene.instantiate()
		f.position = Vector3(x, 0, z)
		f.rotation.y = rot
		add_child(f)
	var yd2 := yard()
	var nx := int(yd2.size.x / 2.0)
	for i in range(nx):
		var x := yd2.position.x + 1.0 + i * 2.0
		place.call(x, yd2.position.y, 0.0)
		place.call(x, yd2.end.y, 0.0)
	var nz := int(yd2.size.y / 2.0)
	for i in range(nz):
		var z := yd2.position.y + 1.0 + i * 2.0
		place.call(yd2.position.x, z, PI / 2)
		place.call(yd2.end.x, z, PI / 2)
	# divider with gate gap (position varies per level)
	var dx: float = L().get("divider_x", DIVIDER_X)
	var gz: float = L().get("gate_z", 0.0)
	for i in range(int(yard().size.y / 2.0)):
		var z := yard().position.y + 1.0 + i * 2.0
		if absf(z - gz) > 1.6:
			place.call(dx, z, PI / 2)
	place.call(dx, gz - 1.55, PI / 2)
	place.call(dx, gz + 1.55, PI / 2)
	gate_node = Node3D.new()
	gate_node.position = Vector3(dx, 0, gz - GATE_HALF)
	# interior walls: counters / piers / stalls / hedges
	var wall_h: float = L().get("wall_h", 1.1)
	for w in L().get("walls", []):
		_box(self, Vector3(w[0], wall_h / 2.0, w[1]), Vector3(w[2], wall_h, w[3]), L().get("wall_color", Color(0.5,0.4,0.3)))
		_static_box(Vector3(w[0], 0.55, w[1]), Vector3(w[2], 1.1, w[3]))
	add_child(gate_node)
	var gate_panel: Node3D = fence_scene.instantiate()
	gate_panel.scale = Vector3(1.1, 1.0, 1.0)
	gate_panel.position = Vector3(0, 0, GATE_HALF)
	gate_panel.rotation.y = PI / 2
	gate_node.add_child(gate_panel)
	# a few decorative bushes outside the fence line
	for p in [Vector3(-11, 0, -4), Vector3(11, 0, 3), Vector3(-4, 0, -8.2), Vector3(5, 0, 8.2), Vector3(11, 0, -6)]:
		var b := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.9
		sm.height = 1.5
		sm.material = _mat(Color(0.20, 0.48, 0.22))
		b.mesh = sm
		b.position = p + Vector3(0, 0.65, 0)
		add_child(b)

func _build_hole() -> void:
	hole_node = Node3D.new()
	add_child(hole_node)
	hole_disc = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.0
	cm.bottom_radius = 0.82
	cm.height = 0.10
	cm.radial_segments = 40
	cm.material = _mat(Color(0.02, 0.02, 0.03), 1.0)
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
	tm.material = _mat(Color(0.45, 0.32, 0.18), 1.0)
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
	var p := {"body": body, "type": type, "state": "idle", "t": 0.0, "home_y": body.position.y, "seed": randf() * 10.0}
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
	_set_hint(msg)
	hint_stage = 4
	var tw := create_tween()
	tw.tween_property(gate_node, "rotation:y", deg_to_rad(-105), 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 16
	top.offset_top = 10
	top.offset_right = -16
	top.add_theme_constant_override("separation", 18)
	layer.add_child(top)
	var title := Label.new()
	title.text = "GULP!  " + L().name
	title.add_theme_font_size_override("font_size", 34)
	top.add_child(title)
	for i in range(LEVELS.size()):
		var lb := Button.new()
		lb.text = str(i + 1)
		lb.disabled = i == level_idx
		lb.pressed.connect(func() -> void:
			Engine.set_meta("gulp_level", i)
			get_tree().reload_current_scene())
		top.add_child(lb)
	hud_count = Label.new()
	hud_count.add_theme_font_size_override("font_size", 26)
	top.add_child(hud_count)
	hud_size = ProgressBar.new()
	hud_size.custom_minimum_size = Vector2(220, 26)
	hud_size.max_value = 2.3
	hud_size.show_percentage = false
	top.add_child(hud_size)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	var reset := Button.new()
	reset.text = "↺ Reset"
	reset.add_theme_font_size_override("font_size", 24)
	reset.pressed.connect(func() -> void: get_tree().reload_current_scene())
	top.add_child(reset)
	hud_hint = Label.new()
	hud_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hud_hint.offset_left = -500
	hud_hint.offset_right = 500
	hud_hint.offset_top = -64
	hud_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_hint.add_theme_font_size_override("font_size", 26)
	hud_hint.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	hud_hint.add_theme_constant_override("shadow_offset_x", 2)
	hud_hint.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(hud_hint)
	var eject := Button.new()
	eject.text = "EJECT"
	eject.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	eject.offset_left = -210
	eject.offset_right = -24
	eject.offset_top = -110
	eject.offset_bottom = -30
	eject.add_theme_font_size_override("font_size", 30)
	eject.pressed.connect(_eject)
	layer.add_child(eject)
	win_panel = PanelContainer.new()
	win_panel.set_anchors_preset(Control.PRESET_CENTER)
	win_panel.offset_left = -260
	win_panel.offset_right = 260
	win_panel.offset_top = -150
	win_panel.offset_bottom = 150
	win_panel.visible = false
	layer.add_child(win_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	win_panel.add_child(vb)
	win_label = Label.new()
	win_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	win_label.add_theme_font_size_override("font_size", 32)
	vb.add_child(win_label)
	var again := Button.new()
	again.text = "Play again"
	again.add_theme_font_size_override("font_size", 28)
	again.pressed.connect(func() -> void: get_tree().reload_current_scene())
	vb.add_child(again)
	if level_idx < LEVELS.size() - 1:
		var nxt := Button.new()
		nxt.text = "Next level ▸"
		nxt.add_theme_font_size_override("font_size", 32)
		nxt.pressed.connect(func() -> void:
			Engine.set_meta("gulp_level", level_idx + 1)
			get_tree().reload_current_scene())
		vb.add_child(nxt)

func _build_audio() -> void:
	for i in range(6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		audio.append(p)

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
	_move_hole(delta)
	hole_r = lerpf(hole_r, hole_target_r, minf(1.0, delta * 5.0))
	_apply_hole_transform()
	_update_aim(delta)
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
	if vel.length() > 0.1:
		facing = vel.normalized()
	var prev := hole_pos
	hole_pos += vel * delta
	# yard bounds (shrink as hole grows)
	var m := hole_r * 0.55
	hole_pos.x = clampf(hole_pos.x, yard().position.x + m, yard().end.x - m)
	hole_pos.z = clampf(hole_pos.z, yard().position.y + m, yard().end.y - m)
	# divider fence / gate
	var dx2: float = L().get("divider_x", DIVIDER_X)
	var gz2: float = L().get("gate_z", 0.0)
	if (prev.x - dx2) * (hole_pos.x - dx2) < 0.0:
		if not gate_open or absf(hole_pos.z - gz2) > GATE_HALF - m * 0.4:
			hole_pos.x = dx2 + signf(prev.x - dx2) * 0.01
			if not gate_open and hint_stage < 3:
				_set_hint("Gate's locked — catapult a snack at the target!" if L().switch != null else "Gate's locked — something heavy on the red plate!")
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
					_open_gate("The plate sinks… pier gate open!")
					break
	for p in props:
		var body: RigidBody3D = p.body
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
			# ducks respect fences and walls: clamp inside yard, push out of walls
			var yd := yard()
			body.position.x = clampf(body.position.x, yd.position.x + 0.5, yd.end.x - 0.5)
			body.position.z = clampf(body.position.z, yd.position.y + 0.5, yd.end.y - 0.5)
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
				elif TYPES[p.type][0] <= hole_r * 1.0 and Vector2(body.position.x - hole_pos.x, body.position.z - hole_pos.z).length() < hole_r * 0.70 and body.position.y < p.home_y + 0.05:
					# fits and centered but bridging (long things): nose it in
					body.sleeping = false
					var cs: Vector3 = TYPES[p.type][2]
					if maxf(cs.x, cs.z) > hole_r * 2.0:
						body.apply_torque(Vector3(1, 0, 0.35).normalized() * body.mass * 2.6)
					body.apply_central_force(Vector3(0, -body.mass * 18.0, 0))
				elif body.position.y < p.home_y + 0.05 and Vector2(body.position.x - hole_pos.x, body.position.z - hole_pos.z).length() < hole_r + maxf(TYPES[p.type][2].x, TYPES[p.type][2].z) * 0.5:
					# edge tipping: hole edge under part of the prop (a table
					# leg, a ball's curve) — that side loses support and drops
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
					# check matters — a tipped-over object also sits low, and
					# without it the funnel drags things across the yard.
					var dir := (hole_pos - body.position)
					dir.y = 0
					body.sleeping = false
					body.apply_central_force(dir * body.mass * 6.0 + Vector3(0, -body.mass * 7.0, 0))
			"eating":
				p.t += delta
				var k := clampf(p.t / 0.8, 0.0, 1.0)
				var y := lerpf(p.sink_y, -3.1, k * k)
				# keep the offset it fell in with — no snap to center;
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
				if p.t > 0.5 and body.position.y < -0.55:
					_finish_eat(p)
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
	hole_target_r += TYPES[p.type][1] * 0.42  # Jordan mode: slower growth
	if hint_stage == 0:
		_set_hint("Aim with mouse / right stick / tap, then EJECT!")
		hint_stage = 1
	elif not gate_open and hint_stage < 2 and eaten_count >= 6:
		_set_hint("That target in the corner looks hittable…" if L().switch != null else "Heavy snack + red plate = open gate.")
		hint_stage = 2
	_update_hud()
	var left := props.size() - eaten_count
	if left == 3:
		_set_hint("Almost there — 3 to go. The big stuff needs a big hole!")
	elif left == 1:
		_set_hint("One left! Get your center right under it.")
	if props.all(func(q): return q.state == "stored"):
		eaten_count = props.size()
		_win()

func _eject() -> void:
	if won:
		return
	if stored.is_empty():
		_set_hint("Belly's empty — eat something first, then catapult it!")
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
		_open_gate("Gate open! The big stuff awaits…")
		var tw2 := create_tween()
		tw2.tween_property(switch_node, "scale", Vector3(1.25, 1.25, 1.25), 0.15)
		tw2.tween_property(switch_node, "scale", Vector3.ONE, 0.3)

func _win() -> void:
	won = true
	_play("win")
	var stars := 3
	if elapsed > 240 or eject_count > 8: stars = 2
	if elapsed > 420 or eject_count > 14: stars = 1
	win_label.text = "YARD CLEARED!\n%s\nTime %d:%02d · Ejects %d" % [
		"⭐".repeat(stars) + "".repeat(3 - stars), int(elapsed) / 60, int(elapsed) % 60, eject_count]
	win_panel.visible = true

func _set_hint(t: String) -> void:
	hud_hint.text = t

func _update_hud() -> void:
	hud_count.text = "%d/%d" % [eaten_count, props.size()]
	hud_size.value = hole_target_r
	if hud_hint.text == "":
		_set_hint(L().intro)

func _update_camera(delta: float) -> void:
	var target := hole_pos * (0.38 if yard().size.x <= 21 else 0.72)
	var want := target + Vector3(0, 16.5, 11.5)
	if delta >= 1.0:
		camera.position = want
	else:
		camera.position = camera.position.lerp(want, minf(1.0, delta * 3.0))
	camera.look_at(target + Vector3(0, 0, -0.6), Vector3.UP)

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
		while p.state not in ["stored", "eating"] and guard < 60:
			var ang := guard * 0.9
			var orb := 0.0 if guard < 24 else 0.25
			hole_pos = Vector3(p.body.position.x + cos(ang) * orb, 0, p.body.position.z + sin(ang) * orb)
			await get_tree().create_timer(0.25).timeout
			guard += 1
		if p.state not in ["stored", "eating"]:
			print("TEST FAIL could not eat %s pos=%s hole_r=%.2f eaten=%d" % [p.type, str(p.body.position), hole_r, eaten_count])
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

func _run_screenshot(args: Array) -> void:
	var path := "res://screenshot.png"
	var idx := args.find("--screenshot")
	if idx + 1 < args.size():
		path = args[idx + 1]
	await get_tree().create_timer(0.6).timeout
	# stage a lively mid-game moment: hole grown, near grill, some props gone
	hole_target_r = 0.85
	hole_r = 0.85
	hole_pos = Vector3(-5.2, 0, 2.6)
	facing = Vector3(-0.7, 0, 0.7).normalized()
	for i in range(8):
		var p: Dictionary = props[i]
		p.state = "stored"
		p.body.visible = false
		p.body.position = Vector3(0, -50, 0)
		stored.append(p)
	eaten_count = 8
	_update_hud()
	_set_hint("SPACE / EJECT catapults your last snack!")
	await get_tree().create_timer(1.2).timeout
	_update_camera(1.0)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(path)
	print("SCREENSHOT SAVED ", path)
	get_tree().quit()

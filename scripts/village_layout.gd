class_name VillageLayout
extends RefCounted

## Single source of truth for the Desa Suka Maju map, its buildings, doors,
## spawns, interaction spots and camera anchors. Every measurement below is
## in world metres unless it is marked as an interior-local position.

const HALF_X: float = 96.0
const HALF_Z: float = 55.0
const SCHOOL_NAME: String = "SMAN 1 Suka Maju"
const STREET_Z_MIN: float = 6.0
const STREET_Z_MAX: float = 12.0

## Claimed zones exclude the 6 m street band (Z +6 ... +12) and the backdrop.
const ZONE_ORDER := ["R1", "R2", "R3", "R4", "R5", "R6", "R7"]
const ZONES := {
	"R1": {"name": "Indah's home plot", "rect": Rect2(-92.0, -34.0, 26.0, 38.0)},
	"R2": {"name": "Neighbour lane", "rect": Rect2(-64.0, -32.0, 20.0, 36.0)},
	"R3": {"name": "Rice terraces", "rect": Rect2(-42.0, -48.0, 38.0, 52.0)},
	"R4": {"name": "School compound", "rect": Rect2(4.0, -48.0, 60.0, 52.0)},
	"R5": {"name": "Post office", "rect": Rect2(70.0, -16.0, 20.0, 20.0)},
	"R6": {"name": "Recycling yard", "rect": Rect2(64.0, 14.0, 30.0, 26.0)},
	"R7": {"name": "Village green", "rect": Rect2(-96.0, 14.0, 154.0, 41.0)},

	"R8": {"name": "Backdrop hills and city", "rect": Rect2(-106.0, -70.0, 212.0, 140.0)},
}

## Nine built structures. The eight interiors sit behind eight of the doors;
## the post office and corner warung are exterior-only places.
const BUILDINGS := [
	{
		"name": "Building_IndahHome", "pos": Vector3(-79.0, 0.0, -12.0), "size": Vector2(9.0, 7.0),
		"height": 2.8, "roof_height": 1.05, "roof_type": "gable", "wall_tex": "plaster.png",
		"wall_tint": Color("#F8F1E4"), "roof_tex": "roof_blue.png", "roof_tint": Color("#6089C2"),
		"door": Vector2(1.4, 2.2), "door_x": 0.0, "porch": true, "porch_depth": 1.35,
		"windows": [Vector2(-2.5, 1.55), Vector2(2.5, 1.55)], "shutters": true,
		"sign": "INDAH'S HOUSE", "door_name": "Door_Village_to_IndahHome",
		"target_scene": "res://scenes/world/interiors/indah_home.tscn", "target_spawn": "Spawn_IndahHome_1",
	},
	{
		"name": "Building_NeighbourA", "pos": Vector3(-59.0, 0.0, -18.0), "size": Vector2(7.0, 6.0),
		"height": 2.7, "roof_height": 0.95, "roof_type": "gable", "wall_tex": "plaster.png",
		"wall_tint": Color("#F4E2C4"), "roof_tex": "roof_orange.png", "roof_tint": Color("#D8763E"),
		"door": Vector2(1.3, 2.2), "door_x": 0.0, "porch": true, "porch_depth": 1.0,
		"windows": [Vector2(-2.1, 1.45), Vector2(2.1, 1.45)], "shutters": true,
		"sign": "NEIGHBOUR", "door_name": "",
	},
	{
		"name": "Building_NeighbourB", "pos": Vector3(-49.0, 0.0, -10.0), "size": Vector2(7.0, 6.0),
		"height": 2.7, "roof_height": 0.95, "roof_type": "gable", "wall_tex": "plaster.png",
		"wall_tint": Color("#EFE6D8"), "roof_tex": "roof_green.png", "roof_tint": Color("#5F8A50"),
		"door": Vector2(1.3, 2.2), "door_x": 0.0, "porch": true, "porch_depth": 1.0,
		"windows": [Vector2(-2.1, 1.45), Vector2(2.1, 1.45)], "shutters": false,
		"sign": "NEIGHBOUR", "door_name": "",
	},
	{
		"name": "Building_WarungBuTini", "pos": Vector3(-46.0, 0.0, 0.9), "size": Vector2(3.4, 2.6),
		"height": 2.6, "roof_height": 0.7, "roof_type": "lean", "wall_tex": "plaster.png",
		"wall_tint": Color("#B7D3CE"), "roof_tex": "roof_terracotta.png", "roof_tint": Color("#B97452"),
		"door": Vector2(2.1, 2.2), "door_x": 0.0, "porch": false, "porch_depth": 0.6,
		"windows": [Vector2(0.0, 1.55)], "shutters": false,
		"sign": "WARUNG BU TINI", "sign_forward": 0.62, "door_name": "",
	},
	{
		"name": "Building_WingA", "pos": Vector3(26.0, 0.0, -22.0), "size": Vector2(40.0, 8.0),
		"height": 3.2, "roof_height": 1.15, "roof_type": "gable", "wall_tex": "school_plaster.png",
		"wall_tint": Color("#F8F1E4"), "roof_tex": "roof_terracotta.png", "roof_tint": Color("#B7AE91"),
		"door": Vector2(1.4, 2.2), "door_x": -14.5, "porch": true, "porch_depth": 1.1,
		"windows": [Vector2(-16.0, 1.8), Vector2(-12.0, 1.8), Vector2(-8.0, 1.8),
			Vector2(-4.0, 1.8), Vector2(0.0, 1.8), Vector2(4.0, 1.8), Vector2(8.0, 1.8), Vector2(16.0, 1.8)],
		"shutters": true, "sign": "WING A", "door_name": "",
	},
	{
		"name": "Building_WingB", "pos": Vector3(26.0, 0.0, -35.0), "size": Vector2(40.0, 8.0),
		"height": 3.1, "roof_height": 1.15, "roof_type": "gable", "wall_tex": "school_plaster.png",
		"wall_tint": Color("#F8F1E4"), "roof_tex": "roof_terracotta.png", "roof_tint": Color("#B7AE91"),
		"door": Vector2(1.4, 2.2), "door_x": -13.5, "porch": true, "porch_depth": 0.9,
		"windows": [Vector2(-17.0, 1.8), Vector2(-16.0, 1.8), Vector2(-7.0, 1.8),
			Vector2(-5.0, 1.8), Vector2(4.0, 1.8), Vector2(6.0, 1.8), Vector2(16.0, 1.8)],
		"shutters": true, "sign": "WING B",
		"door_name": "Door_Village_to_StaffRoom",
		"target_scene": "res://scenes/world/interiors/staff_room.tscn", "target_spawn": "Spawn_StaffRoom_1",
		"extra_doors": [
			{"x": -1.5, "name": "Door_Village_to_BKRoom",
				"target_scene": "res://scenes/world/interiors/bk_room.tscn", "target_spawn": "Spawn_BKRoom_1"},
			{"x": 12.0, "name": "Door_Village_to_ScienceLab",
				"target_scene": "res://scenes/world/interiors/science_lab.tscn", "target_spawn": "Spawn_ScienceLab_1"},
		],
	},
	{
		"name": "Building_Warehouse", "pos": Vector3(56.0, 0.0, -42.0), "size": Vector2(10.0, 7.0),
		"height": 4.2, "roof_height": 0.45, "roof_type": "corrugated", "wall_tex": "plaster.png",
		"wall_tint": Color("#C9D0CE"), "roof_tex": "roof_weathered_blue.png", "roof_tint": Color("#7F98A0"),
		"door": Vector2(6.0, 4.4), "door_x": 0.0, "porch": false, "porch_depth": 0.5,
		"windows": [Vector2(-4.1, 2.8), Vector2(4.1, 2.8)], "shutters": false,
		"sign": "WAREHOUSE", "door_name": "Door_Village_to_Warehouse",
		"target_scene": "res://scenes/world/interiors/school_warehouse.tscn", "target_spawn": "Spawn_Warehouse_1",
	},
	{
		"name": "Building_PostOffice", "pos": Vector3(80.0, 0.0, -6.0), "size": Vector2(8.0, 6.0),
		"height": 3.0, "roof_height": 0.9, "roof_type": "hip", "wall_tex": "plaster.png",
		"wall_tint": Color("#F8F1E4"), "roof_tex": "roof_terracotta.png", "roof_tint": Color("#B97452"),
		"door": Vector2(1.4, 2.2), "door_x": 0.0, "porch": true, "porch_depth": 1.0,
		"windows": [Vector2(-2.5, 1.65), Vector2(2.5, 1.65)], "shutters": false,
		"sign": "POST OFFICE", "door_name": "",
	},
	{
		"name": "Building_RecyclingCentre", "pos": Vector3(79.0, 0.0, 21.0), "size": Vector2(8.0, 7.0),
		"height": 3.0, "roof_height": 0.55, "roof_type": "corrugated", "wall_tex": "plaster.png",
		"wall_tint": Color("#D8D8CC"), "roof_tex": "roof_weathered_blue.png", "roof_tint": Color("#7F98A0"),
		"door": Vector2(3.2, 2.2), "door_x": 0.0, "porch": false, "porch_depth": 0.5,
		"windows": [], "shutters": false, "open_front": false,
		"sign": "E-WASTE RECYCLING", "door_name": "",
	},
	{
		"name": "Building_Church", "pos": Vector3(14.0, 0.0, 28.0), "size": Vector2(9.0, 12.0),
		"height": 4.4, "roof_height": 1.55, "roof_type": "gable", "wall_tex": "plaster.png",
		"wall_tint": Color("#F8F2E3"), "roof_tex": "roof_terracotta.png", "roof_tint": Color("#A9846B"),
		"door": Vector2(1.7, 2.2), "door_x": 0.0, "porch": true, "porch_depth": 1.3,
		"windows": [Vector2(-2.7, 2.35), Vector2(2.7, 2.35)], "shutters": false,
		"sign": "SUKA MAJU CHURCH", "steeple": true, "steeple_pos": Vector3(0.0, 0.0, 1.6), "door_name": "Door_Village_to_Church",
		"target_scene": "res://scenes/world/interiors/church.tscn", "target_spawn": "Spawn_Church_1",
	},
]

## Classroom X-4 desk grid. These are the only angles and distances session 2 is allowed to derive.
const DESK_COLUMNS := [-3.875, -2.325, -0.775, 0.775, 2.325, 3.875]
const DESK_ROWS := [-1.75, -0.50, 2.00, 3.25]
const DESK_TOP_Y: float = 0.75

const ROOMS := {
	"indah_home": {"scene": "res://scenes/world/interiors/indah_home.tscn", "size": Vector2(11.0, 8.0), "height": 2.9},
	"classroom_x4": {"scene": "res://scenes/world/interiors/classroom_x4.tscn", "size": Vector2(12.0, 8.0), "height": 3.0},
	"school_corridor": {"scene": "res://scenes/world/interiors/school_corridor.tscn", "size": Vector2(40.0, 3.2), "height": 2.9},
	"staff_room": {"scene": "res://scenes/world/interiors/staff_room.tscn", "size": Vector2(13.0, 8.0), "height": 2.9},
	"bk_room": {"scene": "res://scenes/world/interiors/bk_room.tscn", "size": Vector2(8.0, 6.0), "height": 2.9},
	"science_lab": {"scene": "res://scenes/world/interiors/science_lab.tscn", "size": Vector2(10.0, 8.0), "height": 3.0},
	"school_warehouse": {"scene": "res://scenes/world/interiors/school_warehouse.tscn", "size": Vector2(10.0, 7.0), "height": 4.2},
	"ewaste_shed": {"scene": "res://scenes/world/interiors/ewaste_shed.tscn", "size": Vector2(12.0, 9.0), "height": 3.6},
	"church": {"scene": "res://scenes/world/interiors/church.tscn", "size": Vector2(10.0, 12.0), "height": 4.0},
}

## Doors are metadata only. No node in this project changes scene.
const DOORS := [
	{"name": "Door_Village_to_IndahHome", "room": "", "pos": Vector3(-79.0, 0.0, -8.45), "yaw": 0.0, "width": 1.4, "height": 2.2, "to": "res://scenes/world/interiors/indah_home.tscn", "spawn": "Spawn_IndahHome_1"},
	{"name": "Door_IndahHome_to_Village", "room": "indah_home", "pos": Vector3(0.0, 0.0, -3.96), "yaw": 0.0, "width": 1.4, "height": 2.2, "to": "res://scenes/main.tscn", "spawn": "Spawn_IndahHome_2"},
	{"name": "Door_Village_to_ClassroomX4", "room": "", "pos": Vector3(11.5, 0.0, -17.95), "yaw": 0.0, "width": 1.4, "height": 2.2, "to": "res://scenes/world/interiors/classroom_x4.tscn", "spawn": "Spawn_ClassroomX4_1"},
	{"name": "Door_ClassroomX4_to_Village", "room": "classroom_x4", "pos": Vector3(-5.96, 0.0, 1.2), "yaw": 90.0, "width": 1.4, "height": 2.2, "to": "res://scenes/main.tscn", "spawn": "Spawn_ClassroomX4_2"},
	{"name": "Door_Corridor_to_Village", "room": "school_corridor", "pos": Vector3(-19.96, 0.0, 0.0), "yaw": 90.0, "width": 1.4, "height": 2.2, "to": "res://scenes/main.tscn", "spawn": "Spawn_Corridor_2"},
	{"name": "Door_Village_to_Corridor", "room": "", "pos": Vector3(9.0, 0.0, -17.975), "yaw": 0.0, "width": 1.4, "height": 2.2, "to": "res://scenes/world/interiors/school_corridor.tscn", "spawn": "Spawn_Corridor_1"},
	{"name": "Door_Village_to_StaffRoom", "room": "", "pos": Vector3(12.5, 0.0, -30.95), "yaw": 0.0, "width": 1.4, "height": 2.2, "to": "res://scenes/world/interiors/staff_room.tscn", "spawn": "Spawn_StaffRoom_1"},
	{"name": "Door_StaffRoom_to_Village", "room": "staff_room", "pos": Vector3(-6.46, 0.0, 1.4), "yaw": 90.0, "width": 1.4, "height": 2.2, "to": "res://scenes/main.tscn", "spawn": "Spawn_StaffRoom_2"},
	{"name": "Door_Village_to_BKRoom", "room": "", "pos": Vector3(24.5, 0.0, -30.95), "yaw": 0.0, "width": 1.4, "height": 2.2, "to": "res://scenes/world/interiors/bk_room.tscn", "spawn": "Spawn_BKRoom_1"},
	{"name": "Door_BKRoom_to_Village", "room": "bk_room", "pos": Vector3(-3.96, 0.0, 0.0), "yaw": 90.0, "width": 1.4, "height": 2.2, "to": "res://scenes/main.tscn", "spawn": "Spawn_BKRoom_2"},
	{"name": "Door_Village_to_ScienceLab", "room": "", "pos": Vector3(38.0, 0.0, -30.95), "yaw": 0.0, "width": 1.4, "height": 2.2, "to": "res://scenes/world/interiors/science_lab.tscn", "spawn": "Spawn_ScienceLab_1"},
	{"name": "Door_ScienceLab_to_Village", "room": "science_lab", "pos": Vector3(-4.96, 0.0, 2.0), "yaw": 90.0, "width": 1.4, "height": 2.2, "to": "res://scenes/main.tscn", "spawn": "Spawn_ScienceLab_2"},
	{"name": "Door_Village_to_Warehouse", "room": "", "pos": Vector3(56.0, 0.0, -38.45), "yaw": 0.0, "width": 6.0, "height": 4.4, "to": "res://scenes/world/interiors/school_warehouse.tscn", "spawn": "Spawn_Warehouse_1"},
	{"name": "Door_Warehouse_to_Village", "room": "school_warehouse", "pos": Vector3(0.0, 0.0, -3.46), "yaw": 0.0, "width": 1.4, "height": 2.2, "to": "res://scenes/main.tscn", "spawn": "Spawn_Warehouse_2"},
	{"name": "Door_Village_to_EWasteShed", "room": "", "pos": Vector3(79.0, 0.0, 24.55), "yaw": 0.0, "width": 3.2, "height": 2.2, "to": "res://scenes/world/interiors/ewaste_shed.tscn", "spawn": "Spawn_EWasteShed_1"},
	{"name": "Door_EWasteShed_to_Village", "room": "ewaste_shed", "pos": Vector3(0.0, 0.0, -4.46), "yaw": 0.0, "width": 1.4, "height": 2.2, "to": "res://scenes/main.tscn", "spawn": "Spawn_EWasteShed_2"},
	{"name": "Door_Village_to_Church", "room": "", "pos": Vector3(14.0, 0.0, 34.012), "yaw": 0.0, "width": 1.7, "height": 2.2, "to": "res://scenes/world/interiors/church.tscn", "spawn": "Spawn_Church_1"},
	{"name": "Door_Church_to_Village", "room": "church", "pos": Vector3(-5.0, 0.0, 3.6), "yaw": 90.0, "width": 1.7, "height": 2.2, "to": "res://scenes/main.tscn", "spawn": "Spawn_Church_2"},
]

## All interaction anchors. "room" means the position is local to that interior root.
const SPOTS := [
	{"room": "", "name": "Spot_NPC_BuRatna_Yard", "pos": Vector3(34.0, 0.0, -6.0), "yaw": 180.0},
	{"room": "", "name": "Spot_NPC_PakUmar_Gate", "pos": Vector3(22.0, 0.0, 2.4), "yaw": -90.0},
	{"room": "", "name": "Spot_NPC_StudentA_Yard", "pos": Vector3(38.0, 0.0, -8.0), "yaw": -135.0},
	{"room": "", "name": "Spot_NPC_StudentB_Yard", "pos": Vector3(40.0, 0.0, -10.0), "yaw": 135.0},
	{"room": "", "name": "Spot_NPC_StudentC_Corridor", "pos": Vector3(16.0, 0.0, -16.3), "yaw": 90.0},
	{"room": "", "name": "Spot_NPC_Dimas_Corridor", "pos": Vector3(12.0, 0.0, -16.3), "yaw": -90.0},
	{"room": "", "name": "Spot_NPC_Ayu_Corridor", "pos": Vector3(20.0, 0.0, -16.3), "yaw": 90.0},
	{"room": "", "name": "Spot_NPC_Rizki_Yard", "pos": Vector3(42.0, 0.0, -6.0), "yaw": 90.0},
	{"room": "", "name": "Spot_NPC_NeighbourA_Lane", "pos": Vector3(-52.0, 0.0, -6.0), "yaw": -90.0},
	{"room": "", "name": "Spot_NPC_NeighbourB_Lane", "pos": Vector3(-58.0, 0.0, -12.0), "yaw": -45.0},
	{"room": "", "name": "Spot_NPC_PakSigit_Counter", "pos": Vector3(84.40, 0.0, -6.0), "yaw": -90.0},
	{"room": "", "name": "Spot_NPC_PakJoko_Shed", "pos": Vector3(79.0, 0.0, 23.4), "yaw": 180.0},

	{"room": "", "name": "Spawn_IndahHome_2", "pos": Vector3(-79.0, 0.0, -7.4)},
	{"room": "", "name": "Spawn_ClassroomX4_2", "pos": Vector3(11.5, 0.0, -17.0)},
	{"room": "", "name": "Spawn_Corridor_2", "pos": Vector3(9.0, 0.0, -17.2)},
	{"room": "", "name": "Spawn_StaffRoom_2", "pos": Vector3(12.5, 0.0, -30.2)},
	{"room": "", "name": "Spawn_BKRoom_2", "pos": Vector3(24.5, 0.0, -30.2)},
	{"room": "", "name": "Spawn_ScienceLab_2", "pos": Vector3(38.0, 0.0, -30.2)},
	{"room": "", "name": "Spawn_Warehouse_2", "pos": Vector3(56.0, 0.0, -37.8)},
	{"room": "", "name": "Spawn_EWasteShed_2", "pos": Vector3(79.0, 0.0, 26.0)},
	{"room": "", "name": "Spawn_Church_2", "pos": Vector3(14.0, 0.0, 35.4)},
	{"room": "", "name": "Spawn_SchoolGate_1", "pos": Vector3(30.0, 0.0, 2.0)},

	{"room": "indah_home", "name": "Spawn_IndahHome_1", "pos": Vector3(0.0, 0.0, -3.1)},
	{"room": "indah_home", "name": "Spot_LivingRoom", "pos": Vector3(0.0, 0.0, 0.4)},
	{"room": "indah_home", "name": "Spot_TV", "pos": Vector3(-2.4, 0.65, -3.0)},
	{"room": "indah_home", "name": "Spot_Newspaper", "pos": Vector3(-1.1, 0.46, -0.7)},
	{"room": "indah_home", "name": "Spot_BoxUnmarked", "pos": Vector3(1.6, 0.75, 2.35)},
	{"room": "indah_home", "name": "Spot_Notebook", "pos": Vector3(3.98, 0.75, -2.13)},
	{"room": "indah_home", "name": "Spot_PencilCase", "pos": Vector3(4.32, 0.75, -2.13)},
	{"room": "indah_home", "name": "Spot_Laptop", "pos": Vector3(3.9, 0.75, -2.4)},
	{"room": "indah_home", "name": "Spot_HDD", "pos": Vector3(4.2, 0.75, -2.4)},
	{"room": "indah_home", "name": "Spot_Bag", "pos": Vector3(3.0, 0.0, -1.25)},
	{"room": "indah_home", "name": "Spot_Bed", "pos": Vector3(2.75, 0.55, -2.25)},
	{"room": "", "name": "Spot_Bicycle", "pos": Vector3(-84.0, 0.0, -6.5)},
	{"room": "", "name": "Spot_Clothesline", "pos": Vector3(-86.0, 0.0, -9.0)},
	{"room": "", "name": "Spot_WaterJar", "pos": Vector3(-73.0, 0.0, -8.5)},

	{"room": "classroom_x4", "name": "Spawn_ClassroomX4_1", "pos": Vector3(-5.0, 0.0, 1.2)},
	{"room": "classroom_x4", "name": "Spot_SeatIndah", "pos": Vector3(3.875, 0.0, 3.25)},
	{"room": "classroom_x4", "name": "Spot_Laptop", "pos": Vector3(3.95, 0.75, 3.25)},
	{"room": "classroom_x4", "name": "Spot_HDD", "pos": Vector3(4.10, 0.36, 3.24)},
	{"room": "classroom_x4", "name": "Spot_Notebook", "pos": Vector3(3.66, 0.75, 3.22)},
	{"room": "classroom_x4", "name": "Spot_Bag", "pos": Vector3(4.85, 0.0, 3.55)},
	{"room": "classroom_x4", "name": "Spot_TeacherDesk", "pos": Vector3(0.0, 0.0, -3.00)},
	{"room": "classroom_x4", "name": "Spot_Blackboard", "pos": Vector3(0.0, 1.02, -3.9)},
	{"room": "classroom_x4", "name": "Spot_WallMap", "pos": Vector3(-2.85, 1.60, -3.9)},
	{"room": "classroom_x4", "name": "Spot_NoticeBoard", "pos": Vector3(-5.7, 1.5, -1.0)},
	{"room": "classroom_x4", "name": "Spot_ShoeRack", "pos": Vector3(-5.6, 0.0, 2.6)},
	{"room": "classroom_x4", "name": "Spot_Router", "pos": Vector3(5.88, 2.30, -2.60)},
	{"room": "classroom_x4", "name": "Spot_NPC_BuRatna_Class", "pos": Vector3(1.9, 0.0, -3.00)},
	{"room": "classroom_x4", "name": "Spot_NPC_Sinta_Class", "pos": Vector3(4.7, 0.0, -0.55)},

	{"room": "school_corridor", "name": "Spawn_Corridor_1", "pos": Vector3(-18.8, 0.0, 0.0)},
	{"room": "school_corridor", "name": "Spot_Corridor_West", "pos": Vector3(-16.0, 0.0, 0.0)},
	{"room": "school_corridor", "name": "Spot_Corridor_East", "pos": Vector3(16.0, 0.0, 0.0)},

	{"room": "staff_room", "name": "Spawn_StaffRoom_1", "pos": Vector3(-5.5, 0.0, 1.4)},
	{"room": "staff_room", "name": "Spot_MediationTable", "pos": Vector3(3.2, 0.0, 0.4)},

	{"room": "bk_room", "name": "Spawn_BKRoom_1", "pos": Vector3(-3.2, 0.0, 0.0)},
	{"room": "bk_room", "name": "Spot_BKChairs", "pos": Vector3(0.0, 0.0, 0.4)},

	{"room": "science_lab", "name": "Spawn_ScienceLab_1", "pos": Vector3(-4.2, 0.0, 2.0)},
	{"room": "science_lab", "name": "Spot_FluidDemo", "pos": Vector3(0.0, 0.9, -1.0)},
	{"room": "science_lab", "name": "Spot_PeriodicTable", "pos": Vector3(4.8, 1.6, -3.9)},

	{"room": "school_warehouse", "name": "Spawn_Warehouse_1", "pos": Vector3(0.0, 0.0, -2.7)},
	{"room": "school_warehouse", "name": "Spot_WarehouseShelves", "pos": Vector3(0.4, 0.0, -1.6)},

	{"room": "church", "name": "Spawn_Church_1", "pos": Vector3(-4.2, 0.0, 3.6)},
	{"room": "church", "name": "Spot_ChurchPew", "pos": Vector3(0.0, 0.0, 1.4)},
	{"room": "church", "name": "Spot_ChurchAltar", "pos": Vector3(0.0, 0.0, -4.4)},

	{"room": "ewaste_shed", "name": "Spawn_EWasteShed_1", "pos": Vector3(0.0, 0.0, -3.6)},
	{"room": "ewaste_shed", "name": "Spot_Conveyor", "pos": Vector3(0.0, 0.0, 1.2)},
	{"room": "ewaste_shed", "name": "Spot_SortingBins", "pos": Vector3(5.35, 0.0, 0.2)},
	{"room": "ewaste_shed", "name": "Spot_Workbench", "pos": Vector3(-4.2, 0.0, 1.2)},
	{"room": "ewaste_shed", "name": "Spot_Microscope", "pos": Vector3(3.4, 0.8, 0.0)},
	{"room": "ewaste_shed", "name": "Spot_ComponentCrates", "pos": Vector3(-4.4, 0.0, -2.8)},
	{"room": "ewaste_shed", "name": "Spot_SortingTub", "pos": Vector3(3.3, 0.0, -3.3)},
	{"room": "", "name": "Spot_ScrapPile", "pos": Vector3(56.0, 0.0, -32.0)},
	{"room": "", "name": "Spot_FungusBoards", "pos": Vector3(52.0, 0.0, -34.0)},
	{"room": "", "name": "Spot_Scarecrow", "pos": Vector3(-12.0, 0.45, -10.0)},
	{"room": "", "name": "Spot_PostCounter", "pos": Vector3(86.05, 0.0, -6.0)},
	{"room": "", "name": "Spot_PostBox", "pos": Vector3(87.0, 0.0, -2.0)},
	{"room": "", "name": "Spot_SortingTub", "pos": Vector3(86.0, 0.0, 0.0)},
]

## Waypoints and route measurement points. Routes are street-band objects by design.
const ROUTE_POINTS := [
	{"name": "Waypoint_SchoolGate", "pos": Vector3(30.0, 0.0, 4.0), "route": false},
	{"name": "Waypoint_PostOffice", "pos": Vector3(80.0, 0.0, 4.0), "route": false},
	{"name": "Route_PostOffice_Start", "pos": Vector3(-79.0, 0.0, 6.5), "route": true},
	{"name": "Route_PostOffice_End", "pos": Vector3(80.0, 0.0, 6.5), "route": true},
	{"name": "Route_Recycling_Start", "pos": Vector3(80.0, 0.0, 6.5), "route": true},
	{"name": "Route_Recycling_End", "pos": Vector3(79.0, 0.0, 27.0), "route": true},
]

## CamShot_* metadata. Interior camera positions are local to their room.
const CAMS := {
	"CamShot_HomeRemote": {"room": "", "pos": Vector3(-79.0, 4.2, 26.0), "look": Vector3(-79.0, 1.6, -8.0), "fov": 40.0},
	"CamShot_SchoolExterior": {"room": "", "pos": Vector3(30.0, 4.6, 34.0), "look": Vector3(30.0, 2.2, -4.0), "fov": 40.0},
	"CamShot_PostCounter": {"room": "", "pos": Vector3(89.4, 2.0, -2.2), "look": Vector3(85.5, 1.15, -6.0), "fov": 40.0},
	"CamShot_ShedInterior": {"room": "", "pos": Vector3(79.0, 2.6, 12.0), "look": Vector3(79.0, 1.2, -2.0), "fov": 40.0},
	"CamShot_ClassroomBack": {"room": "classroom_x4", "pos": Vector3(0.0, 2.35, 7.1), "look": Vector3(0.0, 1.20, -2.60), "fov": 42.0},
	"CamShot_HomeInterior": {"room": "indah_home", "pos": Vector3(0.0, 2.30, 6.4), "look": Vector3(0.0, 1.05, -2.10), "fov": 46.0},
	"CamShot_CorridorLength": {"room": "school_corridor", "pos": Vector3(17.6, 2.05, 0.35), "look": Vector3(8.5, 1.10, 0.0), "fov": 46.0},
	"CamShot_CorridorTwoShot": {"room": "school_corridor", "pos": Vector3(16.35, 1.72, 3.45), "look": Vector3(16.35, 1.12, -0.30), "fov": 35.0},
	"CamShot_StaffRoom": {"room": "staff_room", "pos": Vector3(0.0, 2.30, 6.6), "look": Vector3(2.6, 1.05, 0.0), "fov": 46.0},
	"CamShot_BKRoom": {"room": "bk_room", "pos": Vector3(0.0, 2.25, 5.0), "look": Vector3(0.6, 0.9, -1.0), "fov": 42.0},
	"CamShot_ScienceLab": {"room": "science_lab", "pos": Vector3(0.0, 2.30, 6.6), "look": Vector3(-1.1, 1.10, -2.0), "fov": 44.0},
	"CamShot_Warehouse": {"room": "school_warehouse", "pos": Vector3(0.0, 2.7, 5.9), "look": Vector3(0.0, 1.2, -1.2), "fov": 44.0},
	"CamShot_EWasteShed": {"room": "ewaste_shed", "pos": Vector3(0.0, 2.60, 4.05), "look": Vector3(0.0, 0.72, -1.8), "fov": 58.0},
	"CamShot_Church": {"room": "church", "pos": Vector3(0.0, 2.85, 10.4), "look": Vector3(0.0, 1.35, -3.2), "fov": 44.0},
	"CamShot_ChurchExterior": {"room": "", "pos": Vector3(14.0, 5.6, 48.0), "look": Vector3(14.0, 2.0, 27.0), "fov": 42.0},
}

## Texture shims. New content arrives from Branch A in textures/; until then
## every missing name falls back to an existing prototype texture.
const TEX_FALLBACK := {
	"road_dirt.png": "dirt.png",
	"gravel.png": "dirt_patch.png",
	"cement_floor.png": "plaza.png",
	"school_plaster.png": "plaster.png",
	"roof_terracotta.png": "roof_orange.png",
	"roof_weathered_blue.png": "roof_blue.png",
	"blackboard.png": "plaza.png",
	"wood_desk.png": "bark.png",
	"wood_floor.png": "bark.png",
	"batik_teal.png": "plaza.png",
	"batik_terracotta.png": "plaza.png",
	"batik_lilac.png": "plaza.png",
	"uniform_white.png": "shirt_white.png",
	"fabric_navy.png": "overalls.png",
	"hijab_fabric.png": "shirt_white.png",
	"pcb_green.png": "grass.png",
	"circuit_traces.png": "plaza.png",
	"metal_brushed.png": "plaster.png",
	"platter_sheen.png": "plaster.png",
	"chip_black.png": "dirt.png",
	"mold_gray.png": "plaster.png",
	"mold_green.png": "leaf.png",
	"newspaper_layout.png": "plaster.png",
	"book_cover.png": "plaster.png",
	"notebook_page.png": "plaster.png",
	"wall_map.png": "plaza.png",
	"poster_rules.png": "plaster.png",
	"safety_icon_hazard.png": "plaster.png",
	"safety_icon_recycle.png": "plaster.png",
	"conveyor_belt.png": "dirt.png",
	"cardboard.png": "bark.png",
	"rust_patina.png": "cliff.png",
}

static func zone_of(p: Vector3) -> String:
	for id in ZONE_ORDER:
		var rect: Rect2 = ZONES[id].rect
		if p.x >= rect.position.x and p.x <= rect.end.x and p.z >= rect.position.y and p.z <= rect.end.y:
			return id
	return ""

static func in_zone(id: String, p: Vector3, margin: float = 0.0) -> bool:
	if not ZONES.has(id):
		return false
	var rect: Rect2 = ZONES[id].rect
	if margin > 0.0:
		rect = rect.grow(-margin)
	return p.x >= rect.position.x and p.x <= rect.end.x and p.z >= rect.position.y and p.z <= rect.end.y

static func room_contains(room_id: String, p: Vector3, margin: float = 0.6) -> bool:
	if not ROOMS.has(room_id):
		return false
	var size: Vector2 = ROOMS[room_id]["size"]
	return absf(p.x) <= size.x * 0.5 + margin and absf(p.z) <= size.y * 0.5 + margin and p.y >= -0.25 and p.y <= float(ROOMS[room_id]["height"]) + 0.5

static func validate_all() -> Array[String]:
	var problems: Array[String] = []
	var seen: Array[String] = []
	for id in ZONE_ORDER:
		var a: Rect2 = ZONES[id].rect
		for other in ZONE_ORDER:
			if other == id or other in seen:
				continue
			var b: Rect2 = ZONES[other].rect
			if a.intersects(b, false):
				problems.append("zone overlap: %s and %s" % [id, other])
		seen.append(id)

	for spec in BUILDINGS:
		var center: Vector3 = spec["pos"]
		var half := Vector2(float(spec["size"].x) * 0.5, float(spec["size"].y) * 0.5)
		var footprint := Rect2(center.x - half.x, center.z - half.y, half.x * 2.0, half.y * 2.0)
		var hits := 0
		for id in ZONE_ORDER:
			var zr: Rect2 = ZONES[id].rect
			if zr.encloses(footprint):
				hits += 1
		if hits != 1:
			problems.append("building footprint in %d zones: %s" % [hits, spec["name"]])
		if int(round(float(spec.get("yaw", 0.0)) / 90.0)) * 90 != int(round(float(spec.get("yaw", 0.0)))):
			problems.append("building yaw is not a multiple of 90: %s" % spec["name"])

	for door in DOORS:
		var target := String(door.to)
		var spawn := String(door.spawn)
		if not ResourceLoader.exists(target):
			problems.append("door target missing: %s -> %s" % [door["name"], target])
		if spawn == "":
			problems.append("door target_spawn missing: %s" % door["name"])

	var required: Array[String] = []
	for spot in SPOTS:
		required.append(String(spot.room) + "|" + String(spot.name))
	for r in range(1, DESK_ROWS.size() + 1):
		for c in range(1, DESK_COLUMNS.size() + 1):
			required.append("classroom_x4|Anchor_DeskTop_Seat_R%d_C%d" % [r, c])

	var found: Array[String] = []
	var tree := Engine.get_main_loop() as SceneTree
	if tree and tree.current_scene:
		_scan(tree.current_scene, problems, found)
	for key in required:
		if not found.has(key):
			problems.append("missing required anchor: " + key)
	for door in DOORS:
		var key := String(door["room"]) + "|" + String(door["name"])
		if not found.has(key):
			problems.append("missing required door: " + key)
	return problems

static func _found_global(found: Array[String], node_name: String) -> bool:
	for key in found:
		if key == "|" + node_name:
			return true
	return false

static func _interior_of(n: Node) -> Node3D:
	var cursor := n
	while cursor:
		if cursor is Node3D and cursor.has_meta("interior_root"):
			return cursor as Node3D
		cursor = cursor.get_parent()
	return null

static func _scan(n: Node, problems: Array[String], found: Array[String]) -> void:
	var interior := _interior_of(n)
	var room_id := ""
	var local_pos := Vector3.ZERO
	if interior:
		room_id = String(interior.get_meta("room_id", ""))
		if n is Node3D:
			local_pos = (n as Node3D).position
	else:
		if n is Node3D:
			local_pos = (n as Node3D).global_position

	var named := n.name.begins_with("Spot_") or n.name.begins_with("Anchor_") or n.name.begins_with("Door_") or n.name.begins_with("Spawn_")
	if named:
		found.append(room_id + "|" + n.name)
		if interior:
			if not room_contains(room_id, local_pos, 0.65):
				problems.append("anchor out of interior: %s/%s at %s" % [room_id, n.name, str(local_pos)])
		else:
			if absf(local_pos.x) > HALF_X + 6.0 or absf(local_pos.z) > HALF_Z + 6.0:
				problems.append("anchor outside map bounds: %s at %s" % [n.name, str(local_pos)])
			if zone_of(local_pos) == "" and not n.name.begins_with("Route_"):
				problems.append("anchor in street band or outside zones: %s at %s" % [n.name, str(local_pos)])
	if n.name.begins_with("Door_"):
		if not n.has_meta("target_scene"):
			problems.append("door missing target_scene: " + n.name)
		elif not ResourceLoader.exists(String(n.get_meta("target_scene"))):
			problems.append("door target does not resolve: " + n.name)
		if String(n.get_meta("target_spawn", "")) == "":
			problems.append("door missing target_spawn: " + n.name)
	if n.name.begins_with("Prop_"):
		# Interior props live in their room's local space, so they are measured
		# against the room box instead of the world zone table.
		if interior:
			if not room_contains(room_id, local_pos, 0.35):
				problems.append("prop out of interior: %s/%s at %s" % [room_id, n.name, str(local_pos)])
		else:
			var street_ok := n.name.contains("UtilityPole") or n.name.contains("Footbridge") or n.name.contains("Bench") or n.name.contains("Sign") or n.name.contains("PostBox")
			if not street_ok and zone_of(local_pos) == "":
				problems.append("prop outside zones: %s at %s" % [n.name, str(local_pos)])
	for child in n.get_children():
		_scan(child, problems, found)

static func checked_summary() -> String:
	var p := validate_all()
	if p.is_empty():
		return "LAYOUT OK"
	var out := "LAYOUT FAILED (%d)" % p.size()
	for i in range(p.size()):
		out += "\n%d. %s" % [i + 1, p[i]]
	return out

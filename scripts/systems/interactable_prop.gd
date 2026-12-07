class_name InteractableProp
extends Node3D

## Invisible use-point in front of a prop. The room props are baked meshes, so
## interaction lives here and the director decides what happens next.
var prompt := "Look closer"
var on_use := Callable()
var enabled := true

## Standing markers get the same floor ring as quest beacons, so a chapter's
## "go and press E here" point is visible on the floor instead of invisible.
static func make_ring(color: Color, radius := 0.55) -> MeshInstance3D:
	var torus := TorusMesh.new()
	torus.inner_radius = radius - 0.055
	torus.outer_radius = radius
	torus.rings = 32
	torus.ring_segments = 8
	var ring := MeshInstance3D.new()
	ring.name = "Ring"
	ring.mesh = torus
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 1.6
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.85
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = mat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return ring

static func spawn(parent: Node3D, at: Vector3, text: String, on_use: Callable) -> InteractableProp:
	var node := InteractableProp.new()
	node.name = "Use_" + text.replace(" ", "_")
	node.position = at
	node.prompt = text
	node.on_use = on_use
	parent.add_child(node)
	return node

func _ready() -> void:
	add_to_group("interactable")

func get_prompt_text() -> String:
	return prompt if enabled else ""

func interact(_player: Node) -> void:
	if not enabled or not on_use.is_valid():
		return
	on_use.call(self)

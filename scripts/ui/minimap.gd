extends Control

## Cream minimap drawn from VillageLayout.ZONES, so the corner map never
## disagrees with the world file. It shows the six village zones, the player
## heading, the active quest waypoint and the name of the zone under the player.

const WORLD := Rect2(-96.0, -55.0, 192.0, 110.0)
const SKIP := ["R7", "R8"]

var player: CharacterBody3D

func _ready() -> void:
	name = "Minimap"
	custom_minimum_size = Vector2(176, 176)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	if visible:
		queue_redraw()

func _map_point(world: Vector3) -> Vector2:
	var u := (world.x - WORLD.position.x) / WORLD.size.x
	var v := (world.z - WORLD.position.y) / WORLD.size.y
	return Vector2(clampf(u, 0.0, 1.0) * size.x, clampf(v, 0.0, 1.0) * size.y)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#FBF4E4"), true)
	for zone_id in VillageLayout.ZONES:
		if SKIP.has(String(zone_id)):
			continue
		var zone: Dictionary = VillageLayout.ZONES[zone_id]
		var rect: Rect2 = zone["rect"]
		var a := _map_point(Vector3(rect.position.x, 0.0, rect.position.y))
		var b := _map_point(Vector3(rect.end.x, 0.0, rect.end.y))
		draw_rect(Rect2(a, b - a), Color("#EADFC2"), true)
		var inner := Rect2(a + Vector2(2.0, 2.0), b - a - Vector2(4.0, 4.0))
		if inner.size.x > 4.0 and inner.size.y > 4.0:
			draw_rect(inner, Color("#E2D3B2"), true)
	var indoor := SceneFlow.current_room != ""
	if QuestManager.has_waypoint and not indoor:
		var goal := _map_point(QuestManager.waypoint)
		draw_circle(goal, 4.0, Color("#8FD8AE"))
		draw_arc(goal, 7.0, 0.0, TAU, 20, Color("#6CAF8B"), 1.5, true)
	var body := player
	if body == null or not is_instance_valid(body):
		body = get_tree().get_first_node_in_group("player") as CharacterBody3D
	if body != null and body.is_inside_tree() and not indoor:
		var spot := body.global_position
		var forward := -body.global_transform.basis.z
		var dir := Vector2(forward.x, forward.z)
		if dir.length() < 0.01:
			dir = Vector2(0.0, 1.0)
		dir = dir.normalized()
		var side := Vector2(-dir.y, dir.x)
		var dot := _map_point(spot)
		var tri := PackedVector2Array([dot + dir * 7.0, dot - dir * 4.0 + side * 5.0, dot - dir * 4.0 - side * 5.0])
		draw_colored_polygon(tri, Color("#5B4636"))
		draw_circle(dot, 2.2, Color("#FBF4E4"))
		var label := _zone_label(spot)
		if label != "":
			draw_string(ThemeDB.fallback_font, Vector2(8.0, size.y - 9.0), label, HORIZONTAL_ALIGNMENT_LEFT, size.x - 16.0, 13, Color("#5B4636"))
	if indoor:
		draw_string(ThemeDB.fallback_font, Vector2(8.0, size.y - 9.0), "Indoor", HORIZONTAL_ALIGNMENT_LEFT, size.x - 16.0, 13, Color("#5B4636"))
	draw_rect(Rect2(Vector2.ZERO, size), Color("#E7D9BE"), false, 2.0)

func _zone_label(spot: Vector3) -> String:
	for zone_id in VillageLayout.ZONES:
		if SKIP.has(String(zone_id)):
			continue
		var zone: Dictionary = VillageLayout.ZONES[zone_id]
		var rect: Rect2 = zone["rect"]
		if rect.has_point(Vector2(spot.x, spot.z)):
			return String(zone["name"])
	if SceneFlow.current_room != "":
		return "Indoor"
	return ""

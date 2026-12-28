extends MapToy
class_name MapLake

## Lago de chocolate: dá para atravessar devagar. Quem para no meio afunda e volta para a margem.

@onready var surface: Polygon2D = %surface

var last_dry_point := Vector2.INF


func update_toy(map: WorldMap) -> void:
	var is_inside := has_point(map.bob.global_position)
	if is_inside and last_dry_point == Vector2.INF: last_dry_point = map.start_point.global_position
	if !is_inside: last_dry_point = map.bob.global_position
	if is_inside != map.bob.is_wading:
		SfxManager.play_sfx(SoundsList.BUBBLE_SOUND)
		map.bob.set_wading(is_inside)


func has_point(point: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(surface.to_local(point), surface.polygon)


func bob_stopped(map: WorldMap) -> bool:
	if !has_point(map.bob.global_position): return false
	var sink_point := map.bob.global_position
	SfxManager.play_sfx(SoundsList.BUBBLE_SOUND)
	await map.bob.sink()
	# Um pouco para fora, para não cair na beirada.
	var shore := last_dry_point + sink_point.direction_to(last_dry_point) * 60.0
	await map.bob.jump_out(sink_point, map.closest_ground(shore))
	return true

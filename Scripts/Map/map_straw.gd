extends Node2D
class_name MapStraw

## Canudo: atalho entre as duas pontas da linha "tube". O Bob entra por qualquer uma delas.

@export var travel_speed: float = 1500.0

@onready var tube: Line2D = %tube
@onready var bulge: Polygon2D = %bulge


## Leva o Bob até a outra ponta. A câmera vai junto, porque o Bob anda escondido no canudo.
func travel(from: MapStrawMouth, map: WorldMap) -> void:
	var curve := Curve2D.new()
	for point in tube.points: curve.add_point(tube.to_global(point))
	var length := curve.get_baked_length()
	var is_forward := from.global_position.distance_to(curve.sample_baked(0)) < from.global_position.distance_to(curve.sample_baked(length))
	var exit: MapStrawMouth = %mouth_b if is_forward else %mouth_a
	
	bulge.visible = true
	var follow := func(distance: float):
		map.bob.global_position = curve.sample_baked(distance)
		bulge.global_position = map.bob.global_position
	var tween := create_tween()
	tween.tween_method(follow, 0.0 if is_forward else length, length if is_forward else 0.0, length / travel_speed).set_trans(Tween.TRANS_SINE)
	await tween.finished
	bulge.visible = false
	
	SfxManager.play_sfx(SoundsList.ReleaseNoob_Skywave)
	await map.bob.jump_out(exit.global_position, map.closest_ground(exit.global_position + exit.exit_offset))

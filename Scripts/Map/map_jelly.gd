extends MapToy
class_name MapJelly

## Gelatina: o Bob bate, quica por cima e cai do outro lado.

@export var radius: float = 75.0
@export var hop_distance: float = 230.0
@export var hop_height: float = 170.0

@onready var sprite: Node2D = %pivot

var squash_tween: Tween


## Só quica uma vez por caminho, para o Bob não ficar preso indo e voltando.
var has_bounced: bool = false


func update_toy(map: WorldMap) -> void:
	if !map.bob.is_rolling():
		has_bounced = false
		return
	if has_bounced or !has_point(map.bob.global_position): return
	var destination := map.bob.path[-1]
	bounce(map, global_position if has_point(destination) else destination)


## Ninguém fica parado em cima de uma gelatina.
func bob_stopped(map: WorldMap) -> bool:
	if !has_point(map.bob.global_position): return false
	bounce(map, global_position)
	return true


func has_point(point: Vector2) -> bool:
	return point.distance_to(global_position) <= radius


func bounce(map: WorldMap, destination: Vector2) -> void:
	has_bounced = true
	squash()
	SfxManager.play_sfx(SoundsList.Jump_ChequeredInk)
	map.hop_bob(global_position, destination, hop_distance, hop_height)


func squash() -> void:
	if squash_tween: squash_tween.kill()
	squash_tween = create_tween()
	squash_tween.tween_property(sprite, "scale", Vector2(1.35, 0.55), 0.08)
	squash_tween.tween_property(sprite, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

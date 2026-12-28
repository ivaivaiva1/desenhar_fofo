extends MapToy
class_name MapTree

## Árvore: balança e derruba marshmallows quando o Bob esbarra nela.
## Um MapCandy filho dela fica pendurado e cai também.

@export var radius: float = 105.0

@onready var pivot: Node2D = %pivot

var is_touching: bool = false
var shake_tween: Tween


func update_toy(map: WorldMap) -> void:
	var was_touching := is_touching
	is_touching = map.bob.global_position.distance_to(global_position) <= radius
	if is_touching and !was_touching:
		shake(signf(global_position.x - map.bob.global_position.x))


func shake(side: float) -> void:
	if side == 0.0: side = 1.0
	SfxManager.play_sfx(SoundsList.CLICKKK_Skywave)
	if shake_tween: shake_tween.kill()
	shake_tween = create_tween()
	for angle in [14.0, -10.0, 7.0, -4.0, 0.0]:
		shake_tween.tween_property(pivot, "rotation_degrees", angle * side, 0.1).set_trans(Tween.TRANS_SINE)
	for i in 4: drop_marshmallow()
	for candy in find_children("*", "MapCandy", false): candy.fall()


func drop_marshmallow() -> void:
	var marshmallow := Polygon2D.new()
	marshmallow.polygon = PackedVector2Array([Vector2(-8, -7), Vector2(8, -7), Vector2(8, 7), Vector2(-8, 7)])
	marshmallow.position = Vector2(randf_range(-75, 75), randf_range(-210, -120))
	marshmallow.rotation = randf() * TAU
	add_child(marshmallow)
	
	var ground := randf_range(-5, 45)
	var delay := randf_range(0.0, 0.25)
	var tween := marshmallow.create_tween()
	tween.tween_interval(delay)
	tween.tween_property(marshmallow, "position:y", ground, 0.8).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(marshmallow, "rotation", marshmallow.rotation + 3.0, 0.8)
	tween.tween_interval(0.6)
	tween.tween_property(marshmallow, "modulate:a", 0.0, 0.4)
	tween.tween_callback(marshmallow.queue_free)

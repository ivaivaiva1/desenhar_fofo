extends MapToy
class_name MapMountain

## Montanha: esconde o que está atrás e fica transparente quando o Bob passa por lá.

@onready var sprite: Sprite2D = %sprite

var is_see_through: bool = false
var fade_tween: Tween


func update_toy(map: WorldMap) -> void:
	var bob_position := map.bob.global_position
	var is_behind := bob_position.y < global_position.y and sprite.get_rect().has_point(sprite.to_local(bob_position))
	if is_behind == is_see_through: return
	is_see_through = is_behind
	if fade_tween: fade_tween.kill()
	fade_tween = create_tween()
	fade_tween.tween_property(sprite, "modulate:a", 0.3 if is_behind else 1.0, 0.25)

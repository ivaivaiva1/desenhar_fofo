extends StarRow
class_name PartStars

## Mostra as estrelas da fase no começo de cada parte e some sozinha.

@export var visible_time: float = 1.6

var fade_tween: Tween


func show_stars() -> void:
	set_level_stars(CurrentLevel.current_world, CurrentLevel.current_level, CurrentLevel.current_part)
	if fade_tween: fade_tween.kill()
	modulate.a = 1.0
	fade_tween = create_tween()
	fade_tween.tween_interval(visible_time)
	fade_tween.tween_property(self, "modulate:a", 0.0, 0.5)

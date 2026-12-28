extends Node2D
class_name StarRow

## Uma fileira de estrelas, cheias ou vazias. Desenho provisório.

@export var star_radius: float = 15.0
@export var spacing: float = 34.0

const FULL_COLOR := Color("ffd23f")
const EMPTY_COLOR := Color(1, 1, 1, 0.55)
const OUTLINE_COLOR := Color("5b2a4d")

var filled: Array[bool] = []
## Estrela maior que as outras, ou -1 para nenhuma.
var highlighted: int = -1


func set_stars(new_filled: Array[bool], new_highlighted: int = -1) -> void:
	filled = new_filled
	highlighted = new_highlighted
	queue_redraw()


func set_level_stars(world: CurrentLevel.WORLDS, level: int, current_part: int = 0) -> void:
	var parts := LevelLibrary.get_parts(world, level)
	var states: Array[bool] = []
	for part in parts:
		states.append(Progress.has_star(world, level, part))
	set_stars(states, parts.find(current_part))


func _draw() -> void:
	for i in filled.size():
		var center := Vector2((i - (filled.size() - 1) / 2.0) * spacing, 0)
		var radius := star_radius * (1.5 if i == highlighted else 1.0)
		var points := star_points(center, radius)
		draw_colored_polygon(points, FULL_COLOR if filled[i] else EMPTY_COLOR)
		points.append(points[0])
		draw_polyline(points, OUTLINE_COLOR, 3.0, true)


static func star_points(center: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 10:
		var length := radius if i % 2 == 0 else radius * 0.5
		points.append(center + Vector2.from_angle(-PI / 2 + i * PI / 5) * length)
	return points

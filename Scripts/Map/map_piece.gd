extends Node2D
class_name MapPiece

## Um pedaço do mapa que só aparece quando o jogador tem estrelas suficientes.
## O jogo nunca avisa quantas faltam.
##
## Dentro dele:
## - "under", "land" e "paint": o chão. O Bob anda em cima dos Polygon2D de "land".
## - todo o resto são objetos, que brotam um por um quando o pedaço aparece.

@export var stars_needed: int = 0
## Para lugares longe do mapa principal: o que a câmera mostra quando o Bob está aqui.
@export var camera_area := Rect2()

const GROUND_NAMES := ["under", "land", "paint"]

var is_open: bool = true


func open() -> void:
	is_open = true
	visible = true
	_set_obstacles_enabled(true)


func close() -> void:
	is_open = false
	visible = false
	_set_obstacles_enabled(false)


func land_polygons() -> Array[Polygon2D]:
	var polygons: Array[Polygon2D] = []
	polygons.assign($land.get_children())
	return polygons


## Aparece crescendo: primeiro o chão, depois cada objeto.
func grow() -> void:
	open()
	var tween := create_tween().set_parallel()
	var delay := 0.35
	for child: Node2D in get_children():
		child.scale = Vector2.ONE * 0.01
		if child.name in GROUND_NAMES:
			tween.tween_property(child, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			continue
		tween.tween_property(child, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(delay)
		tween.tween_callback(SfxManager.play_sfx.bind(SoundsList.JUMP_JDWASABI)).set_delay(delay)
		delay += 0.12
	await tween.finished


# Uma parede invisível não pode atrapalhar o caminho do Bob.
func _set_obstacles_enabled(enabled: bool) -> void:
	for body: StaticBody2D in find_children("*", "StaticBody2D", true, false):
		body.collision_layer = 1 if enabled else 0

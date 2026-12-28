extends Node2D
class_name MapCandy

## Doce do mapa: o Bob come quando alcança. Depois de comido, não volta.

enum PLACES {
	GROUND, ## No chão: é só passar por cima, até quicando.
	TREE, ## Pendurado: filho de uma MapTree, cai quando o Bob esbarra nela. A posição do doce é onde ele cai.
	AIR, ## No alto: só dá para pegar quicando, como em cima de uma gelatina.
	STRAW ## Dentro de um canudo: só dá para pegar passando por dentro.
}

@export var place: PLACES = PLACES.GROUND
@export var radius: float = 65.0
## Onde o desenho fica em relação à posição do doce.
@export var body_offset := Vector2(0, -26)

@onready var body: Node2D = %body
@onready var shadow: Node2D = %shadow
@onready var string: Node2D = %string

const GROUND_OFFSET := Vector2(0, -26)
## A altura que o Bob precisa ter para pegar um doce no alto.
const AIR_HEIGHT := 60.0

## O caminho dentro do mapa, que identifica este doce no progresso salvo.
var id: String
var is_collected: bool = false
## Ainda preso na árvore.
var is_hanging: bool = false


func _ready() -> void:
	add_to_group("MapCandy")
	is_hanging = place == PLACES.TREE
	body.position = body_offset
	string.visible = is_hanging
	shadow.visible = place == PLACES.GROUND


func start(candy_id: String, was_collected: bool) -> void:
	id = candy_id
	is_collected = was_collected
	visible = !is_collected
	if !is_collected and place in [PLACES.GROUND, PLACES.AIR]: float_around()


func is_reached_by(bob: MapBob) -> bool:
	if is_collected or is_hanging or !is_visible_in_tree(): return false
	if bob.is_hidden() != (place == PLACES.STRAW): return false
	if place == PLACES.AIR and bob.height() < AIR_HEIGHT: return false
	return global_position.distance_to(bob.global_position) <= radius


## Cai da árvore, e só no chão dá para comer.
func fall() -> void:
	if !string.visible or is_collected: return
	string.visible = false
	shadow.visible = true
	var tween := create_tween().set_parallel()
	tween.tween_property(body, "position:x", GROUND_OFFSET.x, 0.7)
	tween.tween_property(body, "position:y", GROUND_OFFSET.y, 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await tween.finished
	is_hanging = false
	float_around()


func float_around() -> void:
	var tween := create_tween().set_loops()
	var time := randf_range(0.8, 1.1)
	tween.tween_property(body, "position:y", body.position.y - 10.0, time).set_trans(Tween.TRANS_SINE)
	tween.tween_property(body, "position:y", body.position.y, time).set_trans(Tween.TRANS_SINE)


func collect() -> void:
	is_collected = true
	SfxManager.play_sfx(SoundsList.FRUIT_COLLECT)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2.ONE * 1.4, 0.08)
	tween.tween_property(self, "scale", Vector2.ZERO, 0.15)
	tween.tween_callback(hide)

extends Node2D
class_name MapStar

## A estrela que aparece quando todos os doces do mapa foram comidos.

@export var radius: float = 90.0

@onready var body: Node2D = %body
@onready var star_row: StarRow = %star_row

var is_available: bool = false


func _ready() -> void:
	visible = false
	star_row.set_stars([true])


func show_star() -> void:
	is_available = true
	visible = true
	var tween := create_tween().set_loops()
	tween.tween_property(body, "position:y", body.position.y - 16.0, 0.9).set_trans(Tween.TRANS_SINE)
	tween.tween_property(body, "position:y", body.position.y, 0.9).set_trans(Tween.TRANS_SINE)


## Brota no chão, com a câmera olhando.
func appear() -> void:
	show_star()
	SfxManager.play_sfx(SoundsList.DUPLICATE_SOUND)
	scale = Vector2.ONE * 0.01
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	await tween.finished


func collect() -> void:
	is_available = false
	SfxManager.play_sfx(SoundsList.DUPLICATE_SOUND)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2.ONE * 1.8, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2.ZERO, 0.25)
	tween.tween_callback(hide)

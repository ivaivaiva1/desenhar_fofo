extends Node2D
class_name MapBob

## O Bob do mapa: rola pelo caminho até o ponto clicado.

@export var max_speed: float = 900.0
@export var acceleration: float = 1800.0
@export var brake: float = 1500.0
## Tamanho do Bob como bola: quanto menor, mais ele gira para a mesma distância.
@export var ball_radius: float = 60.0

@onready var body: Node2D = %body
@onready var sprite: Sprite2D = %Sprite
@onready var shadow: Polygon2D = %shadow
@onready var sprite_scale: Vector2 = sprite.scale
@onready var ground_height: float = body.position.y

var path := PackedVector2Array()
var speed: float = 0.0
var direction := Vector2.ZERO
var roll_side: float = 1.0
## Parado de propósito: entrando ou saindo de um buraco.
var is_busy: bool = false
## Atravessando o chocolate: anda devagar, afundado até a metade.
var is_wading: bool = false
var wade_tween: Tween
var swallow_tween: Tween

const WADE_SPEED := 0.35
const WADE_VISIBLE := 0.55
const CHOCOLATE_COLOR := Color(0.55, 0.34, 0.26)

signal stopped()


func _ready() -> void:
	SkinPicker.change_skin(SkinPicker.ENTITY_TYPE.BOB, sprite)


func roll_along(new_path: PackedVector2Array) -> void:
	if is_busy or new_path.size() < 2: return
	path = new_path
	path.remove_at(0)


func is_rolling() -> bool:
	return !path.is_empty()


func _process(delta: float) -> void:
	if is_busy or !is_rolling(): return
	
	var stop_speed := sqrt(2.0 * brake * maxf(remaining_distance(), 0.0))
	var top_speed := max_speed * (WADE_SPEED if is_wading else 1.0)
	speed = minf(move_toward(speed, top_speed, acceleration * delta), maxf(stop_speed, 60.0))
	
	var step := speed * delta
	while step > 0.0 and is_rolling():
		var to_point := path[0] - global_position
		if to_point.length() > 0.01: turn_to(to_point.normalized())
		if to_point.length() > step:
			global_position += to_point.normalized() * step
			roll(step)
			break
		global_position = path[0]
		roll(to_point.length())
		step -= to_point.length()
		path.remove_at(0)
	
	if !is_rolling():
		speed = 0.0
		direction = Vector2.ZERO
		stand_up()
		stopped.emit()


func remaining_distance() -> float:
	var distance := 0.0
	var from := global_position
	for point in path:
		distance += from.distance_to(point)
		from = point
	return distance


## Numa curva fechada o Bob perde embalo.
func turn_to(new_direction: Vector2) -> void:
	if direction != Vector2.ZERO:
		speed *= clampf(direction.dot(new_direction), 0.2, 1.0)
	direction = new_direction
	# Subindo ou descendo reto, continua girando para o lado em que já estava.
	if absf(direction.x) > 0.15: roll_side = signf(direction.x)


func roll(distance: float) -> void:
	if is_wading: return
	body.rotation += distance / ball_radius * roll_side


## Termina a volta e fica em pé.
func stand_up() -> void:
	body.rotation = wrapf(body.rotation, -PI, PI)
	create_tween().tween_property(body, "rotation", 0.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func stop() -> void:
	path.clear()
	speed = 0.0
	direction = Vector2.ZERO


## Cai dentro do buraco.
func fall_into(point: Vector2) -> void:
	is_busy = true
	stop()
	SfxManager.play_sfx(SoundsList.BUBBLE_SOUND)
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "global_position", point, 0.35)
	tween.tween_property(body, "scale", Vector2.ZERO, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	tween.tween_property(body, "rotation", body.rotation + TAU, 0.35)
	tween.tween_property(shadow, "scale", Vector2.ZERO, 0.25)
	await tween.finished
	body.rotation = 0.0


## Pula para fora do buraco.
func jump_out(from: Vector2, to: Vector2) -> void:
	is_busy = true
	global_position = from
	body.scale = Vector2.ZERO
	body.rotation = 0.0
	shadow.scale = Vector2.ONE
	var ground := body.position.y
	var tween := create_tween()
	tween.tween_interval(0.35)
	tween.tween_property(body, "scale", Vector2.ONE, 0.2)
	tween.parallel().tween_property(self, "global_position", to, 0.5)
	tween.parallel().tween_property(body, "position:y", ground - 110.0, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(body, "position:y", ground, 0.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).set_delay(0.25)
	await tween.finished
	is_busy = false


## Engole alguma coisa: dá uma inchada.
func swallow() -> void:
	if swallow_tween: swallow_tween.kill()
	sprite.scale = sprite_scale
	swallow_tween = create_tween()
	swallow_tween.tween_property(sprite, "scale", sprite_scale * 1.3, 0.09).set_trans(Tween.TRANS_SINE)
	swallow_tween.tween_property(sprite, "scale", sprite_scale * 0.88, 0.09).set_trans(Tween.TRANS_SINE)
	swallow_tween.tween_property(sprite, "scale", sprite_scale, 0.09).set_trans(Tween.TRANS_SINE)


## Escondido dentro de um buraco ou de um canudo.
func is_hidden() -> bool:
	return body.scale.x < 0.5


## A que altura do chão o Bob está.
func height() -> float:
	return ground_height - body.position.y


## Quica por cima de alguma coisa até "to".
func hop_to(to: Vector2, height: float, duration: float) -> void:
	is_busy = true
	var ground := body.position.y
	var spin := TAU * roll_side
	stop()
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "global_position", to, duration)
	tween.tween_property(body, "rotation", body.rotation + spin, duration)
	tween.tween_property(shadow, "scale", Vector2.ONE * 0.5, duration / 2.0)
	tween.tween_property(shadow, "scale", Vector2.ONE, duration / 2.0).set_delay(duration / 2.0)
	tween.tween_property(body, "position:y", ground - height, duration / 2.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(body, "position:y", ground, duration / 2.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).set_delay(duration / 2.0)
	await tween.finished
	is_busy = false


func set_wading(wading: bool) -> void:
	if wading == is_wading: return
	is_wading = wading
	shadow.visible = !wading
	if wade_tween: wade_tween.kill()
	wade_tween = create_tween()
	if wading:
		speed *= WADE_SPEED
		body.rotation = 0.0
		wade_tween.tween_method(show_above_ground, 1.0, WADE_VISIBLE, 0.15)
	else:
		show_above_ground(1.0)
		# Sai todo melado, e o chocolate vai sumindo.
		sprite.modulate = CHOCOLATE_COLOR
		wade_tween.tween_property(sprite, "modulate", Color.WHITE, 3.0).set_delay(1.0)


## Some dentro do chocolate. Depois disso, jump_out traz ele de volta.
func sink() -> void:
	is_busy = true
	if wade_tween: wade_tween.kill()
	wade_tween = create_tween()
	wade_tween.tween_interval(0.3)
	wade_tween.tween_method(show_above_ground, WADE_VISIBLE, 0.0, 0.7)
	await wade_tween.finished
	body.scale = Vector2.ZERO
	set_wading(false)


## Corta o desenho de baixo para cima: 1 mostra o Bob inteiro, 0 não mostra nada.
func show_above_ground(fraction: float) -> void:
	var size := sprite.texture.get_size()
	sprite.region_enabled = fraction < 1.0
	sprite.region_rect = Rect2(0, 0, size.x, size.y * fraction)
	sprite.position.y = 0.0
	if fraction < 1.0:
		sprite.position.y = -body.position.y - size.y * fraction * sprite.scale.y / 2.0

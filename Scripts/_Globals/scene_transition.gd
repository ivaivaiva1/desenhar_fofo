extends CanvasLayer

## Troca de cena fechando e abrindo um círculo, como em desenho animado.

const IRIS_SHADER := preload("res://Shaders/iris.gdshader")
const DURATION := 0.45

var is_changing: bool = false
var rect := ColorRect.new()


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.material = ShaderMaterial.new()
	rect.material.shader = IRIS_SHADER
	rect.visible = false
	add_child(rect)


## "center" é onde o círculo fecha, em pixels da tela do jogo (1920x1080).
func change_scene(path: String, center := Vector2(960, 540)) -> void:
	var change := func():
		get_tree().change_scene_to_file(path)
		await get_tree().scene_changed
	cover(change, center)


## Fecha o círculo, faz "action" com a tela preta e abre de novo.
## Termina quando a tela começa a abrir.
func cover(action: Callable, center := Vector2(960, 540)) -> void:
	if is_changing: return
	is_changing = true
	rect.visible = true
	rect.material.set_shader_parameter("screen_size", rect.size)
	rect.material.set_shader_parameter("center", center)
	await _animate(1.0, 0.0)
	
	await action.call()
	# Dois quadros para a cena nova se posicionar antes de aparecer.
	await get_tree().process_frame
	await get_tree().process_frame
	
	rect.material.set_shader_parameter("center", rect.size / 2.0)
	is_changing = false
	_open()


func _open() -> void:
	await _animate(0.0, 1.0)
	if !is_changing: rect.visible = false


func _animate(from: float, to: float) -> void:
	var tween := create_tween()
	tween.set_ignore_time_scale(true)
	tween.tween_method(_set_opening, from, to, DURATION).set_trans(Tween.TRANS_SINE)
	await tween.finished


func _set_opening(value: float) -> void:
	rect.material.set_shader_parameter("opening", value)

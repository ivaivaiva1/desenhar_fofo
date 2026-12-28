extends Node2D
class_name WorldMap

## O mapa de um mundo, visto de cima. Clicar leva o Bob; segurar faz ele seguir o mouse.

@export var world: CurrentLevel.WORLDS = CurrentLevel.WORLDS.CANDY
@export var map_size := Vector2(2880, 1620)

## Chão que existe desde o começo. Os MapPiece dentro de "ground" somam mais chão a este.
## O Bob desvia dos StaticBody2D dentro de "ground".
@export var island: Polygon2D

@onready var ground: NavigationRegion2D = %ground
@onready var bob: MapBob = %map_bob
@onready var camera: Camera2D = %camera
@onready var start_point: Marker2D = %start_point
@onready var click_mark: Node2D = %click_mark
@onready var total_label: Label = %total_label
@onready var total_star: StarRow = %total_star
@onready var candy_counter: Node2D = %candy_counter
@onready var candy_label: Label = %candy_label

## Quanto o Bob fica longe da beirada e dos obstáculos.
const WALK_MARGIN := 45.0

var pieces: Array[MapPiece] = []
var entrances: Array[MapEntrance] = []
var toys: Array[MapToy] = []
## Todos os doces do mapa, mesmo os que estão em pedaços fechados.
var candies: Array[MapCandy] = []
## A estrela dos doces. Um mapa sem doces não tem.
var candy_star: MapStar
var hovered_entrance: MapEntrance
var is_ready_to_walk: bool = false
var last_target := Vector2.INF
var click_tween: Tween

## Para onde a câmera olha quando um pedaço novo aparece. Vazio, ela segue o Bob.
var camera_focus: Node2D


# Antes dos filhos ficarem prontos, para o Bob e as portas já saberem em que mundo estão.
func _enter_tree() -> void:
	CurrentLevel.current_world = world


func _ready() -> void:
	Progress.set_last_world(world)
	MusicManager.keep_playing(SoundsList.CANDY_WORLD)
	total_star.set_stars([true])
	
	for node in get_tree().get_nodes_in_group("MapEntrance"):
		if node is LevelHole: node.start(world)
	for piece in ground.find_children("*", "MapPiece", false):
		pieces.append(piece)
		if piece.stars_needed > Progress.get_seen_stars(world): piece.close()
	
	start_candies()
	
	# Sem isto, o Bob tentaria andar por um pedaço novo antes de o caminho existir.
	NavigationServer2D.map_set_use_async_iterations(ground.get_navigation_map(), false)
	NavigationServer2D.region_set_use_async_iterations(ground.get_region_rid(), false)
	
	bob.stopped.connect(_on_bob_stopped)
	update_open_things()
	bake_ground()
	await place_bob()
	await open_new_pieces()


## O que está em pedaços fechados não existe para o jogador.
func update_open_things() -> void:
	total_label.text = str(Progress.total_stars())
	entrances.assign(get_tree().get_nodes_in_group("MapEntrance").filter(is_in_open_piece))
	toys.assign(get_tree().get_nodes_in_group("MapToy").filter(is_in_open_piece))


func is_in_open_piece(node: Node) -> bool:
	return !pieces.any(func(piece: MapPiece): return !piece.is_open and piece.is_ancestor_of(node))


func start_candies() -> void:
	candies.assign(get_tree().get_nodes_in_group("MapCandy"))
	for candy in candies:
		var id := str(ground.get_path_to(candy))
		candy.start(id, Progress.has_candy(world, id))
	candy_counter.visible = !candies.is_empty()
	update_candy_label()
	
	candy_star = find_child("candy_star")
	if candy_star != null and all_candies_collected() and !Progress.has_map_star(world):
		candy_star.show_star()


# Só o que já foi comido: o total entregaria que ainda há mapa para abrir.
func update_candy_label() -> void:
	candy_label.text = str(candies.filter(func(candy: MapCandy): return candy.is_collected).size())


func all_candies_collected() -> bool:
	return !candies.is_empty() and candies.all(func(candy: MapCandy): return candy.is_collected)


func collect_things() -> void:
	for candy in candies:
		if !candy.is_reached_by(bob): continue
		candy.collect()
		bob.swallow()
		Progress.add_candy(world, candy.id)
		update_candy_label()
		if all_candies_collected() and candy_star != null: show_candy_star()
	
	if candy_star == null or !candy_star.is_available or bob.is_busy: return
	if candy_star.global_position.distance_to(bob.global_position) <= candy_star.radius:
		candy_star.collect()
		bob.swallow()
		Progress.add_map_star(world)
		total_label.text = str(Progress.total_stars())
		open_new_pieces()


## O Bob para, e a câmera mostra a estrela aparecendo.
func show_candy_star() -> void:
	while bob.is_busy: await get_tree().process_frame
	bob.stop()
	bob.is_busy = true
	await get_tree().create_timer(0.4).timeout
	camera_focus = candy_star
	await get_tree().create_timer(0.9).timeout
	await candy_star.appear()
	await get_tree().create_timer(0.5).timeout
	camera_focus = null
	bob.is_busy = false
	bob.stand_up()


func bake_ground() -> void:
	is_ready_to_walk = false
	var polygon := NavigationPolygon.new()
	polygon.agent_radius = WALK_MARGIN
	polygon.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	for land in walkable_polygons():
		var outline: PackedVector2Array = ground.global_transform.affine_inverse() * (land.global_transform * land.polygon)
		# Todos para o mesmo lado, senão dois pedaços sobrepostos viram um buraco.
		if Geometry2D.is_polygon_clockwise(outline): outline.reverse()
		polygon.add_outline(outline)
	ground.navigation_polygon = polygon
	ground.bake_navigation_polygon(false)
	# O mapa de navegação só vale depois de a física passar por ele.
	await get_tree().physics_frame
	await get_tree().physics_frame
	is_ready_to_walk = true


func walkable_polygons() -> Array[Polygon2D]:
	var polygons: Array[Polygon2D] = []
	if island != null: polygons.append(island)
	for piece in pieces:
		if piece.is_open: polygons.append_array(piece.land_polygons())
	return polygons


## O Bob volta pelo lugar onde entrou.
func place_bob() -> void:
	bob.global_position = start_point.global_position
	var came_from: MapEntrance
	for entrance in entrances:
		var came_from_level: bool = entrance is LevelHole and entrance.level == CurrentLevel.current_level
		var came_from_world: bool = (
			CurrentLevel.current_level == 0
			and entrance is WorldGate
			and entrance.target_world == CurrentLevel.previous_world
		)
		if came_from_level or came_from_world: came_from = entrance
	
	move_bob_to(came_from.global_position if came_from != null else bob.global_position)
	if came_from != null:
		await bob.jump_out(came_from.global_position, came_from.global_position + came_from.exit_offset)


## Leva o Bob e a câmera de uma vez, sem rolar até lá.
func move_bob_to(point: Vector2) -> void:
	bob.global_position = point
	update_camera()
	camera.reset_smoothing()


func update_camera() -> void:
	camera.global_position = bob.global_position if camera_focus == null else camera_focus.global_position
	var area := Rect2(Vector2.ZERO, map_size)
	for piece in pieces:
		if piece.camera_area.has_point(camera.global_position): area = piece.camera_area
	if camera.limit_left == int(area.position.x) and camera.limit_top == int(area.position.y) and camera.limit_bottom == int(area.end.y): return
	camera.limit_left = int(area.position.x)
	camera.limit_top = int(area.position.y)
	camera.limit_right = int(area.end.x)
	camera.limit_bottom = int(area.end.y)
	camera.reset_smoothing()


## Mostra, um por vez, os pedaços que as estrelas novas abriram.
func open_new_pieces() -> void:
	var stars := Progress.total_stars()
	var new_pieces := pieces.filter(func(piece: MapPiece): return !piece.is_open and piece.stars_needed <= stars)
	new_pieces.sort_custom(func(a: MapPiece, b: MapPiece): return a.stars_needed < b.stars_needed)
	if !new_pieces.is_empty():
		bob.is_busy = true
		await wait_for_transition()
		for piece: MapPiece in new_pieces:
			camera_focus = piece
			await get_tree().create_timer(0.7).timeout
			ScreenShake.do_screen_shake(6, 0.5)
			await piece.grow()
			await get_tree().create_timer(0.3).timeout
		camera_focus = null
		update_open_things()
		await bake_ground()
		bob.is_busy = false
	# Estrelas de teste não contam: na próxima vez o mapa volta ao normal.
	Progress.set_seen_stars(world, stars - Progress.test_stars)


func wait_for_transition() -> void:
	while SceneTransition.is_changing: await get_tree().process_frame


func _process(_delta: float) -> void:
	update_camera()
	update_hover()
	collect_things()
	if !bob.is_busy:
		for toy in toys:
			toy.update_toy(self)
			if bob.is_busy: break
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and get_window().has_focus():
		roll_to(get_global_mouse_position())
	else:
		last_target = Vector2.INF


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		show_click(get_global_mouse_position())
		roll_to(get_global_mouse_position())
	
	# Só no editor: E dá uma estrela de mentira, para ver o mapa crescer sem jogar as fases.
	if OS.has_feature("editor") and event is InputEventKey and event.pressed and !event.echo:
		if event.physical_keycode == KEY_E and !bob.is_busy and is_ready_to_walk:
			Progress.test_stars += 1
			total_label.text = str(Progress.total_stars())
			get_tree().call_group("MapEntrance", "refresh")
			open_new_pieces()


func roll_to(point: Vector2) -> void:
	if !is_ready_to_walk or bob.is_busy or SceneTransition.is_changing: return
	var entrance := entrance_clicked_at(point)
	if entrance != null: point = entrance.global_position + entrance.stop_offset
	# Segurar o botão parado não recalcula nada.
	if point.distance_to(last_target) < 8.0: return
	last_target = point
	bob.roll_along(find_path(point))


func find_path(point: Vector2) -> PackedVector2Array:
	return NavigationServer2D.map_get_path(ground.get_navigation_map(), bob.global_position, point, true)


func closest_ground(point: Vector2) -> Vector2:
	return NavigationServer2D.map_get_closest_point(ground.get_navigation_map(), point)


## O Bob quica por cima de "center" e, se ainda não chegou, continua até "destination".
func hop_bob(center: Vector2, destination: Vector2, distance: float, height: float) -> void:
	var direction := bob.direction
	# Parado, o Bob ainda não tem direção: sai para o lado em que já está.
	if direction == Vector2.ZERO: direction = center.direction_to(bob.global_position)
	if direction == Vector2.ZERO: direction = Vector2.DOWN
	
	await bob.hop_to(find_landing(center, direction, distance), height, 0.55)
	last_target = Vector2.INF
	if destination != center:
		bob.roll_along(find_path(destination))
	else:
		_on_bob_stopped()


## Um lugar livre para cair, o mais para a frente possível.
## Na beirada da ilha, cair em frente deixaria o Bob em cima da mesma gelatina.
func find_landing(center: Vector2, direction: Vector2, distance: float) -> Vector2:
	for angle in [0, 45, -45, 90, -90, 135, -135, 180]:
		var landing := closest_ground(center + direction.rotated(deg_to_rad(angle)) * distance)
		if !toys.any(func(toy: MapToy): return toy is MapJelly and toy.has_point(landing)): return landing
	return start_point.global_position


func entrance_clicked_at(point: Vector2) -> MapEntrance:
	for entrance in entrances:
		if entrance.is_clicked_at(point): return entrance
	return null


func update_hover() -> void:
	var entrance := entrance_clicked_at(get_global_mouse_position())
	if entrance == hovered_entrance: return
	if hovered_entrance != null: hovered_entrance.set_hovered(false)
	if entrance != null: entrance.set_hovered(true)
	hovered_entrance = entrance


func show_click(point: Vector2) -> void:
	click_mark.global_position = point
	click_mark.scale = Vector2.ONE * 0.4
	click_mark.modulate.a = 1.0
	if click_tween: click_tween.kill()
	click_tween = create_tween().set_parallel()
	click_tween.tween_property(click_mark, "scale", Vector2.ONE, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	click_tween.tween_property(click_mark, "modulate:a", 0.0, 0.5)


# Como no golfe: passar rápido por cima não entra, parar em cima entra.
func _on_bob_stopped() -> void:
	for toy in toys:
		if await toy.bob_stopped(self): return
	var here := entrances.filter(func(entrance: MapEntrance): return entrance.has_point(bob.global_position))
	if here.is_empty(): return
	var entrance: MapEntrance = here[0]
	if !entrance.is_open():
		entrance.refuse()
		return
	await bob.fall_into(entrance.global_position)
	entrance.enter(self)

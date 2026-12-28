class_name Line
extends RefCounted

var source_points := PackedVector2Array()
var render_points := PackedVector2Array()
var collision_points := PackedVector2Array()

var color := Color.DEEP_PINK
var width := 10.0
var collision := true

## Sobras de linha menores que isso somem junto, para não ficar farelo na tela.
const MIN_PIECE_LENGTH := 10.0


## Apaga o que estiver a menos de "radius" do caminho from -> to.
## Devolve os pedaços que sobraram, ou a própria linha se a borracha não encostou nela.
func erase(from: Vector2, to: Vector2, radius: float) -> Array[Line]:
	var pieces: Array[Line] = []
	var piece := PackedVector2Array([source_points[0]])
	var touched := false
	
	for i in range(source_points.size() - 1):
		var a := source_points[i]
		var b := source_points[i + 1]
		var closest := Geometry2D.get_closest_points_between_segments(a, b, from, to)
		
		if closest[0].distance_to(closest[1]) >= radius:
			piece.append(b)
			continue
		
		touched = true
		if _distance_to_path(a, from, to) >= radius:
			piece.append(_find_edge(a, closest[0], from, to, radius))
			_add_piece(pieces, piece)
		piece = PackedVector2Array()
		if _distance_to_path(b, from, to) >= radius:
			piece.append(_find_edge(b, closest[0], from, to, radius))
			piece.append(b)
	
	if !touched:
		return [self]
	
	_add_piece(pieces, piece)
	return pieces


## Procura a borda da borracha entre um ponto de fora e um de dentro dela.
func _find_edge(outside: Vector2, inside: Vector2, from: Vector2, to: Vector2, radius: float) -> Vector2:
	for i in range(12):
		var middle := (outside + inside) / 2.0
		if _distance_to_path(middle, from, to) >= radius:
			outside = middle
		else:
			inside = middle
	return outside


func _distance_to_path(point: Vector2, from: Vector2, to: Vector2) -> float:
	return point.distance_to(Geometry2D.get_closest_point_to_segment(point, from, to))


func _add_piece(pieces: Array[Line], points: PackedVector2Array) -> void:
	var length := 0.0
	for i in range(points.size() - 1):
		length += points[i].distance_to(points[i + 1])
	if length < MIN_PIECE_LENGTH:
		return
	
	var line := Line.new()
	line.source_points = points
	line.color = color
	line.width = width
	line.collision = collision
	pieces.append(line)

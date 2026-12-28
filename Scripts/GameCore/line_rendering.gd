extends Node2D
class_name LineRendering

var lines: Array[Line] = []
var line_color: Color

var eraser_visible: bool = false
var eraser_position: Vector2
var eraser_radius: float


func add_line(line: Line):
	lines.append(line)
	queue_redraw()


func remove_line(line: Line):
	lines.erase(line)
	queue_redraw()


func clear():
	lines.clear()
	queue_redraw()


func refresh():
	queue_redraw()


func _draw():
	for line in lines:
		if line.source_points.size() < 2: continue
		draw_polyline(
			line.source_points,
			line_color,
			line.width
		)
	
	if eraser_visible:
		draw_circle(eraser_position, eraser_radius, Color(1, 1, 1, 0.35))
		draw_arc(eraser_position, eraser_radius, 0, TAU, 48, Color.WHITE, 3.0)


func show_eraser(pos: Vector2, radius: float):
	eraser_visible = true
	eraser_position = pos
	eraser_radius = radius
	queue_redraw()


func hide_eraser():
	eraser_visible = false
	queue_redraw()


func erase(from: Vector2, to: Vector2, radius: float):
	var remaining: Array[Line] = []
	for line in lines:
		if line.source_points.size() < 2: continue
		remaining.append_array(line.erase(from, to, radius))
	lines = remaining
	queue_redraw()


func _on_line_started(line: Line):
	lines.append(line)
	queue_redraw()


func _on_point_added(_line: Line, _point: Vector2):
	queue_redraw()


func _on_line_finished(_line: Line):
	queue_redraw()

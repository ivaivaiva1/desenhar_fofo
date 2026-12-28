extends MapEntrance
class_name MapStrawMouth

## Uma das pontas de um MapStraw.

@onready var straw: MapStraw = get_parent()


func enter(map: WorldMap) -> void:
	straw.travel(self, map)

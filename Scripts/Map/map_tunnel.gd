extends MapEntrance
class_name MapTunnel

## Buraco sem bandeira que leva a outro lugar do mapa. Não reage ao mouse, para não se entregar.

@export var exit: MapTunnel


func enter(map: WorldMap) -> void:
	await SceneTransition.cover(func(): map.move_bob_to(exit.global_position), get_global_transform_with_canvas().origin)
	await map.bob.jump_out(exit.global_position, exit.global_position + exit.exit_offset)

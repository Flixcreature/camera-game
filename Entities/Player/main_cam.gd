extends Camera3D

var can_move: bool = false

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and can_move:
		rotation.y -= event.screen_relative.x * 0.005
		rotation.x -= event.screen_relative.y * 0.005
		rotation.x = clamp(rotation.x, deg_to_rad(-65), deg_to_rad(75))
		rotation.y = clamp(rotation.y, deg_to_rad(-75), deg_to_rad(75))


func return_to_monitor(delta: float) -> void:
	rotation.x = move_toward(rotation.x, 0, delta)
	rotation.y = move_toward(rotation.y, 0, delta)

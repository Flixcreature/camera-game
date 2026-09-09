class_name CameraHub extends SubViewport

signal cam_changed(new_cam: CameraNode)
signal menu_opened
signal menu_closed
signal fps_selected
signal fps_deselected

var cam_list: Array[CameraNode] = []
var current_cam: int

func _ready() -> void:
	for child in get_children():
		if child is CameraNode:
			cam_list.append(child)
			
	current_cam = 0
	cam_list[current_cam].current = true
	cam_changed.emit(cam_list[current_cam])

func select_cam(new_cam: int) -> void:
	cam_list[current_cam].current = false
	
	if cam_list[current_cam] is PlayerCameraNode:
		cam_list[current_cam].active = false
		fps_deselected.emit()
	
	current_cam = new_cam
	
	cam_list[current_cam].current = true
	cam_changed.emit(cam_list[current_cam])
	
	if cam_list[current_cam] is PlayerCameraNode:
		cam_list[current_cam].active = true
		fps_selected.emit()

func select_rand_non_fps_camera() -> void:
	var num: int = randi_range(0, cam_list.size() - 1)
	if cam_list[num] is PlayerCameraNode:
		select_rand_non_fps_camera()
	else:
		select_cam(num)

func _on_ui_menu_opened() -> void:
	menu_opened.emit()

func _on_ui_menu_closed() -> void:
	menu_closed.emit()

func _on_player_camera_node_battery_depleted() -> void:
	select_rand_non_fps_camera()

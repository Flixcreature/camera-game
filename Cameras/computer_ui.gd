extends Control

signal menu_opened
signal menu_closed

@export var camera_hub: CameraHub
@export var fps_container: Container
@export var button_container: Container

var button_list: Array[Button]
var menu_open: bool = false

var fps_selected: bool = false

var player_button: Button

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child in camera_hub.get_children():
		if child is CameraNode:
			var new_button: Button = Button.new()
			
			new_button.text = child.cam_name
			set_button_parameters(new_button)
			
			new_button.pressed.connect(_on_camera_button_pressed)
			if child is PlayerCameraNode:
				player_button = new_button
				fps_container.add_child(new_button)
			else:
				button_container.add_child(new_button)
			button_list.append(new_button)
			
	button_list[find_active_camera()].disabled = true

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("tab"):
		if !menu_open:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			$CameraMenu.show()
			menu_opened.emit()
			menu_open = true
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			$CameraMenu.hide()
			menu_closed.emit()
			menu_open = false

func set_button_parameters(button: Button):
	button.custom_minimum_size = Vector2(175, 50)
	button.custom_maximum_size = Vector2(175, 50)
	
	button.grow_horizontal = Control.GROW_DIRECTION_BOTH

func find_active_camera() -> int:
	var i: int = 0
	for child in camera_hub.get_children():
		if child is CameraNode:
			if child.current:
				return i
			i += 1
	return -1

func _on_camera_button_pressed() -> void:
	var i: int = 0
	for button in button_list:
		if button.disabled:
			if camera_hub.cam_list[i] is PlayerCameraNode:
				if !camera_hub.cam_list[i].disabled:
					button.disabled = false
			else:
				button.disabled = false
			
		if button.button_pressed:
			button.disabled = true
			camera_hub.select_cam(i)
		i += 1

func _on_camera_hub_fps_selected() -> void:
	%FPSBatteryBar.show()
	fps_selected = true

func _on_camera_hub_fps_deselected() -> void:
	%FPSBatteryBar.hide()
	fps_selected = false

func _on_player_camera_node_battery_changed(value: float, max_value: float) -> void:
	%FPSBatteryBar.value = (value / max_value) * 100
	%MiniFPSBar.value = (value / max_value) * 100
	
func _on_player_camera_node_battery_depleted() -> void:
	player_button.disabled = true
	button_list[find_active_camera()].disabled = true

func _on_player_camera_node_battery_restored() -> void:
	player_button.disabled = false

func _on_quit_button_pressed() -> void:
	get_tree().quit()

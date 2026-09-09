class_name PlayerCameraNode extends CameraNode

signal battery_changed(value: float, max_value: float)
signal battery_depleted
signal battery_restored

@export var parent: CharacterBody3D
@export var offset: Vector3 = Vector3(0, 0.5, 0)

var active: bool = false
var disabled: bool = false

var max_battery: float = 999 # default = 50
var current_battery: float = max_battery
var drain_speed: float = 0.1 # amount removed per second

func _process(delta: float) -> void:
	if active:
		if current_battery > 0.0:
			current_battery -= delta / drain_speed
			battery_changed.emit(current_battery, max_battery)
			if current_battery <= 0.0:
				disabled = true
				battery_depleted.emit()
	else:
		if current_battery < max_battery:
			current_battery += delta / drain_speed * 0.75
			battery_changed.emit(current_battery, max_battery)
			if disabled && current_battery >= max_battery:
				disabled = false
				battery_restored.emit()

func _physics_process(_delta: float) -> void:
	if active:
		position = parent.position + offset
		rotation.y = parent.rotation.y

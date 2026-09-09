class_name CameraNode extends Camera3D

@onready var flat = $Flat

@export var cam_name: String

var good_basis: Basis

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	good_basis = flat.transform.basis

class_name InteractableComponent extends Area3D

signal interaction_triggered

enum Endings {NOTHING, DESTROY, DISABLE}

## The Scene in which this Component is attached
@export var parent: Node3D
## What the interactable object will do after being interacted with
@export var post_interact: Endings

func do_interaction() -> void:
	interaction_triggered.emit()
	do_ending()
	
func do_ending() -> void:
	match post_interact:
		Endings.DESTROY:
			if parent:
				parent.queue_free()
			else:
				queue_free()
		Endings.DISABLE:
			queue_free()

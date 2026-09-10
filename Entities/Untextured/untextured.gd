class_name Enemy extends CharacterBody3D

signal destination_reached()

@onready var mesh: Node3D = $Mesh
@onready var face_marker: Marker3D = $"Mesh/rig/IKControllers/Head Look At"
@onready var look_at_modifier: LookAtModifier3D = $Mesh/rig/Skeleton3D/LookAtModifier3D
@onready var detection_area: Area3D = $DetectionArea

var move_speed: float = 1.0
var moving: bool = false

var player_in_sight: bool = false
var tracking_player: bool = false
var player: Player
var player_last_known_location: Vector3


func _process(_delta: float) -> void:
	if player_in_sight:
		# incrementally unlock mesh head
		if look_at_modifier.influence < 1:
			look_at_modifier.influence = lerpf(look_at_modifier.influence, 1.0, 0.1)
		
		face_marker.global_position = player.position # look at player location
	else:
		# lock and disable mesh head
		if look_at_modifier.influence > 0:
			look_at_modifier.influence = lerpf(look_at_modifier.influence, 0.0, 0.1)
			if look_at_modifier.influence == 0:
				look_at_modifier.active = false
		
		if tracking_player:
			%Navi.target_position = player_last_known_location
		else:
			%Navi.target_position = Vector3.ZERO # Remove target location


func _physics_process(_delta: float) -> void:
	if !%Navi.target_position: return
	if player_in_sight or tracking_player:
		var dest: Vector3 = %Navi.get_next_path_position()
		var dir: Vector3 = (dest - global_position).normalized()
		
		look_at(position + Vector3(dir.x, 0, dir.z))
		
		velocity.x = dir.x * move_speed
		velocity.z = dir.z * move_speed
		
		if position == %Navi.target_position:
			destination_reached.emit()
		
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed)
		velocity.z = move_toward(velocity.z, 0, move_speed)
	
	move_and_slide()
	%AnimTree.set("parameters/blend_position", velocity.length()) 


func _on_timer_timeout() -> void:
	var collider_overlaps = detection_area.get_overlapping_bodies()
	if collider_overlaps.size() == 0 : return
	
	# Check everything within View
	for overlap in collider_overlaps:
		if overlap is Player:
			%SightRay.look_at(overlap.global_position) # Make sight line look at player
			if !%SightRay.is_colliding(): return # ensure sightline is hitting something
			
			var ray_collision: Node3D = %SightRay.get_collider()
			if ray_collision is Player: # is the sight line seeing the player?
				player_in_sight = true
				player = ray_collision
				%Navi.target_position = player.position # follow the player
			else:
				if player_in_sight:
					player_last_known_location = player.position
					player = null
					tracking_player = true
				player_in_sight = false


func _on_destination_reached() -> void:
	if tracking_player == true:
		print("Tracking Complete")
		tracking_player = false
	elif player_in_sight == true:
		%Navi.target_position = player.position # follow the player

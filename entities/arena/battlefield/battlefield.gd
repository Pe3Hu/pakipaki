@tool
class_name Battlefield
extends Node2D


@onready var soldiers = %Soldiers
@onready var camp = %Camp

@export var camps: Array[Camp]

var is_selection_phase: bool = true

var active_camps: Array[Camp]


func _ready() -> void:
	pass
	soldiers_motion_simulation()

func soldiers_motion_simulation() -> void:
	if is_selection_phase:
		await get_tree().create_timer(1.8).timeout
		is_selection_phase = false
	
	#await get_tree().create_timer(0.9).timeout
	#roster_shuffle()

func _on_ready_button_pressed() -> void:
	soldiers_motion_simulation()


func winner_determination() -> void:
	%VictoryLabel.visible = true

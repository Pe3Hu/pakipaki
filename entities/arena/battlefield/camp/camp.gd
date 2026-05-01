class_name Camp
extends Node2D


@export var battlefield: Battlefield

@export var current_spawn_phalanx: Phalanx

@export var columns: Array[Column]
@export var phalanxs: Array[Phalanx]
@export var tents: Array[Tent]

@onready var tent_timer = %TentTimer

var soldiers: Array[Soldier]

var last_march_solider: Soldier = null

var current_spot: Spot = null
var focus_spots: Array[Spot]


func _ready() -> void:
	init_column_spots()

func _on_tent_timer_timeout() -> void:
	for tent in tents:
		tent.swapn_soldier()
	
	update_spawn_phalanx()

func update_spawn_phalanx() -> void:
	var phalanx_index = current_spawn_phalanx.get_index() + 1
	
	if phalanx_index == phalanxs.size():
		tent_timer.stop()
		current_spawn_phalanx = null
		return
	
	#tent_timer.stop()
	current_spawn_phalanx = phalanxs[phalanx_index]

func init_column_spots() -> void:
	for _i in columns.size():
		var column = columns[_i]
		
		for _j in phalanxs.size():
			var phalanx = phalanxs[_j]
			var spot = phalanx.spots[_i]
			column.spots.push_front(spot)
			spot.column = column

func update_soldier_target_spots() -> void:
	for tent in tents:
		if !soldiers.is_empty():
		
			for soldier in soldiers:
				soldier.update_target_spot()

func roster_shuffle() -> void:
	battlefield.active_camps.append(self)
	last_march_solider = null
	
	for column in columns:
		column.activate()

func unfocus() -> void:
	for spot in focus_spots:
		spot.set_highlight(false)
	
	focus_spots.clear()

func focus_on_spot() -> void:
	if current_spot == null: return
	unfocus()
	focus_spots.append_array(current_spot.phalanx.spots)
	
	for spot in current_spot.column.spots:
		if !focus_spots.has(spot):
			focus_spots.append(spot)
	
	for spot in focus_spots:
		spot.set_highlight(true)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("mouse_click"):
		focus_on_spot()

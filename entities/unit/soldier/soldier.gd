class_name Soldier
extends Unit


@export var tent: Tent

var type: State.Soldier:
	set(value):
		type = value
		update_texture()
var duel_status: State.Duel = State.Duel.TIE

var current_spot: Spot = null
var target_spot: Spot = null

var is_idle: bool = true

var initial_pos: Vector2 = Vector2.ZERO

var original_collision_layer: int
var original_collision_mask: int
var original_z_index: int

@onready var ui: UnitUI = %UnitUI


func _ready() -> void:
	collision_layer = 1 << Catalog.UNIT_LAYER
	collision_mask = 1 << Catalog.UNIT_LAYER
	original_collision_layer = collision_layer
	original_collision_mask = collision_mask
	original_z_index = z_index

func _exit_tree() -> void:
	if current_spot:
		current_spot.detach_soldier()

func _physics_process(_delta: float) -> void:
	if target_spot:
		var direction = global_position.direction_to(target_spot.global_position)
		var distance = global_position.distance_to(target_spot.global_position)
		if distance > 5.0:
			velocity = direction * speed
		else:
			velocity = Vector2.ZERO
			arrive_at_target()
	else:
		velocity = Vector2.ZERO
	
	super._physics_process(_delta)

#region spot
func move_to_spot(new_spot_: Spot) -> void:
	if new_spot_ == current_spot: return
	
	target_spot = null
	velocity = Vector2.ZERO
	
	var old_layer = collision_layer
	var old_mask = collision_mask
	collision_layer = 0
	collision_mask = 0
	
	var tween = create_tween()
	tween.tween_property(self, "global_position", new_spot_.global_position, 0.2)\
		.set_ease(Tween.EASE_OUT)
	await tween.finished
	
	collision_layer = old_layer
	collision_mask = old_mask
	
	attach_to_spot(new_spot_)

func attach_to_spot(spot_: Spot) -> void:
	if current_spot == spot_: return
	
	if current_spot:
		current_spot.detach_soldier()
	
	current_spot = spot_
	
	if spot_:
		spot_.attach_soldier(self)
		global_position = spot_.global_position

func return_to_previous_spot() -> void:
	if Crane.previous_spot:
		move_to_spot(Crane.previous_spot)

func swap_with(other_soldier_: Soldier, original_spot_: Spot = null) -> void:
	var my_spot = original_spot_ if original_spot_ else current_spot
	var other_spot = other_soldier_.current_spot
	
	var my_layer = collision_layer
	var other_layer = other_soldier_.collision_layer
	
	collision_layer = 0
	other_soldier_.collision_layer = 0
	
	my_spot.detach_soldier()
	other_spot.detach_soldier()
	
	velocity = Vector2.ZERO
	other_soldier_.velocity = Vector2.ZERO
	target_spot = null
	other_soldier_.target_spot = null
	
	var tween_self = create_tween().set_ease(Tween.EASE_OUT)
	tween_self.tween_property(self, "global_position", other_spot.global_position, 0.2)
	
	var tween_other = other_soldier_.create_tween().set_ease(Tween.EASE_OUT)
	tween_other.tween_property(other_soldier_, "global_position", my_spot.global_position, 0.2)
	
	await tween_self.finished
	await tween_other.finished
	
	other_spot.attach_soldier(self)
	my_spot.attach_soldier(other_soldier_)
	
	collision_layer = my_layer
	other_soldier_.collision_layer = other_layer

func arrive_at_target() -> void:
	if !target_spot: return
	
	global_position = target_spot.global_position
	var spot_to_attach = target_spot
	target_spot = null
	attach_to_spot(spot_to_attach)
	
	#if tent.camp.is_march:
		#if spot_to_attach.pool != null:
			#tent.camp.is_march = false
		#else:
			#update_target_spot()

func detach_from_spot() -> void:
	current_spot = null

#func update_target_spot() -> void:
	#if !is_alive: return
	#var spots = tent.column.spots
	#var spot_index = (spots.find(current_spot) + 1) % spots.size()
	#target_spot = spots[spot_index]
	#
	#if tent.camp.is_march:
		#tent.camp.last_march_solider = self
		#tent.camp.is_march = false
#endregion

#region visual
func update_texture() -> void:
	if !body_sprite: return
	var type_str = "pawn"#Catalog.soldier_to_string[type]
	var path = "res://entities/unit/soldier/images/%s_soldier.png" % type_str
	body_sprite.texture = load(path)

func update_animation() -> void:
	if !is_idle:
		if duel_status != State.Duel.TIE:
			var animation_name = Catalog.duel_to_string[duel_status]
			animations.play(animation_name)
			return
	
	super.update_animation()
#endregion


func _on_animation_player_animation_finished(animation_name_: String) -> void:
	match animation_name_:
		"victory":
			is_idle = true
		"defeat":
			is_idle = true

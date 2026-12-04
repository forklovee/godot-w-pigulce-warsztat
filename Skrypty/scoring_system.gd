class_name ScoreManager extends Node

signal score_changed(height: int, style: int, combo: int)
signal player_won(height: int, style: int)

@export var player: Player
@export var big_jump_height := 200.0
@export var combo_points := 50
@export var bounce_points := 10

var start_y := 0.0
var takeoff_y := 0.0
var best_height := 0
var style_points := 0
var combo := 0

func _ready() -> void:
	start_y = player.global_position.y
	takeoff_y = start_y
	player.jumped.connect(_on_jumped)
	player.landed.connect(_on_landed)
	player.wall_bounced.connect(_on_wall_bounced)
	player.landed_on_win_platform.connect(_on_landed_on_win_platform)

func _process(_delta: float) -> void:
	var height := int((start_y - player.global_position.y) / 10.0)
	if height > best_height:
		best_height = height
		_update()

func _on_jumped() -> void:
	takeoff_y = player.global_position.y

func _on_landed() -> void:
	var gained := takeoff_y - player.global_position.y
	if gained >= big_jump_height:
		combo += 1
		style_points += combo_points * combo
	else:
		combo = 0
	takeoff_y = player.global_position.y
	_update()

func _on_landed_on_win_platform() -> void:
	player_won.emit()

func _on_wall_bounced() -> void:
	style_points += bounce_points
	_update()

func _update() -> void:
	score_changed.emit(best_height, style_points, combo)

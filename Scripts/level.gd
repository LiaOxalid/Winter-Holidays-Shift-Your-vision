extends Node3D


@export var texture_r: Texture2D        
@export var texture_g: Texture2D        
@export var texture_b: Texture2D        
@export var target_rot := Vector3.ZERO  
@export var tolerance_deg := 4.0        
@export var spot_angle := 30.0          
@export var auto_solve := false        
@export var music: AudioStream          

@onready var gray = $Gray
@onready var real = $Real
@onready var real_scale = real.scale


func _ready():
	real.hide()



func texture_for(k):
	if k == 0:
		return texture_r
	if k == 1:
		return texture_g
	return texture_b



func solve():
	real.scale = Vector3.ZERO
	real.show()
	var t := create_tween()
	t.tween_property(gray, "scale", Vector3.ZERO, 0.2)
	t.tween_callback(gray.hide)
	t.tween_property(real, "scale", real_scale, 0.8).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

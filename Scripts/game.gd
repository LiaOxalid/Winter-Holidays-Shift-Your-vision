extends Node3D

@export var lamps: Array[SpotLight3D]   
@export var levels_root: Node3D         
@export var finale_music: AudioStream   
@export var hold_time := 1.5            
@export var boost := 3.0                
@export var scatter_min := 10.0         
@export var scatter_max := 18.0         
@export var tutorial_offset := 6.0      
@export var turn_speed := 15.0          

@onready var hud = $Hud
@onready var music = $Music
@onready var sound_good = $SoundGood
@onready var sound_bad = $SoundBad


var levels = []                 
var current := 0                
var selected := 0               
var busy := true                
var ok := false                 
var base_energy = []           
var start_rot = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]   
var kept_textures = []         
var next_music: AudioStream     



func _ready():
	levels = levels_root.get_children()
	for lamp in lamps:
		base_energy.append(lamp.light_energy)


	$Hud/Bottom/SpaceButton.pressed.connect(switch_lamp)
	$Hud/HintButton.pressed.connect(try_hint)
	$Hud/Mobile/ExposeButton.pressed.connect(try_expose)

	hud.select_lamp(selected)
	start_level(0)



func _process(delta):
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()

	if Input.is_action_just_pressed("expose"):
		try_expose()
	if Input.is_action_just_pressed("hint"):
		try_hint()
	if Input.is_action_just_pressed("lamp_switch"):
		switch_lamp()
	if not busy:
		aim(delta)



func aim(delta):
	var v := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
	var lamp: SpotLight3D = lamps[selected]
	lamp.rotation_degrees.y -= v.x * turn_speed * delta
	lamp.rotation_degrees.x -= v.y * turn_speed * delta
	lamp.rotation_degrees.x = clampf(lamp.rotation_degrees.x, -89.0, 89.0)


func switch_lamp():
	if busy:
		return
	selected = (selected + 1) % 3
	hud.select_lamp(selected)


func try_expose():
	if busy:
		return

	begin(levels[current].auto_solve)



func try_hint():
	if busy:
		return
	begin(true)



func shortest_turn(from: Vector3, to: Vector3) -> Vector3:
	return Vector3(wrapf(to.x - from.x, -180.0, 180.0), wrapf(to.y - from.y, -180.0, 180.0), 0.0)


func start_level(index):
	current = index
	busy = true
	var level = levels[index]
	hud.set_hint_visible(not level.auto_solve)
	change_music(level.music)

	var t := create_tween().set_parallel(true)
	t.set_trans(Tween.TRANS_BACK)
	t.set_ease(Tween.EASE_OUT)
	for k in 3:
		set_projector(k, level.texture_for(k))
		t.tween_property(lamps[k], "spot_angle", level.spot_angle, 0.8)

		var goal = level.target_rot + start_offset(level, k)
		var step = shortest_turn(lamps[k].rotation_degrees, goal)
		t.tween_property(lamps[k], "rotation_degrees", lamps[k].rotation_degrees + step, 0.8)
	t.finished.connect(unlock)


func start_offset(level, k) -> Vector3:
	var offset := Vector2.ZERO
	if level.auto_solve:

		offset = Vector2.from_angle(deg_to_rad(120.0 * k)) * tutorial_offset
	else:

		offset = Vector2.from_angle(randf() * TAU) * randf_range(scatter_min, scatter_max)
	return Vector3(offset.x, offset.y, 0.0)


func unlock():
	busy = false



func set_projector(k, tex):
	if tex == null or lamps[k].light_projector == tex:
		return
	kept_textures.append(lamps[k].light_projector)
	kept_textures.append(tex)
	lamps[k].light_projector = tex



func begin(force):
	busy = true
	var level = levels[current]
	ok = true
	for k in 3:
		start_rot[k] = lamps[k].rotation_degrees
		if shortest_turn(start_rot[k], level.target_rot).length() > level.tolerance_deg:
			ok = false
	if force:
		ok = true

	if ok:
		sound_good.play()
	else:
		sound_bad.play()


	var t := create_tween().set_parallel(true)
	t.set_trans(Tween.TRANS_SINE)
	t.set_ease(Tween.EASE_IN_OUT)
	for k in 3:
		if ok:
			var step = shortest_turn(start_rot[k], level.target_rot)
			t.tween_property(lamps[k], "rotation_degrees", start_rot[k] + step, hold_time)
		t.tween_property(lamps[k], "light_energy", base_energy[k] * boost, hold_time)
	t.finished.connect(finish)



func finish():
	if ok:
		solved()
	else:
		restore()



func restore():
	var t := create_tween().set_parallel(true)
	for k in 3:
		t.tween_property(lamps[k], "rotation_degrees", start_rot[k], 0.4)
		t.tween_property(lamps[k], "light_energy", base_energy[k], 0.4)
	t.finished.connect(unlock)



func solved():
	levels[current].solve()
	hud.hide_title()

	var flash := create_tween().set_parallel(true)
	for k in 3:
		flash.tween_property(lamps[k], "light_energy", base_energy[k] * boost * 3.0, 0.15)
	flash.chain()
	for k in 3:
		flash.tween_property(lamps[k], "light_energy", base_energy[k], 1.2)

	var timer := create_tween()
	timer.tween_interval(2.0)
	timer.tween_callback(next_level)


func next_level():
	if current + 1 < levels.size():
		start_level(current + 1)
	else:
		finale()



func finale():
	change_music(finale_music)
	var t := create_tween().set_parallel(true)
	for lamp in lamps:
		t.tween_property(lamp, "light_energy", 0.0, 2.0)
	hud.show_finale()



func change_music(stream):
	if stream == null or stream == music.stream:
		return
	next_music = stream
	var t := create_tween()
	if music.playing:
		t.tween_property(music, "volume_db", -40.0, 0.5)
	t.tween_callback(swap_music)
	t.tween_property(music, "volume_db", 0.0, 0.5)


func swap_music():
	music.stream = next_music
	music.volume_db = -40.0
	music.play()

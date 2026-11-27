extends CanvasLayer


@export var show_mobile_controls := false  

@onready var title = $Title
@onready var thanks = $Thanks
@onready var bottom = $Bottom
@onready var lamp_lights = $Bottom/LampLights
@onready var hint_button = $HintButton
@onready var mobile = $Mobile
@onready var settings_panel = $Settings/Panel


func _ready():

	mobile.visible = show_mobile_controls or DisplayServer.is_touchscreen_available()
	$Settings/SoundButton.pressed.connect(toggle_settings)
	$Settings/Panel/Box/MusicSlider.value_changed.connect(on_music_changed)
	$Settings/Panel/Box/SfxSlider.value_changed.connect(on_sfx_changed)



func select_lamp(index):
	lamp_lights.selected = index



func set_hint_visible(value):
	hint_button.visible = value


func hide_title():
	var t := create_tween()
	t.tween_property(title, "modulate:a", 0.0, 2.0)



func show_finale():
	hint_button.hide()
	var t := create_tween()
	t.tween_property(bottom, "modulate:a", 0.0, 2.0)
	t.tween_interval(1.0)
	t.tween_property(thanks, "modulate:a", 1.0, 3.0)



func toggle_settings():
	settings_panel.visible = not settings_panel.visible


func on_music_changed(value):
	set_volume("Music", value)


func on_sfx_changed(value):
	set_volume("SFX", value)



func set_volume(bus_name, value):
	var bus := AudioServer.get_bus_index(bus_name)
	if bus == -1:
		push_warning("Нет аудиошины " + bus_name)
		return
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))

extends Control


@export var radius := 80.0      

var knob := Vector2.ZERO        
var dragging := false           


func _gui_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed
		if dragging:
			move_knob(event.position)
		else:
			release_knob()
	elif event is InputEventMouseMotion and dragging:
		move_knob(event.position)


func move_knob(pos):
	knob = (pos - size / 2.0).limit_length(radius)
	var v := knob / radius
	set_action("aim_left", -v.x)
	set_action("aim_right", v.x)
	set_action("aim_up", -v.y)
	set_action("aim_down", v.y)
	queue_redraw()


func release_knob():
	knob = Vector2.ZERO
	set_action("aim_left", 0.0)
	set_action("aim_right", 0.0)
	set_action("aim_up", 0.0)
	set_action("aim_down", 0.0)
	queue_redraw()


func set_action(action, strength):
	if strength > 0.2:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)


func _draw():
	var center := size / 2.0
	draw_circle(center, radius, Color(1, 1, 1, 0.1))
	draw_arc(center, radius, 0.0, TAU, 48, Color(1, 1, 1, 0.35), 2.0)
	draw_circle(center + knob, radius * 0.35, Color(1, 1, 1, 0.45))

extends Control


@export var colors: Array[Color] = [Color(1.0, 0.2, 0.2), Color(0.2, 1.0, 0.3), Color(0.3, 0.45, 1.0)]
@export var spacing := 70.0     
@export var radius := 22.0      

var selected := 0               
var glow := [0.15, 0.15, 0.15]  


func _process(delta):

	for i in 3:
		var goal := 0.15
		if i == selected:
			goal = 1.0
		glow[i] = move_toward(glow[i], goal, delta * 4.0)
	queue_redraw()


func _draw():
	for i in 3:
		var center := Vector2(size.x / 2.0 + (i - 1) * spacing, size.y / 2.0)
		
		for ring in 10:
			var color: Color = colors[i]
			color.a = glow[i] * 0.12
			draw_circle(center, radius * (1.0 - ring / 10.0), color)
		
		draw_circle(center, radius * 0.15, Color(1, 1, 1, glow[i] * 0.8))

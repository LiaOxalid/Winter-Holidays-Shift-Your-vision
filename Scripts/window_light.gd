extends SpotLight3D



@export var base_energy := 1.5        
@export var flicker_amount := 0.4     
@export var speed := 0.3             

var noise := FastNoiseLite.new()
var t := 0.0

func _ready():
	noise.seed = randi()
	noise.frequency = 1.0

func _process(delta):
	t += delta * speed

	var n = noise.get_noise_1d(t * 10.0)
	light_energy = base_energy + n * flicker_amount

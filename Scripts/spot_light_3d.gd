extends SpotLight3D
class_name ProjectorLamp

var target_basis := Basis.IDENTITY
var target_energy := 4.0
var angle_tol := 1.0
var energy_tol := 0.12
var dial_energy := 0.6      

func aim_at(world_point: Vector3):
	var p := get_parent() as Node3D
	var local_target := p.to_local(world_point)
	target_basis = Transform3D(Basis.IDENTITY, position).looking_at(local_target, Vector3.UP).basis


func scramble(max_deg: float):
	var axis := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-0.3, 0.3)).normalized()
	var ang := deg_to_rad(randf_range(max_deg * 0.5, max_deg))
	basis = Basis(axis, ang) * target_basis
	dial_energy = target_energy * randf_range(0.15, 0.4)
	light_energy = dial_energy


func error_norm() -> float:
	var a := rad_to_deg(basis.get_rotation_quaternion().angle_to(target_basis.get_rotation_quaternion())) / angle_tol
	var e := absf(dial_energy - target_energy) / (target_energy * energy_tol)
	return maxf(a, e)

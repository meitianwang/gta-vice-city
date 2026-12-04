extends StaticBody3D
class_name BreakableProp
## 可撞飞街头设施（路灯、沙滩遮阳伞等）：低速/步行时实体阻挡绝不穿模，高速驾车撞击时迸发火花并向前侧方翻滚飞出

var is_broken: bool = false
var _vel: Vector3 = Vector3.ZERO
var _rot_axis: Vector3 = Vector3.RIGHT
var _rot_speed: float = 0.0
var _life: float = 0.0


func _ready() -> void:
	add_to_group("breakable_props")
	set_physics_process(false)


func knock_down(hit_pos: Vector3, impact_vel: Vector3) -> void:
	if is_broken:
		return
	is_broken = true
	collision_layer = 0
	collision_mask = 0
	for c_node: Node in get_children():
		if c_node is Light3D:
			(c_node as Light3D).visible = false

	var horiz := Vector3(impact_vel.x, 0.0, impact_vel.z)
	var impact_spd: float = horiz.length()
	if impact_spd < 1.0:
		horiz = (global_position - hit_pos)
		horiz.y = 0.0
		impact_spd = 8.0
	var push_dir: Vector3 = horiz.normalized() if horiz.length() > 0.01 else Vector3.FORWARD

	# 根据撞击偏心方向附加侧向抛射分量，速度高于车速确保绝不被车体追上穿模
	var lateral_axis := Vector3(-push_dir.z, 0.0, push_dir.x)
	var offset_side: float = (global_position - hit_pos).dot(lateral_axis)
	var side_sign: float = 1.0 if offset_side >= 0.0 else -1.0

	global_position.y += 0.28
	_vel = push_dir * maxf(impact_spd * 1.32, 12.0) + lateral_axis * (side_sign * 5.2) + Vector3(0.0, 5.4, 0.0)
	_rot_axis = (Vector3(push_dir.z, 0.0, -push_dir.x) + lateral_axis * 0.35 * side_sign).normalized()
	if _rot_axis.length() < 0.1:
		_rot_axis = Vector3.RIGHT
	_rot_speed = 8.8
	_life = 4.2

	AudioManager.play_sfx("melee", -4.0, randf_range(0.75, 0.95))
	var world_p: Node = get_parent()
	if world_p != null:
		WeaponSystem.spawn_impact_sparks(world_p, hit_pos + Vector3(0.0, 0.6, 0.0), Color(1.0, 0.82, 0.32))

	set_physics_process(true)


func apply_damage(amount: float, hit_pos: Vector3, _attacker: Node = null) -> void:
	if amount >= 18.0 and not is_broken:
		var away: Vector3 = (global_position - hit_pos)
		away.y = 0.0
		knock_down(hit_pos, away.normalized() * 10.0)


func _physics_process(delta: float) -> void:
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return

	_vel.y -= 19.5 * delta
	global_position += _vel * delta
	if global_position.y <= 0.14 and _vel.y < 0.0:
		global_position.y = 0.14
		_vel.y = absf(_vel.y) * 0.25
		_vel.x *= 0.55
		_vel.z *= 0.55

	if _rot_speed > 0.05:
		global_transform.basis = global_transform.basis.rotated(_rot_axis, _rot_speed * delta).orthonormalized()
		_rot_speed = move_toward(_rot_speed, 0.0, delta * 2.4)

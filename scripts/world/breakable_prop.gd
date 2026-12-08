extends StaticBody3D
class_name BreakableProp
## 街头可撞毁互动道具（路灯、消防栓水柱喷泉、停车计时器爆钞票、爆炸油桶、长椅、护栏与垃圾桶）

const KIND_ALIASES: Dictionary = {
	"hydrant": "fire_hydrant",
	"streetlight": "lamppost",
	"bench": "park_bench",
	"trash_bin": "trash_can",
	"newsstand": "newspaper_box",
	"phone_booth": "mailbox",
	"bollard": "parking_meter",
	"barrier": "park_bench",
	"barrel": "trash_can",
}

var prop_kind: String = "generic"
var raw_kind: String = "generic"
var model_hint: String = ""
var is_broken: bool = false
var _vel: Vector3 = Vector3.ZERO
var _rot_axis: Vector3 = Vector3.RIGHT
var _rot_speed: float = 0.0
var _life: float = 0.0
var _hp: float = 25.0
var _floor_y: float = 0.14


func _ready() -> void:
	add_to_group("breakable_props")
	add_to_group("damageable")
	var prof: Dictionary = PropPhysicsData.get_profile(prop_kind)
	_hp = float(prof.get("hp", 25.0))
	set_physics_process(false)


func configure_prop(kind: String) -> void:
	raw_kind = kind
	prop_kind = String(KIND_ALIASES.get(kind, kind))
	if model_hint.find("parkmeter") != -1:
		prop_kind = "parking_meter"
	var prof: Dictionary = PropPhysicsData.get_profile(prop_kind)
	_hp = float(prof.get("hp", 25.0))


func setup_prop(kind: String, yaw_rad: float = 0.0, hint: String = "") -> void:
	model_hint = hint.to_lower()
	configure_prop(kind)
	rotation.y = yaw_rad
	collision_layer = 1
	collision_mask = 0
	_floor_y = position.y
	for ch: Node in get_children():
		if ch is CollisionShape3D:
			ch.queue_free()
	var cs := CollisionShape3D.new()
	if prop_kind in ["lamppost", "traffic_light"]:
		var cyl := CylinderShape3D.new()
		cyl.radius = 0.24
		cyl.height = 4.6
		cs.shape = cyl
		cs.position = Vector3(0.0, 2.3, 0.0)
	elif prop_kind in ["park_bench"]:
		var bx := BoxShape3D.new()
		bx.size = Vector3(1.75, 0.95, 0.68)
		cs.shape = bx
		cs.position = Vector3(0.0, 0.48, 0.0)
	elif prop_kind in ["explosive_barrel"]:
		var cyl_b := CylinderShape3D.new()
		cyl_b.radius = 0.36
		cyl_b.height = 1.05
		cs.shape = cyl_b
		cs.position = Vector3(0.0, 0.52, 0.0)
	else:
		var cyl_s := CylinderShape3D.new()
		cyl_s.radius = 0.26
		cyl_s.height = 1.15
		cs.shape = cyl_s
		cs.position = Vector3(0.0, 0.58, 0.0)
	add_child(cs)


func _hide_matching_static_world_mesh() -> void:
	if GameState.city_root == null or not is_instance_valid(GameState.city_root):
		return
	var best_n: Node3D = null
	var best_d2: float = 3.2
	for ch: Node in GameState.city_root.get_children():
		if not (ch is Node3D) or not String(ch.name).begins_with("District_"):
			continue
		for sub: Node in ch.get_children():
			if not (sub is Node3D) or not (sub as Node3D).visible:
				continue
			var snm: String = String(sub.name).to_lower()
			if model_hint != "" and not snm.begins_with(model_hint):
				continue
			var nd := sub as Node3D
			var dx: float = nd.global_position.x - global_position.x
			var dz: float = nd.global_position.z - global_position.z
			var d2: float = dx * dx + dz * dz
			if d2 < best_d2:
				best_d2 = d2
				best_n = nd
	if best_n != null:
		best_n.visible = false


func _ensure_flying_debris_visual() -> void:
	for ch: Node in get_children():
		if ch is MeshInstance3D:
			return
	var mi := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.roughness = 0.55
	if prop_kind == "fire_hydrant":
		var cm := CylinderMesh.new()
		cm.top_radius = 0.14
		cm.bottom_radius = 0.17
		cm.height = 0.78
		mi.mesh = cm
		mi.position = Vector3(0.0, 0.39, 0.0)
		mat.albedo_color = Color(0.84, 0.16, 0.14)
	elif prop_kind in ["lamppost", "traffic_light"]:
		var pm := CylinderMesh.new()
		pm.top_radius = 0.07
		pm.bottom_radius = 0.11
		pm.height = 4.4
		mi.mesh = pm
		mi.position = Vector3(0.0, 2.2, 0.0)
		mat.albedo_color = Color(0.46, 0.48, 0.50)
		mat.metallic = 0.65
	elif prop_kind == "park_bench":
		var bm := BoxMesh.new()
		bm.size = Vector3(1.65, 0.55, 0.55)
		mi.mesh = bm
		mi.position = Vector3(0.0, 0.32, 0.0)
		mat.albedo_color = Color(0.54, 0.36, 0.20) if raw_kind != "barrier" else Color(0.94, 0.54, 0.12)
	else:
		var tm := CylinderMesh.new()
		tm.top_radius = 0.24
		tm.bottom_radius = 0.22
		tm.height = 0.86
		mi.mesh = tm
		mi.position = Vector3(0.0, 0.43, 0.0)
		mat.albedo_color = Color(0.26, 0.38, 0.30)
	mi.material_override = mat
	add_child(mi)


func knock_down(hit_pos: Vector3, impact_vel: Vector3) -> void:
	if is_broken:
		return
	is_broken = true
	var prof: Dictionary = PropPhysicsData.get_profile(prop_kind)
	var effect_type: String = String(prof.get("effect", "none"))
	var base_pos: Vector3 = global_position
	_floor_y = base_pos.y + 0.14

	collision_layer = 0
	collision_mask = 0
	_hide_matching_static_world_mesh()
	for c_node: Node in get_children():
		if c_node is Light3D:
			(c_node as Light3D).visible = false

	var world_p: Node = GameState.city_root if (GameState.city_root != null and is_instance_valid(GameState.city_root)) else get_parent()

	if effect_type in ["explode", "explosion"]:
		if world_p != null:
			WeaponSystem.spawn_explosion(world_p, base_pos + Vector3(0.0, 0.65, 0.0), 8.5, 115.0, GameState.player)
			WeaponSystem.spawn_fire_patch(world_p, base_pos, 9.0, 2.8, GameState.player)
		queue_free()
		return

	_ensure_flying_debris_visual()

	if effect_type in ["hydrant_geyser", "water_geyser"] and world_p != null:
		_spawn_hydrant_geyser(world_p, base_pos)

	if effect_type in ["drop_coins", "coin_burst"] and GameState.spawner != null and GameState.spawner.has_method("spawn_loot_drop"):
		for c_i: int in range(3):
			var off := Vector3(randf_range(-1.2, 1.2), 0.35, randf_range(-1.2, 1.2))
			GameState.spawner.call("spawn_loot_drop", base_pos + off, randi_range(15, 35), false)
		AudioManager.play_sfx_3d("cash", base_pos, -6.0, randf_range(1.1, 1.3), 38.0, 7.0)

	var horiz := Vector3(impact_vel.x, 0.0, impact_vel.z)
	var impact_spd: float = horiz.length()
	if impact_spd < 1.0:
		horiz = (base_pos - hit_pos)
		horiz.y = 0.0
		impact_spd = 8.0
	var push_dir: Vector3 = horiz.normalized() if horiz.length() > 0.01 else Vector3.FORWARD

	var lateral_axis := Vector3(-push_dir.z, 0.0, push_dir.x)
	var offset_side: float = (base_pos - hit_pos).dot(lateral_axis)
	var side_sign: float = 1.0 if offset_side >= 0.0 else -1.0

	var mass_scale: float = clampf(140.0 / maxf(float(prof.get("mass", 140.0)), 18.0), 0.55, 1.65)
	global_position.y += 0.28
	_vel = push_dir * maxf(impact_spd * 1.25 * mass_scale, 11.0) + lateral_axis * (side_sign * 4.8 * mass_scale) + Vector3(0.0, 4.8 * mass_scale, 0.0)
	_rot_axis = (Vector3(push_dir.z, 0.0, -push_dir.x) + lateral_axis * 0.35 * side_sign).normalized()
	if _rot_axis.length() < 0.1:
		_rot_axis = Vector3.RIGHT
	_rot_speed = 7.8 * mass_scale
	_life = 4.2

	AudioManager.play_sfx_3d("crash_light", base_pos, -5.0, randf_range(0.85, 1.08), 44.0, 8.0)
	if world_p != null:
		var spark_col: Color = Color(0.55, 0.88, 1.0) if effect_type in ["sparks", "hydrant_geyser", "water_geyser"] else Color(1.0, 0.82, 0.32)
		WeaponSystem.spawn_impact_sparks(world_p, hit_pos + Vector3(0.0, 0.6, 0.0), spark_col)

	set_physics_process(true)


func _spawn_hydrant_geyser(world_p: Node, pos: Vector3) -> void:
	var geyser := Node3D.new()
	geyser.add_to_group("transient_world_hazards")
	geyser.position = Vector3(pos.x, pos.y + 0.05, pos.z)
	world_p.add_child(geyser)

	var stream := CPUParticles3D.new()
	stream.amount = 72
	stream.lifetime = 0.85
	stream.emitting = true
	stream.direction = Vector3(0.0, 1.0, 0.0)
	stream.spread = 8.5
	stream.gravity = Vector3(0.0, -16.5, 0.0)
	stream.initial_velocity_min = 10.5
	stream.initial_velocity_max = 14.2
	stream.scale_amount_min = 0.65
	stream.scale_amount_max = 1.45
	var w_mat := StandardMaterial3D.new()
	w_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	w_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	w_mat.albedo_color = Color(0.78, 0.94, 1.0, 0.68)
	var sp := SphereMesh.new()
	sp.radius = 0.14
	sp.height = 0.28
	sp.radial_segments = 6
	sp.rings = 3
	sp.material = w_mat
	stream.mesh = sp
	geyser.add_child(stream)

	var col_mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.16
	cyl.bottom_radius = 0.07
	cyl.height = 4.6
	col_mi.mesh = cyl
	col_mi.position = Vector3(0.0, 2.3, 0.0)
	var col_mat := StandardMaterial3D.new()
	col_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	col_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	col_mat.albedo_color = Color(0.84, 0.96, 1.0, 0.44)
	col_mi.material_override = col_mat
	geyser.add_child(col_mi)

	var tw: Tween = geyser.create_tween()
	tw.tween_interval(11.5)
	tw.tween_property(col_mat, "albedo_color:a", 0.0, 0.8)
	tw.tween_callback(geyser.queue_free)


func apply_damage(amount: float, hit_pos: Vector3, _attacker: Node = null) -> void:
	if is_broken:
		return
	_hp -= amount
	if _hp <= 0.0 or amount >= 22.0:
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
	if global_position.y <= _floor_y and _vel.y < 0.0:
		global_position.y = _floor_y
		_vel.y = absf(_vel.y) * 0.25
		_vel.x *= 0.55
		_vel.z *= 0.55

	if _rot_speed > 0.05:
		global_transform.basis = global_transform.basis.rotated(_rot_axis, _rot_speed * delta).orthonormalized()
		_rot_speed = move_toward(_rot_speed, 0.0, delta * 2.4)

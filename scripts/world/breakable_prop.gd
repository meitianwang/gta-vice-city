extends StaticBody3D
class_name BreakableProp
## 街头与室内动态可破坏物件（消防栓高压水柱、加油机连环爆炸、商场橱窗击碎、停车计时器爆金币、木箱纸箱路牌撞飞）

const KIND_ALIASES: Dictionary = {
	"hydrant": "fire_hydrant",
	"streetlight": "lamppost",
	"bench": "park_bench",
	"trash_bin": "trash_can",
	"newsstand": "newspaper_box",
	"news_vendor": "newspaper_box",
	"bollard": "bollard_light",
	"barrier": "wood_crate",
	"bouy": "buoy",
}

signal shattered(prop: BreakableProp)

var prop_kind: String = "generic"
var model_hint: String = ""
var node_hint: String = ""
var prop_cell_key: String = ""
var origin_pos: Vector3 = Vector3.ZERO
var box_size: Vector3 = Vector3(0.65, 1.25, 0.65)
var causes_explosion_override: bool = false
static var _hydrant_drop_sphere: SphereMesh = null
static var _hydrant_col_cyl: CylinderMesh = null


static func clear_cache() -> void:
	_hydrant_drop_sphere = null
	_hydrant_col_cyl = null
var is_broken: bool = false

var _vel: Vector3 = Vector3.ZERO
var _rot_axis: Vector3 = Vector3.RIGHT
var _rot_speed: float = 0.0
var _life: float = 0.0
var _hp: float = 25.0
var _floor_y: float = 0.14
var _sway_time: float = 0.0
var _keepie_count: int = 0
var _sway_visual: Node3D = null
var _sway_visual_checked: bool = false
var _sway_base_y: float = 0.0


func _ready() -> void:
	add_to_group("breakable_props")
	add_to_group("damageable")
	var prof: Dictionary = PropPhysicsData.get_profile(prop_kind)
	_hp = float(prof.get("hp", 25.0))
	set_physics_process(prop_kind in ["buoy", "palm"])


func configure_prop(kind: String) -> void:
	prop_kind = String(KIND_ALIASES.get(kind, kind))
	if model_hint.find("parkmeter") != -1 or model_hint.find("parkingmeter") != -1:
		prop_kind = "parking_meter"
	elif model_hint.find("gaspump") != -1 or model_hint.find("petrolpump") != -1:
		prop_kind = "gas_pump"
	elif model_hint.find("hydrant") != -1:
		prop_kind = "fire_hydrant"
	elif model_hint.find("beachball") != -1:
		prop_kind = "beachball"
	elif model_hint.find("palm") != -1:
		prop_kind = "palm"
	elif model_hint.find("bouy") != -1 or model_hint.find("buoy") != -1:
		prop_kind = "buoy"
	elif model_hint.find("submarine") != -1 or model_hint.find("submar") != -1:
		prop_kind = "submarine"
	var prof: Dictionary = PropPhysicsData.get_profile(prop_kind)
	_hp = float(prof.get("hp", 25.0))
	if causes_explosion_override and _hp > 35.0:
		_hp = 35.0
	set_physics_process(prop_kind in ["buoy", "palm"])


func setup_prop(kind: String, yaw_rad: float = 0.0, hint: String = "") -> void:
	model_hint = hint.to_lower()
	origin_pos = position
	configure_prop(kind)
	rotation.y = yaw_rad
	collision_layer = 1
	collision_mask = 0
	_floor_y = position.y
	_rebuild_collision_shape()


func setup_from_record(rec: Dictionary, pkey: String = "") -> void:
	prop_cell_key = pkey
	model_hint = String(rec.get("m", "")).to_lower()
	node_hint = String(rec.get("nd", ""))
	causes_explosion_override = int(rec.get("exp", 0)) == 1
	var op_v: Variant = rec.get("op", rec.get("p", []))
	if op_v is Array and (op_v as Array).size() >= 3:
		var oa: Array = op_v as Array
		origin_pos = Vector3(float(oa[0]), float(oa[1]), float(oa[2]))
	else:
		origin_pos = position
	var sz_v: Variant = rec.get("sz", [])
	if sz_v is Array and (sz_v as Array).size() >= 3:
		var sa: Array = sz_v as Array
		box_size = Vector3(maxf(0.28, float(sa[0])), maxf(0.40, float(sa[1])), maxf(0.28, float(sa[2])))
	configure_prop(String(rec.get("t", "generic_prop")))
	rotation.y = float(rec.get("r", 0.0))
	collision_layer = 1
	collision_mask = 0
	_floor_y = position.y
	_rebuild_collision_shape()


func _rebuild_collision_shape() -> void:
	for ch: Node in get_children():
		if ch is CollisionShape3D:
			ch.queue_free()
	var cs := CollisionShape3D.new()
	if prop_kind == "smash_glass":
		var gbx := BoxShape3D.new()
		gbx.size = Vector3(maxf(0.45, box_size.x), maxf(0.90, box_size.y), maxf(0.45, box_size.z))
		cs.shape = gbx
		cs.position = Vector3.ZERO if node_hint != "" else Vector3(0.0, gbx.size.y * 0.5, 0.0)
	elif prop_kind in ["lamppost", "traffic_light"]:
		var cyl := CylinderShape3D.new()
		cyl.radius = 0.24
		cyl.height = 4.6
		cs.shape = cyl
		cs.position = Vector3(0.0, 2.3, 0.0)
	elif prop_kind in ["park_bench", "gas_pump", "wood_crate", "cardboard_box", "phone_booth"]:
		var bx := BoxShape3D.new()
		bx.size = box_size
		cs.shape = bx
		cs.position = Vector3(0.0, box_size.y * 0.5, 0.0)
	elif prop_kind in ["explosive_barrel", "barrel"]:
		var cyl_b := CylinderShape3D.new()
		cyl_b.radius = 0.36
		cyl_b.height = 1.05
		cs.shape = cyl_b
		cs.position = Vector3(0.0, 0.52, 0.0)
	else:
		var cyl_s := CylinderShape3D.new()
		cyl_s.radius = clampf(maxf(box_size.x, box_size.z) * 0.45, 0.22, 0.55)
		cyl_s.height = clampf(box_size.y, 0.85, 2.4)
		cs.shape = cyl_s
		cs.position = Vector3(0.0, cyl_s.height * 0.5, 0.0)
	add_child(cs)


func _hide_matching_static_world_mesh() -> void:
	if GameState.city_root == null or not is_instance_valid(GameState.city_root):
		return
	if node_hint != "":
		for r_ch: Node in GameState.city_root.get_children():
			if r_ch is Node3D and (String(r_ch.name).begins_with("Interior_") or String(r_ch.name).begins_with("District_")):
				var exact: Node3D = (r_ch as Node3D).get_node_or_null(node_hint) as Node3D
				if exact != null:
					exact.visible = false
					return

	var ref_p: Vector3 = origin_pos if origin_pos != Vector3.ZERO else global_position
	var best_n: Node3D = null
	var best_d2: float = 9.0
	for ch: Node in GameState.city_root.get_children():
		if not (ch is Node3D):
			continue
		var cnm: String = String(ch.name)
		if not (cnm.begins_with("District_") or cnm.begins_with("Interior_")):
			continue
		for sub: Node in ch.get_children():
			if not (sub is Node3D) or not (sub as Node3D).visible:
				continue
			var snm: String = String(sub.name).to_lower()
			if snm.begins_with("sm_"):
				snm = snm.substr(3)
			if model_hint != "" and not snm.begins_with(model_hint):
				continue
			var nd := sub as Node3D
			var dx: float = nd.global_position.x - ref_p.x
			var dz: float = nd.global_position.z - ref_p.z
			var d2: float = dx * dx + dz * dz
			if d2 < best_d2:
				best_d2 = d2
				best_n = nd
	if best_n != null:
		best_n.visible = false


func _ensure_flying_debris_visual() -> void:
	if prop_kind == "smash_glass":
		return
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
	elif prop_kind in ["park_bench", "wood_crate", "cardboard_box"]:
		var bm := BoxMesh.new()
		bm.size = box_size.clamp(Vector3(0.45, 0.38, 0.45), Vector3(1.8, 1.1, 1.8))
		mi.mesh = bm
		mi.position = Vector3(0.0, bm.size.y * 0.5, 0.0)
		mat.albedo_color = Color(0.68, 0.53, 0.34) if prop_kind == "cardboard_box" else Color(0.54, 0.36, 0.20)
	elif prop_kind in ["bollard_light", "parking_meter", "street_sign"]:
		var sm_c := CylinderMesh.new()
		sm_c.top_radius = 0.08
		sm_c.bottom_radius = 0.10
		sm_c.height = clampf(box_size.y, 0.95, 2.2)
		mi.mesh = sm_c
		mi.position = Vector3(0.0, sm_c.height * 0.5, 0.0)
		mat.albedo_color = Color(0.42, 0.46, 0.50)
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


func _spawn_glass_shards(world_p: Node, pos: Vector3, push_dir: Vector3) -> void:
	var holder := Node3D.new()
	holder.position = pos
	world_p.add_child(holder)
	var gmat := StandardMaterial3D.new()
	gmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	gmat.albedo_color = Color(0.80, 0.95, 1.0, 0.62)
	var gmesh := BoxMesh.new()
	gmesh.size = Vector3(0.22, 0.26, 0.03)
	for i: int in range(14):
		var sh := MeshInstance3D.new()
		sh.mesh = gmesh
		sh.material_override = gmat
		sh.position = Vector3(randf_range(-0.75, 0.75), randf_range(-0.75, 0.75), randf_range(-0.35, 0.35))
		sh.rotation = Vector3(randf() * TAU, randf() * TAU, randf() * TAU)
		holder.add_child(sh)
		var target_p: Vector3 = sh.position + push_dir * randf_range(1.2, 3.4) + Vector3(randf_range(-1.2, 1.2), -1.35, randf_range(-1.2, 1.2))
		var tw_s: Tween = holder.create_tween()
		tw_s.tween_property(sh, "position", target_p, 0.48)
	var tw: Tween = holder.create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(gmat, "albedo_color:a", 0.0, 0.5)
	tw.tween_callback(holder.queue_free)


func knock_down(hit_pos: Vector3, impact_vel: Vector3, attacker: Node = null) -> void:
	if prop_kind == "submarine":
		return
	if prop_kind == "beachball":
		_life = 28.0
		_floor_y = minf(_floor_y, global_position.y)
		var bdir: Vector3 = (global_position - hit_pos)
		bdir.y = 0.0
		if bdir.length_squared() < 0.001:
			bdir = Vector3(impact_vel.x, 0.0, impact_vel.z)
		if bdir.length_squared() < 0.001:
			bdir = Vector3.FORWARD
		_vel = bdir.normalized() * clampf(impact_vel.length() * 0.65, 2.2, 6.5) + Vector3(0.0, randf_range(5.4, 7.2), 0.0)
		_rot_axis = Vector3(-bdir.z, 0.0, bdir.x).normalized()
		if _rot_axis.length() < 0.1:
			_rot_axis = Vector3.RIGHT
		_rot_speed = 6.2
		_keepie_count += 1
		if _keepie_count > GameState.keepie_uppy_best:
			GameState.keepie_uppy_best = _keepie_count
		AudioManager.play_sfx_3d("crash_light", global_position, -12.0, randf_range(1.45, 1.72), 28.0, 5.0)
		set_physics_process(true)
		return
	if prop_kind == "buoy":
		var b_push: Vector3 = Vector3(impact_vel.x, 0.0, impact_vel.z)
		_vel = b_push.normalized() * clampf(b_push.length() * 0.3, 1.0, 3.0) + Vector3(0.0, 1.5, 0.0)
		_rot_axis = Vector3.RIGHT
		_rot_speed = 2.8
		set_physics_process(true)
		return
	if prop_kind == "palm":
		_sway_time = 0.01
		_rot_speed = 3.2
		set_physics_process(true)
		return
	if is_broken:
		return
	is_broken = true
	var prof: Dictionary = PropPhysicsData.get_profile(prop_kind)
	var effect_type: String = String(prof.get("effect", "none"))
	if causes_explosion_override:
		effect_type = "explosion"
	var base_pos: Vector3 = global_position
	_floor_y = base_pos.y + 0.14

	collision_layer = 0
	collision_mask = 0
	_hide_matching_static_world_mesh()
	for c_node: Node in get_children():
		if c_node is Light3D:
			(c_node as Light3D).visible = false
		elif c_node is CollisionShape3D:
			(c_node as CollisionShape3D).set_deferred("disabled", true)

	shattered.emit(self)
	GameState.property_destroyed_value += (450 if effect_type in ["explode", "explosion"] else 95)

	var world_p: Node = GameState.city_root if (GameState.city_root != null and is_instance_valid(GameState.city_root)) else get_parent()
	var who: Node = attacker if attacker != null else GameState.player

	if effect_type in ["explode", "explosion"]:
		var exp_r: float = maxf(8.5, float(prof.get("explosion_radius", 9.0)))
		if world_p != null:
			WeaponSystem.spawn_explosion(world_p, base_pos + Vector3(0.0, 0.65, 0.0), exp_r, 125.0, who)
			WeaponSystem.spawn_fire_patch(world_p, base_pos, 9.0, 2.8, who)
		queue_free()
		return

	if effect_type == "glass_shatter":
		AudioManager.play_sfx_3d("glass_break", base_pos, -2.5, randf_range(0.94, 1.10), 48.0, 8.0)
		var gdir: Vector3 = impact_vel.normalized() if impact_vel.length_squared() > 0.05 else (base_pos - hit_pos).normalized()
		if world_p != null:
			_spawn_glass_shards(world_p, base_pos, gdir)
		queue_free()
		return

	_ensure_flying_debris_visual()

	if effect_type in ["hydrant_geyser", "water_geyser"] and world_p != null:
		_spawn_hydrant_geyser(world_p, base_pos)

	if effect_type in ["drop_coins", "coin_burst"] and GameState.spawner != null and GameState.spawner.has_method("spawn_loot_drop"):
		var coins: int = maxi(1, int(prof.get("coin_count", 3)))
		for c_i: int in range(coins):
			var off := Vector3(randf_range(-1.1, 1.1), 0.35, randf_range(-1.1, 1.1))
			GameState.spawner.call("spawn_loot_drop", base_pos + off, randi_range(10, 28), false)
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
	_vel = push_dir * maxf(impact_spd * 1.25 * mass_scale, 10.5) + lateral_axis * (side_sign * 4.5 * mass_scale) + Vector3(0.0, 4.8 * mass_scale, 0.0)
	_rot_axis = (Vector3(push_dir.z, 0.0, -push_dir.x) + lateral_axis * 0.35 * side_sign).normalized()
	if _rot_axis.length() < 0.1:
		_rot_axis = Vector3.RIGHT
	_rot_speed = 7.8 * mass_scale
	_life = 4.2

	AudioManager.play_sfx_3d("crash_light", base_pos, -5.0, randf_range(0.85, 1.08), 44.0, 8.0)
	if world_p != null:
		var spark_col: Color = Color(0.55, 0.88, 1.0) if effect_type in ["sparks", "hydrant_geyser", "water_geyser"] else Color(1.0, 0.82, 0.32)
		WeaponSystem.spawn_impact_sparks(world_p, hit_pos + Vector3(0.0, 0.5, 0.0), spark_col)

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
	if _hydrant_drop_sphere == null:
		var w_mat := StandardMaterial3D.new()
		w_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		w_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		w_mat.albedo_color = Color(0.78, 0.94, 1.0, 0.68)
		_hydrant_drop_sphere = SphereMesh.new()
		_hydrant_drop_sphere.radius = 0.14
		_hydrant_drop_sphere.height = 0.28
		_hydrant_drop_sphere.radial_segments = 6
		_hydrant_drop_sphere.rings = 3
		_hydrant_drop_sphere.material = w_mat
	stream.mesh = _hydrant_drop_sphere
	geyser.add_child(stream)

	var col_mi := MeshInstance3D.new()
	if _hydrant_col_cyl == null:
		_hydrant_col_cyl = CylinderMesh.new()
		_hydrant_col_cyl.top_radius = 0.16
		_hydrant_col_cyl.bottom_radius = 0.07
		_hydrant_col_cyl.height = 4.6
	col_mi.mesh = _hydrant_col_cyl
	col_mi.position = Vector3(0.0, 2.3, 0.0)
	var col_mat := StandardMaterial3D.new()
	col_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	col_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	col_mat.albedo_color = Color(0.84, 0.96, 1.0, 0.44)
	col_mi.material_override = col_mat
	geyser.add_child(col_mi)

	var tw: Tween = geyser.create_tween()
	tw.tween_interval(12.5)
	tw.tween_property(col_mat, "albedo_color:a", 0.0, 0.8)
	tw.tween_callback(geyser.queue_free)


func apply_bullet_hit(amount: float, hit_pos: Vector3, _hit_normal: Vector3 = Vector3.UP, attacker: Node = null) -> void:
	apply_damage(amount, hit_pos, attacker)


func apply_damage(amount: float, hit_pos: Vector3, attacker: Node = null) -> void:
	if is_broken:
		return
	var prof: Dictionary = PropPhysicsData.get_profile(prop_kind)
	var bullet_ok: bool = bool(prof.get("bullet_breakable", false)) or causes_explosion_override
	if not bullet_ok and amount < 65.0:
		return
	_hp -= amount
	if _hp <= 0.0 or prop_kind == "smash_glass":
		var away: Vector3 = (global_position - hit_pos)
		away.y = 0.0
		knock_down(hit_pos, away.normalized() * 10.0, attacker)


func _physics_process(delta: float) -> void:
	if prop_kind == "buoy" or prop_kind == "palm":
		var pl_ref: Node3D = GameState.player as Node3D
		if pl_ref != null and is_instance_valid(pl_ref) and _rot_speed <= 0.0:
			var dx: float = position.x - pl_ref.global_position.x
			var dz: float = position.z - pl_ref.global_position.z
			var dist_sq: float = dx * dx + dz * dz
			if dist_sq > 10000.0: # > 100m: keep physics active, skip sway updates
				return
			if dist_sq > 1600.0 and ((Engine.get_physics_frames() + absi(get_instance_id())) & 3) != 0:
				return
		if not _sway_visual_checked:
			_sway_visual_checked = true
			for ch: Node in get_children():
				if ch is Node3D and not (ch is CollisionShape3D):
					_sway_visual = ch as Node3D
					_sway_base_y = _sway_visual.position.y
					break
		var target_n: Node3D = _sway_visual if _sway_visual != null else self
		if prop_kind == "buoy":
			_sway_time += delta
			var wy: float = GameState.get_water_level_at(global_position.x, global_position.z)
			var amp: float = GameState.get_wave_amp_at()
			var bob_y: float = sin(_sway_time * 1.9 + origin_pos.x * 0.12) * amp * 0.65
			if _sway_visual != null:
				_sway_visual.position.y = _sway_base_y + (wy - position.y) + bob_y
			else:
				position.y = wy + bob_y
			target_n.rotation.x = sin(_sway_time * 1.5 + origin_pos.z * 0.10) * 0.12 * clampf(amp / 0.20, 0.6, 2.2)
			target_n.rotation.z = cos(_sway_time * 1.3 + origin_pos.x * 0.08) * 0.12 * clampf(amp / 0.20, 0.6, 2.2)
			return
		_sway_time += delta
		var wind: float = clampf(GameState.get_weather_wave_scale() * 0.018, 0.012, 0.075)
		target_n.rotation.z = sin(_sway_time * 1.1 + origin_pos.x * 0.07) * wind + sin(_sway_time * 9.0) * _rot_speed * 0.025
		target_n.rotation.x = cos(_sway_time * 0.9 + origin_pos.z * 0.07) * wind * 0.7
		if _rot_speed > 0.0:
			_rot_speed = move_toward(_rot_speed, 0.0, delta * 3.8)
		return
	if prop_kind == "beachball":
		_life -= delta
		_vel.y -= 9.8 * delta
		global_position += _vel * delta
		if global_position.y <= _floor_y and _vel.y < 0.0:
			global_position.y = _floor_y
			_vel.y = absf(_vel.y) * 0.72
			_vel.x *= 0.84
			_vel.z *= 0.84
			if _vel.y < 0.4:
				_keepie_count = 0
		if _rot_speed > 0.05:
			global_transform.basis = global_transform.basis.rotated(_rot_axis, _rot_speed * delta).orthonormalized()
			_rot_speed = move_toward(_rot_speed, 0.0, delta * 1.1)
		if _life <= 0.0 and _vel.length() < 0.15:
			set_physics_process(false)
		return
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

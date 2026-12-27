extends StaticBody3D
class_name SeagullActor
## 海滨巡飞 3D 海鸥实体：沿海岸线与码头高空盘旋扇翅，支持狙击与枪械击落统计

var orbit_center: Vector3 = Vector3(320.0, 20.0, 1180.0)
var orbit_radius: float = 42.0
var orbit_speed: float = 0.24
var orbit_phase: float = 0.0
var cruise_alt: float = 21.0
var flap_phase: float = 0.0
var is_shot_down: bool = false
var _fall_vel: Vector3 = Vector3.ZERO
var _respawn_timer: float = 0.0
var _wing_l: Node3D = null
var _wing_r: Node3D = null
var _visual_root: Node3D = null

static var _white_mat: StandardMaterial3D = null
static var _grey_tip_mat: StandardMaterial3D = null
static var _beak_mat: StandardMaterial3D = null
static var _feather_quad_mesh: QuadMesh = null


static func clear_cache() -> void:
	_white_mat = null
	_grey_tip_mat = null
	_beak_mat = null
	_feather_quad_mesh = null


static func _ensure_mats() -> void:
	if _white_mat != null:
		return
	_white_mat = StandardMaterial3D.new()
	_white_mat.albedo_color = Color(0.95, 0.96, 0.98)
	_white_mat.roughness = 0.72
	_grey_tip_mat = StandardMaterial3D.new()
	_grey_tip_mat.albedo_color = Color(0.46, 0.50, 0.56)
	_grey_tip_mat.roughness = 0.75
	_beak_mat = StandardMaterial3D.new()
	_beak_mat.albedo_color = Color(0.96, 0.68, 0.14)
	_beak_mat.roughness = 0.55


func _ready() -> void:
	_ensure_mats()
	collision_layer = 8
	collision_mask = 0
	add_to_group("damageable")
	add_to_group("seagulls")

	var cs := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 0.72
	cs.shape = sp
	add_child(cs)

	_visual_root = Node3D.new()
	add_child(_visual_root)

	var body_mi := MeshInstance3D.new()
	var body_m := CapsuleMesh.new()
	body_m.radius = 0.10
	body_m.height = 0.48
	body_mi.mesh = body_m
	body_mi.rotation_degrees.x = 90.0
	body_mi.material_override = _white_mat
	body_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_visual_root.add_child(body_mi)

	var beak_mi := MeshInstance3D.new()
	var beak_m := PrismMesh.new()
	beak_m.size = Vector3(0.05, 0.12, 0.05)
	beak_mi.mesh = beak_m
	beak_mi.rotation_degrees.x = -90.0
	beak_mi.position = Vector3(0.0, 0.02, -0.28)
	beak_mi.material_override = _beak_mat
	beak_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_visual_root.add_child(beak_mi)

	var tail_mi := MeshInstance3D.new()
	var tail_m := BoxMesh.new()
	tail_m.size = Vector3(0.18, 0.02, 0.16)
	tail_mi.mesh = tail_m
	tail_mi.position = Vector3(0.0, 0.02, 0.24)
	tail_mi.material_override = _grey_tip_mat
	tail_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_visual_root.add_child(tail_mi)

	for side_i: int in [-1, 1]:
		var wpiv := Node3D.new()
		wpiv.position = Vector3(0.06 * float(side_i), 0.03, -0.02)
		_visual_root.add_child(wpiv)
		var inner_mi := MeshInstance3D.new()
		var inner_bm := BoxMesh.new()
		inner_bm.size = Vector3(0.38, 0.022, 0.16)
		inner_mi.mesh = inner_bm
		inner_mi.position = Vector3(0.19 * float(side_i), 0.0, 0.01)
		inner_mi.material_override = _white_mat
		inner_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wpiv.add_child(inner_mi)

		var outer_mi := MeshInstance3D.new()
		var outer_bm := BoxMesh.new()
		outer_bm.size = Vector3(0.30, 0.018, 0.12)
		outer_mi.mesh = outer_bm
		outer_mi.position = Vector3(0.48 * float(side_i), -0.01, 0.04)
		outer_mi.rotation_degrees.y = -12.0 * float(side_i)
		outer_mi.material_override = _grey_tip_mat
		outer_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wpiv.add_child(outer_mi)

		if side_i < 0:
			_wing_l = wpiv
		else:
			_wing_r = wpiv


func setup_orbit(center: Vector3, radius: float, alt: float, phase: float, spd: float = 0.24) -> void:
	orbit_center = center
	orbit_radius = radius
	cruise_alt = alt
	orbit_phase = phase
	orbit_speed = spd
	flap_phase = phase * 3.7
	_update_flight_pose(0.0)


func _process(delta: float) -> void:
	if is_shot_down:
		_respawn_timer -= delta
		_fall_vel.y -= 18.5 * delta
		global_position += _fall_vel * delta
		if _visual_root != null:
			_visual_root.rotation.x += 7.5 * delta
			_visual_root.rotation.z += 9.2 * delta
		if global_position.y < -1.5 or _respawn_timer <= 0.0:
			is_shot_down = false
			collision_layer = 8
			if _visual_root != null:
				_visual_root.rotation = Vector3.ZERO
			orbit_phase = randf() * TAU
			_recenter_near_player()
			_update_flight_pose(0.0)
		return

	if GameState.player != null and is_instance_valid(GameState.player):
		var p_pos: Vector3 = GameState.player.global_position
		if Vector2(p_pos.x - orbit_center.x, p_pos.z - orbit_center.z).length() > 340.0:
			_recenter_near_player()

	_update_flight_pose(delta)


func _recenter_near_player() -> void:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return
	var p: Vector3 = GameState.player.global_position
	var ang: float = randf() * TAU
	var d: float = randf_range(55.0, 135.0)
	orbit_center = Vector3(p.x + cos(ang) * d, cruise_alt, p.z + sin(ang) * d)


func _update_flight_pose(delta: float) -> void:
	orbit_phase += orbit_speed * delta
	flap_phase += delta * 6.8
	var px: float = orbit_center.x + cos(orbit_phase) * orbit_radius
	var pz: float = orbit_center.z + sin(orbit_phase) * orbit_radius
	var py: float = cruise_alt + sin(orbit_phase * 2.0) * 2.2
	var next_p := Vector3(px, py, pz)
	var tang := Vector3(-sin(orbit_phase) * orbit_speed, 0.0, cos(orbit_phase) * orbit_speed)
	if tang.length_squared() > 0.00001:
		rotation.y = atan2(-tang.x, -tang.z)
	global_position = next_p
	var glide_cycle: float = sin(orbit_phase * 1.5)
	var flap_amp: float = 0.42 if glide_cycle > -0.25 else 0.08
	var wing_ang: float = sin(flap_phase) * flap_amp + 0.06
	if _wing_l != null:
		_wing_l.rotation.z = wing_ang
	if _wing_r != null:
		_wing_r.rotation.z = -wing_ang
	if _visual_root != null:
		_visual_root.rotation.z = -0.20 * signf(orbit_speed)


func apply_damage(amount: float, hit_pos: Vector3, attacker: Node = null) -> void:
	if is_shot_down or amount <= 0.0:
		return
	is_shot_down = true
	collision_layer = 0
	_respawn_timer = 14.0
	_fall_vel = Vector3(randf_range(-2.2, 2.2), 1.8, randf_range(-2.2, 2.2))
	AudioManager.play_sfx_3d("bullet_ped", hit_pos, -4.5, 1.45, 55.0)
	if attacker == GameState.player:
		GameState.seagulls_sniped += 1
		GameState.bullets_hit += 1
	var p_parent: Node = get_parent()
	if p_parent != null:
		var feathers := CPUParticles3D.new()
		feathers.emitting = false
		feathers.one_shot = true
		feathers.explosiveness = 0.94
		feathers.amount = 14
		feathers.lifetime = 1.35
		if _feather_quad_mesh == null:
			_feather_quad_mesh = QuadMesh.new()
			_feather_quad_mesh.size = Vector2(0.14, 0.08)
			var fm := StandardMaterial3D.new()
			fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			fm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			fm.albedo_color = Color(0.96, 0.97, 1.0, 0.92)
			_feather_quad_mesh.material = fm
		feathers.mesh = _feather_quad_mesh
		feathers.direction = Vector3.UP
		feathers.spread = 180.0
		feathers.initial_velocity_min = 1.8
		feathers.initial_velocity_max = 4.6
		feathers.gravity = Vector3(0.0, -3.2, 0.0)
		p_parent.add_child(feathers)
		feathers.global_position = global_position
		feathers.emitting = true
		var tw: Tween = p_parent.create_tween()
		tw.tween_interval(1.6)
		tw.tween_callback(feathers.queue_free)

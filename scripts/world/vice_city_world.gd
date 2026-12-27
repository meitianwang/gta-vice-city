extends Node3D
class_name ViceCityWorld
## 全岛开放世界流式加载器（22 大街区、全岛路网、远景天际线与大西洋海面）

const MANIFEST_PATH: String = "res://scripts/data/vc_world_manifest.json"
const NAV_GRAPH_PATH: String = "res://scripts/data/vc_nav_graph.json"
const OCCLUDERS_PATH: String = "res://scripts/data/vc_occluders.json"
const FX_2DFX_PATH: String = "res://scripts/data/vc_2dfx.json"
const WorldGameplayDirectorScript = preload("res://scripts/world/world_gameplay_director.gd")
const WORLD_Y_OFFSET: float = -6.0
const PRELOAD_DISTRICTS: Array[String] = ["oceandrv", "oceandn", "washints", "washintn", "landmarks_ext"]
const STREAM_LOAD_DIST_MAC: float = 340.0
const STREAM_KEEP_DIST_MAC: float = 540.0
const STREAM_LOAD_DIST_DESKTOP: float = 435.0
const STREAM_KEEP_DIST_DESKTOP: float = 640.0
const NAV_GRID_CELL: float = 80.0

static var _s_preloaded_world_bundle: Dictionary = {}

var _chunks_meta: Array[Dictionary] = []
var _loaded_chunks: Dictionary = {} # name -> Node3D
var _hlod_nodes: Dictionary = {} # name -> Node3D
var _hlod_pending: Array[String] = []
var _hlod_root: Node3D = null
var _car_roads: Array = []
var _ped_paths: Array = []
var _car_nodes: Array = []
var _ped_nodes: Array = []
var _car_generators: Array = []
var _car_grid: Dictionary = {} # Vector2i -> PackedInt32Array
var _ped_grid: Dictionary = {} # Vector2i -> PackedInt32Array
var _stream_timer: float = 0.0
var _stream_queue: Array[Dictionary] = []
var _async_task_id: int = -1
var _async_chunk_name: String = ""
var _async_parsed: Dictionary = {}
var _initial_collision_ready: bool = false
var _boot_complete: bool = false
var _boot_props_done: bool = false
var _boot_district_queue: Array[Dictionary] = []
var _boot_hlod_queue: Array[Dictionary] = []
var _timed_nodes_by_chunk: Dictionary = {} # chunk_name -> Array
var _last_sched_hour_bucket: int = -1
var _last_landmark_sig: String = ""
var _interior_chunks: Dictionary = {} # int_id -> Node3D
var _gameplay_director: Node3D = null
var _traffic_stops_by_chunk: Dictionary = {} # chunk_name -> Array[Dictionary]
var _tl_quad_mesh: QuadMesh = null
var _tl_mats: Dictionary = {} # "ns_r", "ns_y", "ns_g", "ew_r", "ew_y", "ew_g"
var _lighthouse_pivot: Node3D = null
var _lighthouse_spot_a: SpotLight3D = null
var _lighthouse_spot_b: SpotLight3D = null
var _lighthouse_cone_mat: StandardMaterial3D = null
var _ambient_planes: Array[Dictionary] = []
var _occluder_root: Node3D = null
var _fx_2dfx_cells: Dictionary = {}
var _fx_2dfx_interiors: Dictionary = {}
var _fx_2dfx_cell_size: float = 120.0
var _active_2dfx_cells: Dictionary = {} # cell_key -> Node3D
var _active_2dfx_int_id: String = ""
var _active_2dfx_int_root: Node3D = null
var _active_ped_attractors: Array[Dictionary] = []
var _fx_2dfx_timer: float = 0.0
var _fx_corona_quad: QuadMesh = null
var _fx_pool_quad: QuadMesh = null
var _fx_corona_mats: Dictionary = {}
var _fx_pool_mats: Dictionary = {}
var _fx_night_lights: Array[Node3D] = []
var _fx_day_glares: Array[Node3D] = []


static func set_preloaded_bundle(bundle: Dictionary) -> void:
	clear_preloaded_bundle()
	_s_preloaded_world_bundle = bundle


static func clear_preloaded_bundle() -> void:
	if _s_preloaded_world_bundle.is_empty():
		return
	var pd_raw: Variant = _s_preloaded_world_bundle.get("parsed_districts", {})
	if pd_raw is Dictionary:
		var pd: Dictionary = pd_raw as Dictionary
		for k: Variant in pd.keys():
			if pd[k] is Dictionary:
				VCAssetLoader.discard_parsed_gltf(pd[k] as Dictionary)
	var ph_raw: Variant = _s_preloaded_world_bundle.get("parsed_hlods", {})
	if ph_raw is Dictionary:
		var ph: Dictionary = ph_raw as Dictionary
		for k2: Variant in ph.keys():
			if ph[k2] is Dictionary:
				VCAssetLoader.discard_parsed_gltf(ph[k2] as Dictionary)
	_s_preloaded_world_bundle.clear()


static func _water_cell_at_xz_from_bytes(x: float, z: float, water_cells: PackedByteArray) -> bool:
	if water_cells.size() == 2048:
		var ix: int = floori((x - GameState.WATER_GRID_MIN_X) / GameState.WATER_CELL_STEP)
		var iy: int = floori(((-z) - GameState.WATER_GRID_MIN_VY) / GameState.WATER_CELL_STEP)
		if ix < 0 or ix >= GameState.WATER_CELL_DIM or iy < 0 or iy >= GameState.WATER_CELL_DIM:
			return true
		var cidx: int = ix * GameState.WATER_CELL_DIM + iy
		return (water_cells[cidx >> 3] & (1 << (cidx & 7))) != 0
	return true


static func build_cutout_ocean_arrays_worker(water_cells: PackedByteArray) -> Array:
	var xs := PackedFloat32Array([
		-3856.0, -3504.0, -3152.0, -2800.0
	])
	for ix: int in range(129):
		xs.append(-2448.0 + float(ix) * 32.0)
	xs.append_array(PackedFloat32Array([2000.0, 2352.0, 2704.0, 3056.0]))

	var zs := PackedFloat32Array([
		-3456.0, -3104.0, -2752.0, -2400.0
	])
	for iz: int in range(129):
		zs.append(-2048.0 + float(iz) * 32.0)
	zs.append_array(PackedFloat32Array([2400.0, 2752.0, 3104.0, 3456.0]))

	var nx: int = xs.size()
	var nz: int = zs.size()
	var total_v: int = nx * nz
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	verts.resize(total_v)
	norms.resize(total_v)
	uvs.resize(total_v)

	for zi: int in range(nz):
		var zv: float = zs[zi]
		var row_off: int = zi * nx
		for xi: int in range(nx):
			var xv: float = xs[xi]
			var vi: int = row_off + xi
			verts[vi] = Vector3(xv, 0.0, zv)
			norms[vi] = Vector3.UP
			uvs[vi] = Vector2((xv + 3856.0) / 6912.0, (zv + 3456.0) / 6912.0)

	var indices := PackedInt32Array()
	for zi: int in range(nz - 1):
		var mz: float = (zs[zi] + zs[zi + 1]) * 0.5
		var row0: int = zi * nx
		var row1: int = (zi + 1) * nx
		for xi: int in range(nx - 1):
			var mx: float = (xs[xi] + xs[xi + 1]) * 0.5
			if not _water_cell_at_xz_from_bytes(mx, mz, water_cells):
				continue
			var v00: int = row0 + xi
			var v10: int = v00 + 1
			var v01: int = row1 + xi
			var v11: int = v01 + 1
			indices.append(v00)
			indices.append(v11)
			indices.append(v10)
			indices.append(v00)
			indices.append(v01)
			indices.append(v11)

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = indices
	return arr


static func build_startup_world_bundle_worker(target_pos: Vector3, water_cells: PackedByteArray) -> Dictionary:
	var out: Dictionary = {}
	var chunks_meta: Array[Dictionary] = []
	var car_roads: Array = []
	var ped_paths: Array = []
	var abs_m: String = ProjectSettings.globalize_path(MANIFEST_PATH)
	if FileAccess.file_exists(abs_m):
		var parsed_m: Variant = JSON.parse_string(FileAccess.get_file_as_string(abs_m))
		if parsed_m is Dictionary:
			var dm: Dictionary = parsed_m as Dictionary
			var rc: Variant = dm.get("chunks", [])
			if rc is Array:
				for c: Variant in rc:
					if c is Dictionary:
						chunks_meta.append(c as Dictionary)
			var rcar: Variant = dm.get("car_roads", [])
			if rcar is Array:
				car_roads = rcar as Array
			var rped: Variant = dm.get("ped_paths", [])
			if rped is Array:
				ped_paths = rped as Array
	out["chunks_meta"] = chunks_meta
	out["car_roads"] = car_roads
	out["ped_paths"] = ped_paths

	var initial_metas: Array[Dictionary] = []
	var initial_names: Dictionary = {}
	var hlod_names: Array[String] = []
	var p2 := Vector2(target_pos.x, target_pos.z)
	for meta: Dictionary in chunks_meta:
		var nm: String = String(meta.get("name", ""))
		if nm == "":
			continue
		var c_arr: Array = meta.get("center", [0.0, 0.0, 0.0])
		var rad: float = float(meta.get("radius", 320.0))
		var near_target: bool = (p2.distance_to(Vector2(float(c_arr[0]), float(c_arr[2]))) - rad <= 160.0)
		if (nm in PRELOAD_DISTRICTS) or near_target:
			initial_metas.append(meta)
			initial_names[nm] = true
		if not (nm in PRELOAD_DISTRICTS):
			hlod_names.append(nm)
	out["initial_metas"] = initial_metas
	out["initial_names"] = initial_names
	out["hlod_names"] = hlod_names

	var car_nodes: Array = []
	var ped_nodes: Array = []
	var car_generators: Array = []
	var car_grid: Dictionary = {}
	var ped_grid: Dictionary = {}
	var abs_n: String = ProjectSettings.globalize_path(NAV_GRAPH_PATH)
	if FileAccess.file_exists(abs_n):
		var parsed_n: Variant = JSON.parse_string(FileAccess.get_file_as_string(abs_n))
		if parsed_n is Dictionary:
			var dn: Dictionary = parsed_n as Dictionary
			var cn: Variant = dn.get("car_nodes", [])
			if cn is Array:
				car_nodes = cn as Array
			var pn: Variant = dn.get("ped_nodes", [])
			if pn is Array:
				ped_nodes = pn as Array
			var cg: Variant = dn.get("car_generators", [])
			if cg is Array:
				car_generators = cg as Array
			for i: int in range(car_nodes.size()):
				var p: Array = (car_nodes[i] as Dictionary)["p"] as Array
				var cell := Vector2i(int(floor(float(p[0]) / NAV_GRID_CELL)), int(floor(float(p[2]) / NAV_GRID_CELL)))
				if not car_grid.has(cell):
					car_grid[cell] = PackedInt32Array([i])
				else:
					var arr_c: PackedInt32Array = car_grid[cell]
					arr_c.append(i)
					car_grid[cell] = arr_c
			for j: int in range(ped_nodes.size()):
				var pp: Array = (ped_nodes[j] as Dictionary)["p"] as Array
				var pcell := Vector2i(int(floor(float(pp[0]) / NAV_GRID_CELL)), int(floor(float(pp[2]) / NAV_GRID_CELL)))
				if not ped_grid.has(pcell):
					ped_grid[pcell] = PackedInt32Array([j])
				else:
					var parr: PackedInt32Array = ped_grid[pcell]
					parr.append(j)
					ped_grid[pcell] = parr
	out["car_nodes"] = car_nodes
	out["ped_nodes"] = ped_nodes
	out["car_generators"] = car_generators
	out["car_grid"] = car_grid
	out["ped_grid"] = ped_grid
	out["ocean_arrays"] = build_cutout_ocean_arrays_worker(water_cells)
	out["radar_img"] = VCAssetLoader.decode_image_worker("res://assets/vc/hud/vc_radar_map.png", false)
	out["hlod_atlas_img"] = VCAssetLoader.decode_image_worker("res://assets/vc/world/hlod/hlod_atlas.jpg", false)
	return out


func _ready() -> void:
	GameState.use_real_vc_world = true
	GameState.city_root = self
	GameState.building_footprints.clear()
	GameState.shop_markers.clear()
	GameState.helipad_markers.clear()
	GameState.stunt_ramps.clear()
	GameState.interior_buildings.clear()

	var pre_ocean_arrays: Array = []
	var pre_districts: Dictionary = {}
	var pre_hlods: Dictionary = {}
	var pre_initial_metas: Array = []
	var pre_hlod_names: Array = []
	var has_bundle: bool = not _s_preloaded_world_bundle.is_empty()
	if has_bundle:
		var b: Dictionary = _s_preloaded_world_bundle
		_s_preloaded_world_bundle = {}
		var cm_raw: Variant = b.get("chunks_meta", [])
		if cm_raw is Array:
			for c_v: Variant in (cm_raw as Array):
				if c_v is Dictionary:
					_chunks_meta.append(c_v as Dictionary)
		_car_roads = b.get("car_roads", []) as Array
		_ped_paths = b.get("ped_paths", []) as Array
		_car_nodes = b.get("car_nodes", []) as Array
		_ped_nodes = b.get("ped_nodes", []) as Array
		_car_generators = b.get("car_generators", []) as Array
		_car_grid = b.get("car_grid", {}) as Dictionary
		_ped_grid = b.get("ped_grid", {}) as Dictionary
		pre_ocean_arrays = b.get("ocean_arrays", []) as Array
		pre_districts = b.get("parsed_districts", {}) as Dictionary
		pre_hlods = b.get("parsed_hlods", {}) as Dictionary
		pre_initial_metas = b.get("initial_metas", []) as Array
		pre_hlod_names = b.get("hlod_names", []) as Array
	else:
		_load_manifest()
		_load_nav_graph()

	_build_ocean_and_seabed(pre_ocean_arrays)
	_register_vc_landmarks_and_roads()

	_hlod_root = Node3D.new()
	_hlod_root.name = "DistantIslandSkyline"
	add_child(_hlod_root)

	if GameState.streaming_boot_in_progress:
		_initial_collision_ready = false
		_boot_complete = false
		_boot_props_done = false
		_boot_district_queue.clear()
		_boot_hlod_queue.clear()
		if not pre_initial_metas.is_empty():
			for m_v: Variant in pre_initial_metas:
				if m_v is Dictionary:
					var md: Dictionary = m_v as Dictionary
					var d_nm: String = String(md.get("name", ""))
					var p_dict: Dictionary = pre_districts.get(d_nm, {}) as Dictionary
					pre_districts.erase(d_nm)
					_boot_district_queue.append({"name": d_nm, "meta": md, "parsed": p_dict})
		else:
			for meta_d: Dictionary in _chunks_meta:
				var d_nm2: String = String(meta_d.get("name", ""))
				if d_nm2 in PRELOAD_DISTRICTS:
					var p_dict2: Dictionary = pre_districts.get(d_nm2, {}) as Dictionary
					pre_districts.erase(d_nm2)
					_boot_district_queue.append({"name": d_nm2, "meta": meta_d, "parsed": p_dict2})
		for leftover_k: Variant in pre_districts.keys():
			if pre_districts[leftover_k] is Dictionary:
				VCAssetLoader.discard_parsed_gltf(pre_districts[leftover_k] as Dictionary)

		if not pre_hlod_names.is_empty():
			for h_v: Variant in pre_hlod_names:
				var h_nm: String = String(h_v)
				var hp_dict: Dictionary = pre_hlods.get(h_nm, {}) as Dictionary
				pre_hlods.erase(h_nm)
				_boot_hlod_queue.append({"name": h_nm, "parsed": hp_dict})
		else:
			for meta_h: Dictionary in _chunks_meta:
				var h_nm2: String = String(meta_h.get("name", ""))
				if h_nm2 != "" and not (h_nm2 in PRELOAD_DISTRICTS):
					var hp_dict2: Dictionary = pre_hlods.get(h_nm2, {}) as Dictionary
					pre_hlods.erase(h_nm2)
					_boot_hlod_queue.append({"name": h_nm2, "parsed": hp_dict2})
		for leftover_hk: Variant in pre_hlods.keys():
			if pre_hlods[leftover_hk] is Dictionary:
				VCAssetLoader.discard_parsed_gltf(pre_hlods[leftover_hk] as Dictionary)
		return

	for unused_dk: Variant in pre_districts.keys():
		if pre_districts[unused_dk] is Dictionary:
			VCAssetLoader.discard_parsed_gltf(pre_districts[unused_dk] as Dictionary)
	for unused_hk: Variant in pre_hlods.keys():
		if pre_hlods[unused_hk] is Dictionary:
			VCAssetLoader.discard_parsed_gltf(pre_hlods[unused_hk] as Dictionary)

	# 立即加载起点所在的海滩大道 / 海滩区 / 南华盛顿海滩视觉与碰撞网格，确保开局实景无缝落地
	for meta: Dictionary in _chunks_meta:
		var nm: String = String(meta.get("name", ""))
		if nm in PRELOAD_DISTRICTS:
			_load_chunk_now(meta)
		elif nm != "":
			_mount_hlod_chunk(nm)
	_spawn_vc_interactive_props()
	_update_world_time_state(GameState.time_of_day, true)
	_initial_collision_ready = true
	_boot_props_done = true
	_boot_complete = true


func is_initial_collision_ready() -> bool:
	return _initial_collision_ready


func is_streaming_boot_complete() -> bool:
	return _boot_complete


func step_streaming_boot() -> bool:
	if not _boot_district_queue.is_empty():
		var item: Dictionary = _boot_district_queue.pop_front()
		var nm: String = String(item.get("name", ""))
		var meta: Dictionary = item.get("meta", {}) as Dictionary
		var parsed: Dictionary = item.get("parsed", {}) as Dictionary
		if nm != "" and not _loaded_chunks.has(nm):
			if not parsed.is_empty():
				var n: Node3D = VCAssetLoader.finalize_gltf_node(parsed, true)
				if n != null:
					n.name = "District_" + nm
					n.position = Vector3(0.0, WORLD_Y_OFFSET, 0.0)
					add_child(n)
					var shapes: Array = parsed.get("shapes", []) as Array
					VCAssetLoader.attach_district_collision(n, nm, shapes)
					_loaded_chunks[nm] = n
					_register_chunk_timed_nodes(nm, n)
					if _hlod_nodes.has(nm):
						(_hlod_nodes[nm] as Node3D).visible = false
				parsed.clear()
			else:
				_load_chunk_now(meta)
		elif not parsed.is_empty():
			VCAssetLoader.discard_parsed_gltf(parsed)
		return false

	if not _initial_collision_ready:
		_initial_collision_ready = true
		if not _boot_props_done:
			_boot_props_done = true
			_spawn_vc_interactive_props()
		return false

	if not _boot_hlod_queue.is_empty():
		var batch: int = 0
		while batch < 2 and not _boot_hlod_queue.is_empty():
			var h_item: Dictionary = _boot_hlod_queue.pop_front()
			var h_nm: String = String(h_item.get("name", ""))
			var h_parsed: Dictionary = h_item.get("parsed", {}) as Dictionary
			if h_nm != "" and not _hlod_nodes.has(h_nm) and _hlod_root != null:
				if not h_parsed.is_empty():
					var hnode: Node3D = VCAssetLoader.finalize_hlod_node(h_parsed)
					h_parsed.clear()
					if hnode != null:
						hnode.name = "HLOD_" + h_nm
						hnode.position = Vector3(0.0, WORLD_Y_OFFSET, 0.0)
						hnode.visible = not _loaded_chunks.has(h_nm)
						_hlod_root.add_child(hnode)
						_hlod_nodes[h_nm] = hnode
						_register_chunk_timed_nodes("hlod_" + h_nm, hnode)
				else:
					_mount_hlod_chunk(h_nm)
			elif not h_parsed.is_empty():
				VCAssetLoader.discard_parsed_gltf(h_parsed)
			batch += 1
		if not _boot_hlod_queue.is_empty():
			return false

	_boot_complete = true
	_update_world_time_state(GameState.time_of_day, true)
	return true


func _mount_hlod_chunk(nm: String) -> void:
	if nm == "" or _hlod_nodes.has(nm) or _hlod_root == null:
		return
	var hpath: String = "res://assets/vc/world/hlod/" + nm + "_hlod.gltf"
	if not FileAccess.file_exists(ProjectSettings.globalize_path(hpath)):
		var hpath_glb: String = "res://assets/vc/world/hlod/" + nm + "_hlod.glb"
		if FileAccess.file_exists(ProjectSettings.globalize_path(hpath_glb)):
			hpath = hpath_glb
		else:
			return
	var hnode: Node3D = VCAssetLoader.load_gltf_node(hpath, false, true)
	if hnode == null:
		return
	hnode.name = "HLOD_" + nm
	hnode.position = Vector3(0.0, WORLD_Y_OFFSET, 0.0)
	var yacht_departed: bool = (nm == "int_yacht" and GameState.completed_missions.has("all_hands_on_deck") and GameState.active_mission_id != "all_hands_on_deck")
	hnode.visible = (not _loaded_chunks.has(nm)) and (not yacht_departed)
	_hlod_root.add_child(hnode)
	_hlod_nodes[nm] = hnode
	_register_chunk_timed_nodes("hlod_" + nm, hnode)


func _set_chunk_active(root: Node3D, active: bool) -> void:
	if root == null or not is_instance_valid(root):
		return
	root.visible = active
	for ch: Node in root.get_children():
		if ch is StaticBody3D:
			(ch as StaticBody3D).collision_layer = 1 if active else 0


func _is_standalone_interior_active() -> bool:
	return (
		GameState.active_interior_id != ""
		and WorldGameplayCatalog.INTERIOR_CHUNKS.has(GameState.active_interior_id)
		and not WorldGameplayCatalog.ADDITIVE_SUB_INTERIORS.has(GameState.active_interior_id)
	)


func set_active_interior(int_id: String) -> void:
	GameState.active_interior_id = int_id
	var has_chunk: bool = (int_id != "" and WorldGameplayCatalog.INTERIOR_CHUNKS.has(int_id))
	var hide_ext: bool = (has_chunk and not WorldGameplayCatalog.ADDITIVE_SUB_INTERIORS.has(int_id))
	if has_chunk and not _interior_chunks.has(int_id):
		var ipath: String = String(WorldGameplayCatalog.INTERIOR_CHUNKS[int_id])
		var inode: Node3D = VCAssetLoader.load_gltf_node(ipath, false)
		if inode != null:
			inode.name = "Interior_" + int_id
			inode.position = Vector3(0.0, WORLD_Y_OFFSET, 0.0)
			add_child(inode)
			VCAssetLoader.attach_district_collision(inode, int_id)
			_interior_chunks[int_id] = inode
			if int_id == "int_club":
				var rig := Node3D.new()
				rig.name = "cl_spots_rig"
				rig.position = Vector3(479.8838, 14.4381, 63.0178)
				rig.rotation.y = 2.0 * atan2(-0.5519369841, 0.8338858485)
				var cl_mesh: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/cl_spots.glb", false)
				if cl_mesh != null:
					cl_mesh.name = "cl_spots"
					rig.add_child(cl_mesh)
				var spot_specs: Array = [
					[Vector3(-1.4, -1.6, 0.0), Color(0.18, 0.45, 1.0)],
					[Vector3(0.0, -1.6, 0.0), Color(0.25, 1.0, 0.35)],
					[Vector3(1.4, -1.6, 0.0), Color(1.0, 0.18, 0.22)],
				]
				for ss: Array in spot_specs:
					var sp := SpotLight3D.new()
					sp.position = ss[0] as Vector3
					sp.rotation_degrees = Vector3(-72.0, 0.0, 0.0)
					sp.light_color = ss[1] as Color
					sp.light_energy = 2.6
					sp.spot_range = 14.0
					sp.spot_angle = 36.0
					rig.add_child(sp)
				inode.add_child(rig)
				_mount_real_ipl_prop(inode, "club_exterior08", "res://assets/vc/props/club_exterior08.glb", Vector3(498.3995, 9.7034, 87.0325), 0.0)
				_mount_real_ipl_prop(inode, "club_exterior09", "res://assets/vc/props/club_exterior09.glb", Vector3(499.5497, 9.9175, 88.3089), 0.0)
				_mount_real_ipl_prop(inode, "club_exterior11", "res://assets/vc/props/club_exterior11.glb", Vector3(575.3843, 28.1392, 104.5386), 0.0)
				_mount_real_ipl_prop(inode, "club_exterior12", "res://assets/vc/props/club_exterior12.glb", Vector3(541.4019, 17.7842, 89.9218), 0.0)
			elif int_id == "int_mansion":
				var chand: Node3D = _mount_real_ipl_prop(inode, "man_f_chandelier", "res://assets/vc/props/man_f_chandelier.glb", Vector3(-378.3752, 30.5341, 593.9045), 0.0)
				if chand != null:
					var cl := OmniLight3D.new()
					cl.light_color = Color(1.0, 0.86, 0.62)
					cl.light_energy = 0.72
					cl.omni_range = 11.5
					cl.omni_attenuation = 1.65
					chand.add_child(cl)
			elif int_id == "int_stadint":
				_mount_real_ipl_prop(inode, "kick_start_banner01", "res://assets/vc/props/kick_start_banner01.glb", Vector3(-1396.5300, 301.3385, -1489.3682), 2.0 * atan2(0.7071067691, 0.7071067691))
				_mount_real_ipl_prop(inode, "destruct04", "res://assets/vc/props/destruct04.glb", Vector3(-1312.4565, 294.3034, -998.4628), 0.0)
			_register_chunk_timed_nodes("int_" + int_id, inode)

	for k_int: Variant in _interior_chunks.keys():
		var k_int_s: String = String(k_int)
		var in_nd: Node3D = _interior_chunks[k_int] as Node3D
		_set_chunk_active(in_nd, k_int_s == int_id)
		if k_int_s == int_id and k_int_s == "int_mall":
			_apply_dynamic_landmark_to_chunk("int_mall", in_nd)

	for k_ext: Variant in _loaded_chunks.keys():
		var ex_nd: Node3D = _loaded_chunks[k_ext] as Node3D
		_set_chunk_active(ex_nd, not hide_ext)

	if _hlod_root != null and is_instance_valid(_hlod_root):
		_hlod_root.visible = not hide_ext
	var ocean_n: Node3D = get_node_or_null("ViceBayOcean") as Node3D
	if ocean_n != null:
		ocean_n.visible = not hide_ext
	if _loaded_chunks.has("oceandn"):
		_apply_dynamic_landmark_to_chunk("oceandn", _loaded_chunks["oceandn"] as Node3D)
	if _loaded_chunks.has("haitin"):
		_apply_dynamic_landmark_to_chunk("haitin", _loaded_chunks["haitin"] as Node3D)
	if _loaded_chunks.has("downtows"):
		_apply_dynamic_landmark_to_chunk("downtows", _loaded_chunks["downtows"] as Node3D)


func _mount_real_ipl_prop(parent: Node3D, node_name: String, glb_path: String, local_pos: Vector3, yaw_rad: float) -> Node3D:
	if parent == null or not FileAccess.file_exists(ProjectSettings.globalize_path(glb_path)):
		return null
	var nd: Node3D = VCAssetLoader.load_gltf_node(glb_path, false)
	if nd == null:
		return null
	nd.name = node_name
	nd.position = local_pos
	nd.rotation.y = yaw_rad
	parent.add_child(nd)
	return nd


func _spawn_vc_interactive_props() -> void:
	_mount_world_occluders()
	_load_2dfx_table()
	_setup_lighthouse_and_ambient_aircraft()
	if _gameplay_director != null and is_instance_valid(_gameplay_director):
		return
	var dir_node: Node3D = WorldGameplayDirectorScript.new()
	if dir_node.has_method("setup"):
		dir_node.call("setup", self)
	add_child(dir_node)
	_gameplay_director = dir_node
	if dir_node.has_method("on_district_chunk_mounted"):
		for ck: Variant in _loaded_chunks.keys():
			dir_node.call("on_district_chunk_mounted", String(ck), _loaded_chunks[ck] as Node3D)


func _process(delta: float) -> void:
	_update_world_time_state(GameState.time_of_day, false)
	_update_traffic_signals_and_sky(delta)
	_tick_2dfx_streaming(delta)
	if not _boot_complete or GameState.frontend_active:
		return
	if not _hlod_pending.is_empty():
		var next_hlod: String = _hlod_pending.pop_front()
		_mount_hlod_chunk(next_hlod)

	# 1. 后台线程纯 CPU 解析完成后，在主线程瞬间生成场景节点并挂载预构建空间碰撞体
	if _async_task_id != -1 and WorkerThreadPool.is_task_completed(_async_task_id):
		WorkerThreadPool.wait_for_task_completion(_async_task_id)
		_async_task_id = -1
		if not _async_parsed.is_empty() and not _loaded_chunks.has(_async_chunk_name):
			var n: Node3D = VCAssetLoader.finalize_gltf_node(_async_parsed, true)
			if n != null:
				n.name = "District_" + _async_chunk_name
				n.position = Vector3(0.0, WORLD_Y_OFFSET, 0.0)
				add_child(n)
				var shapes: Array = _async_parsed.get("shapes", []) as Array
				VCAssetLoader.attach_district_collision(n, _async_chunk_name, shapes)
				_loaded_chunks[_async_chunk_name] = n
				_register_chunk_timed_nodes(_async_chunk_name, n)
				if _is_standalone_interior_active():
					_set_chunk_active(n, false)
				if _hlod_nodes.has(_async_chunk_name):
					(_hlod_nodes[_async_chunk_name] as Node3D).visible = false
		_async_parsed = {}
		_async_chunk_name = ""

	# 2. 按距离定期刷新待流式加载街区队列
	_stream_timer += delta
	if _stream_timer >= 0.45:
		_stream_timer = 0.0
		_update_chunk_streaming()

	# 3. 后台空闲时派发下一个街区至 WorkerThreadPool 异步解码 glTF/纹理与碰撞体
	if _async_task_id == -1 and not _stream_queue.is_empty():
		var next_meta: Dictionary = _stream_queue.pop_front()
		var nm: String = String(next_meta.get("name", ""))
		var path: String = String(next_meta.get("path", ""))
		if nm != "" and not _loaded_chunks.has(nm):
			_async_chunk_name = nm
			_async_parsed = {}
			var known_snap: Dictionary = VCAssetLoader.snapshot_known_normal_paths()
			_async_task_id = WorkerThreadPool.add_task(func() -> void:
				_async_parsed = VCAssetLoader.parse_gltf_async(path, nm, known_snap)
			)


func _exit_tree() -> void:
	if _async_task_id != -1:
		WorkerThreadPool.wait_for_task_completion(_async_task_id)
		_async_task_id = -1
	if _async_parsed.has("doc") and _async_parsed.has("state"):
		VCAssetLoader.discard_parsed_gltf(_async_parsed)
	for d_it: Dictionary in _boot_district_queue:
		if d_it.get("parsed", null) is Dictionary:
			VCAssetLoader.discard_parsed_gltf(d_it["parsed"] as Dictionary)
	_boot_district_queue.clear()
	for h_it: Dictionary in _boot_hlod_queue:
		if h_it.get("parsed", null) is Dictionary:
			VCAssetLoader.discard_parsed_gltf(h_it["parsed"] as Dictionary)
	_boot_hlod_queue.clear()
	_async_parsed.clear()
	_stream_queue.clear()
	_loaded_chunks.clear()
	_interior_chunks.clear()
	_timed_nodes_by_chunk.clear()
	_traffic_stops_by_chunk.clear()
	_ambient_planes.clear()
	_hlod_nodes.clear()


func _load_manifest() -> void:
	var abs_p: String = ProjectSettings.globalize_path(MANIFEST_PATH)
	if not FileAccess.file_exists(abs_p):
		return
	var txt: String = FileAccess.get_file_as_string(abs_p)
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return
	var data: Dictionary = parsed as Dictionary
	var raw_chunks: Variant = data.get("chunks", [])
	if raw_chunks is Array:
		for c: Variant in raw_chunks:
			if c is Dictionary:
				_chunks_meta.append(c as Dictionary)
	var raw_car: Variant = data.get("car_roads", [])
	if raw_car is Array:
		_car_roads = raw_car as Array
	var raw_ped: Variant = data.get("ped_paths", [])
	if raw_ped is Array:
		_ped_paths = raw_ped as Array


func _build_cutout_ocean_mesh() -> ArrayMesh:
	var xs := PackedFloat32Array([
		-3856.0, -3504.0, -3152.0, -2800.0
	])
	for ix: int in range(129):
		xs.append(-2448.0 + float(ix) * 32.0)
	xs.append_array(PackedFloat32Array([2000.0, 2352.0, 2704.0, 3056.0]))

	var zs := PackedFloat32Array([
		-3456.0, -3104.0, -2752.0, -2400.0
	])
	for iz: int in range(129):
		zs.append(-2048.0 + float(iz) * 32.0)
	zs.append_array(PackedFloat32Array([2400.0, 2752.0, 3104.0, 3456.0]))

	var nx: int = xs.size()
	var nz: int = zs.size()
	var total_v: int = nx * nz
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	verts.resize(total_v)
	norms.resize(total_v)
	uvs.resize(total_v)

	for zi: int in range(nz):
		var zv: float = zs[zi]
		var row_off: int = zi * nx
		for xi: int in range(nx):
			var xv: float = xs[xi]
			var vi: int = row_off + xi
			verts[vi] = Vector3(xv, 0.0, zv)
			norms[vi] = Vector3.UP
			uvs[vi] = Vector2((xv + 3856.0) / 6912.0, (zv + 3456.0) / 6912.0)

	var indices := PackedInt32Array()
	for zi: int in range(nz - 1):
		var mz: float = (zs[zi] + zs[zi + 1]) * 0.5
		var row0: int = zi * nx
		var row1: int = (zi + 1) * nx
		for xi: int in range(nx - 1):
			var mx: float = (xs[xi] + xs[xi + 1]) * 0.5
			if not GameState.has_water_cell_xz(mx, mz):
				continue
			var v00: int = row0 + xi
			var v10: int = v00 + 1
			var v01: int = row1 + xi
			var v11: int = v01 + 1
			indices.append(v00)
			indices.append(v11)
			indices.append(v10)
			indices.append(v00)
			indices.append(v01)
			indices.append(v11)

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


func _build_ocean_and_seabed(precomputed_arrays: Array = []) -> void:
	var water_root := Node3D.new()
	water_root.name = "ViceBayOcean"
	add_child(water_root)

	# 按海岸分块水体掩码生成挖空陆地底部的水面网格，消除建筑与街区地下的连续暗面水层
	var sea_mi := MeshInstance3D.new()
	if precomputed_arrays.size() == Mesh.ARRAY_MAX:
		var pre_mesh := ArrayMesh.new()
		pre_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, precomputed_arrays)
		sea_mi.mesh = pre_mesh
	else:
		sea_mi.mesh = _build_cutout_ocean_mesh()
	sea_mi.position = Vector3(0.0, GameState.WATER_SURFACE_Y, 0.0)
	var ocean_shader: Shader = load("res://shaders/ocean_water.gdshader") as Shader
	if ocean_shader != null:
		var smat := ShaderMaterial.new()
		smat.shader = ocean_shader
		var det_tex: Texture2D = VCAssetLoader.load_texture("res://assets/vc/fx/waterclear256.png")
		if det_tex != null:
			smat.set_shader_parameter("water_detail_tex", det_tex)
			smat.set_shader_parameter("has_detail_tex", true)
		smat.set_shader_parameter("wave_height", clampf(GameState.get_wave_amp_at(), 0.08, 0.45))
		sea_mi.material_override = smat
	else:
		var fallback := StandardMaterial3D.new()
		fallback.albedo_color = Color(0.05, 0.34, 0.48, 0.88)
		fallback.roughness = 0.14
		fallback.metallic = 0.12
		sea_mi.material_override = fallback
	sea_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_root.add_child(sea_mi)

	# 海底安全托底平面（防止落海载具穿透海床坠入虚空）
	var bed_body := StaticBody3D.new()
	bed_body.collision_layer = 1
	var bed_cs := CollisionShape3D.new()
	var bed_box := BoxShape3D.new()
	bed_box.size = Vector3(6800.0, 2.0, 6800.0)
	bed_cs.shape = bed_box
	bed_cs.position = Vector3(-400.0, -9.5, 0.0)
	bed_body.add_child(bed_cs)
	water_root.add_child(bed_body)


func _load_chunk_now(meta: Dictionary) -> void:
	var nm: String = String(meta.get("name", ""))
	if nm == "" or _loaded_chunks.has(nm):
		return
	var path: String = String(meta.get("path", ""))
	var node: Node3D = VCAssetLoader.load_gltf_node(path, false)
	if node == null:
		return
	node.name = "District_" + nm
	node.position = Vector3(0.0, WORLD_Y_OFFSET, 0.0)
	add_child(node)
	VCAssetLoader.attach_district_collision(node, nm)
	_loaded_chunks[nm] = node
	_register_chunk_timed_nodes(nm, node)
	if _is_standalone_interior_active():
		_set_chunk_active(node, false)
	if _hlod_nodes.has(nm):
		(_hlod_nodes[nm] as Node3D).visible = false


static func _compute_night_emission_factor(hour: float) -> float:
	var h: float = fposmod(hour, 24.0)
	if h >= 19.6 or h < 5.4:
		return 1.0
	if h >= 17.6 and h < 19.6:
		var t: float = (h - 17.6) / 2.0
		return t * t * (3.0 - 2.0 * t)
	if h >= 5.4 and h < 6.8:
		var t2: float = 1.0 - (h - 5.4) / 1.4
		return t2 * t2 * (3.0 - 2.0 * t2)
	return 0.0


static func _is_hour_in_schedule(cur_h: int, ton: int, toff: int) -> bool:
	if ton == toff:
		return true
	if ton < toff:
		return cur_h >= ton and cur_h < toff
	return cur_h >= ton or cur_h < toff


static func _tobj_stem_and_kind(raw_name: String) -> Array:
	var b: String = raw_name.to_lower()
	var us: int = b.rfind("_")
	if us > 0:
		var tail: String = b.substr(us + 1)
		if tail.is_valid_int():
			b = b.substr(0, us)
	for suf_pair: Array in [["day_dy", "dy"], ["ight_nt", "nt"], ["_dy", "dy"], ["_nt", "nt"], ["_day", "dy"], ["_night", "nt"]]:
		var suf: String = String(suf_pair[0])
		if b.ends_with(suf):
			return [b.substr(0, b.length() - suf.length()), String(suf_pair[1])]
	return ["", ""]


func _apply_timed_list_for_hour(arr: Array, cur_h: int) -> void:
	for item: Variant in arr:
		if item is Array:
			var tup: Array = item as Array
			var nd_t: Variant = tup[0]
			if not is_instance_valid(nd_t):
				continue
			var vis_t: bool = _is_hour_in_schedule(cur_h, int(tup[1]), int(tup[2]))
			if not vis_t and bool(tup[3]):
				vis_t = true
			(nd_t as Node3D).visible = vis_t
			continue
		if not is_instance_valid(item) or not (item is Node3D):
			continue
		var nd := item as Node3D
		var ton: int = int(nd.get_meta("time_on", 0))
		var toff: int = int(nd.get_meta("time_off", 24))
		var vis: bool = _is_hour_in_schedule(cur_h, ton, toff)
		if not vis and bool(nd.get_meta("tobj_keep_if_no_partner", false)):
			vis = true
		nd.visible = vis


func _register_chunk_timed_nodes(nm: String, root: Node3D) -> void:
	if root == null:
		return
	_attach_chunk_traffic_signals(nm, root)
	_apply_dynamic_landmark_to_chunk(nm, root)
	if root.has_meta("timed_nodes"):
		var arr_v: Variant = root.get_meta("timed_nodes")
		if arr_v is Array and not (arr_v as Array).is_empty():
			var arr: Array = arr_v as Array
			var nt_stems: Dictionary = {}
			for item: Variant in arr:
				if not is_instance_valid(item) or not (item is Node3D):
					continue
				var sk: Array = _tobj_stem_and_kind(String((item as Node3D).name))
				if String(sk[1]) == "nt" and String(sk[0]) != "":
					nt_stems[String(sk[0])] = true
			var cached_entries: Array = []
			for item2: Variant in arr:
				if not is_instance_valid(item2) or not (item2 is Node3D):
					continue
				var nd2 := item2 as Node3D
				var sk2: Array = _tobj_stem_and_kind(String(nd2.name))
				var keep_no_partner: bool = (String(sk2[1]) == "dy" and String(sk2[0]) != "" and not nt_stems.has(String(sk2[0])))
				if keep_no_partner:
					nd2.set_meta("tobj_keep_if_no_partner", true)
				cached_entries.append([nd2, int(nd2.get_meta("time_on", 0)), int(nd2.get_meta("time_off", 24)), keep_no_partner])
			_timed_nodes_by_chunk[nm] = cached_entries
			var cur_h: int = posmod(int(floor(GameState.time_of_day)), 24)
			_apply_timed_list_for_hour(cached_entries, cur_h)


func _attach_trimesh_body_recursive(holder: Node3D, body_name: String) -> StaticBody3D:
	var existing: StaticBody3D = holder.get_node_or_null(body_name) as StaticBody3D
	if existing != null:
		return existing
	var sb := StaticBody3D.new()
	sb.name = body_name
	sb.collision_layer = 1
	sb.collision_mask = 0
	var stack: Array[Node] = [holder]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			if mi.mesh != null:
				var cs := CollisionShape3D.new()
				cs.shape = mi.mesh.create_trimesh_shape()
				cs.transform = holder.global_transform.affine_inverse() * mi.global_transform if holder.is_inside_tree() else mi.transform
				sb.add_child(cs)
		for ch_n: Node in cur.get_children():
			if ch_n != sb:
				stack.append(ch_n)
	holder.add_child(sb)
	return sb


func _apply_dynamic_landmark_to_chunk(nm: String, root: Node3D) -> void:
	if root == null or not is_instance_valid(root):
		return
	if nm == "int_yacht":
		var yacht_departed: bool = GameState.completed_missions.has("all_hands_on_deck") and GameState.active_mission_id != "all_hands_on_deck"
		if yacht_departed:
			_set_chunk_active(root, false)
			if _hlod_nodes.has("int_yacht"):
				(_hlod_nodes["int_yacht"] as Node3D).visible = false
		elif not _is_standalone_interior_active():
			_set_chunk_active(root, true)
	elif nm == "haitin":
		var factory_destroyed: bool = GameState.completed_missions.has("trojan_voodoo") or bool(GameState.get_meta("haitian_factory_exploded", false))
		var in_kauf: bool = (GameState.active_interior_id == "int_kaufman")
		for ch: Node in root.get_children():
			if not (ch is Node3D):
				continue
			var cn: String = ch.name.to_lower()
			if cn.begins_with("hdrugfactoryint") or cn.begins_with("build1_"):
				(ch as Node3D).visible = not factory_destroyed
			elif cn.begins_with("hdrugfactorypol"):
				(ch as Node3D).visible = factory_destroyed
			elif cn.begins_with("haitaxidr"):
				(ch as Node3D).visible = not in_kauf
		var blown_nd: Node3D = root.get_node_or_null("DestroyedFactoryMesh") as Node3D
		if factory_destroyed:
			if blown_nd == null:
				var b_res: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/buildblown.glb", true)
				if b_res != null:
					b_res.name = "DestroyedFactoryMesh"
					b_res.position = Vector3(-1165.497, 17.582, -84.806)
					root.add_child(b_res)
			else:
				blown_nd.visible = true
		elif blown_nd != null:
			blown_nd.visible = false
	elif nm == "nbeachw":
		var site_demolished: bool = GameState.completed_missions.has("demolition_man")
		for ch2: Node in root.get_children():
			if not (ch2 is Node3D):
				continue
			var cn2: String = ch2.name.to_lower()
			if cn2.begins_with("bldngst2mesh"):
				(ch2 as Node3D).visible = not site_demolished
		var dam_existing: Node3D = root.get_node_or_null("DemolishedSiteMesh") as Node3D
		if site_demolished:
			if dam_existing == null:
				var dam_res: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/bldngst2_dam.glb", true)
				if dam_res != null:
					dam_res.name = "DemolishedSiteMesh"
					dam_res.position = Vector3(114.909, 7.631, 366.160)
					root.add_child(dam_res)
			else:
				dam_existing.visible = true
		elif dam_existing != null:
			dam_existing.visible = false
	elif nm == "starisl":
		for ch_s: Node in root.get_children():
			if ch_s is Node3D and ch_s.name.to_lower().begins_with("beachball"):
				(ch_s as Node3D).visible = false
	elif nm == "oceandn":
		var in_polhq: bool = (GameState.active_interior_id == "int_polhq")
		for ch3: Node in root.get_children():
			if not (ch3 is Node3D):
				continue
			var cn3: String = ch3.name.to_lower()
			if cn3.begins_with("cop_blackpoly") or cn3.begins_with("cop_entrance_fake") or cn3.begins_with("cop_hallway_fake") or cn3.begins_with("cop_pillar_fake"):
				(ch3 as Node3D).visible = not in_polhq
	elif nm == "downtows":
		var in_bar: bool = (GameState.active_interior_id == "int_bar")
		var gspot_done: bool = GameState.completed_missions.has("g_spotlight")
		for ch5: Node in root.get_children():
			if not (ch5 is Node3D):
				continue
			var cn5: String = ch5.name.to_lower()
			if cn5.begins_with("dwn_bikerbarfrnt"):
				(ch5 as Node3D).visible = not in_bar
			elif cn5.begins_with("dts_glassplane_a"):
				var gl_nd := ch5 as Node3D
				gl_nd.visible = not gspot_done
				if gl_nd is MeshInstance3D:
					var gl_mi := gl_nd as MeshInstance3D
					var gl_sb: StaticBody3D = gl_mi.get_node_or_null("GlassPlaneCol") as StaticBody3D
					if gl_sb == null and gl_mi.mesh != null:
						gl_sb = StaticBody3D.new()
						gl_sb.name = "GlassPlaneCol"
						gl_sb.collision_mask = 0
						var gl_cs := CollisionShape3D.new()
						gl_cs.shape = gl_mi.mesh.create_trimesh_shape()
						gl_sb.add_child(gl_cs)
						gl_mi.add_child(gl_sb)
					if gl_sb != null:
						gl_sb.collision_layer = 0 if gspot_done else 1
		var cur_h_dt: int = posmod(int(floor(GameState.time_of_day)), 24)
		var show_spot: bool = gspot_done and (cur_h_dt >= 19 or cur_h_dt < 6) and not _is_standalone_interior_active()
		var beam_nd: Node3D = root.get_node_or_null("GSpotlightBeam") as Node3D
		var proj_nd: Node3D = root.get_node_or_null("GSpotlightProj") as Node3D
		if gspot_done:
			if beam_nd == null:
				beam_nd = VCAssetLoader.load_gltf_node("res://assets/vc/props/dts_spotlight_beam.glb", true)
				if beam_nd != null:
					beam_nd.name = "GSpotlightBeam"
					beam_nd.position = Vector3(-324.797, 71.708, -991.184)
					root.add_child(beam_nd)
			if proj_nd == null:
				proj_nd = VCAssetLoader.load_gltf_node("res://assets/vc/props/dts_spotlight_proj.glb", true)
				if proj_nd != null:
					proj_nd.name = "GSpotlightProj"
					proj_nd.position = Vector3(-419.280, 140.660, -952.886)
					root.add_child(proj_nd)
		if beam_nd != null:
			beam_nd.visible = show_spot
		if proj_nd != null:
			proj_nd.visible = show_spot
	elif nm == "int_mall":
		var cafe_blown: bool = GameState.completed_missions.has("cop_land") or bool(GameState.get_meta("tarbrush_exploded", false))
		var mall_active: bool = (GameState.active_interior_id == "int_mall")
		var intact_nd: Node3D = root.get_node_or_null("TarbrushIntactMesh") as Node3D
		if intact_nd == null:
			intact_nd = VCAssetLoader.load_gltf_node("res://assets/vc/props/ml_tarbrush.glb", true)
			if intact_nd != null:
				intact_nd.name = "TarbrushIntactMesh"
				intact_nd.position = Vector3(468.882, 20.681, -1006.670)
				root.add_child(intact_nd)
				_attach_trimesh_body_recursive(intact_nd, "TarbrushCol")
		var dam_cafe_nd: Node3D = root.get_node_or_null("TarbrushDamagedMesh") as Node3D
		if dam_cafe_nd == null:
			dam_cafe_nd = VCAssetLoader.load_gltf_node("res://assets/vc/props/ml_tarbrushdamage.glb", true)
			if dam_cafe_nd != null:
				dam_cafe_nd.name = "TarbrushDamagedMesh"
				dam_cafe_nd.position = Vector3(468.882, 20.681, -1006.670)
				root.add_child(dam_cafe_nd)
				_attach_trimesh_body_recursive(dam_cafe_nd, "TarbrushDamCol")
		if intact_nd != null:
			intact_nd.visible = (not cafe_blown)
			var sb_i: StaticBody3D = intact_nd.get_node_or_null("TarbrushCol") as StaticBody3D
			if sb_i != null:
				sb_i.collision_layer = 1 if (mall_active and not cafe_blown) else 0
		if dam_cafe_nd != null:
			dam_cafe_nd.visible = cafe_blown
			var sb_d: StaticBody3D = dam_cafe_nd.get_node_or_null("TarbrushDamCol") as StaticBody3D
			if sb_d != null:
				sb_d.collision_layer = 1 if (mall_active and cafe_blown) else 0
		for mch: Node in root.get_children():
			if mch is Node3D:
				var mcn: String = mch.name.to_lower()
				if mcn.begins_with("sm_ml_tartable_") or mcn.begins_with("sm_mug_169"):
					(mch as Node3D).visible = not cafe_blown


func _sync_all_dynamic_landmarks(force: bool = false) -> void:
	var cur_h_sig: int = posmod(int(floor(GameState.time_of_day)), 24)
	var night_spot_sig: int = 1 if (cur_h_sig >= 19 or cur_h_sig < 6) else 0
	var sig: String = "%d|%d|%d|%s|%s|%d|%s|%d|%d" % [
		_loaded_chunks.size(),
		_interior_chunks.size(),
		GameState.completed_missions.size(),
		"|".join(GameState.completed_missions),
		GameState.active_mission_id,
		night_spot_sig,
		GameState.active_interior_id,
		1 if bool(GameState.get_meta("tarbrush_exploded", false)) else 0,
		1 if bool(GameState.get_meta("haitian_factory_exploded", false)) else 0,
	]
	if not force and sig == _last_landmark_sig:
		return
	_last_landmark_sig = sig
	for nm_k: Variant in _loaded_chunks.keys():
		var nm_s: String = String(nm_k)
		if nm_s in ["int_yacht", "haitin", "nbeachw", "oceandn", "downtows", "starisl"]:
			_apply_dynamic_landmark_to_chunk(nm_s, _loaded_chunks[nm_k] as Node3D)
	if _interior_chunks.has("int_mall"):
		_apply_dynamic_landmark_to_chunk("int_mall", _interior_chunks["int_mall"] as Node3D)
	if _hlod_nodes.has("haitin"):
		var h_haitin: Node3D = _hlod_nodes["haitin"] as Node3D
		var fac_blown: bool = GameState.completed_missions.has("trojan_voodoo") or bool(GameState.get_meta("haitian_factory_exploded", false))
		var h_blown: Node3D = h_haitin.get_node_or_null("HLODDestroyedFactory") as Node3D
		if fac_blown and h_blown == null:
			h_blown = VCAssetLoader.load_gltf_node("res://assets/vc/props/buildblown.glb", true)
			if h_blown != null:
				h_blown.name = "HLODDestroyedFactory"
				h_blown.position = Vector3(-1165.497, 17.582, -84.806)
				h_haitin.add_child(h_blown)
		if h_blown != null:
			h_blown.visible = fac_blown
	if GameState.completed_missions.has("all_hands_on_deck") and GameState.active_mission_id != "all_hands_on_deck":
		if _hlod_nodes.has("int_yacht"):
			(_hlod_nodes["int_yacht"] as Node3D).visible = false


func _update_world_time_state(hour: float, force_schedules: bool = false) -> void:
	VCAssetLoader.set_world_night_factor(_compute_night_emission_factor(hour))
	var cur_h: int = posmod(int(floor(hour)), 24)
	if not force_schedules and cur_h == _last_sched_hour_bucket:
		return
	_last_sched_hour_bucket = cur_h
	for ck: Variant in _timed_nodes_by_chunk.keys():
		var arr_v: Variant = _timed_nodes_by_chunk[ck]
		if arr_v is Array:
			_apply_timed_list_for_hour(arr_v as Array, cur_h)


func force_load_around(pos: Vector3, radius_extra: float = 550.0) -> void:
	var p2 := Vector2(pos.x, pos.z)
	for meta: Dictionary in _chunks_meta:
		var nm: String = String(meta.get("name", ""))
		if _loaded_chunks.has(nm):
			continue
		var c_arr: Array = meta.get("center", [0.0, 0.0, 0.0])
		var rad: float = float(meta.get("radius", 320.0))
		if p2.distance_to(Vector2(float(c_arr[0]), float(c_arr[2]))) - rad <= radius_extra:
			_load_chunk_now(meta)


func _update_chunk_streaming() -> void:
	var is_macos: bool = (OS.get_name() == "macOS")
	var dist_scale: float = clampf(float(GameState.user_settings.get("distance_scale", 1.0)), 0.65, 1.45)
	var load_dist: float = (STREAM_LOAD_DIST_MAC if is_macos else STREAM_LOAD_DIST_DESKTOP) * dist_scale
	var keep_dist: float = (STREAM_KEEP_DIST_MAC if is_macos else STREAM_KEEP_DIST_DESKTOP) * dist_scale
	var focus_pos: Vector3 = Vector3(244.0, 4.0, 1265.0)
	if GameState.cutscene_active and GameState.cutscene_stream_focus != Vector3.ZERO:
		focus_pos = GameState.cutscene_stream_focus
	elif GameState.cutscene_cam_active and GameState.cutscene_cam_pos != Vector3.ZERO:
		focus_pos = GameState.cutscene_cam_pos
	elif GameState.player != null and is_instance_valid(GameState.player):
		focus_pos = GameState.player.global_position
	var p2 := Vector2(focus_pos.x, focus_pos.z)

	for meta: Dictionary in _chunks_meta:
		var nm: String = String(meta.get("name", ""))
		var c_arr: Array = meta.get("center", [0.0, 0.0, 0.0])
		var rad: float = float(meta.get("radius", 320.0))
		var dist: float = p2.distance_to(Vector2(float(c_arr[0]), float(c_arr[2]))) - rad
		if dist <= load_dist:
			if not _loaded_chunks.has(nm):
				var queued: bool = false
				for q: Dictionary in _stream_queue:
					if String(q.get("name", "")) == nm:
						q["_dist"] = dist
						queued = true
						break
				if not queued:
					var m_copy: Dictionary = meta.duplicate()
					m_copy["_dist"] = dist
					_stream_queue.append(m_copy)
		elif dist > keep_dist and not (nm in PRELOAD_DISTRICTS):
			if _loaded_chunks.has(nm):
				var old_n: Node3D = _loaded_chunks[nm] as Node3D
				if old_n != null and is_instance_valid(old_n):
					old_n.queue_free()
				_loaded_chunks.erase(nm)
				_timed_nodes_by_chunk.erase(nm)
				_traffic_stops_by_chunk.erase(nm)
				if _hlod_nodes.has(nm):
					var hide_y_hlod: bool = (nm == "int_yacht" and GameState.completed_missions.has("all_hands_on_deck") and GameState.active_mission_id != "all_hands_on_deck")
					(_hlod_nodes[nm] as Node3D).visible = not hide_y_hlod

	if _stream_queue.size() > 1:
		_stream_queue.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float(a.get("_dist", 9999.0)) < float(b.get("_dist", 9999.0))
		)
	_sync_all_dynamic_landmarks()


func _register_vc_landmarks_and_roads() -> void:
	# 1. 注册全城军火店与五金店目录点位
	for st: Dictionary in PickupCatalog.STORE_LOCATIONS:
		GameState.shop_markers.append(st.duplicate(true))

	GameState.helipad_markers.clear()
	GameState.helipad_markers.append({"name": "海星岛维尔切蒂庄园停机坪", "pos": Vector3(-378.0, 22.0, 575.0)})
	GameState.helipad_markers.append({"name": "市中心海曼公寓楼顶停机坪", "pos": Vector3(-830.0, 48.0, -1310.0)})
	GameState.helipad_markers.append({"name": "埃斯科巴国际机场停机坪", "pos": Vector3(-1355.0, 5.5, 1294.0)})

	GameState.stunt_ramps.clear()
	for usj: Dictionary in WorldGameplayCatalog.UNIQUE_STUNT_JUMPS:
		var tk: Vector3 = usj["takeoff"] as Vector3
		var ext: Vector3 = usj["takeoff_ext"] as Vector3
		GameState.stunt_ramps.append({
			"id": int(usj["id"]),
			"pos": tk,
			"ext": ext,
			"cam": usj["cam"] as Vector3,
			"target": usj["target"] as Vector3,
			"radius": maxf(ext.x, ext.z) + 2.5,
		})


func get_car_roads() -> Array:
	return _car_roads


func get_ped_paths() -> Array:
	return _ped_paths


func get_car_generators() -> Array:
	return _car_generators


func _mount_world_occluders() -> void:
	if _occluder_root != null and is_instance_valid(_occluder_root):
		return
	var abs_p: String = ProjectSettings.globalize_path(OCCLUDERS_PATH)
	if not FileAccess.file_exists(abs_p):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(abs_p))
	if not (parsed is Dictionary):
		return
	var arr_v: Variant = (parsed as Dictionary).get("occluders", [])
	if not (arr_v is Array):
		return
	_occluder_root = Node3D.new()
	_occluder_root.name = "WorldOccluders"
	add_child(_occluder_root)
	for oc_raw: Variant in (arr_v as Array):
		if not (oc_raw is Dictionary):
			continue
		var od: Dictionary = oc_raw as Dictionary
		var pa: Array = od.get("p", []) as Array
		var sa: Array = od.get("s", []) as Array
		if pa.size() < 3 or sa.size() < 3:
			continue
		var oi := OccluderInstance3D.new()
		var box_oc := BoxOccluder3D.new()
		box_oc.size = Vector3(float(sa[0]), float(sa[1]), float(sa[2]))
		oi.occluder = box_oc
		oi.position = Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
		oi.rotation.y = float(od.get("yaw", 0.0))
		_occluder_root.add_child(oi)


func _load_2dfx_table() -> void:
	if not _fx_2dfx_cells.is_empty():
		return
	var abs_p: String = ProjectSettings.globalize_path(FX_2DFX_PATH)
	if not FileAccess.file_exists(abs_p):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(abs_p))
	if parsed is Dictionary:
		var d: Dictionary = parsed as Dictionary
		_fx_2dfx_cell_size = maxf(40.0, float(d.get("cell_size", 120.0)))
		_fx_2dfx_cells = d.get("cells", {}) as Dictionary
		_fx_2dfx_interiors = d.get("interiors", {}) as Dictionary
	_fx_corona_quad = QuadMesh.new()
	_fx_corona_quad.size = Vector2(1.0, 1.0)
	_fx_pool_quad = QuadMesh.new()
	_fx_pool_quad.size = Vector2(1.0, 1.0)


func _get_2dfx_corona_mat(tex_key: String, col_rgb: Array) -> StandardMaterial3D:
	var r8: int = clampi(int(col_rgb[0]) if col_rgb.size() > 0 else 255, 0, 255)
	var g8: int = clampi(int(col_rgb[1]) if col_rgb.size() > 1 else 230, 0, 255)
	var b8: int = clampi(int(col_rgb[2]) if col_rgb.size() > 2 else 190, 0, 255)
	var k: String = "%s_%d_%d_%d" % [tex_key, r8 >> 3, g8 >> 3, b8 >> 3]
	if _fx_corona_mats.has(k):
		return _fx_corona_mats[k] as StandardMaterial3D
	var tk: String = tex_key.to_lower()
	var tex_p: String = "res://assets/vc/fx/coronastar.png"
	if tk.contains("moon"):
		tex_p = "res://assets/vc/fx/coronamoon.png"
	elif tk.contains("ring"):
		tex_p = "res://assets/vc/fx/coronaringa.png"
	elif tk.contains("reflect"):
		tex_p = "res://assets/vc/fx/coronareflect.png"
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.no_depth_test = false
	mat.albedo_color = Color(float(r8) / 255.0, float(g8) / 255.0, float(b8) / 255.0, 0.78)
	var tx: Texture2D = VCAssetLoader.load_texture(tex_p, false)
	if tx != null:
		mat.albedo_texture = tx
	_fx_corona_mats[k] = mat
	return mat


func _get_2dfx_pool_mat(tex_key: String, col_rgb: Array) -> StandardMaterial3D:
	var r8: int = clampi(int(col_rgb[0]) if col_rgb.size() > 0 else 255, 0, 255)
	var g8: int = clampi(int(col_rgb[1]) if col_rgb.size() > 1 else 220, 0, 255)
	var b8: int = clampi(int(col_rgb[2]) if col_rgb.size() > 2 else 175, 0, 255)
	var k: String = "p_%s_%d_%d_%d" % [tex_key, r8 >> 3, g8 >> 3, b8 >> 3]
	if _fx_pool_mats.has(k):
		return _fx_pool_mats[k] as StandardMaterial3D
	var tk: String = tex_key.to_lower()
	var tex_p: String = "res://assets/vc/fx/shad_exp.png" if tk.contains("exp") else "res://assets/vc/fx/lamp_shad_64.png"
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color(float(r8) / 255.0, float(g8) / 255.0, float(b8) / 255.0, 0.34)
	var tx: Texture2D = VCAssetLoader.load_texture(tex_p, false)
	if tx != null:
		mat.albedo_texture = tx
	_fx_pool_mats[k] = mat
	return mat


func _populate_2dfx_bucket(bucket: Node3D, items: Array, is_interior: bool) -> void:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state if get_world_3d() != null else null
	for raw_it: Variant in items:
		if not (raw_it is Dictionary):
			continue
		var rec: Dictionary = raw_it as Dictionary
		var ft: int = int(rec.get("t", -1))
		var pa: Array = rec.get("p", []) as Array
		if pa.size() < 3:
			continue
		var wp := Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
		var col_a: Array = rec.get("c", [255, 230, 190]) as Array
		if ft == 0:
			var sz: float = clampf(float(rec.get("sz", 0.7)) * 1.35, 0.25, 3.6)
			var dist_end: float = clampf(float(rec.get("dist", 95.0)), 36.0, 190.0)
			var flag_v: int = int(rec.get("flag", 1))
			# flag 1 = LOS_CHECK / NIGHT_ONLY street & building lights; interior lights stay active
			var night_only: bool = (not is_interior) and ((flag_v & 2) == 0 or float(rec.get("range", 0.0)) >= 4.0)
			var holder := Node3D.new()
			holder.position = wp
			bucket.add_child(holder)
			var c_mi := MeshInstance3D.new()
			c_mi.mesh = _fx_corona_quad
			c_mi.set_meta("base_sz", sz)
			c_mi.scale = Vector3(sz, sz, sz)
			c_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			c_mi.visibility_range_end = dist_end
			c_mi.material_override = _get_2dfx_corona_mat(String(rec.get("ctex", "coronastar")), col_a)
			holder.add_child(c_mi)
			var ssz: float = float(rec.get("ssz", 0.0))
			var stex: String = String(rec.get("stex", ""))
			if ssz > 0.6 and stex != "" and stex != "none" and space != null:
				var rq := PhysicsRayQueryParameters3D.create(wp + Vector3(0.0, 0.2, 0.0), wp + Vector3(0.0, -11.5, 0.0), 1)
				var rh: Dictionary = space.intersect_ray(rq)
				if not rh.is_empty():
					var gp: Vector3 = rh["position"]
					var pool := MeshInstance3D.new()
					pool.mesh = _fx_pool_quad
					var psz: float = clampf(ssz * 1.35, 1.5, 11.0)
					pool.scale = Vector3(psz, psz, psz)
					pool.rotation.x = -PI * 0.5
					pool.position = Vector3(0.0, gp.y - wp.y + 0.045, 0.0)
					pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					pool.visibility_range_end = minf(dist_end, 95.0)
					pool.material_override = _get_2dfx_pool_mat(stex, col_a)
					holder.add_child(pool)
			if night_only:
				_fx_night_lights.append(holder)
		elif ft == 1:
			var pt_idx: int = int(rec.get("pt", 0))
			var pcfg: Dictionary = ParticleCatalog.get_by_2dfx_particle_type(pt_idx)
			var cp := CPUParticles3D.new()
			cp.position = wp
			cp.amount = 14
			var da: Array = rec.get("d", [0.0, 1.0, 0.0]) as Array
			var dv := Vector3(float(da[0]), maxf(0.15, float(da[1])), float(da[2]))
			ParticleCatalog.apply_to_cpu_particles(cp, pcfg, col_a, float(rec.get("sc", -1.0)), dv, GameState.rain_intensity)
			bucket.add_child(cp)
		elif ft == 3:
			_active_ped_attractors.append({
				"pos": wp,
				"kind": int(rec.get("at", 1)),
				"yaw": float(rec.get("yaw", 0.0)),
				"cell": bucket.name,
			})
		elif ft == 4:
			var gl := MeshInstance3D.new()
			gl.mesh = _fx_corona_quad
			gl.position = wp
			gl.scale = Vector3(1.65, 1.65, 1.65)
			gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			gl.visibility_range_end = 135.0
			gl.material_override = _get_2dfx_corona_mat("coronastar", [255, 250, 225])
			bucket.add_child(gl)
			_fx_day_glares.append(gl)


func _tick_2dfx_streaming(delta: float) -> void:
	if _fx_2dfx_cells.is_empty():
		return
	_fx_2dfx_timer -= delta
	if _fx_2dfx_timer > 0.0:
		return
	_fx_2dfx_timer = 0.55

	var cur_int: String = GameState.active_interior_id
	var is_night: bool = _compute_night_emission_factor(GameState.time_of_day) > 0.22
	var is_sunny_day: bool = (not is_night) and GameState.rain_intensity < 0.15 and GameState.weather_mode in ["SUNNY", "EXTRASUNNY"]

	if _occluder_root != null and is_instance_valid(_occluder_root):
		_occluder_root.visible = not _is_standalone_interior_active()

	if cur_int != _active_2dfx_int_id:
		if _active_2dfx_int_root != null and is_instance_valid(_active_2dfx_int_root):
			var rm_nm: String = _active_2dfx_int_root.name
			_active_ped_attractors = _active_ped_attractors.filter(func(d: Dictionary) -> bool: return String(d.get("cell", "")) != rm_nm)
			_active_2dfx_int_root.queue_free()
		_active_2dfx_int_root = null
		_active_2dfx_int_id = cur_int
		if cur_int != "" and _fx_2dfx_interiors.has(cur_int):
			_active_2dfx_int_root = Node3D.new()
			_active_2dfx_int_root.name = "FX2D_Int_" + cur_int
			add_child(_active_2dfx_int_root)
			_populate_2dfx_bucket(_active_2dfx_int_root, _fx_2dfx_interiors[cur_int] as Array, true)

	if _is_standalone_interior_active():
		for ck_old: Variant in _active_2dfx_cells.keys():
			var ob: Node3D = _active_2dfx_cells[ck_old] as Node3D
			if ob != null and is_instance_valid(ob):
				ob.visible = false
		return

	var focus: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else Vector3(244.0, 4.0, 1265.0)
	var cx: int = int(floor(focus.x / _fx_2dfx_cell_size))
	var cz: int = int(floor(focus.z / _fx_2dfx_cell_size))
	var wanted: Dictionary = {}
	for dx: int in range(-1, 2):
		for dz: int in range(-1, 2):
			var ck: String = "%d,%d" % [cx + dx, cz + dz]
			wanted[ck] = true
			if _active_2dfx_cells.has(ck):
				var eb: Node3D = _active_2dfx_cells[ck] as Node3D
				if eb != null and is_instance_valid(eb):
					eb.visible = true
			elif _fx_2dfx_cells.has(ck):
				var nb := Node3D.new()
				nb.name = "FX2D_" + ck
				add_child(nb)
				_populate_2dfx_bucket(nb, _fx_2dfx_cells[ck] as Array, false)
				_active_2dfx_cells[ck] = nb

	for ex_k: Variant in _active_2dfx_cells.keys().duplicate():
		var ks: String = String(ex_k)
		if not wanted.has(ks):
			var old_n: Node3D = _active_2dfx_cells[ks] as Node3D
			if old_n != null and is_instance_valid(old_n):
				var bnm: String = old_n.name
				_active_ped_attractors = _active_ped_attractors.filter(func(d: Dictionary) -> bool: return String(d.get("cell", "")) != bnm)
				old_n.queue_free()
			_active_2dfx_cells.erase(ks)

	var tc_spr_sz: float = clampf(GameState.timecyc_sprite_size / 1.5, 0.55, 1.85)
	var tc_spr_br: float = clampf(GameState.timecyc_sprite_brightness, 0.35, 2.0)
	var tc_lg: float = clampf(GameState.timecyc_light_on_ground, 0.35, 1.8)
	var tc_light_sh: float = clampf(GameState.timecyc_light_shadow, 0.25, 1.35)
	var tc_pole_sh: float = clampf(GameState.timecyc_pole_shadow, 0.25, 1.35)
	for cm_v: Variant in _fx_corona_mats.values():
		var cm: StandardMaterial3D = cm_v as StandardMaterial3D
		if cm != null:
			var cc: Color = cm.albedo_color
			cc.a = clampf(0.68 * tc_spr_br, 0.22, 0.96)
			cm.albedo_color = cc
	for pm_v: Variant in _fx_pool_mats.values():
		var pm: StandardMaterial3D = pm_v as StandardMaterial3D
		if pm != null:
			var pc2: Color = pm.albedo_color
			pc2.a = clampf(0.32 * tc_lg * lerpf(0.65, 1.25, clampf(tc_light_sh, 0.0, 1.0)), 0.10, 0.68)
			pm.albedo_color = pc2
	var nw: int = 0
	for i: int in range(_fx_night_lights.size()):
		var nl: Node3D = _fx_night_lights[i]
		if nl != null and is_instance_valid(nl):
			nl.visible = is_night
			if is_night and nl.get_child_count() > 0:
				var c0: Node3D = nl.get_child(0) as Node3D
				if c0 != null and c0.has_meta("base_sz"):
					var bsz: float = float(c0.get_meta("base_sz")) * tc_spr_sz
					c0.scale = Vector3(bsz, bsz, bsz)
				if nl.get_child_count() > 1:
					var pool_n: Node3D = nl.get_child(1) as Node3D
					if pool_n != null:
						if not pool_n.has_meta("base_pool_sz"):
							pool_n.set_meta("base_pool_sz", pool_n.scale.x)
						var bps: float = float(pool_n.get_meta("base_pool_sz")) * lerpf(0.84, 1.16, clampf(tc_pole_sh, 0.0, 1.0))
						pool_n.scale = Vector3(bps, bps, bps)
			_fx_night_lights[nw] = nl
			nw += 1
	if nw < _fx_night_lights.size():
		_fx_night_lights.resize(nw)

	var gw: int = 0
	for j: int in range(_fx_day_glares.size()):
		var gl_n: Node3D = _fx_day_glares[j]
		if gl_n != null and is_instance_valid(gl_n):
			gl_n.visible = is_sunny_day
			if is_sunny_day:
				var gsz: float = 1.65 * tc_spr_sz * clampf(0.75 + GameState.timecyc_sun_corona.get_luminance() * 0.6, 0.75, 1.5)
				gl_n.scale = Vector3(gsz, gsz, gsz)
			_fx_day_glares[gw] = gl_n
			gw += 1
	if gw < _fx_day_glares.size():
		_fx_day_glares.resize(gw)


func find_nearby_ped_attractor(pos: Vector3, max_radius: float = 11.0) -> Dictionary:
	var best: Dictionary = {}
	var best_d2: float = max_radius * max_radius
	for at: Dictionary in _active_ped_attractors:
		var ap: Vector3 = at["pos"] as Vector3
		if absf(ap.y - pos.y) > 2.4:
			continue
		var d2: float = (ap.x - pos.x) * (ap.x - pos.x) + (ap.z - pos.z) * (ap.z - pos.z)
		if d2 < best_d2:
			best_d2 = d2
			best = at
	return best


func _load_nav_graph() -> void:
	var abs_p: String = ProjectSettings.globalize_path(NAV_GRAPH_PATH)
	if not FileAccess.file_exists(abs_p):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(abs_p))
	if not (parsed is Dictionary):
		return
	var d: Dictionary = parsed as Dictionary
	var cn: Variant = d.get("car_nodes", [])
	if cn is Array:
		_car_nodes = cn as Array
	var pn: Variant = d.get("ped_nodes", [])
	if pn is Array:
		_ped_nodes = pn as Array
	var cg: Variant = d.get("car_generators", [])
	if cg is Array:
		_car_generators = cg as Array

	_car_grid.clear()
	for i: int in range(_car_nodes.size()):
		var p: Array = (_car_nodes[i] as Dictionary)["p"] as Array
		var cell := Vector2i(int(floor(float(p[0]) / NAV_GRID_CELL)), int(floor(float(p[2]) / NAV_GRID_CELL)))
		if not _car_grid.has(cell):
			_car_grid[cell] = PackedInt32Array([i])
		else:
			var arr: PackedInt32Array = _car_grid[cell]
			arr.append(i)
			_car_grid[cell] = arr

	_ped_grid.clear()
	for j: int in range(_ped_nodes.size()):
		var pp: Array = (_ped_nodes[j] as Dictionary)["p"] as Array
		var pcell := Vector2i(int(floor(float(pp[0]) / NAV_GRID_CELL)), int(floor(float(pp[2]) / NAV_GRID_CELL)))
		if not _ped_grid.has(pcell):
			_ped_grid[pcell] = PackedInt32Array([j])
		else:
			var parr: PackedInt32Array = _ped_grid[pcell]
			parr.append(j)
			_ped_grid[pcell] = parr


func get_car_node_pos(nid: int) -> Vector3:
	if nid < 0 or nid >= _car_nodes.size():
		return Vector3.ZERO
	var p: Array = (_car_nodes[nid] as Dictionary)["p"] as Array
	return Vector3(float(p[0]), float(p[1]), float(p[2]))


func get_car_node_speed_limit(nid: int) -> float:
	if nid < 0 or nid >= _car_nodes.size():
		return 14.5
	var spd_code: int = int((_car_nodes[nid] as Dictionary).get("spd", 1))
	match spd_code:
		0:
			return 12.2
		1:
			return 16.5
		2:
			return 22.0
		_:
			return 15.5


func get_ped_node_pos(nid: int) -> Vector3:
	if nid < 0 or nid >= _ped_nodes.size():
		return Vector3.ZERO
	var p: Array = (_ped_nodes[nid] as Dictionary)["p"] as Array
	return Vector3(float(p[0]), float(p[1]), float(p[2]))


func is_car_node_drivable(nid: int) -> bool:
	if nid < 0 or nid >= _car_nodes.size():
		return false
	return (int((_car_nodes[nid] as Dictionary).get("flg", 0)) & 3) == 0


func compute_lane_world_pos(from_pos: Vector3, to_pos: Vector3, lane_idx: int, lanes_fwd: int, median_half: float, opp_lanes: int = 1) -> Vector3:
	var dir_v := Vector3(to_pos.x - from_pos.x, 0.0, to_pos.z - from_pos.z)
	if dir_v.length_squared() < 0.001:
		return from_pos
	dir_v = dir_v.normalized()
	var right_v := Vector3(-dir_v.z, 0.0, dir_v.x)
	var eff_lanes: int = maxi(1, lanes_fwd)
	var clamped_lane: int = clampi(lane_idx, 0, eff_lanes - 1)
	if opp_lanes <= 0 and median_half <= 0.05:
		var ow_off: float = (float(clamped_lane) - 0.5 * float(eff_lanes - 1)) * 3.85
		return from_pos + right_v * ow_off
	var lat_off: float = median_half + 2.35 + float(clamped_lane) * 3.85
	return from_pos + right_v * lat_off


func pick_next_car_link(cur_nid: int, prev_nid: int, cur_lane: int = 0) -> Dictionary:
	if cur_nid < 0 or cur_nid >= _car_nodes.size():
		return {}
	var adj: Array = (_car_nodes[cur_nid] as Dictionary).get("a", []) as Array
	if adj.is_empty():
		return {}
	var street_cands: Array = []
	var fallback_cands: Array = []
	var rev_cands: Array = []
	for link_raw: Variant in adj:
		var lk: Array = link_raw as Array
		var fwd_l: int = int(lk[1])
		if fwd_l <= 0:
			continue
		var nxt_id: int = int(lk[0])
		if nxt_id == prev_nid:
			rev_cands.append(lk)
			continue
		if is_car_node_drivable(nxt_id):
			street_cands.append(lk)
		else:
			fallback_cands.append(lk)
	var cands: Array = street_cands
	if cands.is_empty():
		cands = fallback_cands if not fallback_cands.is_empty() else rev_cands
	if cands.is_empty():
		return {}
	var chosen: Array = cands[randi() % cands.size()] as Array
	var next_id: int = int(chosen[0])
	var lanes_f: int = maxi(1, int(chosen[1]))
	var med_h: float = float(chosen[2])
	var is_cr: int = int(chosen[3])
	var opp_l: int = int(chosen[4]) if chosen.size() > 4 else 1
	return {
		"next_id": next_id,
		"lanes": lanes_f,
		"median": med_h,
		"cross": is_cr,
		"opp_lanes": opp_l,
		"lane_idx": clampi(cur_lane, 0, lanes_f - 1),
	}


func pick_next_car_link_toward(cur_nid: int, prev_nid: int, target_pos: Vector3, cur_lane: int = 0) -> Dictionary:
	if cur_nid < 0 or cur_nid >= _car_nodes.size():
		return {}
	var adj: Array = (_car_nodes[cur_nid] as Dictionary).get("a", []) as Array
	if adj.is_empty():
		return {}
	var street_cands: Array = []
	var fallback_cands: Array = []
	var rev_cands: Array = []
	for link_raw: Variant in adj:
		var lk: Array = link_raw as Array
		if int(lk[1]) <= 0:
			continue
		var nxt_id: int = int(lk[0])
		if nxt_id == prev_nid:
			rev_cands.append(lk)
			continue
		if is_car_node_drivable(nxt_id):
			street_cands.append(lk)
		else:
			fallback_cands.append(lk)
	var cands: Array = street_cands
	if cands.is_empty():
		cands = fallback_cands if not fallback_cands.is_empty() else rev_cands
	if cands.is_empty():
		return {}
	var best_lk: Array = cands[0] as Array
	var best_cost: float = 1e12
	for cand_raw: Variant in cands:
		var lk: Array = cand_raw as Array
		var w: int = int(lk[0])
		var pw: Vector3 = get_car_node_pos(w)
		var d1: float = Vector2(pw.x - target_pos.x, pw.z - target_pos.z).length() + absf(pw.y - target_pos.y) * 3.0
		var best_d2: float = d1
		if w >= 0 and w < _car_nodes.size():
			var adj2: Array = (_car_nodes[w] as Dictionary).get("a", []) as Array
			var found_hop2: bool = false
			for lk2_raw: Variant in adj2:
				var lk2: Array = lk2_raw as Array
				if int(lk2[1]) <= 0 or int(lk2[0]) == cur_nid:
					continue
				var w2: int = int(lk2[0])
				if street_cands.size() > 0 and not is_car_node_drivable(w2):
					continue
				var pw2: Vector3 = get_car_node_pos(w2)
				var d2: float = Vector2(pw2.x - target_pos.x, pw2.z - target_pos.z).length() + absf(pw2.y - target_pos.y) * 3.0
				if not found_hop2 or d2 < best_d2:
					best_d2 = d2
					found_hop2 = true
		var cost: float = d1 * 0.35 + best_d2 * 0.65
		if cost < best_cost:
			best_cost = cost
			best_lk = lk
	var lanes_f: int = maxi(1, int(best_lk[1]))
	var opp_l: int = int(best_lk[4]) if best_lk.size() > 4 else 1
	return {
		"next_id": int(best_lk[0]),
		"lanes": lanes_f,
		"median": float(best_lk[2]),
		"cross": int(best_lk[3]),
		"opp_lanes": opp_l,
		"lane_idx": clampi(cur_lane, 0, lanes_f - 1),
	}


func is_on_car_road(pos: Vector3, max_dist: float = 17.5) -> bool:
	if _car_nodes.is_empty():
		return false
	var cx: int = int(floor(pos.x / NAV_GRID_CELL))
	var cz: int = int(floor(pos.z / NAV_GRID_CELL))
	var max_d2: float = max_dist * max_dist
	for dx: int in range(-1, 2):
		for dz: int in range(-1, 2):
			var cell := Vector2i(cx + dx, cz + dz)
			if not _car_grid.has(cell):
				continue
			var ids: PackedInt32Array = _car_grid[cell]
			for u: int in ids:
				var pu: Vector3 = get_car_node_pos(u)
				if absf(pu.y - pos.y) > 8.5:
					continue
				var ddx: float = pu.x - pos.x
				var ddz: float = pu.z - pos.z
				if ddx * ddx + ddz * ddz <= max_d2:
					return true
				var adj: Array = (_car_nodes[u] as Dictionary).get("a", []) as Array
				for lk_raw: Variant in adj:
					var lk: Array = lk_raw as Array
					var w: int = int(lk[0])
					if w <= u:
						continue
					var pw: Vector3 = get_car_node_pos(w)
					var vx: float = pw.x - pu.x
					var vz: float = pw.z - pu.z
					var len2: float = vx * vx + vz * vz
					if len2 < 0.25:
						continue
					var t: float = clampf(((pos.x - pu.x) * vx + (pos.z - pu.z) * vz) / len2, 0.0, 1.0)
					var px: float = pu.x + vx * t
					var pz: float = pu.z + vz * t
					var py: float = lerpf(pu.y, pw.y, t)
					if absf(py - pos.y) <= 8.5 and ((pos.x - px) * (pos.x - px) + (pos.z - pz) * (pos.z - pz)) <= max_d2:
						return true
	return false


func snap_vehicle_to_car_graph(pos: Vector3, fwd_dir: Vector3, allow_disabled: bool = false) -> Dictionary:
	if _car_nodes.is_empty():
		return {}
	var cx: int = int(floor(pos.x / NAV_GRID_CELL))
	var cz: int = int(floor(pos.z / NAV_GRID_CELL))
	var best_u: int = -1
	var best_lk: Array = []
	var best_score: float = 1e9
	for dx: int in range(-2, 3):
		for dz: int in range(-2, 3):
			var cell := Vector2i(cx + dx, cz + dz)
			if not _car_grid.has(cell):
				continue
			var ids: PackedInt32Array = _car_grid[cell]
			for u: int in ids:
				if not allow_disabled and not is_car_node_drivable(u):
					continue
				var pu: Vector3 = get_car_node_pos(u)
				var d2d: float = Vector2(pu.x - pos.x, pu.z - pos.z).length()
				if d2d > 140.0 or absf(pu.y - pos.y) > 12.0:
					continue
				var adj: Array = (_car_nodes[u] as Dictionary).get("a", []) as Array
				for lk_raw: Variant in adj:
					var lk: Array = lk_raw as Array
					if int(lk[1]) <= 0:
						continue
					var w: int = int(lk[0])
					if not allow_disabled and not is_car_node_drivable(w):
						continue
					var pw: Vector3 = get_car_node_pos(w)
					var seg_dir := Vector3(pw.x - pu.x, 0.0, pw.z - pu.z)
					if seg_dir.length_squared() < 0.25:
						continue
					seg_dir = seg_dir.normalized()
					var align: float = seg_dir.dot(fwd_dir)
					var closest: Vector3 = Geometry3D.get_closest_point_to_segment(
						Vector3(pos.x, 0.0, pos.z),
						Vector3(pu.x, 0.0, pu.z),
						Vector3(pw.x, 0.0, pw.z)
					)
					var seg_d: float = closest.distance_to(Vector3(pos.x, 0.0, pos.z))
					var score: float = seg_d - align * 14.0
					if score < best_score:
						best_score = score
						best_u = u
						best_lk = lk
	if best_u < 0 or best_lk.is_empty():
		return {}
	var lanes_f: int = maxi(1, int(best_lk[1]))
	var med_h: float = float(best_lk[2])
	var opp_l: int = int(best_lk[4]) if best_lk.size() > 4 else 1
	var pu_b: Vector3 = get_car_node_pos(best_u)
	var pw_b: Vector3 = get_car_node_pos(int(best_lk[0]))
	var best_lane: int = 0
	var best_lane_d: float = 1e9
	for li: int in range(lanes_f):
		var lp: Vector3 = compute_lane_world_pos(pu_b, pw_b, li, lanes_f, med_h, opp_l)
		var lpw: Vector3 = compute_lane_world_pos(pw_b, pw_b + (pw_b - pu_b), li, lanes_f, med_h, opp_l)
		var c_lp: Vector3 = Geometry3D.get_closest_point_to_segment(
			Vector3(pos.x, 0.0, pos.z),
			Vector3(lp.x, 0.0, lp.z),
			Vector3(lpw.x, 0.0, lpw.z)
		)
		var ld: float = c_lp.distance_to(Vector3(pos.x, 0.0, pos.z))
		if ld < best_lane_d:
			best_lane_d = ld
			best_lane = li
	return {
		"cur_id": best_u,
		"next_id": int(best_lk[0]),
		"lanes": lanes_f,
		"median": med_h,
		"cross": int(best_lk[3]),
		"opp_lanes": opp_l,
		"lane_idx": best_lane,
	}


func pick_next_ped_node(cur_nid: int, prev_nid: int) -> Dictionary:
	if cur_nid < 0 or cur_nid >= _ped_nodes.size():
		return {}
	var adj: Array = (_ped_nodes[cur_nid] as Dictionary).get("a", []) as Array
	if adj.is_empty():
		return {}
	var cands: Array = []
	for lk_raw: Variant in adj:
		var lk: Array = lk_raw as Array
		if int(lk[0]) != prev_nid:
			cands.append(lk)
	if cands.is_empty():
		cands = adj
	var chosen: Array = cands[randi() % cands.size()] as Array
	return {"next_id": int(chosen[0]), "cross": int(chosen[1])}


func snap_ped_to_graph(pos: Vector3) -> Dictionary:
	if _ped_nodes.is_empty():
		return {}
	var cx: int = int(floor(pos.x / NAV_GRID_CELL))
	var cz: int = int(floor(pos.z / NAV_GRID_CELL))
	var best_u: int = -1
	var best_d: float = 1e9
	for dx: int in range(-2, 3):
		for dz: int in range(-2, 3):
			var cell := Vector2i(cx + dx, cz + dz)
			if not _ped_grid.has(cell):
				continue
			var ids: PackedInt32Array = _ped_grid[cell]
			for u: int in ids:
				var nd: Dictionary = _ped_nodes[u] as Dictionary
				if (nd.get("a", []) as Array).is_empty():
					continue
				var pu: Vector3 = get_ped_node_pos(u)
				var d: float = Vector2(pu.x - pos.x, pu.z - pos.z).length() + absf(pu.y - pos.y) * 2.5
				if d < best_d:
					best_d = d
					best_u = u
	if best_u < 0:
		return {}
	var nxt: Dictionary = pick_next_ped_node(best_u, -1)
	if nxt.is_empty():
		return {}
	return {"cur_id": best_u, "next_id": int(nxt["next_id"]), "cross": int(nxt["cross"])}


func sample_road_spawn_near(center: Vector3, min_r: float = 55.0, max_r: float = 185.0) -> Dictionary:
	if not _car_nodes.is_empty():
		var cands: Array[Dictionary] = []
		var c2 := Vector2(center.x, center.z)
		var r_cells: int = int(ceil(max_r / NAV_GRID_CELL))
		var cx: int = int(floor(center.x / NAV_GRID_CELL))
		var cz: int = int(floor(center.z / NAV_GRID_CELL))
		for dx: int in range(-r_cells, r_cells + 1):
			for dz: int in range(-r_cells, r_cells + 1):
				var cell := Vector2i(cx + dx, cz + dz)
				if not _car_grid.has(cell):
					continue
				var ids: PackedInt32Array = _car_grid[cell]
				for u: int in ids:
					if not is_car_node_drivable(u):
						continue
					var nd: Dictionary = _car_nodes[u] as Dictionary
					var n_rate: float = float(nd.get("rate", 1.0))
					if n_rate <= 0.05:
						continue
					if n_rate < 0.95 and randf() > clampf(n_rate * 1.15, 0.20, 1.0):
						continue
					var pu: Vector3 = get_car_node_pos(u)
					var d: float = c2.distance_to(Vector2(pu.x, pu.z))
					if d < min_r or d > max_r or absf(pu.y - center.y) > 22.0:
						continue
					var adj: Array = nd.get("a", []) as Array
					for lk_raw: Variant in adj:
						var lk: Array = lk_raw as Array
						var raw_lanes: int = int(lk[1])
						if raw_lanes <= 0:
							continue
						var w: int = int(lk[0])
						if not is_car_node_drivable(w):
							continue
						var lanes_f: int = maxi(1, raw_lanes)
						var med_h: float = float(lk[2])
						var opp_l: int = int(lk[4]) if lk.size() > 4 else 1
						var pw: Vector3 = get_car_node_pos(w)
						var seg_v := Vector3(pw.x - pu.x, 0.0, pw.z - pu.z)
						var seg_len: float = seg_v.length()
						if seg_len < 6.0:
							continue
						var lane_i: int = randi() % lanes_f
						var t_along: float = randf_range(0.18, 0.68)
						var base_pt: Vector3 = pu.lerp(pw, t_along)
						var lane_pt: Vector3 = compute_lane_world_pos(base_pt, base_pt + seg_v, lane_i, lanes_f, med_h, opp_l)
						var yaw: float = atan2(-seg_v.x, -seg_v.z)
						cands.append({
							"pos": lane_pt + Vector3(0.0, 0.22, 0.0),
							"yaw": yaw,
							"cur_id": u,
							"next_id": w,
							"lanes": lanes_f,
							"median": med_h,
							"cross": int(lk[3]),
							"opp_lanes": opp_l,
							"lane_idx": lane_i,
						})
		if not cands.is_empty():
			return cands[randi() % cands.size()]

	var best_list: Array[Dictionary] = []
	var c2_fb := Vector2(center.x, center.z)
	for seg_raw: Variant in _car_roads:
		if not (seg_raw is Array):
			continue
		var seg: Array = seg_raw as Array
		if seg.size() < 2:
			continue
		for i: int in range(seg.size() - 1):
			var a: Array = seg[i]
			var b: Array = seg[i + 1]
			var p0 := Vector3(float(a[0]), float(a[1]) + WORLD_Y_OFFSET, float(a[2]))
			var p1 := Vector3(float(b[0]), float(b[1]) + WORLD_Y_OFFSET, float(b[2]))
			var d: float = c2_fb.distance_to(Vector2(p0.x, p0.z))
			if d >= min_r and d <= max_r:
				var dir_v := Vector3(p1.x - p0.x, 0.0, p1.z - p0.z)
				if dir_v.length_squared() > 1.0:
					var yaw: float = atan2(-dir_v.x, -dir_v.z)
					best_list.append({"pos": p0 + Vector3(0.0, 0.35, 0.0), "yaw": yaw})
	if best_list.is_empty():
		return {}
	return best_list[randi() % best_list.size()]


func sample_ped_spawn_near(center: Vector3, min_r: float = 22.0, max_r: float = 115.0) -> Dictionary:
	if not _ped_nodes.is_empty():
		var cands: Array[Dictionary] = []
		var c2 := Vector2(center.x, center.z)
		var r_cells: int = int(ceil(max_r / NAV_GRID_CELL))
		var cx: int = int(floor(center.x / NAV_GRID_CELL))
		var cz: int = int(floor(center.z / NAV_GRID_CELL))
		for dx: int in range(-r_cells, r_cells + 1):
			for dz: int in range(-r_cells, r_cells + 1):
				var cell := Vector2i(cx + dx, cz + dz)
				if not _ped_grid.has(cell):
					continue
				var ids: PackedInt32Array = _ped_grid[cell]
				for u: int in ids:
					var nd: Dictionary = _ped_nodes[u] as Dictionary
					if float(nd.get("rate", 1.0)) <= 0.05:
						continue
					var adj: Array = nd.get("a", []) as Array
					if adj.is_empty():
						continue
					var pu: Vector3 = get_ped_node_pos(u)
					var d: float = c2.distance_to(Vector2(pu.x, pu.z))
					if d < min_r or d > max_r or absf(pu.y - center.y) > 16.0:
						continue
					# 绝不在斑马线过街连线上直接刷人，只在标准人行道/海滨步道段刷出
					var sw_links: Array = []
					for lk_raw: Variant in adj:
						var lk: Array = lk_raw as Array
						if int(lk[1]) == 0:
							sw_links.append(lk)
					if sw_links.is_empty():
						continue
					var chosen_lk: Array = sw_links[randi() % sw_links.size()] as Array
					var w: int = int(chosen_lk[0])
					var pw: Vector3 = get_ped_node_pos(w)
					var spawn_p: Vector3 = pu.lerp(pw, randf_range(0.15, 0.75)) + Vector3(0.0, 0.14, 0.0)
					cands.append({
						"pos": spawn_p,
						"cur_id": u,
						"next_id": w,
						"cross": 0,
					})
		if not cands.is_empty():
			return cands[randi() % cands.size()]

	var fb_cands: Array[Vector3] = []
	var c2_fb := Vector2(center.x, center.z)
	for seg_raw: Variant in _ped_paths:
		if not (seg_raw is Array):
			continue
		var seg: Array = seg_raw as Array
		for pt_raw: Variant in seg:
			if not (pt_raw is Array):
				continue
			var pt: Array = pt_raw as Array
			var p := Vector3(float(pt[0]), float(pt[1]) + WORLD_Y_OFFSET + 0.15, float(pt[2]))
			var d: float = c2_fb.distance_to(Vector2(p.x, p.z))
			if d >= min_r and d <= max_r:
				fb_cands.append(p)
	if fb_cands.is_empty():
		return {}
	return {"pos": fb_cands[randi() % fb_cands.size()], "cur_id": -1, "next_id": -1, "cross": 0}


func find_safe_surface_pos(pos: Vector3, prefer_road: bool = false) -> Vector3:
	force_load_around(pos, 140.0)
	var w3d: World3D = get_world_3d()
	if w3d == null:
		return Vector3(pos.x, maxf(pos.y, 4.5), pos.z)
	var space: PhysicsDirectSpaceState3D = w3d.direct_space_state

	# 1. 先检查当前水平位置是否存在有效室外地面且头顶净空通畅（排除空心建筑外壳）
	var direct_q := PhysicsRayQueryParameters3D.create(
		Vector3(pos.x, 12.0, pos.z),
		Vector3(pos.x, -1.2, pos.z),
		1
	)
	var direct_hit: Dictionary = space.intersect_ray(direct_q)
	if not direct_hit.is_empty():
		var dn: Vector3 = direct_hit["normal"]
		var dy: float = float(direct_hit["position"].y)
		if dn.y >= 0.72 and dy >= -0.10:
			var ceil_q := PhysicsRayQueryParameters3D.create(
				Vector3(pos.x, dy + 0.25, pos.z),
				Vector3(pos.x, dy + 2.1, pos.z),
				1
			)
			var roof_shell_q := PhysicsRayQueryParameters3D.create(
				Vector3(pos.x, 38.0, pos.z),
				Vector3(pos.x, dy + 2.2, pos.z),
				1
			)
			if space.intersect_ray(ceil_q).is_empty() and space.intersect_ray(roof_shell_q).is_empty():
				return Vector3(pos.x, dy + 0.12, pos.z)

	# 2. 若当前位于空心建筑内部或无地面区域，吸附至最近且具备实体碰撞地面的人行道或道路节点
	var c2 := Vector2(pos.x, pos.z)
	var cx: int = int(floor(pos.x / NAV_GRID_CELL))
	var cz: int = int(floor(pos.z / NAV_GRID_CELL))
	var cand_pts: Array[Vector3] = []

	var use_car_first: Array = [true, false] if prefer_road else [false, true]
	for is_car_raw: Variant in use_car_first:
		var is_car: bool = bool(is_car_raw)
		var grid_ref: Dictionary = _car_grid if is_car else _ped_grid
		for dx: int in range(-2, 3):
			for dz: int in range(-2, 3):
				var cell := Vector2i(cx + dx, cz + dz)
				if not grid_ref.has(cell):
					continue
				var ids: PackedInt32Array = grid_ref[cell]
				for nid: int in ids:
					var np: Vector3 = get_car_node_pos(nid) if is_car else get_ped_node_pos(nid)
					if c2.distance_to(Vector2(np.x, np.z)) <= 160.0:
						cand_pts.append(np)
		if not cand_pts.is_empty():
			cand_pts.sort_custom(func(a: Vector3, b: Vector3) -> bool:
				return c2.distance_squared_to(Vector2(a.x, a.z)) < c2.distance_squared_to(Vector2(b.x, b.z))
			)
			var check_lim: int = mini(cand_pts.size(), 48)
			for ci: int in range(check_lim):
				var cp: Vector3 = cand_pts[ci]
				var nq := PhysicsRayQueryParameters3D.create(
					Vector3(cp.x, cp.y + 2.5, cp.z),
					Vector3(cp.x, cp.y - 3.2, cp.z),
					1
				)
				var nhit: Dictionary = space.intersect_ray(nq)
				if nhit.is_empty():
					continue
				var nn: Vector3 = nhit["normal"]
				var ny: float = float(nhit["position"].y)
				if nn.y < 0.72 or ny < -0.10:
					continue
				var hq := PhysicsRayQueryParameters3D.create(
					Vector3(cp.x, ny + 0.25, cp.z),
					Vector3(cp.x, ny + 1.95, cp.z),
					1
				)
				if space.intersect_ray(hq).is_empty():
					return Vector3(cp.x, ny + 0.14, cp.z)
			cand_pts.clear()

	return GameState.NEW_GAME_SPAWN_POS


const M_TRAFFIC1_OFFSETS: Dictionary = {
	"r": [Vector3(-1.430, 2.582, -0.841), Vector3(-7.306, 2.585, -1.734)],
	"y": [Vector3(-1.021, 2.582, -0.850), Vector3(-6.891, 2.585, -1.714)],
	"g": [Vector3(-0.617, 2.589, -0.824), Vector3(-6.488, 2.585, -1.708)],
}

const M_TRAFFIC2_OFFSETS: Dictionary = {
	"r": [Vector3(1.105, 3.005, 0.385), Vector3(-11.087, 3.030, -0.797)],
	"y": [Vector3(1.123, 2.530, 0.385), Vector3(-11.065, 2.511, -0.797)],
	"g": [Vector3(1.151, 2.052, 0.386), Vector3(-11.068, 2.047, -0.797)],
}


func _ensure_traffic_light_resources() -> void:
	if _tl_quad_mesh != null:
		return
	_tl_quad_mesh = QuadMesh.new()
	_tl_quad_mesh.size = Vector2(0.54, 0.54)

	var sz: int = 32
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half: float = float(sz - 1) * 0.5
	for py: int in range(sz):
		for px: int in range(sz):
			var dx: float = (float(px) - half) / half
			var dy: float = (float(py) - half) / half
			var r: float = sqrt(dx * dx + dy * dy)
			var core: float = clampf(1.0 - r * 2.2, 0.0, 1.0)
			var halo: float = pow(clampf(1.0 - r, 0.0, 1.0), 2.1)
			var a: float = clampf(core * 0.95 + halo * 0.65, 0.0, 1.0)
			img.set_pixel(px, py, Color(1.0, 1.0, 1.0, a))
	var glow_tex := ImageTexture.create_from_image(img)

	for grp: String in ["ns", "ew"]:
		for col_k: String in ["r", "y", "g"]:
			var mat := StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			mat.albedo_texture = glow_tex
			mat.albedo_color = Color(0.0, 0.0, 0.0, 0.0)
			_tl_mats[grp + "_" + col_k] = mat


func _attach_chunk_traffic_signals(nm: String, root: Node3D) -> void:
	_ensure_traffic_light_resources()
	var stops: Array[Dictionary] = []
	for child: Node in root.get_children():
		if not (child is Node3D):
			continue
		var c3 := child as Node3D
		var low: String = c3.name.to_lower()
		var is_t1: bool = low.begins_with("mtraffic1_")
		var is_t2: bool = (not is_t1) and low.begins_with("mtraffic2_")
		if not is_t1 and not is_t2:
			continue
		var z_axis: Vector3 = c3.transform.basis.z
		var is_ns: bool = (absf(z_axis.z) >= absf(z_axis.x))
		var grp: String = "ns" if is_ns else "ew"
		var offs: Dictionary = M_TRAFFIC1_OFFSETS if is_t1 else M_TRAFFIC2_OFFSETS
		for col_k: String in ["r", "y", "g"]:
			var mat: StandardMaterial3D = _tl_mats[grp + "_" + col_k] as StandardMaterial3D
			for lpos: Vector3 in (offs[col_k] as Array):
				var bulb := MeshInstance3D.new()
				bulb.mesh = _tl_quad_mesh
				bulb.material_override = mat
				bulb.position = lpos
				bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				bulb.visibility_range_end = 185.0
				c3.add_child(bulb)
		var arm_mid_local := Vector3(-4.2, 0.0, -1.2) if is_t1 else Vector3(-5.0, 0.0, -0.2)
		var stop_world: Vector3 = c3.transform * arm_mid_local + Vector3(0.0, WORLD_Y_OFFSET, 0.0)
		var ctrl_axis := Vector3(z_axis.x, 0.0, z_axis.z).normalized()
		if ctrl_axis.length_squared() > 0.25:
			stops.append({"pos": stop_world, "axis": ctrl_axis, "ns": is_ns})
	if not stops.is_empty():
		_traffic_stops_by_chunk[nm] = stops
	if _gameplay_director != null and is_instance_valid(_gameplay_director) and _gameplay_director.has_method("on_district_chunk_mounted"):
		_gameplay_director.call("on_district_chunk_mounted", nm, root)


func _get_signal_phase_states() -> Dictionary:
	if GameState.all_green_lights_cheat:
		return {"ns": 2, "ew": 2} # 2 = green, 1 = amber, 0 = red
	var cyc: float = maxf(12.0, GameState.TRAFFIC_CYCLE_SEC)
	var half: float = cyc * 0.5
	var t: float = fposmod(GameState.traffic_clock, cyc)
	var ns_state: int = 0
	var ew_state: int = 0
	if t < half - 2.6:
		ns_state = 2
		ew_state = 0
	elif t < half - 0.5:
		ns_state = 1
		ew_state = 0
	elif t < half:
		ns_state = 0
		ew_state = 0
	elif t < cyc - 2.6:
		ns_state = 0
		ew_state = 2
	elif t < cyc - 0.5:
		ns_state = 0
		ew_state = 1
	else:
		ns_state = 0
		ew_state = 0
	return {"ns": ns_state, "ew": ew_state}


func get_red_light_stop_distance(veh_pos: Vector3, veh_fwd: Vector3) -> float:
	if GameState.all_green_lights_cheat or _traffic_stops_by_chunk.is_empty():
		return -1.0
	var phases: Dictionary = _get_signal_phase_states()
	var best_d: float = 999.0
	for ck: Variant in _traffic_stops_by_chunk.keys():
		var arr: Array = _traffic_stops_by_chunk[ck] as Array
		for st: Dictionary in arr:
			var is_ns: bool = bool(st["ns"])
			var st_code: int = int(phases["ns" if is_ns else "ew"])
			if st_code == 2:
				continue
			var sp: Vector3 = st["pos"] as Vector3
			var to_s := Vector3(sp.x - veh_pos.x, 0.0, sp.z - veh_pos.z)
			if absf(sp.y - veh_pos.y) > 7.5 or to_s.length_squared() > 360.0:
				continue
			var axis: Vector3 = st["axis"] as Vector3
			if absf(veh_fwd.dot(axis)) < 0.72:
				continue
			var ahead: float = to_s.dot(veh_fwd)
			var lat: float = absf(to_s.x * veh_fwd.z - to_s.z * veh_fwd.x)
			if ahead >= 1.4 and ahead <= 19.5 and lat <= 8.6:
				if ahead < best_d:
					best_d = ahead
	return best_d if best_d < 900.0 else -1.0


func _setup_lighthouse_and_ambient_aircraft() -> void:
	if _lighthouse_pivot != null:
		return
	# 1. 大洋海滩灯塔夜间旋转双光束 (474.34, 54.09, 1717.67)
	_lighthouse_pivot = Node3D.new()
	_lighthouse_pivot.name = "OceanBeachLighthouseBeam"
	_lighthouse_pivot.position = Vector3(474.34, 54.09, 1717.67)
	add_child(_lighthouse_pivot)

	_lighthouse_cone_mat = StandardMaterial3D.new()
	_lighthouse_cone_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lighthouse_cone_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_lighthouse_cone_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_lighthouse_cone_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_lighthouse_cone_mat.no_depth_test = false
	_lighthouse_cone_mat.albedo_color = Color(1.0, 0.94, 0.76, 0.11)

	var cone_mesh := CylinderMesh.new()
	cone_mesh.top_radius = 0.42
	cone_mesh.bottom_radius = 11.5
	cone_mesh.height = 96.0
	cone_mesh.radial_segments = 14
	cone_mesh.cap_top = false
	cone_mesh.cap_bottom = false

	for side_sgn: float in [1.0, -1.0]:
		var cone_mi := MeshInstance3D.new()
		cone_mi.mesh = cone_mesh
		cone_mi.material_override = _lighthouse_cone_mat
		cone_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cone_mi.rotation.x = side_sgn * PI * 0.5
		cone_mi.position = Vector3(0.0, -2.4, side_sgn * 48.5)
		cone_mi.visibility_range_end = 1800.0
		_lighthouse_pivot.add_child(cone_mi)

	_lighthouse_spot_a = SpotLight3D.new()
	_lighthouse_spot_a.light_color = Color(1.0, 0.95, 0.80)
	_lighthouse_spot_a.light_energy = 7.5
	_lighthouse_spot_a.spot_range = 175.0
	_lighthouse_spot_a.spot_angle = 18.0
	_lighthouse_spot_a.shadow_enabled = false
	_lighthouse_pivot.add_child(_lighthouse_spot_a)

	_lighthouse_spot_b = SpotLight3D.new()
	_lighthouse_spot_b.light_color = Color(1.0, 0.95, 0.80)
	_lighthouse_spot_b.light_energy = 7.5
	_lighthouse_spot_b.spot_range = 175.0
	_lighthouse_spot_b.spot_angle = 18.0
	_lighthouse_spot_b.rotation.y = PI
	_lighthouse_spot_b.shadow_enabled = false
	_lighthouse_pivot.add_child(_lighthouse_spot_b)

	# 2. 城市上空巡航客机与海滩拖曳横幅轻型飞机 (vc_flight_paths.json)
	var fp_abs: String = ProjectSettings.globalize_path("res://scripts/data/vc_flight_paths.json")
	if not FileAccess.file_exists(fp_abs):
		return
	var fp_parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(fp_abs))
	if not (fp_parsed is Dictionary):
		return
	var fp_dict: Dictionary = fp_parsed as Dictionary
	var sky_root := Node3D.new()
	sky_root.name = "AmbientSkyAircraft"
	add_child(sky_root)

	var configs: Array[Dictionary] = [
		{"key": "airtrain_airport", "glb": "res://assets/vc/vehicles/airtrain.glb", "speed": 52.0, "phase": 0.0, "banner": false},
		{"key": "deaddodo_banner", "glb": "res://assets/vc/vehicles/deaddodo.glb", "speed": 26.0, "phase": 0.35, "banner": true},
		{"key": "airtrain_city", "glb": "res://assets/vc/vehicles/airtrain.glb", "speed": 56.0, "phase": 0.62, "banner": false},
	]
	for cfg: Dictionary in configs:
		var raw_pts: Variant = fp_dict.get(String(cfg["key"]), [])
		if not (raw_pts is Array) or (raw_pts as Array).size() < 4:
			continue
		var pts := PackedVector3Array()
		for p_v: Variant in (raw_pts as Array):
			if p_v is Array and (p_v as Array).size() >= 3:
				var pa: Array = p_v as Array
				pts.append(Vector3(float(pa[0]), float(pa[1]), float(pa[2])))
		if pts.size() < 4:
			continue
		var plane_node: Node3D = VCAssetLoader.load_gltf_node(String(cfg["glb"]), true)
		if plane_node == null:
			continue
		var holder := Node3D.new()
		holder.name = "Sky_" + String(cfg["key"])
		holder.add_child(plane_node)
		if bool(cfg["banner"]):
			var banner_mi := MeshInstance3D.new()
			var bq := QuadMesh.new()
			bq.size = Vector2(14.5, 2.2)
			banner_mi.mesh = bq
			var bmat := StandardMaterial3D.new()
			bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
			bmat.albedo_color = Color(0.98, 0.30, 0.62)
			banner_mi.material_override = bmat
			banner_mi.rotation.y = PI * 0.5
			banner_mi.position = Vector3(0.0, 0.2, 14.5)
			banner_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			holder.add_child(banner_mi)
		sky_root.add_child(holder)

		var cum_len := PackedFloat32Array()
		cum_len.resize(pts.size())
		cum_len[0] = 0.0
		var tot_l: float = 0.0
		for i: int in range(1, pts.size()):
			tot_l += pts[i - 1].distance_to(pts[i])
			cum_len[i] = tot_l
		_ambient_planes.append({
			"node": holder,
			"pts": pts,
			"cum": cum_len,
			"total_len": maxf(1.0, tot_l),
			"dist": tot_l * float(cfg["phase"]),
			"speed": float(cfg["speed"]),
		})


func _update_traffic_signals_and_sky(delta: float) -> void:
	if not _tl_mats.is_empty():
		var phases: Dictionary = _get_signal_phase_states()
		var night_boost: float = lerpf(0.86, 1.0, _compute_night_emission_factor(GameState.time_of_day))
		for grp: String in ["ns", "ew"]:
			var st: int = int(phases[grp])
			(_tl_mats[grp + "_r"] as StandardMaterial3D).albedo_color = Color(1.0, 0.16, 0.12, 0.95 * night_boost) if st == 0 else Color(0.0, 0.0, 0.0, 0.0)
			(_tl_mats[grp + "_y"] as StandardMaterial3D).albedo_color = Color(1.0, 0.76, 0.12, 0.95 * night_boost) if st == 1 else Color(0.0, 0.0, 0.0, 0.0)
			(_tl_mats[grp + "_g"] as StandardMaterial3D).albedo_color = Color(0.14, 1.0, 0.36, 0.95 * night_boost) if st == 2 else Color(0.0, 0.0, 0.0, 0.0)

	if _lighthouse_pivot != null:
		var nf: float = _compute_night_emission_factor(GameState.time_of_day)
		var beam_on: bool = (nf > 0.08 and GameState.active_interior_id == "")
		_lighthouse_pivot.visible = beam_on
		if beam_on:
			_lighthouse_pivot.rotation.y = fposmod(_lighthouse_pivot.rotation.y + delta * 0.78, TAU)
			if _lighthouse_cone_mat != null:
				_lighthouse_cone_mat.albedo_color = Color(1.0, 0.94, 0.76, 0.12 * nf)
			if _lighthouse_spot_a != null:
				_lighthouse_spot_a.light_energy = 7.8 * nf
			if _lighthouse_spot_b != null:
				_lighthouse_spot_b.light_energy = 7.8 * nf

	var sky_vis: bool = (GameState.active_interior_id == "")
	for pl_d: Dictionary in _ambient_planes:
		var holder: Node3D = pl_d["node"] as Node3D
		if holder == null or not is_instance_valid(holder):
			continue
		holder.visible = sky_vis
		if not sky_vis:
			continue
		var tot_l: float = float(pl_d["total_len"])
		var d_cur: float = fposmod(float(pl_d["dist"]) + float(pl_d["speed"]) * delta, tot_l)
		pl_d["dist"] = d_cur
		var pts: PackedVector3Array = pl_d["pts"] as PackedVector3Array
		var cum: PackedFloat32Array = pl_d["cum"] as PackedFloat32Array
		var lo: int = 0
		var hi: int = cum.size() - 1
		while lo + 1 < hi:
			var mid: int = (lo + hi) >> 1
			if cum[mid] <= d_cur:
				lo = mid
			else:
				hi = mid
		var seg_l: float = maxf(0.01, cum[lo + 1] - cum[lo])
		var frac: float = clampf((d_cur - cum[lo]) / seg_l, 0.0, 1.0)
		var p_now: Vector3 = pts[lo].lerp(pts[lo + 1], frac)
		var p_fwd: Vector3 = pts[(lo + 1) % pts.size()]
		holder.global_position = p_now
		var dir: Vector3 = p_fwd - p_now
		if dir.length_squared() > 0.04:
			holder.look_at(p_now + dir.normalized(), Vector3.UP)



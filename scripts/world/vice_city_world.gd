extends Node3D
class_name ViceCityWorld
## 全岛开放世界流式加载器（22 大街区、全岛路网、远景天际线与大西洋海面）

const MANIFEST_PATH: String = "res://scripts/data/vc_world_manifest.json"
const NAV_GRAPH_PATH: String = "res://scripts/data/vc_nav_graph.json"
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
var _interior_chunks: Dictionary = {} # int_id -> Node3D
var _gameplay_director: Node3D = null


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
	GameState.road_segments.clear()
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
	var hnode: Node3D = VCAssetLoader.load_gltf_node(hpath, false, true)
	if hnode == null:
		return
	hnode.name = "HLOD_" + nm
	hnode.position = Vector3(0.0, WORLD_Y_OFFSET, 0.0)
	hnode.visible = not _loaded_chunks.has(nm)
	_hlod_root.add_child(hnode)
	_hlod_nodes[nm] = hnode


func _set_chunk_active(root: Node3D, active: bool) -> void:
	if root == null or not is_instance_valid(root):
		return
	root.visible = active
	for ch: Node in root.get_children():
		if ch is StaticBody3D:
			(ch as StaticBody3D).collision_layer = 1 if active else 0


func _is_standalone_interior_active() -> bool:
	return GameState.active_interior_id != "" and WorldGameplayCatalog.INTERIOR_CHUNKS.has(GameState.active_interior_id)


func set_active_interior(int_id: String) -> void:
	GameState.active_interior_id = int_id
	var standalone: bool = (int_id != "" and WorldGameplayCatalog.INTERIOR_CHUNKS.has(int_id))
	if standalone and not _interior_chunks.has(int_id):
		var ipath: String = String(WorldGameplayCatalog.INTERIOR_CHUNKS[int_id])
		var inode: Node3D = VCAssetLoader.load_gltf_node(ipath, false)
		if inode != null:
			inode.name = "Interior_" + int_id
			inode.position = Vector3(0.0, WORLD_Y_OFFSET, 0.0)
			add_child(inode)
			VCAssetLoader.attach_district_collision(inode, int_id)
			_interior_chunks[int_id] = inode

	for k_int: Variant in _interior_chunks.keys():
		var in_nd: Node3D = _interior_chunks[k_int] as Node3D
		_set_chunk_active(in_nd, standalone and String(k_int) == int_id)

	for k_ext: Variant in _loaded_chunks.keys():
		var ex_nd: Node3D = _loaded_chunks[k_ext] as Node3D
		_set_chunk_active(ex_nd, not standalone)

	if _hlod_root != null and is_instance_valid(_hlod_root):
		_hlod_root.visible = not standalone
	var ocean_n: Node3D = get_node_or_null("ViceBayOcean") as Node3D
	if ocean_n != null:
		ocean_n.visible = not standalone


func _spawn_vc_interactive_props() -> void:
	if _gameplay_director != null and is_instance_valid(_gameplay_director):
		return
	var dir_node: Node3D = WorldGameplayDirectorScript.new()
	if dir_node.has_method("setup"):
		dir_node.call("setup", self)
	add_child(dir_node)
	_gameplay_director = dir_node


func _process(delta: float) -> void:
	_update_world_time_state(GameState.time_of_day, false)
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


func _apply_timed_list_for_hour(arr: Array, cur_h: int) -> void:
	for item: Variant in arr:
		if not is_instance_valid(item) or not (item is Node3D):
			continue
		var nd := item as Node3D
		var ton: int = int(nd.get_meta("time_on", 0))
		var toff: int = int(nd.get_meta("time_off", 24))
		nd.visible = _is_hour_in_schedule(cur_h, ton, toff)


func _register_chunk_timed_nodes(nm: String, root: Node3D) -> void:
	if root == null or not root.has_meta("timed_nodes"):
		return
	var arr_v: Variant = root.get_meta("timed_nodes")
	if not (arr_v is Array) or (arr_v as Array).is_empty():
		return
	var arr: Array = arr_v as Array
	_timed_nodes_by_chunk[nm] = arr
	var cur_h: int = posmod(int(floor(GameState.time_of_day)), 24)
	_apply_timed_list_for_hour(arr, cur_h)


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
				if _hlod_nodes.has(nm):
					(_hlod_nodes[nm] as Node3D).visible = true

	if _stream_queue.size() > 1:
		_stream_queue.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float(a.get("_dist", 9999.0)) < float(b.get("_dist", 9999.0))
		)


func _register_vc_landmarks_and_roads() -> void:
	# 1. 将 709 段罪恶都市机动车道写入全局路网（供雷达绘制与 AI 交通寻路）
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
			if p0.distance_to(p1) > 1.5 and p0.distance_to(p1) < 180.0:
				GameState.road_segments.append({"a": Vector2(p0.x, p0.z), "b": Vector2(p1.x, p1.z)})

	# 2. 注册全城军火店、五金店、喷漆房与街边餐厅坐标
	var shops: Array[Dictionary] = []
	for st: Dictionary in PickupCatalog.STORE_LOCATIONS:
		shops.append(st.duplicate(true))
	var extra_shops: Array[Dictionary] = [
		{"id": "pay_n_spray_beach", "name": "海滩区 Pay 'n' Spray 喷漆行", "pos": Vector3(-3.8, 6.0, 1265.8), "radius": 6.4, "cost": 100, "color": Color(0.22, 0.94, 0.96)},
		{"id": "pay_n_spray_vp", "name": "罪恶角 Pay 'n' Spray 喷漆行", "pos": Vector3(319.0, 6.0, -441.3), "radius": 6.4, "cost": 100, "color": Color(0.22, 0.94, 0.96)},
		{"id": "pay_n_spray_lh", "name": "小海地 Pay 'n' Spray 喷漆行", "pos": Vector3(-876.2, 6.0, 105.5), "radius": 6.4, "cost": 100, "color": Color(0.22, 0.94, 0.96)},
		{"id": "pay_n_spray_docks", "name": "罪恶港 Pay 'n' Spray 喷漆行", "pos": Vector3(-903.0, 6.0, 1261.1), "radius": 6.4, "cost": 100, "color": Color(0.22, 0.94, 0.96)},
		{"id": "convenience_247", "name": "罪恶角 Well Stacked 披萨店", "pos": Vector3(419.8, 4.8, -88.3), "radius": 5.0, "cost": 45, "color": Color(0.98, 0.36, 0.24)},
		{"id": "convenience_lh", "name": "小海地 Well Stacked 披萨店", "pos": Vector3(-1045.5, 5.2, -82.5), "radius": 5.0, "cost": 45, "color": Color(0.98, 0.36, 0.24)},
		{"id": "convenience_dt", "name": "市中心 Well Stacked 披萨店", "pos": Vector3(-900.4, 5.2, -797.5), "radius": 5.0, "cost": 45, "color": Color(0.98, 0.36, 0.24)},
	]
	for esh: Dictionary in extra_shops:
		shops.append(esh)
	for sh: Dictionary in shops:
		GameState.shop_markers.append(sh)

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


extends Node3D
class_name CityBuilder
## 开放世界根容器：挂载 22 街区与独立室内流式场景系统


func _ready() -> void:
	GameState.city_root = self
	GameState.road_segments.clear()
	GameState.building_footprints.clear()
	GameState.shop_markers.clear()
	GameState.helipad_markers.clear()
	GameState.stunt_ramps.clear()
	GameState.interior_buildings.clear()

	if FileAccess.file_exists(ProjectSettings.globalize_path(ViceCityWorld.MANIFEST_PATH)):
		var vc_world := ViceCityWorld.new()
		vc_world.name = "RealViceCityWorld"
		add_child(vc_world)

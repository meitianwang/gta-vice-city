extends Node3D
class_name PayNSprayGarage
## 修车喷漆行准入校验工具

const SERVICE_COST: int = 100


static func is_vehicle_eligible(veh: VehicleActor) -> bool:
	if veh == null or not is_instance_valid(veh):
		return false
	if veh.domain != "land" or veh.is_destroyed:
		return false
	# 执勤执法车、救护消防车、军用卡车/坦克与大型巴士不可进喷漆行（便衣警车 Vice Cheetah 允许重喷）
	if veh.vehicle_type in [
		"police", "vcpd_cruiser", "enforcer", "swat_van",
		"fbi_rancher", "fbi_washington", "ambulance", "fire_truck",
		"barracks_ol", "rhino_tank", "bus", "coach",
	]:
		return false
	return true

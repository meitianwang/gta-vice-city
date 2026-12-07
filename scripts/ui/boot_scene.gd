extends Control
## 启动引导场景：普通启动进入片头动画与主菜单流程；命令行自测或实机截图模式直接进入开放世界主场景


func _ready() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.0, 0.0, 0.0, 1.0)
	add_child(bg)

	if GameState.is_direct_gameplay_cli():
		var fe: Node = get_node_or_null("/root/FrontendMenu")
		if fe != null and fe.has_method("hide_all"):
			fe.call("hide_all")
		get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")
		return

	var fe_boot: Node = get_node_or_null("/root/FrontendMenu")
	if fe_boot != null and fe_boot.has_method("start_post_launch_sequence"):
		fe_boot.call("start_post_launch_sequence")

# arena_scene.gd
# 比赛场直播场景根脚本（插件 streaming_arena）。
# 继承 PluginScene，获得插件身份与统一数据接口。
# 计时器 / 开局藏品 / 解说名单等子组件由场景内的脚本自行处理。
#
# 纹理与字体不走 .tscn ext_resource：png/otf 在部署态会被 remap 到
# res://.godot/imported/（仅存在于 pck 内部），命中不了 exe 同级真实目录
# mods/ 里的源文件。改为场景就绪时以脚本位置为基准，从插件自带 assets/
# 真实路径加载；加载失败时 push_warning 并保留占位（无纹理 / 默认字体），
# 不让场景崩。着色器是文本资源不受 remap 影响，仍由 .tscn 直接引用。

extends PluginScene

# 场景引用的插件自带资源（相对本脚本目录）
const TEXTURE_ARENA_BG: String = "../assets/textures/streaming_arena.png"
const TEXTURE_UNDERBAR1: String = "../assets/textures/underbar1.png"
const TEXTURE_UNDERBAR2: String = "../assets/textures/underbar2.png"
const TEXTURE_STAR: String = "../assets/textures/star.png"
const TEXTURE_CIVILIGHT_ETERNA: String = "../assets/textures/civilight_eterna.png"
const FONT_SOURCE_HAN_SERIF: String = "../assets/fonts/SourceHanSerifSC-Bold.otf"

# 原场景中挂思源黑体的 Label（场景内路径）
const FONT_LABEL_PATHS: Array[String] = [
	"UnderBar/UnderBar1/Counter/TimeDisplay",
	"UnderBar/UnderBar1/OpeningRelic",
	"UnderBar/UnderBar2/AnnouncersList",
	"LeftIDBar/Player/PlayerName",
	"LeftIDBar/Team/TeamID",
	"LeftIDBar/OpeningOperator/OperatorName",
	"LeftIDBar/OpeningSquad/SquadName",
]

func _on_scene_enter() -> void:
	print("[StreamingArena] 比赛场场景进入（plugin=%s scene=%s）" % [plugin_id, scene_id])
	_load_scene_textures()
	_apply_scene_font()

# ── 资源运行时加载（部署态真实路径） ─────────────────────────────────────────

# 以脚本位置为基准拼接插件内相对路径
# （部署态为 exe 同级 mods/ 真实目录，开发态为 res://plugins/<id>/…）
func _plugin_asset_path(rel_path: String) -> String:
	# get_script() 返回 Variant，存路径的变量必须显式 : String 标注（AGENTS.md 5.3）
	var script_path: String = get_script().resource_path
	return script_path.get_base_dir().path_join(rel_path)

func _load_scene_textures() -> void:
	_assign_texture("GamelayFrame", TEXTURE_ARENA_BG)
	_assign_texture("UnderBar/UnderBar1", TEXTURE_UNDERBAR1)
	_assign_texture("UnderBar/UnderBar2", TEXTURE_UNDERBAR2)
	_assign_texture("UnderBar/UnderBar2/CivilightEterna", TEXTURE_CIVILIGHT_ETERNA)
	var star_texture := _load_texture(TEXTURE_STAR)
	for star_name in ["star1", "star2", "star3"]:
		var star := get_node_or_null("UnderBar/UnderBar1/Counter/%s" % star_name) as TextureRect
		if star == null:
			push_warning("[StreamingArena] 找不到节点 %s，跳过星标纹理赋值" % star_name)
			continue
		star.texture = star_texture

func _assign_texture(node_path: String, rel_texture_path: String) -> void:
	var rect := get_node_or_null(node_path) as TextureRect
	if rect == null:
		push_warning("[StreamingArena] 找不到节点 %s，跳过纹理赋值" % node_path)
		return
	var texture := _load_texture(rel_texture_path)
	if texture != null:
		rect.texture = texture

func _load_texture(rel_path: String) -> Texture2D:
	var path := _plugin_asset_path(rel_path)
	var img := Image.load_from_file(path)
	if img == null:
		push_warning("[StreamingArena] 纹理加载失败，保留占位（无纹理）: %s" % path)
		return null
	return ImageTexture.create_from_image(img)

func _apply_scene_font() -> void:
	var path := _plugin_asset_path(FONT_SOURCE_HAN_SERIF)
	var font := FontFile.new()
	var err: int = font.load_dynamic_font(path)
	if err != OK:
		push_warning("[StreamingArena] 字体加载失败（err=%d），各 Label 回落默认字体: %s" % [err, path])
		return
	print("[StreamingArena] 字体已加载: %s（%s）" % [font.get_font_name(), path])
	for label_path in FONT_LABEL_PATHS:
		var label := get_node_or_null(label_path) as Label
		if label == null:
			push_warning("[StreamingArena] 找不到节点 %s，跳过字体覆盖" % label_path)
			continue
		label.add_theme_font_override("font", font)

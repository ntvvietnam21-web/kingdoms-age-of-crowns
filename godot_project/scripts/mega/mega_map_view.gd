extends Node2D
class_name MegaMapView
## Massive 8192x4096 Native (24,576 x 12,288 World Space) AoH3-Inspired GPU Map Renderer
## - 5 Cấp độ Zoom độc lập (0.08x -> 5.50x): WORLD / REGIONAL / PROVINCE / DETAILED / CLOSEUP
## - Bản đồ Chính trị phẳng sạch chuẩn AoH3 + Viền sáng riêng luôn hiển thị cho Vương quốc Người chơi
## - Hiển thị Tên tỉnh, Thành phố, 10 Tài nguyên & Công trình theo bố cục vòng cung không chồng lấp

signal province_clicked(pid: int)
signal province_hovered(pid: int)
signal armies_selected(army_ids: Array)
signal army_march_ordered(army_ids: Array, dest_pid: int)
signal battle_clicked(pid: int)
signal camera_moved(cam_pos: Vector2, cam_zoom: float, lod_name: String)

const LUT_W := 256
const LUT_H := 64
const WORLD_SCALE := 1.5 # 8192x4096 native -> 12,288 x 6,144 không gian thế giới (41x dải zoom!)
const MIN_ZOOM := 0.15
const MAX_ZOOM := 6.50

const MAP_MODES := [
	{"id": "POLITICAL",      "label": "Chính trị",     "legend": "Màu thống nhất 300+ Vương quốc · Viền Vàng = Vương quốc của bạn · Sọc chéo = Bị chiếm đóng"},
	{"id": "TERRAIN",        "label": "Địa hình",      "legend": "Đồng bằng (Lục) · Rừng (Lục đậm) · Núi (Đá) · Sa mạc (Vàng) · Băng (Trắng) · Biển xanh sạch"},
	{"id": "RESOURCES",      "label": "Tài nguyên",    "legend": "Vàng (Kim) · Sắt (Thép) · Gỗ (Lục đậm) · Đá (Xám) · Lương thực (Lục sáng) · Muối (Lam) · Vải (Tím) · Gia súc (Nâu) · Xa xỉ (Đỏ)"},
	{"id": "ECONOMY",        "label": "Kinh tế",       "legend": "Đỏ (Yếu) → Hổ phách (Trung bình) → Lục bảo (Phát triển mạnh)"},
	{"id": "POPULATION",     "label": "Dân số",        "legend": "Tối (< 6k) → Hổ phách (8–11k) → Vàng sáng (> 12k dân/tỉnh)"},
	{"id": "MILITARY",       "label": "Quân sự",       "legend": "Xám (Phòng thủ thấp) → Lam thép (Có Pháo đài) → Đỏ rèn (Đại cường)"},
	{"id": "DIPLOMACY",      "label": "Ngoại giao",    "legend": "Lam (Bạn) · Lục (Đồng minh) · Đỏ (Chiến tranh) · Tím (Chư hầu) · Xám (Trung lập)"},
	{"id": "STABILITY",      "label": "Ổn định",       "legend": "Lam hoàng gia (Ổn định) → Vàng (Bất ổn) → Đỏ thẫm (Nguy cơ bạo loạn)"},
	{"id": "TRADE",          "label": "Thương mại",    "legend": "Vàng rực (Thương cảng / Chợ cao) → Trầm (Nội địa)"},
	{"id": "BUILDINGS",      "label": "Công trình",    "legend": "Trầm (Chưa xây) → Đồng (1–2 cấp) → Vàng kim (3+ cấp Nông/Chợ/Pháo đài)"},
	{"id": "INFRASTRUCTURE", "label": "Hạ tầng",       "legend": "Đường bộ, Bến cảng, Kênh đào & Mạng lưới kết nối vận chuyển"},
	{"id": "AGRICULTURE",    "label": "Nông nghiệp",   "legend": "Độ màu mỡ đất, Lượng mưa & An ninh lương thực vùng"},
	{"id": "EDUCATION",      "label": "Giáo dục",      "legend": "Trí tuệ tỉnh (0–100), Trường học, Thư viện & Học viện"},
	{"id": "DEVELOPMENT",    "label": "Phát triển",    "legend": "Chỉ số Phát triển tổng hợp tỉnh (Hạ tầng + Công trình + Trí tuệ)"},
	{"id": "EXPLORATION",    "label": "Khám phá",      "legend": "Lục bảo (Đã khám phá) · Tối sẫm (Vùng chưa khám phá cần Đoàn thám hiểm)"},
	{"id": "RELIGION",       "label": "Tôn giáo",      "legend": "7 Hệ Tôn Giáo chính phân bố theo các Đại lục"},
	{"id": "CULTURE",        "label": "Văn hóa",       "legend": "7 Nhóm Văn Hóa cổ đại trên 7 Đại lục"},
	{"id": "LOGISTICS",      "label": "Hậu cần",       "legend": "Khả năng tiếp tế quân sự & tuyến hậu cần theo Hạ tầng + Kho lương"},
	{"id": "NOBLE_INFLUENCE","label": "Gia tộc",       "legend": "Mức ảnh hưởng Quý tộc & Quy chế tự trị địa phương từng tỉnh"},
]

const RESOURCE_COLORS := [
	Color("#2c7d42"), # 0 Gỗ
	Color("#7c8794"), # 1 Đá
	Color("#4ca8cc"), # 2 Muối
	Color("#9b64b8"), # 3 Vải
	Color("#b87c3e"), # 4 Gia súc
	Color("#d94848"), # 5 Hàng xa xỉ
	Color("#7dc456"), # 6 Lương thực
	Color("#f2c844"), # 7 Vàng / Mỏ quý
	Color("#5c7491"), # 8 Sắt
]
const RESOURCE_NAMES := ["Gỗ", "Đá", "Muối", "Vải", "Gia súc", "Xa xỉ", "Lương", "Vàng", "Sắt"]
const RESOURCE_ICONS := ["loc_farm", "loc_mine", "loc_port", "loc_trade", "res_food", "ui_crown", "res_food", "res_gold", "res_iron"]

const RELIGION_COLORS := [
	Color("#d4a438"), Color("#2e7d47"), Color("#4c8fa6"), Color("#c96b2c"),
	Color("#2c629c"), Color("#7c4da8"), Color("#a64949")
]
const CULTURE_COLORS := [
	Color("#32629e"), Color("#3e7c8f"), Color("#6d4d9e"), Color("#2f7048"),
	Color("#c78f3c"), Color("#b35a2a"), Color("#21827c")
]

var sim: MegaSim
var map_mode: String = "POLITICAL"
var selected_pid := -1
var selected_owner_id := -1
var hovered_pid := -1
var selected_army_ids: Array = []
var historical_owners_override: PackedInt32Array = PackedInt32Array()

var layers := {
	"geography": true, "terrain": true, "political": true,
	"prov_borders": true, "nat_borders": true, "settlements": true,
	"military": true, "trade": true, "weather": false, "selection": true,
}

var _sprite: Sprite2D
var _shader_mat: ShaderMaterial
var _id_image: Image
var _color_lut_img: Image
var _owner_lut_img: Image
var _color_lut_tex: ImageTexture
var _owner_lut_tex: ImageTexture
var _title_font: Font
var _body_font: Font
var _serif_font: Font
var _icons: Dictionary = {}

var _camera: Camera2D
var _target_pos := Vector2(12288.0, 6144.0)
var _target_zoom := 0.085
var _dragging := false
var _drag_moved := false
var _touch_points: Dictionary = {} # index -> Vector2 (Mobile 1-finger drag + 2-finger pinch zoom)
var _last_tap_ms := 0
var _last_tap_pos := Vector2.ZERO
var camera_locked := false
var _drag_start_mouse := Vector2.ZERO
var _drag_start_cam := Vector2.ZERO
var _box_selecting := false
var _box_start_world := Vector2.ZERO
var _box_cur_world := Vector2.ZERO
var _time_acc := 0.0

func _world_w() -> float:
	return float(sim.map_width) * WORLD_SCALE

func _world_h() -> float:
	return float(sim.map_height) * WORLD_SCALE

func _prov_world_pos(pid: int) -> Vector2:
	return Vector2(sim.prov_cx[pid] * WORLD_SCALE, sim.prov_cy[pid] * WORLD_SCALE)

static func get_province_resource_idx(ter: int, loc: int, pid: int) -> int:
	if loc == 7:
		return 7 if (pid % 3 == 0) else 8 # Mỏ -> Vàng hoặc Sắt
	if loc == 0 or loc == 9 or ter == 8:
		return 5 # Hàng xa xỉ
	if ter == 1 or ter == 7:
		return 0 # Gỗ
	if ter == 2 or ter == 5:
		return 8 if (pid % 2 == 0) else 1 # Sắt hoặc Đá
	if ter == 3 or loc == 6:
		return 2 # Muối
	if ter == 6:
		return 4 # Gia súc
	return 6 if (pid % 2 == 0) else 3 # Đồng bằng -> Lương thực hoặc Vải

func setup(mega_sim: MegaSim) -> void:
	sim = mega_sim
	_title_font = load("res://assets/fonts/BeVietnamPro-Bold.ttf") if ResourceLoader.exists("res://assets/fonts/BeVietnamPro-Bold.ttf") else load("res://assets/fonts/CormorantGaramond-Bold.ttf")
	_body_font = load("res://assets/fonts/BeVietnamPro-Regular.ttf") if ResourceLoader.exists("res://assets/fonts/BeVietnamPro-Regular.ttf") else load("res://assets/fonts/Lora-Variable.ttf")
	_serif_font = load("res://assets/fonts/CormorantGaramond-Bold.ttf") if ResourceLoader.exists("res://assets/fonts/CormorantGaramond-Bold.ttf") else _title_font
	for nm in ["res_military", "res_gold", "res_food", "res_iron", "ui_crown", "loc_capital", "loc_major_city", "loc_castle", "loc_fortress", "loc_port", "loc_mine", "loc_farm", "loc_trade"]:
		var p := "res://assets/icons/%s.png" % nm
		if ResourceLoader.exists(p):
			_icons[nm] = load(p) as Texture2D

	var id_tex: Texture2D = load("res://data/mega_world/province_id_map.png")
	var relief_tex: Texture2D = load("res://data/mega_world/world_relief.jpg")
	var norm_tex: Texture2D = load("res://data/mega_world/world_normal_detail.png")
	_id_image = id_tex.get_image()
	if _id_image.is_compressed():
		_id_image.decompress()

	_color_lut_img = Image.create(LUT_W, LUT_H, false, Image.FORMAT_RGBA8)
	_owner_lut_img = Image.create(LUT_W, LUT_H, false, Image.FORMAT_RGBA8)
	_color_lut_tex = ImageTexture.create_from_image(_color_lut_img)
	_owner_lut_tex = ImageTexture.create_from_image(_owner_lut_img)

	_shader_mat = ShaderMaterial.new()
	_shader_mat.shader = load("res://shaders/world_map.gdshader")
	_shader_mat.set_shader_parameter("province_id_map", id_tex)
	_shader_mat.set_shader_parameter("world_relief", relief_tex)
	_shader_mat.set_shader_parameter("world_normal_detail", norm_tex)
	_shader_mat.set_shader_parameter("province_color_lut", _color_lut_tex)
	_shader_mat.set_shader_parameter("province_owner_lut", _owner_lut_tex)
	if ResourceLoader.exists("res://assets/textures/parchment_overlay.jpg"):
		_shader_mat.set_shader_parameter("parchment_overlay", load("res://assets/textures/parchment_overlay.jpg"))
	_shader_mat.set_shader_parameter("map_tex_size", Vector2(float(sim.map_width), float(sim.map_height)))
	_shader_mat.set_shader_parameter("player_kingdom_id", sim.player_kingdom_idx)
	_shader_mat.set_shader_parameter("zoom_level", _target_zoom)

	_sprite = Sprite2D.new()
	_sprite.texture = relief_tex
	_sprite.centered = false
	_sprite.scale = Vector2(WORLD_SCALE, WORLD_SCALE)
	_sprite.material = _shader_mat
	_sprite.show_behind_parent = true
	add_child(_sprite)

	_target_pos = Vector2(_world_w() * 0.5, _world_h() * 0.5)
	_target_zoom = clampf(1920.0 / maxf(1.0, _world_w()), MIN_ZOOM, 0.25)

	_camera = Camera2D.new()
	_camera.position = _target_pos
	_camera.zoom = Vector2(_target_zoom, _target_zoom)
	_camera.enabled = true
	add_child(_camera)
	_camera.make_current()

	sim.lut_dirty.connect(rebuild_luts)
	sim.day_passed.connect(queue_redraw)
	_sync_layer_uniforms()
	rebuild_luts()

func _sync_layer_uniforms() -> void:
	if not _shader_mat:
		return
	_shader_mat.set_shader_parameter("layer_geography", bool(layers["geography"]))
	_shader_mat.set_shader_parameter("layer_terrain", bool(layers["terrain"]))
	_shader_mat.set_shader_parameter("layer_political", bool(layers["political"]))
	_shader_mat.set_shader_parameter("layer_prov_borders", bool(layers["prov_borders"]))
	_shader_mat.set_shader_parameter("layer_nat_borders", bool(layers["nat_borders"]))
	_shader_mat.set_shader_parameter("layer_weather", bool(layers["weather"]))
	_shader_mat.set_shader_parameter("layer_selection", bool(layers["selection"]))

func toggle_render_layer(layer_key: String, enabled: bool) -> void:
	layers[layer_key] = enabled
	_sync_layer_uniforms()
	queue_redraw()

func set_map_mode(mode_id: String) -> void:
	map_mode = mode_id
	_shader_mat.set_shader_parameter("tint_strength", 0.0 if mode_id == "TERRAIN" else (0.72 if mode_id != "POLITICAL" else 0.66))
	rebuild_luts()

func preview_historical_owners(snap_owners: PackedInt32Array) -> void:
	historical_owners_override = snap_owners
	rebuild_luts()

func clear_historical_preview() -> void:
	historical_owners_override = PackedInt32Array()
	rebuild_luts()

func rebuild_luts() -> void:
	if not sim or not sim.loaded or not _color_lut_img:
		return
	var p_k := sim.player_kingdom_idx
	if _shader_mat:
		_shader_mat.set_shader_parameter("player_kingdom_id", p_k)

	for pid in range(1, sim.province_count + 1):
		var lx := pid % LUT_W
		var ly := pid / LUT_W
		var own := historical_owners_override[pid] if (historical_owners_override.size() > pid) else sim.prov_owner[pid]
		var occ := -1 if historical_owners_override.size() > pid else sim.prov_occupied_by[pid]
		var col := Color("#6b7f5a")
		match map_mode:
			"POLITICAL":
				var base_k := Color(sim.kingdoms[occ if occ >= 0 else own]["color"])
				# AoH3 Dark Earthy Historical Palette: trầm, đầm, độ bão hòa vừa phải để quân đội & viền vàng bật nổi!
				var h_var := float(((pid * 37) % 11) - 5) * 0.009
				col = Color.from_hsv(base_k.h, clampf(base_k.s * 0.80, 0.24, 0.52), clampf(base_k.v * 0.72 + h_var, 0.22, 0.48), 1.0)
			"TERRAIN":
				col = Color("#8f9482")
			"RESOURCES":
				var ridx := get_province_resource_idx(sim.prov_terrain[pid], sim.prov_loc[pid], pid)
				col = RESOURCE_COLORS[ridx % RESOURCE_COLORS.size()]
			"POPULATION":
				var t: float = clampf(float(sim.prov_pop[pid] - 4000) / 11000.0, 0.0, 1.0)
				col = Color("#1e2a38").lerp(Color("#d99a32"), minf(1.0, t * 1.5)).lerp(Color("#f7e58d"), maxf(0.0, t * 2.0 - 1.0))
			"ECONOMY":
				var inc := float(sim.prov_pop[pid]) / 380.0 + float(sim.prov_market[pid]) * 8.0 + float(sim.prov_farm[pid]) * 6.0
				col = Color("#8a2b2b").lerp(Color("#d4a442"), clampf(inc / 35.0, 0.0, 1.0)).lerp(Color("#2a8c56"), clampf((inc - 25.0) / 30.0, 0.0, 1.0))
			"MILITARY":
				var m: float = clampf((float(sim.prov_fort[pid]) * 25.0 + float(sim.k_soldiers[own]) * 0.025) / 110.0, 0.0, 1.0)
				col = Color("#3e4852").lerp(Color("#3a6b9e"), m).lerp(Color("#c4332b"), maxf(0.0, m * 2.0 - 1.0))
			"STABILITY":
				var u: float = clampf(sim.prov_unrest[pid] / 85.0, 0.0, 1.0)
				col = Color("#285c8c").lerp(Color("#d9a938"), minf(1.0, u * 1.8)).lerp(Color("#b82424"), maxf(0.0, u * 2.0 - 1.0))
			"DIPLOMACY":
				if own == p_k:
					col = Color("#2474b5")
				elif sim.k_vassal_of[own] == p_k:
					col = Color("#8e4db8")
				else:
					var st := String(sim.get_diplo(p_k, own)["status"])
					col = Color("#c9302c") if st == "WAR" else (Color("#2c9658") if st == "ALLIANCE" else Color("#5e5a52"))
			"TRADE":
				var tr: float = clampf((float(sim.prov_market[pid]) * 22.0 + (35.0 if sim.prov_loc[pid] in [6, 9] else 0.0)) / 95.0, 0.0, 1.0)
				col = Color("#2c2620").lerp(Color("#d99c2b"), tr).lerp(Color("#fff09c"), maxf(0.0, tr * 2.0 - 1.0))
			"BUILDINGS":
				var inf: float = clampf(float(sim.prov_farm[pid] + sim.prov_market[pid] + sim.prov_fort[pid]) / 5.0, 0.0, 1.0)
				col = Color("#2b2622").lerp(Color("#a67532"), inf).lerp(Color("#f2d06b"), maxf(0.0, inf * 2.0 - 1.0))
			"INFRASTRUCTURE":
				var ir := float(sim.infra_sys.prov_road[pid] + sim.infra_sys.prov_port[pid] + sim.infra_sys.prov_canal[pid]) / 5.0 if sim.infra_sys else 0.2
				col = Color("#242830").lerp(Color("#3a7ca5"), clampf(ir, 0.0, 1.0)).lerp(Color("#88e0f2"), maxf(0.0, ir * 2.0 - 1.0))
			"AGRICULTURE":
				var ag := float(sim.infra_sys.prov_fertility[pid]) / 100.0 if sim.infra_sys else 0.5
				col = Color("#6e4c2e").lerp(Color("#5ba846"), clampf(ag, 0.0, 1.0)).lerp(Color("#b8f066"), maxf(0.0, ag * 2.0 - 1.0))
			"EDUCATION":
				var ed := sim.prov_sys.prov_edu[pid] / 100.0 if sim.prov_sys else 0.2
				col = Color("#1e2030").lerp(Color("#4c6ec4"), clampf(ed, 0.0, 1.0)).lerp(Color("#a8d4ff"), maxf(0.0, ed * 2.0 - 1.0))
			"DEVELOPMENT":
				var dv := sim.infra_sys.get_province_development(sim, pid) / 100.0 if sim.infra_sys else 0.3
				col = Color("#3a2224").lerp(Color("#c98a2e"), clampf(dv, 0.0, 1.0)).lerp(Color("#fff088"), maxf(0.0, dv * 2.0 - 1.0))
			"EXPLORATION":
				var exp_ok := (sim.hist_sys.explored_conts[sim.prov_cont[pid] % sim.hist_sys.explored_conts.size()] == 1) if (sim.hist_sys and sim.hist_sys.explored_conts.size() > 0) else true
				col = Color("#2e7d52") if exp_ok else Color("#141822")
			"RELIGION":
				col = RELIGION_COLORS[sim.k_religion[own] % RELIGION_COLORS.size()]
			"CULTURE":
				col = CULTURE_COLORS[sim.k_culture[own] % CULTURE_COLORS.size()]
			"LOGISTICS":
				var sup_sc := clampf(float(sim.prov_farm[pid] + sim.prov_market[pid] + sim.prov_fort[pid]) / 6.0 + (0.25 if sim.prov_coastal[pid] == 1 else 0.0), 0.0, 1.0)
				col = Color("#6e2b2b").lerp(Color("#2fa872"), sup_sc)
			"NOBLE_INFLUENCE":
				var atype := int(sim.gov_sys.prov_autonomy_type[pid]) if (sim.gov_sys and pid < sim.gov_sys.prov_autonomy_type.size()) else 0
				col = [Color("#3b5c8c"), Color("#52946a"), Color("#a84654"), Color("#c99d3b"), Color("#70488c"), Color("#2c8c8c")][atype % 6]
		_color_lut_img.set_pixel(lx, ly, col)
		var flag_f := 0.85 if sim.prov_flags[pid] in [1, 3] else (0.55 if occ >= 0 else 0.0)
		_owner_lut_img.set_pixel(lx, ly, Color(float(own % 256) / 255.0, float(own / 256) / 255.0, flag_f, 1.0))
	_color_lut_tex.update(_color_lut_img)
	_owner_lut_tex.update(_owner_lut_img)
	queue_redraw()

## 5 Cấp độ Zoom độc lập: WORLD -> REGIONAL -> PROVINCE -> DETAILED -> CLOSEUP
func get_lod_name(z: float) -> String:
	if z < 0.25:
		return "WORLD"
	if z < 0.95:
		return "REGIONAL"
	if z < 1.65:
		return "PROVINCE"
	if z < 3.00:
		return "DETAILED"
	return "CLOSEUP"

func focus_on_province(pid: int, zoom_val: float = 1.15) -> void:
	if pid <= 0 or pid > sim.province_count:
		return
	_target_pos = _prov_world_pos(pid)
	_target_zoom = clampf(zoom_val, MIN_ZOOM, MAX_ZOOM)
	selected_pid = pid
	selected_owner_id = sim.prov_owner[pid]
	_shader_mat.set_shader_parameter("selected_pid", selected_pid)
	_shader_mat.set_shader_parameter("selected_owner_id", selected_owner_id)
	province_clicked.emit(selected_pid)
	queue_redraw()

## Tính khung bao chính xác toàn bộ lãnh thổ người chơi (lấy từ player_kingdom_idx!)
func focus_on_player_kingdom(immediate: bool = false) -> void:
	var pk := sim.player_kingdom_idx
	var min_x := 1e18; var max_x := -1e18
	var min_y := 1e18; var max_y := -1e18
	var found := false
	for pid in range(1, sim.province_count + 1):
		if sim.prov_owner[pid] == pk:
			var wp := _prov_world_pos(pid)
			min_x = minf(min_x, wp.x); max_x = maxf(max_x, wp.x)
			min_y = minf(min_y, wp.y); max_y = maxf(max_y, wp.y)
			found = true
	if not found:
		return
	var center := Vector2((min_x + max_x) * 0.5, (min_y + max_y) * 0.5)
	var span_x := maxf(400.0, (max_x - min_x) * 1.45)
	var span_y := maxf(300.0, (max_y - min_y) * 1.55)
	var z_fit := clampf(minf(1920.0 / span_x, 1080.0 / span_y), 0.30, 1.50)
	if immediate:
		set_camera_immediate(center, z_fit)
	else:
		_target_pos = center
		_target_zoom = z_fit

func _clamp_cam_pos(pos: Vector2, z: float) -> Vector2:
	var vp := get_viewport_rect().size
	if vp.x <= 0:
		vp = Vector2(1920.0, 1080.0)
	var hw := (vp.x * 0.5) / maxf(z, 0.05)
	var hh := (vp.y * 0.5) / maxf(z, 0.05)
	var ww := _world_w()
	var wh := _world_h()
	var cx := ww * 0.5 if hw * 2.0 >= ww else clampf(pos.x, hw, ww - hw)
	var cy := wh * 0.5 if hh * 2.0 >= wh else clampf(pos.y, hh, wh - hh)
	return Vector2(cx, cy)

func set_camera_immediate(world_pos: Vector2, z: float) -> void:
	_target_zoom = clampf(z, MIN_ZOOM, MAX_ZOOM)
	_target_pos = _clamp_cam_pos(world_pos, _target_zoom)
	if _camera:
		_camera.make_current()
		_camera.position = _target_pos
		_camera.zoom = Vector2(_target_zoom, _target_zoom)
		_shader_mat.set_shader_parameter("zoom_level", _target_zoom)
		camera_moved.emit(_camera.position, _target_zoom, get_lod_name(_target_zoom))
	queue_redraw()

func jump_to_world_pos(world_pos: Vector2) -> void:
	_target_pos = Vector2(clampf(world_pos.x, 0.0, _world_w()), clampf(world_pos.y, 0.0, _world_h()))

func reset_camera() -> void:
	_target_pos = Vector2(_world_w() * 0.5, _world_h() * 0.5)
	_target_zoom = clampf(1920.0 / maxf(1.0, _world_w()), MIN_ZOOM, 0.22)

func pick_province_o1(world_pt: Vector2) -> int:
	if not _id_image:
		return 0
	var ix := int(floor(world_pt.x / WORLD_SCALE))
	var iy := int(floor(world_pt.y / WORLD_SCALE))
	if ix < 0 or iy < 0 or ix >= sim.map_width or iy >= sim.map_height:
		return 0
	var px := _id_image.get_pixel(ix, iy)
	return int(round(px.r * 255.0)) + int(round(px.g * 255.0)) * 256 + int(round(px.b * 255.0)) * 65536

func _get_army_world_pos(a: Dictionary) -> Vector2:
	var cur := int(a["pid"])
	var p1 := _prov_world_pos(cur)
	var path: PackedInt32Array = a["path"]
	if not path.is_empty():
		var p2 := _prov_world_pos(path[0])
		return p1.lerp(p2, clampf(float(a["move_prog"]), 0.0, 1.0))
	return p1

func _pick_active_battle(world_pt: Vector2) -> int:
	var hit_r := 44.0 / _camera.zoom.x
	for b in sim.active_battles:
		var bpid := int(b["pid"])
		if _prov_world_pos(bpid).distance_to(world_pt) <= hit_r:
			return bpid
	return -1

func _pick_player_army(world_pt: Vector2) -> int:
	var hit_r := 28.0 / _camera.zoom.x
	for a in sim.armies:
		if int(a["owner"]) == sim.player_kingdom_idx and MegaSim.get_army_total(a) > 0:
			if _get_army_world_pos(a).distance_to(world_pt) <= hit_r:
				return int(a["id"])
	return -1

func _process(delta: float) -> void:
	if not _camera or not sim:
		return
	_time_acc += delta
	if _shader_mat:
		_shader_mat.set_shader_parameter("time_sec", _time_acc)
	var pan := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): pan.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): pan.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): pan.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): pan.y += 1.0
	if pan != Vector2.ZERO:
		_target_pos += pan.normalized() * (980.0 / _target_zoom) * delta

	_target_pos = _clamp_cam_pos(_target_pos, _target_zoom)

	var old_z := _camera.zoom.x
	var z := lerpf(old_z, _target_zoom, minf(1.0, delta * 11.0))
	_camera.zoom = Vector2(z, z)
	var old_p := _camera.position
	_camera.position = _camera.position.lerp(_target_pos, minf(1.0, delta * 13.0))

	if absf(z - old_z) > 0.0005 or old_p.distance_to(_camera.position) > 0.8:
		_shader_mat.set_shader_parameter("zoom_level", z)
		camera_moved.emit(_camera.position, z, get_lod_name(z))
		queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not sim or not sim.loaded:
		return
	# MOBILE TOUCH CONTROLS: 1-ngón kéo, 2-ngón phóng to/thu nhỏ (Pinch), Chạm 2 lần tập trung
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_touch_points[st.index] = st.position
			if _touch_points.size() == 1:
				var now := Time.get_ticks_msec()
				if now - _last_tap_ms < 320 and st.position.distance_to(_last_tap_pos) < 42.0:
					var pid := pick_province_o1(get_global_mouse_position())
					if pid > 0:
						focus_on_province(pid, clampf(_target_zoom * 1.65, 0.85, 3.2))
				_last_tap_ms = now
				_last_tap_pos = st.position
		else:
			_touch_points.erase(st.index)
		return
	if event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		var prev_pos: Vector2 = _touch_points.get(sd.index, sd.position)
		_touch_points[sd.index] = sd.position
		if camera_locked:
			return
		if _touch_points.size() == 1:
			_target_pos -= sd.relative / maxf(0.15, _camera.zoom.x)
		elif _touch_points.size() == 2:
			var keys := _touch_points.keys()
			var other_idx: int = int(keys[0]) if int(keys[1]) == sd.index else int(keys[1])
			var other_pos: Vector2 = _touch_points[other_idx]
			var old_d := prev_pos.distance_to(other_pos)
			var new_d := sd.position.distance_to(other_pos)
			if old_d > 8.0:
				var mid := (sd.position + other_pos) * 0.5
				var dz := ((new_d / old_d) - 1.0) * _target_zoom
				_zoom_at(mid, dz)
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_zoom_at(mb.position, 0.22 * _target_zoom)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_zoom_at(mb.position, -0.18 * _target_zoom)
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			if not selected_army_ids.is_empty():
				var dest := pick_province_o1(get_global_mouse_position())
				if dest > 0:
					army_march_ordered.emit(selected_army_ids.duplicate(), dest)
					queue_redraw()
			else:
				_dragging = true; _drag_moved = false; _drag_start_mouse = mb.position; _drag_start_cam = _target_pos
		elif mb.button_index == MOUSE_BUTTON_RIGHT and not mb.pressed:
			_dragging = false
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			if mb.pressed:
				_dragging = true; _drag_moved = false; _drag_start_mouse = mb.position; _drag_start_cam = _target_pos
			else:
				_dragging = false
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if Input.is_key_pressed(KEY_SHIFT):
					_box_selecting = true; _box_start_world = get_global_mouse_position(); _box_cur_world = _box_start_world
				else:
					_dragging = true; _drag_moved = false; _drag_start_mouse = mb.position; _drag_start_cam = _target_pos
			else:
				if _box_selecting:
					_box_selecting = false
					var rect := Rect2(_box_start_world, _box_cur_world - _box_start_world).abs()
					selected_army_ids.clear()
					for a in sim.armies:
						if int(a["owner"]) == sim.player_kingdom_idx and MegaSim.get_army_total(a) > 0:
							if rect.has_point(_get_army_world_pos(a)):
								selected_army_ids.append(int(a["id"]))
					armies_selected.emit(selected_army_ids.duplicate())
					queue_redraw()
				elif _dragging and not _drag_moved:
					var wpt := get_global_mouse_position()
					var hit_bat := _pick_active_battle(wpt)
					if hit_bat > 0:
						battle_clicked.emit(hit_bat)
						queue_redraw()
						_dragging = false
						return
					var hit_army := _pick_player_army(wpt)
					if hit_army > 0:
						selected_army_ids = [hit_army]
						armies_selected.emit(selected_army_ids.duplicate())
					else:
						selected_army_ids.clear()
						armies_selected.emit([])
						var pid := pick_province_o1(wpt)
						selected_pid = pid if pid > 0 else -1
						selected_owner_id = sim.prov_owner[pid] if pid > 0 else -1
						_shader_mat.set_shader_parameter("selected_pid", selected_pid)
						_shader_mat.set_shader_parameter("selected_owner_id", selected_owner_id)
						province_clicked.emit(selected_pid)
					queue_redraw()
				_dragging = false
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _box_selecting:
			_box_cur_world = get_global_mouse_position(); queue_redraw()
		elif _dragging:
			var diff := mm.position - _drag_start_mouse
			if diff.length() > 10.0:
				_drag_moved = true
			if _drag_moved:
				_target_pos = _drag_start_cam - diff / _camera.zoom.x
		else:
			var pid := pick_province_o1(get_global_mouse_position())
			var h := pid if pid > 0 else -1
			if h != hovered_pid:
				hovered_pid = h
				_shader_mat.set_shader_parameter("hovered_pid", hovered_pid)
				province_hovered.emit(hovered_pid)

func _zoom_at(screen_pos: Vector2, dz: float) -> void:
	var old_z := _target_zoom
	var new_z: float = clampf(old_z + dz, MIN_ZOOM, MAX_ZOOM)
	if is_equal_approx(old_z, new_z):
		return
	var offset := screen_pos - get_viewport_rect().size * 0.5
	_target_pos += offset * (1.0 / old_z - 1.0 / new_z)
	_target_zoom = new_z

func _space_carto_name(raw: String) -> String:
	var up := raw.to_upper()
	var out := ""
	for i in range(up.length()):
		var ch := up[i]
		if ch == " ":
			out += "  "
		else:
			out += ch
			if i + 1 < up.length() and up[i + 1] != " ":
				out += " "
	return out

func _rects_overlap(r: Rect2, placed: Array[Rect2]) -> bool:
	for p in placed:
		if r.intersects(p):
			return true
	return false

func _draw_map_label(font: Font, pos: Vector2, txt: String, fsz: int, col: Color, inv_z: float, outline_px: float = 2.0) -> void:
	# Soft dark drop-shadow + subtle halo (clean grand-strategy readability, never harsh thick border)
	var sh := maxf(1.5, 2.2 * inv_z)
	draw_string(font, pos + Vector2(sh, sh), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(0.02, 0.02, 0.03, 0.65))
	var ol := int(clampf(round(outline_px * inv_z), 1.0, 28.0))
	draw_string_outline(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, ol, Color(0.04, 0.035, 0.03, 0.78))
	draw_string(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, col)

func _draw() -> void:
	if not sim or not sim.loaded or not _camera:
		return
	var tfont: Font = _title_font if _title_font else ThemeDB.fallback_font
	var bfont: Font = _body_font if _body_font else ThemeDB.fallback_font
	var z := _camera.zoom.x
	var inv_z := 1.0 / z
	var lod := get_lod_name(z)
	var vp := get_viewport_rect().size
	if vp.x <= 0:
		vp = Vector2(1920, 1080)
	var half := (vp * 0.5) * inv_z
	var vis := Rect2(_camera.position - half - Vector2(160.0 * inv_z, 160.0 * inv_z), half * 2.0 + Vector2(320.0 * inv_z, 320.0 * inv_z))
	var pk := sim.player_kingdom_idx
	var placed_rects: Array[Rect2] = []

	# ==========================================================================
	# CẤP 1 — WORLD VIEW: Thủ đô Người chơi + Tên 7 Đại lục (Chống đè chữ 100%!)
	# ==========================================================================
	if lod == "WORLD":
		# 1. Đặt Thủ đô Người chơi trước để giữ vị trí ưu tiên cao nhất (kèm vòng sáng thở nhẹ!)
		if pk >= 0 and pk < sim.kingdoms.size():
			var pcap := int(sim.kingdoms[pk]["capital_idx"])
			var ppos := _prov_world_pos(pcap)
			var cr_ic: Texture2D = _icons.get("loc_capital", null)
			var sz := 34.0 * inv_z
			var breath := 1.0 + 0.07 * sin(_time_acc * 3.0)
			draw_circle(ppos, sz * 0.62, Color(0.06, 0.05, 0.08, 0.72))
			draw_arc(ppos, sz * 0.72 * breath, 0, TAU, 28, Color("#F2D06B"), 3.0 * inv_z, true)
			if cr_ic:
				draw_texture_rect(cr_ic, Rect2(ppos.x - sz * 0.48, ppos.y - sz * 0.48, sz * 0.96, sz * 0.96), false)
			var pnm := String(sim.kingdoms[pk]["title"]).to_upper()
			var pfsz := int(clampf(round(16.0 * inv_z), 14, 180))
			var ptw := tfont.get_string_size(pnm, HORIZONTAL_ALIGNMENT_LEFT, -1, pfsz).x
			var ptpos := ppos + Vector2(-ptw * 0.5, sz * 0.95)
			_draw_map_label(tfont, ptpos, pnm, pfsz, Color("#FFE875"), inv_z, 2.2)
			var pad := 14.0 * inv_z
			placed_rects.append(Rect2(ppos.x - maxf(sz, ptw * 0.5) - pad, ppos.y - sz * 0.75 - pad, maxf(sz * 2.0, ptw) + pad * 2.0, sz * 1.95 + float(pfsz) + pad * 2.0))

		# 1b. Tên các Đại Dương & Vùng Biển cổ điển (EU5 / Project Caesar Maritime Cartography)
		var sfont: Font = _serif_font if _serif_font else tfont
		var seas := [
			["B Ắ C   B Ă N G   H Ả I", Vector2(0.14, 0.14)],
			["Đ Ô N G   H Ả I   C Ổ", Vector2(0.88, 0.16)],
			["T Â Y   D Ư Ơ N G", Vector2(0.06, 0.55)],
			["N A M   H Ả I   B Í C H   T H Ủ Y", Vector2(0.50, 0.93)],
			["V Ị N H   H O À N G   K I M", Vector2(0.91, 0.86)],
		]
		for sea in seas:
			var spos := Vector2(float(sea[1].x) * _world_w(), float(sea[1].y) * _world_h())
			var sfsz := int(clampf(round(15.0 * inv_z), 13, 180))
			var stw := sfont.get_string_size(String(sea[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, sfsz).x
			draw_string(sfont, spos + Vector2(-stw * 0.5, 0.0), String(sea[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, sfsz, Color(0.58, 0.75, 0.88, 0.38))

		# 2. Tên 7 Đại lục — tự động dịch lên/xuống nếu chạm vào Vương miện Thủ đô!
		for c in sim.continents:
			var lp: Array = c["label_pos"]
			var pos := Vector2(float(lp[0]) * WORLD_SCALE, float(lp[1]) * WORLD_SCALE)
			var cname := String(c["name"]).to_upper()
			var fsz := int(clampf(round(30.0 * inv_z), 24, 340))
			var tw := tfont.get_string_size(cname, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
			var th := float(fsz) * 1.15
			var best_pos := pos
			var offsets := [0.0, -54.0 * inv_z, 54.0 * inv_z, -98.0 * inv_z, 98.0 * inv_z]
			for dy in offsets:
				var cand := pos + Vector2(0.0, dy)
				var r := Rect2(cand.x - tw * 0.5 - 8.0 * inv_z, cand.y - th * 0.7, tw + 16.0 * inv_z, th)
				if not _rects_overlap(r, placed_rects):
					best_pos = cand
					placed_rects.append(r)
					break
			var tpos := best_pos + Vector2(-tw * 0.5, fsz * 0.3)
			_draw_map_label(tfont, tpos, cname, fsz, Color("#F5E7C4"), inv_z, 2.4)
		return

	# ==========================================================================
	# CẤP 2..5 — REGIONAL / PROVINCE / DETAILED / CLOSEUP
	# ==========================================================================
	# 0. Đăng ký vùng chiếm chỗ của các huy hiệu Đạo quân trước để Tên Vương quốc không đè lên quân!
	if bool(layers["military"]):
		for a in sim.armies:
			if MegaSim.get_army_total(a) <= 0:
				continue
			var apos := _get_army_world_pos(a)
			if vis.has_point(apos):
				var abw := 72.0 * inv_z
				var abh := 28.0 * inv_z
				placed_rects.append(Rect2(apos.x - abw * 0.5, apos.y - abh - 6.0 * inv_z, abw, abh + 8.0 * inv_z))

	# 1. Sắp xếp Vương quốc theo ưu tiên (Người chơi -> Lãnh thổ lớn nhất) để chống đè nhãn
	var vis_k_indices: Array[int] = []
	for k in sim.kingdoms:
		var ki := int(k["idx"])
		if sim.k_prov_count[ki] <= 0:
			continue
		var cpos := _prov_world_pos(int(k["capital_idx"]))
		if vis.has_point(cpos):
			vis_k_indices.append(ki)
	vis_k_indices.sort_custom(func(a: int, b: int) -> bool:
		if a == pk: return true
		if b == pk: return false
		return sim.k_prov_count[a] > sim.k_prov_count[b]
	)

	for ki in vis_k_indices:
		var k: Dictionary = sim.kingdoms[ki]
		var cap := int(k["capital_idx"])
		var cpos := _prov_world_pos(cap)
		var is_player := (ki == pk)
		var kcol := Color(k["color"])

		# Thẻ Thủ đô gọn [Huy hiệu nhỏ | Tên nước]
		if bool(layers["settlements"]):
			var coa := HeraldryGenerator.get_coat_of_arms(ki, kcol)
			var tag_txt := String(k["name"])
			var tfsz := int(clampf(round(12.5 * inv_z), 8, 44))
			var tw := bfont.get_string_size(tag_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tfsz).x
			var bw := 22.0 * inv_z + tw + 8.0 * inv_z
			var bh := 20.0 * inv_z
			var bp := cpos + Vector2(-bw * 0.5, 6.0 * inv_z)
			var tag_rect := Rect2(bp.x - 3.0 * inv_z, bp.y - 3.0 * inv_z, bw + 6.0 * inv_z, bh + 6.0 * inv_z)
			if is_player or not _rects_overlap(tag_rect, placed_rects):
				placed_rects.append(tag_rect)
				draw_rect(Rect2(bp.x, bp.y, bw, bh), Color(0.067, 0.067, 0.086, 0.90), true)
				draw_rect(Rect2(bp.x, bp.y, bw, bh), Color("#E5C178") if is_player else Color(0.55, 0.48, 0.35, 0.78), false, (1.8 if is_player else 1.1) * inv_z)
				draw_texture_rect(coa, Rect2(bp.x + 2.5 * inv_z, bp.y + 2.0 * inv_z, 14.0 * inv_z, 16.0 * inv_z), false)
				draw_string(bfont, bp + Vector2(20.0 * inv_z, 14.5 * inv_z), tag_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tfsz, Color("#FFE875") if is_player else Color("#F3EFE6"))

		# Tên Vương quốc (rõ ở Regional & Province View, chống đè hoàn toàn với Thẻ Thủ đô!)
		if lod == "REGIONAL" or lod == "PROVINCE":
			var lp: Array = k["label_pos"]
			var lpos := Vector2(float(lp[0]) * WORLD_SCALE, float(lp[1]) * WORLD_SCALE)
			var kname := String(k["name"]).to_upper()
			var size_scale := clampf(sqrt(float(sim.k_prov_count[ki])) / 5.5, 0.85, 1.40)
			var base_sz := (21.0 if is_player else 14.5) * size_scale
			var fsz := int(clampf(round(base_sz * inv_z), 10, 110))
			var tw := tfont.get_string_size(kname, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
			var placed_ok := false
			var final_tpos := lpos + Vector2(-tw * 0.5, -18.0 * inv_z)
			for dy in [-18.0 * inv_z, -42.0 * inv_z, 34.0 * inv_z]:
				var cand_tpos := lpos + Vector2(-tw * 0.5, dy)
				var lr := Rect2(cand_tpos.x - 4.0 * inv_z, cand_tpos.y - float(fsz), tw + 8.0 * inv_z, float(fsz) * 1.25)
				if not _rects_overlap(lr, placed_rects):
					final_tpos = cand_tpos
					placed_rects.append(lr)
					placed_ok = true
					break
			if placed_ok or is_player:
				_draw_map_label(tfont, final_tpos, kname, fsz, Color("#FFE875") if is_player else Color("#F3EFE6"), inv_z, 1.9)

	# 2. CẤP 3, 4, 5 — MẠNG LƯỚI ĐƯỜNG GIAO THÔNG CỔ (EU5) + CHỮ TỈNH SERIF GIÃN CHỮ MỰC CHÌM
	if lod == "PROVINCE" or lod == "DETAILED" or lod == "CLOSEUP":
		# v2.8: Đường giao thông cổ nối Thủ đô & Đại thành thị trong cùng quốc gia
		var road_cnt := 0
		for pid in range(1, sim.province_count + 1):
			if road_cnt >= 160:
				break
			var lt_r := sim.prov_loc[pid]
			if lt_r > 2 and lt_r != 6 and lt_r != 9:
				continue
			var pos_r := _prov_world_pos(pid)
			if not vis.has_point(pos_r):
				continue
			var own_r := sim.prov_owner[pid]
			var nbs_r: PackedInt32Array = sim.prov_neighbors[pid]
			for nb in nbs_r:
				if nb > pid and sim.prov_owner[nb] == own_r and (sim.prov_loc[nb] <= 2 or sim.prov_loc[nb] in [6, 9] or sim.prov_market[nb] > 0):
					var nb_pos := _prov_world_pos(nb)
					draw_dashed_line(pos_r, nb_pos, Color(0.28, 0.20, 0.12, 0.42), 1.4 * inv_z, 5.0 * inv_z)
					road_cnt += 1
					if road_cnt >= 160:
						break

		# v2.8: Luồng mũi tên Thương Mại động khi bật Map Mode TRADE
		if map_mode == "TRADE":
			var t_phase := fmod(Time.get_ticks_msec() * 0.0012, 1.0)
			var flow_cnt := 0
			for ki in range(mini(sim.kingdom_count, 120)):
				if flow_cnt >= 90 or sim.k_prov_count[ki] <= 0:
					break
				var cap_a := int(sim.kingdoms[ki]["capital_idx"])
				var pa := _prov_world_pos(cap_a)
				if not vis.has_point(pa):
					continue
				for nbk in sim.k_adj_kingdoms[ki]:
					var nk := int(nbk)
					if nk <= ki or sim.k_prov_count[nk] <= 0:
						continue
					var pb := _prov_world_pos(int(sim.kingdoms[nk]["capital_idx"]))
					var at_w := sim.is_at_war(ki, nk)
					var fc := Color(0.92, 0.28, 0.25, 0.72) if at_w else Color(0.96, 0.78, 0.30, 0.76)
					draw_dashed_line(pa, pb, fc, 2.2 * inv_z, 9.0 * inv_z)
					if not at_w:
						var dot_p := pa.lerp(pb, t_phase)
						draw_circle(dot_p, 4.2 * inv_z, Color("#fff2a8"))
					flow_cnt += 1
					if flow_cnt >= 90:
						break

		var pfont: Font = _serif_font if _serif_font else tfont
		var drawn_p := 0
		var max_p := 450
		for pid in range(1, sim.province_count + 1):
			var pos := _prov_world_pos(pid)
			if not vis.has_point(pos):
				continue
			drawn_p += 1
			if drawn_p > max_p:
				break
			var lt := sim.prov_loc[pid]
			var is_cap := (lt == 0)

			# Xoay nhẹ ngẫu nhiên ổn định theo từng tỉnh (-11°..+11°) giống chữ bản đồ cổ
			var ang := float(((pid * 29) % 15) - 7) * 0.026
			draw_set_transform(pos, ang, Vector2(inv_z, inv_z))
			var p_title := _space_carto_name(sim.get_province_name(pid))
			var pfsz := 12 if lod == "PROVINCE" else (14 if lod == "DETAILED" else 16)
			var ptw := pfont.get_string_size(p_title, HORIZONTAL_ALIGNMENT_LEFT, -1, pfsz).x
			var ty_off := -26.0 if is_cap else 3.0
			draw_string(pfont, Vector2(-ptw * 0.5 + 0.8, ty_off + 0.8), p_title, HORIZONTAL_ALIGNMENT_LEFT, -1, pfsz, Color(0.98, 0.94, 0.82, 0.20))
			draw_string(pfont, Vector2(-ptw * 0.5, ty_off), p_title, HORIZONTAL_ALIGNMENT_LEFT, -1, pfsz, Color(0.05, 0.045, 0.035, 0.78))

			# v3.0: Dọn sạch nhiễu thẻ [1] trên bản đồ! Chỉ hiện Pháo đài lớn (Cấp >= 2) ở dưới chữ hoặc tất cả khi zoom cực sát (CLOSEUP)!
			var show_card := (lod == "CLOSEUP" and (sim.prov_fort[pid] > 0 or sim.prov_market[pid] > 0 or sim.prov_farm[pid] > 0)) or (sim.prov_fort[pid] >= 2 and not is_cap)
			if show_card:
				var b_ic_key := "loc_fortress" if sim.prov_fort[pid] > 0 else ("loc_trade" if sim.prov_market[pid] > 0 else "loc_farm")
				var b_lvl := sim.prov_fort[pid] + sim.prov_market[pid] + sim.prov_farm[pid]
				var tex: Texture2D = _icons.get(b_ic_key, null)
				if tex:
					draw_set_transform(pos, 0.0, Vector2(inv_z, inv_z))
					var cw := 28.0
					var ch := 18.0
					var cy := 10.0
					var cr := Rect2(-cw * 0.5, cy, cw, ch)
					draw_rect(cr, Color(0.07, 0.065, 0.08, 0.88), true)
					draw_rect(cr, Color(0.76, 0.64, 0.42, 0.78), false, 1.1)
					draw_texture_rect(tex, Rect2(-cw * 0.5 + 2.5, cy + 2.0, ch - 4.0, ch - 4.0), false)
					draw_string(bfont, Vector2(-cw * 0.5 + ch + 1.0, cy + ch - 4.5), "%d" % b_lvl, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#f2d06b"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 3. ĐẠO QUÂN, MŨI TÊN HÀNH QUÂN A*, VÂY THÀNH & GIAO TRANH
	if bool(layers["military"]):
		for a in sim.armies:
			var tot := MegaSim.get_army_total(a)
			if tot <= 0:
				continue
			var own := int(a["owner"])
			var is_mine := (own == pk)
			var is_sel := int(a["id"]) in selected_army_ids
			var apos := _get_army_world_pos(a)
			if not vis.has_point(apos) and not is_sel:
				continue

			var path: PackedInt32Array = a["path"]
			var is_ret := bool(a.get("retreating", false))
			var is_guard := bool(a.get("is_guard", false))
			var s_days := int(a.get("supply_days", 30))
			var s_src := int(a.get("supply_source_pid", -1))
			# v2.7: Vẽ Tuyến Tiếp Tế Lương Thảo chấm vàng mảnh khi chọn đạo quân (RTK14 Style!)
			if is_sel and s_src > 0 and s_src != int(a["pid"]):
				var src_p := _prov_world_pos(s_src)
				draw_dashed_line(src_p, apos, Color(0.96, 0.82, 0.34, 0.85), 2.2 * inv_z, 7.0 * inv_z)
				draw_circle(src_p, 4.5 * inv_z, Color("#f2d06b"))
			if not path.is_empty():
				var prev := apos
				var line_col := Color(0.95, 0.95, 0.98, 0.82) if is_ret else (Color("#ffe066") if is_mine else Color(0.9, 0.35, 0.3, 0.75))
				for step_pid in path:
					var nxt := _prov_world_pos(step_pid)
					draw_line(prev, nxt, line_col, (2.6 if is_ret else (3.0 if is_sel else 2.0)) * inv_z, true)
					prev = nxt
				draw_circle(prev, 5.0 * inv_z, line_col)

			var kcol := Color(sim.kingdoms[own]["color"])
			var coa := HeraldryGenerator.get_coat_of_arms(own, kcol)
			var num_txt := ("%.1fk" % (float(tot) / 1000.0)) if tot >= 10000 else ("%d" % tot)
			var nfsz := int(clampf(round(13.5 * inv_z), 7, 40))
			var nw := bfont.get_string_size(num_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, nfsz).x
			var ret_extra := (18.0 * inv_z) if is_ret else 0.0
			var bw := 22.0 * inv_z + nw + 10.0 * inv_z + ret_extra
			var bh := 22.0 * inv_z
			var bp := apos + Vector2(-bw * 0.5, -bh - 4.0 * inv_z)
			if is_sel:
				draw_rect(Rect2(bp.x - 2.5 * inv_z, bp.y - 2.5 * inv_z, bw + 5.0 * inv_z, bh + 5.0 * inv_z), Color("#ffe373"), false, 2.4 * inv_z)
			var badge_bg := Color("#3d3d45") if is_ret else (Color("#1e5e3a") if is_mine else (Color("#8f2424") if sim.is_at_war(pk, own) else Color("#243959")))
			draw_rect(Rect2(bp.x, bp.y, bw, bh), badge_bg, true)
			draw_rect(Rect2(bp.x, bp.y, bw, bh), Color("#ffffff") if is_ret else (Color("#ffe854") if (is_sel or is_mine) else Color(0.85, 0.78, 0.62, 0.85)), false, 1.3 * inv_z)
			draw_texture_rect(coa, Rect2(bp.x + 2.5 * inv_z, bp.y + 2.0 * inv_z, 15.0 * inv_z, 17.5 * inv_z), false)
			draw_string(bfont, bp + Vector2(21.0 * inv_z, 15.5 * inv_z), num_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, nfsz, Color("#ffffff"))
			# Điểm 2: Biểu tượng Cờ Trắng tháo chạy (Shattered Retreat!)
			if is_ret:
				var fx := bp.x + bw - 14.0 * inv_z
				var fy := bp.y + 4.0 * inv_z
				draw_line(Vector2(fx, fy), Vector2(fx, fy + 13.0 * inv_z), Color("#d8d8d8"), 1.6 * inv_z)
				draw_rect(Rect2(fx + 1.0 * inv_z, fy, 9.5 * inv_z, 7.0 * inv_z), Color("#ffffff"), true)
				draw_rect(Rect2(fx + 1.0 * inv_z, fy, 9.5 * inv_z, 7.0 * inv_z), Color("#202020"), false, 0.8 * inv_z)

			var mor_ratio := clampf(float(a["morale"]) / 100.0, 0.0, 1.0)
			var mor_col := Color("#4ee07a") if mor_ratio > 0.55 else (Color("#f0c446") if mor_ratio > 0.25 else Color("#e64545"))
			draw_rect(Rect2(bp.x, bp.y + bh - 2.5 * inv_z, bw * mor_ratio, 2.5 * inv_z), mor_col, true)
			# v2.7: Huy hiệu Cận Vệ Hoàng Gia (vàng) & Cảnh báo Thiếu Lương (đỏ)
			if is_guard:
				draw_rect(Rect2(bp.x - 1.5 * inv_z, bp.y - 1.5 * inv_z, bw + 3.0 * inv_z, bh + 3.0 * inv_z), Color("#ffd700"), false, 1.8 * inv_z)
			if (is_mine or is_sel) and s_days <= 8:
				var sw := 72.0 * inv_z
				var sh := 14.0 * inv_z
				var sp_r := Rect2(bp.x + (bw - sw) * 0.5, bp.y - sh - 3.0 * inv_z, sw, sh)
				draw_rect(sp_r, Color(0.55, 0.10, 0.10, 0.92), true)
				draw_rect(sp_r, Color("#f87171"), false, 1.0 * inv_z)
				draw_string(bfont, sp_r.position + Vector2(4.0 * inv_z, 10.5 * inv_z), "THIẾU LƯƠNG %dd" % s_days, HORIZONTAL_ALIGNMENT_LEFT, -1, int(clampf(round(9.5 * inv_z), 7, 26)), Color("#ffdede"))

	# Điểm 4 + v4.7 (#42): Thanh Vây thành + Khói lửa Công thành sống động ngay trên bản đồ!
	var fort_ic: Texture2D = _icons.get("loc_fortress", null)
	for pid in range(1, sim.province_count + 1):
		if sim.prov_siege_pct[pid] > 0.5:
			var sp := _prov_world_pos(pid)
			if vis.has_point(sp):
				var pct := clampf(sim.prov_siege_pct[pid], 0.0, 100.0)
				draw_set_transform(sp, 0.0, Vector2(inv_z, inv_z))
				# Khói lửa công thành bốc lên nhẹ
				for sm_i in range(4):
					var sm_t := fmod(_time_acc * 0.7 + float(sm_i) * 0.25, 1.0)
					var sm_p := Vector2(sin(_time_acc * 2.0 + float(sm_i) * 1.9) * 8.0, -4.0 - sm_t * 24.0)
					draw_circle(sm_p, 4.5 + sm_t * 5.0, Color(0.18, 0.16, 0.15, (1.0 - sm_t) * 0.55))
				draw_circle(Vector2(0, -2), 4.5 + sin(_time_acc * 9.0) * 1.2, Color(0.98, 0.45, 0.12, 0.85))
				var sbw := 68.0
				var sbh := 18.0
				var sx := -sbw * 0.5
				var sy := 10.0
				draw_rect(Rect2(sx, sy, sbw, sbh), Color(0.07, 0.06, 0.08, 0.92), true)
				draw_rect(Rect2(sx + 1.0, sy + 1.0, (sbw - 2.0) * (pct / 100.0), sbh - 2.0), Color("#d9982b"), true)
				draw_rect(Rect2(sx, sy, sbw, sbh), Color("#f2d06b"), false, 1.3)
				if fort_ic:
					draw_texture_rect(fort_ic, Rect2(sx + 2.0, sy + 1.0, 15.0, 15.0), false)
				var s_txt := "Vây %.0f%%" % pct
				draw_string(bfont, Vector2(sx + 20.0, sy + 13.0), s_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffffff"))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# v4.7 (#42): Hào quang vàng dịu quanh Thủ đô người chơi + Hạm đội & Nổi loạn (#18, #26)
	var pk_cap := int(sim.kingdoms[pk]["capital_idx"])
	if pk_cap > 0 and pk_cap <= sim.province_count:
		var cap_p := _prov_world_pos(pk_cap)
		if vis.has_point(cap_p):
			var aura_r := (26.0 + 4.0 * sin(_time_acc * 2.4)) * inv_z
			draw_arc(cap_p, aura_r, 0.0, TAU, 28, Color(0.96, 0.82, 0.36, 0.45), 2.2 * inv_z, true)
	if sim.naval_tech_sys:
		for fl in sim.naval_tech_sys.fleets:
			var fpid := int(fl["pid"])
			var fp := _prov_world_pos(fpid)
			if not vis.has_point(fp):
				continue
			var tot_s := int(fl["light"]) + int(fl["heavy"]) + int(fl["transport"])
			if tot_s <= 0:
				continue
			var is_blk := int(fl.get("blockading_pid", -1)) == fpid
			var f_r := Rect2(fp.x - 22.0 * inv_z, fp.y + 8.0 * inv_z, 44.0 * inv_z, 15.0 * inv_z)
			draw_rect(f_r, Color("#7a1d1d") if is_blk else Color("#173654"), true)
			draw_rect(f_r, Color("#f87171") if is_blk else Color("#7dd3fc"), false, 1.2 * inv_z)
			draw_string(bfont, f_r.position + Vector2(4.0 * inv_z, 11.5 * inv_z), "⚓%d" % tot_s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(clampf(round(10.5 * inv_z), 7, 26)), Color("#ffffff"))
		for reb in sim.naval_tech_sys.active_rebellions:
			var rpid := int(reb["pid"])
			var rp := _prov_world_pos(rpid)
			if vis.has_point(rp):
				draw_circle(rp + Vector2(0, -14.0 * inv_z), 9.0 * inv_z, Color(0.75, 0.14, 0.14, 0.92))
				draw_arc(rp + Vector2(0, -14.0 * inv_z), 9.0 * inv_z, 0, TAU, 16, Color("#fbbf24"), 1.6 * inv_z, true)

	# Điểm 1: Thanh Kéo Co Giao Tranh trực tiếp trên bản đồ (AoH3 Live Battle Tug-of-War Bar!)
	var sw_ic: Texture2D = _icons.get("res_military", null)
	for b in sim.active_battles:
		var bpid := int(b["pid"])
		var bp := _prov_world_pos(bpid)
		if not vis.has_point(bp):
			continue
		var atk_a := sim.get_army_by_id(int(b["atk_id"]))
		var def_a := sim.get_army_by_id(int(b["def_id"]))
		if atk_a.is_empty() or def_a.is_empty():
			continue
		var atk_tot := MegaSim.get_army_total(atk_a)
		var def_tot := MegaSim.get_army_total(def_a)
		var ak := int(b["atk_k"])
		var dk := int(b["def_k"])
		var atk_coa := HeraldryGenerator.get_coat_of_arms(ak, Color(sim.kingdoms[ak]["color"]))
		var def_coa := HeraldryGenerator.get_coat_of_arms(dk, Color(sim.kingdoms[dk]["color"]))
		var ratio := float(atk_tot) / maxf(1.0, float(atk_tot + def_tot))

		draw_set_transform(bp, 0.0, Vector2(inv_z, inv_z))
		# Biểu tượng gươm giao tranh phía trên + v3.9 Tia lửa chiến trường 2D sống động
		var pulse := 1.0 + 0.08 * sin(_time_acc * 7.0)
		draw_circle(Vector2(0, -18), 14.0 * pulse, Color(0.68, 0.12, 0.12, 0.94))
		draw_arc(Vector2(0, -18), 14.0 * pulse, 0, TAU, 20, Color("#ffe070"), 2.0, true)
		for sp_i in range(6):
			var sp_ang := _time_acc * 2.8 + float(sp_i) * (TAU / 6.0)
			var sp_rad := 16.0 + fmod(_time_acc * 28.0 + float(sp_i) * 7.0, 14.0)
			var sp_p := Vector2(cos(sp_ang) * sp_rad, -18.0 + sin(sp_ang) * sp_rad)
			draw_circle(sp_p, 1.8, Color(1.0, 0.85, 0.35, 0.85))
		if sw_ic:
			draw_texture_rect(sw_ic, Rect2(-10, -28, 20, 20), false)

		# Thanh kéo co quân số [CoA Atk | 2.4k | ====XANH====|===ĐỎ=== | 2.6k | CoA Def]
		var bar_w := 148.0
		var bar_h := 24.0
		var bx := -bar_w * 0.5
		var by := -2.0
		draw_rect(Rect2(bx, by, bar_w, bar_h), Color(0.06, 0.06, 0.09, 0.95), true)
		draw_rect(Rect2(bx, by, bar_w, bar_h), Color("#e5c178"), false, 1.5)
		draw_texture_rect(atk_coa, Rect2(bx + 3, by + 3, 15, 18), false)
		draw_texture_rect(def_coa, Rect2(bx + bar_w - 18, by + 3, 15, 18), false)

		var mid_x := bx + 22.0
		var mid_w := bar_w - 44.0
		var atk_col := Color("#2ea85d") if ak == pk else Color("#3b82f6")
		var def_col := Color("#2ea85d") if dk == pk else Color("#dc2626")
		draw_rect(Rect2(mid_x, by + 4, mid_w * ratio, 9.0), atk_col, true)
		draw_rect(Rect2(mid_x + mid_w * ratio, by + 4, mid_w * (1.0 - ratio), 9.0), def_col, true)
		draw_line(Vector2(mid_x + mid_w * ratio, by + 3), Vector2(mid_x + mid_w * ratio, by + 14), Color("#ffffff"), 1.6)

		var a_str := ("%.1fk" % (float(atk_tot) / 1000.0)) if atk_tot >= 1000 else ("%d" % atk_tot)
		var d_str := ("%.1fk" % (float(def_tot) / 1000.0)) if def_tot >= 1000 else ("%d" % def_tot)
		draw_string(bfont, Vector2(mid_x + 2, by + 22), a_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#f3efe6"))
		var dw := bfont.get_string_size(d_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		draw_string(bfont, Vector2(mid_x + mid_w - dw - 2, by + 22), d_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#f3efe6"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if _box_selecting:
		var br := Rect2(_box_start_world, _box_cur_world - _box_start_world).abs()
		draw_rect(br, Color(0.98, 0.86, 0.42, 0.18), true)
		draw_rect(br, Color("#ffe070"), false, 1.8 * inv_z)

	# v3.9: Hiệu ứng Tuyết rơi nhẹ toàn cảnh khi vào Mùa Đông (siêu nhẹ 0 node, 60 FPS!)
	if sim.season_idx == 3:
		var v_pos := vis.position
		var v_sz := vis.size
		for si in range(55):
			var fx := fmod(float((si * 97) % 1000) * 0.001 + _time_acc * 0.015 + sin(_time_acc + float(si)) * 0.01, 1.0)
			var fy := fmod(float((si * 233) % 1000) * 0.001 + _time_acc * (0.045 + float(si % 4) * 0.012), 1.0)
			if fx < 0.0: fx += 1.0
			var sp := Vector2(v_pos.x + fx * v_sz.x, v_pos.y + fy * v_sz.y)
			draw_circle(sp, (1.6 + float(si % 3) * 0.65) * inv_z, Color(0.94, 0.97, 1.0, 0.42))

extends Control
class_name MegaWorldScreen
## Clean Floating Age-of-History-3 Style UI/UX cho Đại Thế Giới (300 Vương quốc · 11.670 Tỉnh)
## - Bản đồ chiếm 85–90% màn hình · Không còn thanh Top/Bottom cồng kềnh
## - Góc trên trái: Huy hiệu lớn + Dải Tài nguyên 2 dòng (+Thu/-Chi) + Cảnh báo Chiến tranh
## - Cạnh trái: Thanh dọc Icon-only 52px + Thẻ Ngữ cảnh (Quốc gia 4x3 / Tỉnh / Ngân sách / Tuyển quân / Hòa ước)
## - Góc trên phải: Cụm Thời gian Real-Time (Pause + 1x..5x) + Outliner Đạo quân & Mục tiêu
## - Cửa sổ Báo cáo Chiến trận 2 tuyến & Sự kiện Hoàng gia nhân quả

signal back_to_classic

# ==============================================================================
# MODULE 6: UNIFIED DESIGN TOKENS (CK3 / EU4 Dark Translucent + Brushed Gold)
# ==============================================================================
const UI_BG_PANEL := Color(0.067, 0.067, 0.086, 0.90)
const UI_BG_CARD := Color(0.075, 0.075, 0.105, 0.94)
const UI_BG_BTN := Color(0.105, 0.102, 0.145, 0.94)
const UI_BG_BTN_HOV := Color(0.185, 0.165, 0.140, 0.96)
const UI_BORDER := Color(0.769, 0.627, 0.353, 0.45)
const UI_BORDER_STRONG := Color(0.769, 0.627, 0.353, 0.85)
const UI_BORDER_HOVER := Color(0.898, 0.757, 0.471, 0.95)
const UI_TEXT_PRIMARY := Color("#F3EFE6")
const UI_TEXT_MUTED := Color("#A8A29E")
const UI_TEXT_GOLD := Color("#E5C178")
const UI_TEXT_POS := Color("#4ADE80")
const UI_TEXT_NEG := Color("#F87171")
const UI_TEXT_NEUTRAL := Color("#9CA3AF")

var sim: MegaSim
var map_view: MegaMapView

var _title_font: Font
var _body_font: Font
var _theme: Theme
var _icons: Dictionary = {}
var _terrains: Dictionary = {}
var _portraits: Array[Texture2D] = []

var _ui_scales: Array[float] = [0.80, 0.90, 1.00, 1.10, 1.25, 1.50]
var _ui_scale_idx := 2
var font_offset := 0
var high_contrast := false
var card_pinned := false
var _card_history: Array[String] = []
var _nav_collapsed := true # v3.0: Mặc định dải icon dọc 58px để Bản đồ chiếm >90% màn hình (kiểu AoH3/EU4)!
var _open_nav_group := ""
var _ornate_tex_cache: Dictionary = {}
var _nav_panel: PanelContainer
var _nav_vb: VBoxContainer
var scale_btn: Button
var sfx_sys: SoundFxSys
var sfx_btn: Button

# Floating Top-Left
var top_coa_btn: Button
var res_panel: PanelContainer
var res_hb: HBoxContainer
var res_cells: Dictionary = {} # key -> {val: Label, rate: Label, box: PanelContainer}
var war_strip: HBoxContainer

# Floating Top-Right (Clock + Split Outliner Cards)
var clk_panel: PanelContainer
var date_lbl: Label
var pause_btn: Button
var speed_lbl: Label
var speed_pips: Array[ColorRect] = []
var outliner_stack: VBoxContainer
var army_outliner_panel: PanelContainer
var army_outliner_box: VBoxContainer
var mission_outliner_panel: PanelContainer
var mission_outliner_box: VBoxContainer
var _mission_collapsed := false
var outliner_panel: Control # alias to outliner_stack for backwards compatibility

# Contextual Left Card (next to 52px Icon Rail)
var left_card: PanelContainer
var card_title: Label
var card_subtitle: Label
var card_body: VBoxContainer
var _card_mode: String = "HIDDEN" # HIDDEN | COUNTRY | PROVINCE | BUDGET | BUILD | RECRUIT | TECH | PEACE | TOP20 | CHRONICLE | FINDER
var _selected_pid := -1
var _selected_kid := -1
var _peace_target_k := -1
var _peace_demands: Array[int] = []
var _peace_vassalize := false
var _peace_gold := 0

# Map-Click 1-Click Builder Brush
var _build_brush: String = "" # "" | "farm" | "market" | "fort" | "inf"
var brush_banner: PanelContainer
var brush_lbl: Label

# Selected Army Bar (Bottom-Center)
var army_bar: PanelContainer
var army_bar_lbl: Label
var army_auto_btn: Button
var _selected_army_ids: Array = []

# Bottom-Right Unified Map Mode Dock & Minimap
var br_dock: PanelContainer
var mode_toggle_btn: Button
var mm_tog_btn: Button
var mode_popup: PanelContainer
var minimap_panel: PanelContainer
var minimap_tex_rect: TextureRect
var minimap_cam_rect: ColorRect
var status_lbl: Label

# Hover Floating Tooltip, Toast, Picker Banner & Modals
var hover_panel: PanelContainer
var hover_title_lbl: Label
var hover_owner_lbl: Label
var hover_detail_lbl: Label
var hover_lbl: Label # alias to hover_title_lbl for compatibility
var toast_panel: PanelContainer
var toast_lbl: Label
var war_banner_panel: PanelContainer
var war_banner_title: Label
var war_banner_sub: Label
var paused_ribbon: PanelContainer
var event_feed_panel: PanelContainer
var event_feed_box: VBoxContainer
var council_bar_panel: PanelContainer
var council_bar_hb: HBoxContainer
var _roster_sort_key: String = "mar" # adm | mar | dip | int | loy
var _war_banner_timer := 0.0
var _live_battle_pid := -1
var selection_mode := false
var picker_banner: PanelContainer
var modal_overlay: ColorRect
var modal_box: PanelContainer
var modal_vb: VBoxContainer

const MODE_ICON_KEYS := {
	"POLITICAL": "ui_kingdom", "TERRAIN": "mode_terrain", "RESOURCES": "res_gold",
	"POPULATION": "res_population", "ECONOMY": "ui_economy", "MILITARY": "res_military",
	"STABILITY": "mode_stability", "DIPLOMACY": "ui_diplomacy", "TRADE": "loc_trade",
	"BUILDINGS": "loc_farm", "INFRASTRUCTURE": "mode_infra", "AGRICULTURE": "res_food",
	"EDUCATION": "ui_chronicle", "DEVELOPMENT": "ui_crown", "EXPLORATION": "ui_globe",
	"RELIGION": "mode_religion", "CULTURE": "mode_culture",
	"LOGISTICS": "res_food", "NOBLE_INFLUENCE": "ui_crown",
}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title_font = _load_font_safe("res://assets/fonts/BeVietnamPro-Bold.ttf")
	_body_font = _load_font_safe("res://assets/fonts/BeVietnamPro-Regular.ttf")
	if not _title_font:
		_title_font = load("res://assets/fonts/CormorantGaramond-Bold.ttf")
	if not _body_font:
		_body_font = load("res://assets/fonts/Lora-Variable.ttf")
	_load_assets()
	_load_ui_settings()

	_theme = Theme.new()
	if _body_font:
		_theme.default_font = _body_font
		_theme.default_font_size = 16 + font_offset
	theme = _theme

	sim = MegaSim.new()
	sim.load_mega_world(7007)
	sfx_sys = SoundFxSys.new()
	add_child(sfx_sys)
	if OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios"):
		_nav_collapsed = true
	_build_ui()
	sim.state_updated.connect(_refresh_hud)
	sim.day_passed.connect(_refresh_clock)
	sim.battle_finished.connect(_show_battle_report_modal)
	sim.royal_event_triggered.connect(_show_royal_event_modal)
	sim.peace_offer_received.connect(_on_ai_peace_offer)
	sim.war_banner_triggered.connect(_show_war_banner)
	_refresh_hud()

func _process(delta: float) -> void:
	if sim and sim.loaded and not selection_mode:
		sim.advance_realtime(delta)
	if hover_panel and hover_panel.visible:
		_position_hover_tooltip()
	if war_banner_panel and war_banner_panel.visible and _war_banner_timer > 0.0:
		_war_banner_timer -= delta
		if _war_banner_timer <= 0.0:
			war_banner_panel.visible = false
	_adapt_top_bar_responsive()

func _fmt_num(n: int) -> String:
	var neg := n < 0
	var s := str(absi(n))
	var out := ""
	var cnt := 0
	for i in range(s.length() - 1, -1, -1):
		if cnt > 0 and cnt % 3 == 0:
			out = "." + out
		out = s[i] + out
		cnt += 1
	return ("-" + out) if neg else out

func _position_hover_tooltip() -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 0.0:
		vp = Vector2(1920.0, 1080.0)
	var mpos := get_viewport().get_mouse_position()
	var sz := hover_panel.get_combined_minimum_size()
	sz.x = maxf(sz.x, hover_panel.size.x)
	sz.y = maxf(sz.y, hover_panel.size.y)
	var px := mpos.x + 18.0
	var py := mpos.y + 18.0
	if px + sz.x > vp.x - 14.0:
		px = mpos.x - sz.x - 16.0
	if py + sz.y > vp.y - 14.0:
		py = mpos.y - sz.y - 16.0
	hover_panel.position = Vector2(clampf(px, 10.0, maxf(10.0, vp.x - sz.x - 10.0)), clampf(py, 76.0, maxf(76.0, vp.y - sz.y - 10.0)))

func _adapt_top_bar_responsive() -> void:
	if not res_hb or not clk_panel:
		return
	var vw := get_viewport_rect().size.x
	if vw <= 0.0:
		return
	var sep := 14 if vw >= 1600.0 else (10 if vw >= 1340.0 else 7)
	if res_hb.get_theme_constant("separation") != sep:
		res_hb.add_theme_constant_override("separation", sep)
	if date_lbl:
		var dsz := 16 if vw >= 1500.0 else (14 if vw >= 1340.0 else 13)
		if date_lbl.get_theme_font_size("font_size") != dsz:
			date_lbl.add_theme_font_size_override("font_size", dsz)
	var min_clk_w := maxf(460.0, clk_panel.get_combined_minimum_size().x)
	if absf(clk_panel.offset_left - (-min_clk_w - 10.0)) > 2.0:
		clk_panel.offset_left = -min_clk_w - 10.0

func _load_font_safe(path: String) -> Font:
	if ResourceLoader.exists(path):
		var f := load(path)
		if f is Font:
			return f as Font
	var ff := FontFile.new()
	if ff.load_dynamic_font(path) == OK:
		return ff
	return null

func _load_assets() -> void:
	var icon_names := [
		"res_gold", "res_food", "res_iron", "res_manpower", "res_military",
		"res_population", "res_prosperity", "res_unrest",
		"ui_search", "ui_layers", "ui_kingdom", "ui_crown", "ui_diplomacy",
		"ui_economy", "ui_chronicle", "ui_capital", "ui_globe", "ui_save",
		"ui_load", "ui_scale", "ui_turn",
		"mode_terrain", "mode_religion", "mode_culture", "mode_infra", "mode_stability",
		"loc_capital", "loc_major_city", "loc_town", "loc_village", "loc_castle",
		"loc_fortress", "loc_port", "loc_mine", "loc_farm", "loc_trade",
	]
	for n in icon_names:
		var path := "res://assets/icons/%s.png" % n
		if ResourceLoader.exists(path):
			_icons[n] = load(path) as Texture2D

	for tkey in ["plains", "forest", "mountains", "coast", "desert", "tundra"]:
		var tpath := "res://assets/terrains/terrain_%s.jpg" % tkey
		if ResourceLoader.exists(tpath):
			_terrains[tkey] = load(tpath) as Texture2D

	for pfile in ["portrait_king_aldric.jpg", "portrait_queen_elara.jpg", "portrait_marshal_gareth.jpg", "portrait_chancellor_vance.jpg", "portrait_prince_cedric.jpg"]:
		var ppath := "res://assets/portraits/%s" % pfile
		if ResourceLoader.exists(ppath):
			_portraits.append(load(ppath) as Texture2D)

func _ic(key: String) -> Texture2D:
	return _icons.get(key, null) as Texture2D

func _get_terrain_banner(terrain_idx: int) -> Texture2D:
	match terrain_idx:
		0: return _terrains.get("plains", null) as Texture2D
		1, 7: return _terrains.get("forest", null) as Texture2D
		2, 5: return _terrains.get("mountains", null) as Texture2D
		3: return _terrains.get("coast", null) as Texture2D
		4: return _terrains.get("tundra", null) as Texture2D
		_: return _terrains.get("desert", null) as Texture2D

func _make_ornate_frame_tex(bg: Color, border: Color) -> ImageTexture:
	var key := "%s_%s" % [bg.to_html(true), border.to_html(true)]
	if _ornate_tex_cache.has(key):
		return _ornate_tex_cache[key] as ImageTexture
	var sz := 48
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var gold_hi := border.lightened(0.28)
	var gold_dim := border.darkened(0.35)
	for y in range(sz):
		var grad := 1.0 - (float(y) / float(sz)) * 0.14
		var fill := Color(bg.r * grad, bg.g * grad, bg.b * grad, bg.a)
		for x in range(sz):
			var d := mini(mini(x, sz - 1 - x), mini(y, sz - 1 - y))
			var col := fill
			# Outer dark bevel + double brushed gold hairline + ornate filigree corner brackets!
			if d == 0:
				col = Color(0.03, 0.025, 0.04, bg.a)
			elif d == 1:
				col = border
			elif d == 2:
				col = gold_dim
			elif d == 4:
				col = Color(border.r, border.g, border.b, border.a * 0.25)
			# Ornate chiseled gold corner accents (10x10 corners)
			var cx := mini(x, sz - 1 - x)
			var cy := mini(y, sz - 1 - y)
			if cx <= 9 and cy <= 9:
				if (cx <= 2 and cy <= 9) or (cy <= 2 and cx <= 9):
					col = gold_hi if (cx == 1 or cy == 1) else border
				elif cx == 4 and cy == 4:
					col = gold_hi
			img.set_pixel(x, y, col)
	var tex := ImageTexture.create_from_image(img)
	_ornate_tex_cache[key] = tex
	return tex

func _ornate_box(bg: Color, border: Color, pad_h: int = 12, pad_v: int = 8) -> StyleBoxTexture:
	var st := StyleBoxTexture.new()
	st.texture = _make_ornate_frame_tex(bg, border)
	st.texture_margin_left = 12; st.texture_margin_right = 12
	st.texture_margin_top = 12; st.texture_margin_bottom = 12
	st.content_margin_left = pad_h; st.content_margin_right = pad_h
	st.content_margin_top = pad_v; st.content_margin_bottom = pad_v
	return st

func _box(bg: Color, border: Color, bw: int = 1, r: int = 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(r)
	s.shadow_color = Color(0, 0, 0, 0.55)
	s.shadow_size = 6
	return s

func _sbtn(btn: Button, bg: Color, hov: Color, brd: Color, txt: Color = Color("#f5ebd4"), pad_v: int = 5) -> void:
	var n := _box(bg, brd, 1, 5)
	n.content_margin_left = 8; n.content_margin_right = 8
	n.content_margin_top = pad_v; n.content_margin_bottom = pad_v
	n.shadow_size = 2
	var h := _box(hov, Color("#f2d06b"), 1, 5)
	h.content_margin_left = 8; h.content_margin_right = 8
	h.content_margin_top = pad_v; h.content_margin_bottom = pad_v
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_color_override("font_color", txt)
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_constant_override("icon_max_width", 22)

func _title(lbl: Label, sz: int, col: Color = Color("#fae8bc")) -> void:
	if _title_font:
		lbl.add_theme_font_override("font", _title_font)
	lbl.add_theme_font_size_override("font_size", sz)
	lbl.add_theme_color_override("font_color", col)

func _build_ui() -> void:
	map_view = MegaMapView.new()
	add_child(map_view)
	map_view.setup(sim)
	map_view.province_clicked.connect(_on_province_clicked)
	map_view.province_hovered.connect(_on_province_hovered)
	map_view.armies_selected.connect(_on_armies_selected)
	map_view.army_march_ordered.connect(_on_army_march_ordered)
	map_view.battle_clicked.connect(_on_battle_clicked)
	map_view.camera_moved.connect(_on_camera_moved)

	var hud := CanvasLayer.new()
	hud.layer = 12
	add_child(hud)

	var root := Control.new()
	root.theme = _theme
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(root)

	# ==========================================================================
	# 1. FLOATING TOP-LEFT CREST + COMPACT 2-LINE RESOURCE BAR (Module 1 & 6)
	# ==========================================================================
	top_coa_btn = Button.new()
	top_coa_btn.offset_left = 10; top_coa_btn.offset_top = 10
	top_coa_btn.offset_right = 76; top_coa_btn.offset_bottom = 80
	top_coa_btn.z_index = 10
	top_coa_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top_coa_btn.expand_icon = true
	top_coa_btn.tooltip_text = "Mở Trang Tổng Quan Quốc Gia (7 Tab)"
	_sbtn(top_coa_btn, UI_BG_CARD, UI_BG_BTN_HOV, UI_BORDER_STRONG, UI_TEXT_PRIMARY, 4)
	top_coa_btn.add_theme_constant_override("icon_max_width", 52)
	top_coa_btn.pressed.connect(func(): _open_card("OVERVIEW"))
	root.add_child(top_coa_btn)

	res_panel = PanelContainer.new()
	res_panel.offset_left = 82; res_panel.offset_top = 10
	res_panel.z_index = 10
	res_panel.add_theme_stylebox_override("panel", _ornate_box(UI_BG_PANEL, UI_BORDER_STRONG, 12, 5))
	root.add_child(res_panel)

	res_hb = HBoxContainer.new()
	res_hb.add_theme_constant_override("separation", 16)
	res_panel.add_child(res_hb)

	for spec in [
		["gold", "res_gold", "Ngân khố Vàng & Thu/Chi ròng tháng"],
		["food", "res_food", "Kho Lương thực & Sản lượng ròng"],
		["iron", "res_iron", "Kho Sắt & Nguyên liệu"],
		["mp", "res_manpower", "Nhân lực dự bị"],
		["legacy", "mode_religion", "Công nghệ & Điểm Di sản"],
		["diplo", "ui_diplomacy", "Điểm Ngoại giao"],
		["army", "res_military", "Tổng Quân lực hiện có"],
	]:
		var cell := PanelContainer.new()
		cell.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		cell.tooltip_text = spec[2]
		var chb := HBoxContainer.new()
		chb.add_theme_constant_override("separation", 6)
		cell.add_child(chb)
		var ic := TextureRect.new()
		ic.texture = _ic(spec[1])
		ic.custom_minimum_size = Vector2(24, 24)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		chb.add_child(ic)
		var cvb := VBoxContainer.new()
		cvb.add_theme_constant_override("separation", -2)
		var vl := Label.new()
		if _title_font: vl.add_theme_font_override("font", _title_font)
		vl.add_theme_font_size_override("font_size", 17)
		vl.add_theme_color_override("font_color", UI_TEXT_PRIMARY)
		var rl := Label.new()
		rl.add_theme_font_size_override("font_size", 13)
		rl.add_theme_color_override("font_color", UI_TEXT_POS)
		cvb.add_child(vl); cvb.add_child(rl)
		chb.add_child(cvb)
		res_hb.add_child(cell)
		res_cells[spec[0]] = {"val": vl, "rate": rl, "box": cell}

	# Hàng huy hiệu Chiến tranh đang diễn ra ngay dưới thanh tài nguyên
	war_strip = HBoxContainer.new()
	war_strip.offset_left = 82; war_strip.offset_top = 72
	war_strip.z_index = 10
	war_strip.add_theme_constant_override("separation", 8)
	root.add_child(war_strip)

	# ==========================================================================
	# 2. THANH ĐIỀU HƯỚNG 3 NHÓM NGHIỆP VỤ SẠCH ĐẸP (Module 3 — Không còn A..H)
	# ==========================================================================
	_nav_panel = PanelContainer.new()
	_nav_panel.offset_left = 10; _nav_panel.offset_top = 88
	_nav_panel.offset_right = 58 if _nav_collapsed else 232
	_nav_panel.z_index = 12
	_nav_panel.add_theme_stylebox_override("panel", _ornate_box(UI_BG_PANEL, UI_BORDER_STRONG, 7, 7))
	root.add_child(_nav_panel)

	_nav_vb = VBoxContainer.new()
	_nav_vb.add_theme_constant_override("separation", 4)
	_nav_panel.add_child(_nav_vb)
	_rebuild_left_nav()

	# ==========================================================================
	# 3. RIGHT CONTEXTUAL INSPECTOR (Cạnh phải · Có Quay lại / Ghim / Đóng — Bản đồ luôn rộng!)
	# ==========================================================================
	left_card = PanelContainer.new()
	left_card.anchor_left = 1.0; left_card.anchor_right = 1.0
	left_card.offset_left = -560; left_card.offset_right = -12
	left_card.offset_top = 68
	left_card.anchor_bottom = 1.0; left_card.offset_bottom = -64
	left_card.z_index = 40
	left_card.add_theme_stylebox_override("panel", _ornate_box(UI_BG_CARD, UI_BORDER_HOVER, 14, 12))
	left_card.visible = false
	root.add_child(left_card)

	var lcvb := VBoxContainer.new()
	lcvb.add_theme_constant_override("separation", 8)
	left_card.add_child(lcvb)

	var lch := HBoxContainer.new()
	lch.add_theme_constant_override("separation", 5)
	var lcht := VBoxContainer.new()
	lcht.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_title = Label.new()
	_title(card_title, 22, Color("#ffe8a6"))
	card_subtitle = Label.new()
	card_subtitle.add_theme_font_size_override("font_size", 14)
	card_subtitle.add_theme_color_override("font_color", Color("#d0c7b0"))
	lcht.add_child(card_title); lcht.add_child(card_subtitle)
	var lc_back := Button.new(); lc_back.text = "←"; lc_back.tooltip_text = "Quay lại bảng trước"
	lc_back.add_theme_font_size_override("font_size", 15)
	_sbtn(lc_back, Color("#1c1b26"), Color("#302d40"), Color("#8c6d38"))
	lc_back.pressed.connect(_go_back_card)
	var lc_pin := Button.new(); lc_pin.text = "Ghim"; lc_pin.tooltip_text = "Ghim bảng không tự đóng khi bấm ra ngoài"
	lc_pin.add_theme_font_size_override("font_size", 14)
	_sbtn(lc_pin, Color("#1c2420"), Color("#2c3c34"), Color("#8c6d38"))
	lc_pin.pressed.connect(func():
		card_pinned = not card_pinned
		lc_pin.text = "Đã Ghim" if card_pinned else "Ghim"
		_toast("Đã ghim bảng thông tin!" if card_pinned else "Đã bỏ ghim bảng thông tin.")
	)
	var lc_close := Button.new()
	lc_close.text = "✕"
	lc_close.add_theme_font_size_override("font_size", 15)
	_sbtn(lc_close, Color("#241b1c"), Color("#5c2424"), Color("#8c6d38"))
	lc_close.pressed.connect(_close_card)
	lch.add_child(lcht); lch.add_child(lc_back); lch.add_child(lc_pin); lch.add_child(lc_close)
	lcvb.add_child(lch)
	lcvb.add_child(HSeparator.new())

	var lc_scroll := ScrollContainer.new()
	lc_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lc_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lcvb.add_child(lc_scroll)
	card_body = VBoxContainer.new()
	card_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_body.add_theme_constant_override("separation", 8)
	lc_scroll.add_child(card_body)

	# ==========================================================================
	# 4. FLOATING TOP-RIGHT CLOCK (5-Pip Speed + Play/Pause) + SPLIT OUTLINER CARDS
	# ==========================================================================
	clk_panel = PanelContainer.new()
	clk_panel.anchor_left = 1.0; clk_panel.anchor_right = 1.0
	clk_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	clk_panel.offset_left = -590; clk_panel.offset_right = -10
	clk_panel.offset_top = 10; clk_panel.offset_bottom = 60
	clk_panel.z_index = 10
	clk_panel.add_theme_stylebox_override("panel", _ornate_box(UI_BG_PANEL, UI_BORDER_STRONG, 10, 4))
	root.add_child(clk_panel)

	var chb := HBoxContainer.new()
	chb.add_theme_constant_override("separation", 6)
	clk_panel.add_child(chb)

	var spd_dn := Button.new(); spd_dn.text = "−"; spd_dn.add_theme_font_size_override("font_size", 15)
	spd_dn.tooltip_text = "Giảm tốc độ thời gian (-)"
	_sbtn(spd_dn, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER)
	spd_dn.pressed.connect(func(): sim.set_speed(sim.speed_idx - 1))
	chb.add_child(spd_dn)

	# Visual 5-pip speed indicator + label
	var spd_vb := VBoxContainer.new()
	spd_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	spd_vb.add_theme_constant_override("separation", 2)
	speed_lbl = Label.new(); speed_lbl.text = "2x"
	speed_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _title_font: speed_lbl.add_theme_font_override("font", _title_font)
	speed_lbl.add_theme_font_size_override("font_size", 14)
	speed_lbl.add_theme_color_override("font_color", UI_TEXT_GOLD)
	spd_vb.add_child(speed_lbl)
	var pip_hb := HBoxContainer.new()
	pip_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	pip_hb.add_theme_constant_override("separation", 3)
	speed_pips.clear()
	for pi in range(5):
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(7, 5)
		pip.color = UI_TEXT_GOLD if pi < 2 else Color(0.32, 0.30, 0.28, 0.7)
		pip_hb.add_child(pip)
		speed_pips.append(pip)
	spd_vb.add_child(pip_hb)
	chb.add_child(spd_vb)

	var spd_up := Button.new(); spd_up.text = "+"; spd_up.add_theme_font_size_override("font_size", 15)
	spd_up.tooltip_text = "Tăng tốc độ thời gian (+)"
	_sbtn(spd_up, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER)
	spd_up.pressed.connect(func(): sim.set_speed(sim.speed_idx + 1))
	chb.add_child(spd_up)

	date_lbl = Label.new()
	date_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	date_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title(date_lbl, 16, UI_TEXT_PRIMARY)
	chb.add_child(date_lbl)

	pause_btn = Button.new(); pause_btn.text = "⏸ Dừng"
	pause_btn.tooltip_text = "Phím Space để Tạm dừng / Chạy Thời gian thực"
	pause_btn.add_theme_font_size_override("font_size", 14)
	_sbtn(pause_btn, Color("#5e3612"), Color("#7d4919"), Color("#f59e0b"), Color("#fff7e0"), 4)
	pause_btn.pressed.connect(func(): sim.toggle_pause())
	chb.add_child(pause_btn)

	scale_btn = Button.new(); scale_btn.text = "%d%%" % int(round(_ui_scales[_ui_scale_idx] * 100.0))
	scale_btn.tooltip_text = "Cài Đặt Giao Diện: UI Scale (80–150%), Cỡ chữ & Tương phản cao"
	scale_btn.add_theme_font_size_override("font_size", 13)
	_sbtn(scale_btn, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER)
	scale_btn.pressed.connect(func(): _open_card("UI_SETTINGS"))
	chb.add_child(scale_btn)

	var sv_b := Button.new(); sv_b.icon = _ic("ui_save"); sv_b.tooltip_text = "Quản Lý Lưu / Tải (4 Ô Save ZSTD v13)"
	_sbtn(sv_b, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER)
	sv_b.pressed.connect(func(): _show_save_load_modal())
	chb.add_child(sv_b)

	var ld_b := Button.new(); ld_b.icon = _ic("ui_load"); ld_b.tooltip_text = "Tải Nhanh Save Gần Nhất"
	_sbtn(ld_b, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER)
	ld_b.pressed.connect(func():
		var r := sim.load_delta_compressed()
		_toast("Đã tải Save v13 (%.1f ms)" % float(r.get("ms", 0)) if bool(r["ok"]) else String(r.get("error", "")))
	)
	chb.add_child(ld_b)

	sfx_btn = Button.new(); sfx_btn.text = "🔊"; sfx_btn.tooltip_text = "Bật/Tắt Âm thanh tương tác"
	sfx_btn.add_theme_font_size_override("font_size", 14)
	_sbtn(sfx_btn, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER)
	sfx_btn.pressed.connect(func():
		if sfx_sys:
			sfx_sys.set_muted(not sfx_sys.muted)
			sfx_btn.text = "🔇" if sfx_sys.muted else "🔊"
	)
	chb.add_child(sfx_btn)

	# MODULE 4: 2 THẺ OUTLINER TÁCH BIỆT GÓC PHẢI (Đạo quân + Mục tiêu có ProgressBar)
	outliner_stack = VBoxContainer.new()
	outliner_stack.anchor_left = 1.0; outliner_stack.anchor_right = 1.0
	outliner_stack.offset_left = -290; outliner_stack.offset_right = -10
	outliner_stack.offset_top = 68
	outliner_stack.z_index = 10
	outliner_stack.add_theme_constant_override("separation", 10)
	root.add_child(outliner_stack)
	outliner_panel = outliner_stack

	army_outliner_panel = PanelContainer.new()
	army_outliner_panel.add_theme_stylebox_override("panel", _ornate_box(UI_BG_PANEL, UI_BORDER_STRONG, 10, 8))
	outliner_stack.add_child(army_outliner_panel)
	army_outliner_box = VBoxContainer.new()
	army_outliner_box.add_theme_constant_override("separation", 6)
	army_outliner_panel.add_child(army_outliner_box)

	mission_outliner_panel = PanelContainer.new()
	mission_outliner_panel.add_theme_stylebox_override("panel", _ornate_box(UI_BG_PANEL, UI_BORDER_STRONG, 10, 8))
	outliner_stack.add_child(mission_outliner_panel)
	mission_outliner_box = VBoxContainer.new()
	mission_outliner_box.add_theme_constant_override("separation", 6)
	mission_outliner_panel.add_child(mission_outliner_box)

	# ==========================================================================
	# 5. BOTTOM-CENTER SELECTED ARMY BAR + BUILD BRUSH BANNER
	# ==========================================================================
	army_bar = PanelContainer.new()
	army_bar.anchor_left = 0.5; army_bar.anchor_right = 0.5
	army_bar.anchor_top = 1.0; army_bar.anchor_bottom = 1.0
	army_bar.offset_left = -350; army_bar.offset_right = 350
	army_bar.offset_top = -78; army_bar.offset_bottom = -14
	army_bar.add_theme_stylebox_override("panel", _box(Color(0.09, 0.11, 0.10, 0.96), Color("#f2d06b"), 2, 8))
	army_bar.visible = false
	root.add_child(army_bar)

	var ahb := HBoxContainer.new()
	ahb.add_theme_constant_override("separation", 10)
	army_bar.add_child(ahb)
	army_bar_lbl = Label.new()
	army_bar_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	army_bar_lbl.add_theme_font_size_override("font_size", 14)
	army_bar_lbl.add_theme_color_override("font_color", Color("#fff5d8"))
	ahb.add_child(army_bar_lbl)

	army_auto_btn = Button.new()
	army_auto_btn.text = "Tự Động Đánh: TẮT"
	army_auto_btn.add_theme_font_size_override("font_size", 14)
	_sbtn(army_auto_btn, Color("#24364a"), Color("#324d6b"), Color("#78a8d9"))
	army_auto_btn.pressed.connect(func():
		for aid in _selected_army_ids:
			sim.toggle_army_auto(int(aid))
		_refresh_army_bar()
	)
	ahb.add_child(army_auto_btn)

	brush_banner = PanelContainer.new()
	brush_banner.anchor_left = 0.5; brush_banner.anchor_right = 0.5
	brush_banner.offset_left = -280; brush_banner.offset_right = 280
	brush_banner.offset_top = 66; brush_banner.offset_bottom = 104
	brush_banner.add_theme_stylebox_override("panel", _box(Color(0.11, 0.24, 0.17, 0.96), Color("#82cfa6"), 2, 7))
	brush_banner.visible = false
	root.add_child(brush_banner)
	var bbhb := HBoxContainer.new()
	brush_banner.add_child(bbhb)
	brush_lbl = Label.new(); brush_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brush_lbl.add_theme_font_size_override("font_size", 14)
	bbhb.add_child(brush_lbl)
	var bstop := Button.new(); bstop.text = "Tắt Cọ (Esc)"
	_sbtn(bstop, Color("#521e1e"), Color("#782b2b"), Color("#e08b82"))
	bstop.pressed.connect(func(): _set_build_brush(""))
	bbhb.add_child(bstop)

	# ==========================================================================
	# 6. MODULE 5: UNIFIED BOTTOM-RIGHT MAP MODE & CAMERA DOCK + MINIMAP
	# ==========================================================================
	var br_hb := HBoxContainer.new()
	br_hb.anchor_left = 1.0; br_hb.anchor_right = 1.0
	br_hb.anchor_top = 1.0; br_hb.anchor_bottom = 1.0
	br_hb.offset_left = -700; br_hb.offset_right = -10
	br_hb.offset_top = -56; br_hb.offset_bottom = -10
	br_hb.alignment = BoxContainer.ALIGNMENT_END
	br_hb.z_index = 12
	br_hb.add_theme_constant_override("separation", 8)
	root.add_child(br_hb)

	var leg_box := PanelContainer.new()
	leg_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var leg_st := _box(UI_BG_PANEL, UI_BORDER, 1, 7)
	leg_st.content_margin_left = 10; leg_st.content_margin_right = 10
	leg_st.content_margin_top = 6; leg_st.content_margin_bottom = 6
	leg_box.add_theme_stylebox_override("panel", leg_st)
	status_lbl = Label.new()
	status_lbl.text = "WORLD · Chính trị"
	status_lbl.clip_text = true
	status_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	status_lbl.add_theme_font_size_override("font_size", 13)
	status_lbl.add_theme_color_override("font_color", UI_TEXT_PRIMARY)
	leg_box.add_child(status_lbl)
	br_hb.add_child(leg_box)

	# Unified Dock Container (Zoom +, Zoom -, Capital, World, Map Mode, Minimap)
	br_dock = PanelContainer.new()
	br_dock.add_theme_stylebox_override("panel", _ornate_box(UI_BG_PANEL, UI_BORDER_STRONG, 7, 4))
	br_hb.add_child(br_dock)

	var dock_hb := HBoxContainer.new()
	dock_hb.add_theme_constant_override("separation", 5)
	br_dock.add_child(dock_hb)

	for tbtn in [
		["+", "Phóng to bản đồ (Cuộn lên)", func(): map_view._zoom_at(get_viewport_rect().size * 0.5, 0.35 * map_view._target_zoom)],
		["−", "Thu nhỏ bản đồ (Cuộn xuống)", func(): map_view._zoom_at(get_viewport_rect().size * 0.5, -0.28 * map_view._target_zoom)],
		["🏰", "Về Thủ Đô (Phím H)", func(): map_view.focus_on_province(int(sim.kingdoms[sim.player_kingdom_idx]["capital_idx"]), 0.85)],
		["🌍", "Toàn Thế Giới (Phím G)", func(): map_view.reset_camera()],
	]:
		var tb := Button.new()
		tb.text = tbtn[0]; tb.tooltip_text = tbtn[1]
		tb.custom_minimum_size = Vector2(38, 38)
		tb.add_theme_font_size_override("font_size", 16)
		_sbtn(tb, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER, UI_TEXT_GOLD, 3)
		tb.pressed.connect(func():
			if sfx_sys: sfx_sys.play_click()
			tbtn[2].call()
		)
		dock_hb.add_child(tb)

	var dock_sep := ColorRect.new()
	dock_sep.custom_minimum_size = Vector2(1, 26)
	dock_sep.color = UI_BORDER
	dock_hb.add_child(dock_sep)

	mode_toggle_btn = Button.new()
	mode_toggle_btn.text = "Chính trị ▴"
	mode_toggle_btn.icon = _ic("ui_layers")
	mode_toggle_btn.custom_minimum_size = Vector2(0, 38)
	mode_toggle_btn.tooltip_text = "Chọn 19 Chế độ hiển thị Bản đồ (Phím 1-4)"
	mode_toggle_btn.add_theme_font_size_override("font_size", 14)
	_sbtn(mode_toggle_btn, Color("#241e14"), UI_BG_BTN_HOV, UI_BORDER_HOVER, UI_TEXT_GOLD, 4)
	mode_toggle_btn.pressed.connect(func():
		mode_popup.visible = not mode_popup.visible
		if mode_popup.visible:
			minimap_panel.visible = false
	)
	dock_hb.add_child(mode_toggle_btn)

	mm_tog_btn = Button.new()
	mm_tog_btn.icon = _ic("ui_globe")
	mm_tog_btn.custom_minimum_size = Vector2(38, 38)
	mm_tog_btn.tooltip_text = "Bật / Tắt Bản đồ thu nhỏ (Minimap)"
	_sbtn(mm_tog_btn, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER, UI_TEXT_PRIMARY, 4)
	mm_tog_btn.pressed.connect(func():
		minimap_panel.visible = not minimap_panel.visible
		if minimap_panel.visible:
			mode_popup.visible = false
	)
	dock_hb.add_child(mm_tog_btn)

	mode_popup = PanelContainer.new()
	mode_popup.anchor_left = 1.0; mode_popup.anchor_right = 1.0
	mode_popup.anchor_top = 1.0; mode_popup.anchor_bottom = 1.0
	mode_popup.offset_left = -450; mode_popup.offset_right = -10
	mode_popup.offset_top = -300; mode_popup.offset_bottom = -64
	mode_popup.z_index = 45
	mode_popup.add_theme_stylebox_override("panel", _box(UI_BG_CARD, UI_BORDER_HOVER, 2, 8))
	mode_popup.visible = false
	root.add_child(mode_popup)

	var mgrid := GridContainer.new(); mgrid.columns = 3
	mgrid.add_theme_constant_override("h_separation", 6); mgrid.add_theme_constant_override("v_separation", 6)
	mode_popup.add_child(mgrid)
	for m in MegaMapView.MAP_MODES:
		var mb := Button.new()
		mb.text = m["label"]
		var mk: String = m["id"]
		mb.icon = _ic(String(MODE_ICON_KEYS.get(mk, "ui_layers")))
		mb.add_theme_font_size_override("font_size", 14)
		_sbtn(mb, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER)
		mb.pressed.connect(func():
			map_view.set_map_mode(mk)
			mode_toggle_btn.text = "%s ▴" % m["label"]
			mode_popup.visible = false
		)
		mgrid.add_child(mb)

	minimap_panel = PanelContainer.new()
	minimap_panel.anchor_left = 1.0; minimap_panel.anchor_right = 1.0
	minimap_panel.anchor_top = 1.0; minimap_panel.anchor_bottom = 1.0
	minimap_panel.offset_left = -254; minimap_panel.offset_right = -10
	minimap_panel.offset_top = -186; minimap_panel.offset_bottom = -64
	minimap_panel.z_index = 45
	minimap_panel.add_theme_stylebox_override("panel", _box(Color("#0e0d12"), UI_BORDER_HOVER, 2, 7))
	minimap_panel.visible = false
	root.add_child(minimap_panel)

	minimap_tex_rect = TextureRect.new()
	minimap_tex_rect.texture = load("res://data/mega_world/world_relief.jpg")
	minimap_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	minimap_tex_rect.stretch_mode = TextureRect.STRETCH_SCALE
	minimap_tex_rect.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			var lp: Vector2 = ev.position
			map_view.jump_to_world_pos(Vector2(clampf(lp.x / maxf(1.0, minimap_tex_rect.size.x), 0.0, 1.0) * float(sim.map_width) * MegaMapView.WORLD_SCALE, clampf(lp.y / maxf(1.0, minimap_tex_rect.size.y), 0.0, 1.0) * float(sim.map_height) * MegaMapView.WORLD_SCALE))
	)
	minimap_panel.add_child(minimap_tex_rect)
	minimap_cam_rect = ColorRect.new()
	minimap_cam_rect.color = Color(0.98, 0.85, 0.45, 0.34)
	minimap_cam_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap_tex_rect.add_child(minimap_cam_rect)

	# ==========================================================================
	# 7. MODULE 1: FLOATING CURSOR HOVER TOOLTIP (KHÔNG CÒN ĐÈ TOP BAR!), TOAST & MODALS
	# ==========================================================================
	hover_panel = PanelContainer.new()
	hover_panel.z_index = 120
	var hst := _box(Color(0.06, 0.06, 0.085, 0.95), UI_BORDER_HOVER, 1, 7)
	hst.content_margin_left = 12; hst.content_margin_right = 12
	hst.content_margin_top = 8; hst.content_margin_bottom = 8
	hover_panel.add_theme_stylebox_override("panel", hst)
	hover_panel.visible = false
	hover_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hover_panel)

	var hvb := VBoxContainer.new()
	hvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hvb.add_theme_constant_override("separation", 2)
	hover_panel.add_child(hvb)

	hover_title_lbl = Label.new()
	hover_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title(hover_title_lbl, 15, UI_TEXT_GOLD)
	hvb.add_child(hover_title_lbl)
	hover_lbl = hover_title_lbl

	hover_owner_lbl = Label.new()
	hover_owner_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hover_owner_lbl.add_theme_font_size_override("font_size", 13)
	hover_owner_lbl.add_theme_color_override("font_color", UI_TEXT_PRIMARY)
	hvb.add_child(hover_owner_lbl)

	hover_detail_lbl = Label.new()
	hover_detail_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hover_detail_lbl.add_theme_font_size_override("font_size", 12)
	hover_detail_lbl.add_theme_color_override("font_color", UI_TEXT_MUTED)
	hvb.add_child(hover_detail_lbl)

	toast_panel = PanelContainer.new()
	toast_panel.anchor_left = 0.5; toast_panel.anchor_right = 0.5
	toast_panel.anchor_top = 1.0; toast_panel.anchor_bottom = 1.0
	toast_panel.offset_left = -330; toast_panel.offset_right = 330
	toast_panel.offset_top = -124; toast_panel.offset_bottom = -86
	toast_panel.z_index = 140
	toast_panel.add_theme_stylebox_override("panel", _box(Color(0.10, 0.09, 0.075, 0.96), UI_BORDER_HOVER, 2, 7))
	toast_panel.visible = false; toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(toast_panel)
	toast_lbl = Label.new(); toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_lbl.add_theme_font_size_override("font_size", 15)
	toast_lbl.add_theme_color_override("font_color", UI_TEXT_PRIMARY)
	toast_panel.add_child(toast_lbl)

	# Điểm 5: Dải Banner Chiến Tranh / Thắng Trận gọn (không chặn chuột, tự ẩn!)
	war_banner_panel = PanelContainer.new()
	war_banner_panel.anchor_left = 0.5; war_banner_panel.anchor_right = 0.5
	war_banner_panel.offset_left = -260; war_banner_panel.offset_right = 260
	war_banner_panel.offset_top = 72; war_banner_panel.offset_bottom = 128
	war_banner_panel.z_index = 135
	war_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	war_banner_panel.visible = false
	root.add_child(war_banner_panel)
	var wb_vb := VBoxContainer.new()
	wb_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wb_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	wb_vb.add_theme_constant_override("separation", 2)
	war_banner_panel.add_child(wb_vb)
	war_banner_title = Label.new()
	war_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	war_banner_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title(war_banner_title, 17, UI_TEXT_GOLD)
	wb_vb.add_child(war_banner_title)
	war_banner_sub = Label.new()
	war_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	war_banner_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	war_banner_sub.add_theme_font_size_override("font_size", 13)
	war_banner_sub.add_theme_color_override("font_color", UI_TEXT_PRIMARY)
	wb_vb.add_child(war_banner_sub)

	# AoH3 Thin Top-Center PAUSED Ribbon (chỉ hiện khi tạm dừng, không chặn chuột!)
	paused_ribbon = PanelContainer.new()
	paused_ribbon.anchor_left = 0.5; paused_ribbon.anchor_right = 0.5
	paused_ribbon.offset_left = -82; paused_ribbon.offset_right = 82
	paused_ribbon.offset_top = 12; paused_ribbon.offset_bottom = 38
	paused_ribbon.z_index = 15
	paused_ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pr_st := _box(Color(0.06, 0.055, 0.075, 0.88), UI_BORDER_STRONG, 1, 5)
	pr_st.content_margin_left = 10; pr_st.content_margin_right = 10
	pr_st.content_margin_top = 2; pr_st.content_margin_bottom = 2
	paused_ribbon.add_theme_stylebox_override("panel", pr_st)
	var pr_lbl := Label.new()
	pr_lbl.text = "⏸ TẠM DỪNG"
	pr_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pr_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title(pr_lbl, 13, UI_TEXT_GOLD)
	paused_ribbon.add_child(pr_lbl)
	root.add_child(paused_ribbon)

	# AoH3 Bottom-Right Live War / Siege Notification Feed (xếp ngay trên Dock góc dưới phải!)
	event_feed_panel = PanelContainer.new()
	event_feed_panel.anchor_left = 1.0; event_feed_panel.anchor_right = 1.0
	event_feed_panel.anchor_top = 1.0; event_feed_panel.anchor_bottom = 1.0
	event_feed_panel.offset_left = -320; event_feed_panel.offset_right = -10
	event_feed_panel.offset_top = -172; event_feed_panel.offset_bottom = -64
	event_feed_panel.z_index = 11
	var ef_st := _box(Color(0.06, 0.06, 0.085, 0.84), UI_BORDER, 1, 7)
	ef_st.content_margin_left = 8; ef_st.content_margin_right = 8
	ef_st.content_margin_top = 6; ef_st.content_margin_bottom = 6
	event_feed_panel.add_theme_stylebox_override("panel", ef_st)
	root.add_child(event_feed_panel)
	event_feed_box = VBoxContainer.new()
	event_feed_box.add_theme_constant_override("separation", 3)
	event_feed_panel.add_child(event_feed_box)

	# v2.5 KoH2-Style Bottom-Center 6-Portrait Royal Council Quick Bar (tự ẩn khi chọn đạo quân!)
	council_bar_panel = PanelContainer.new()
	council_bar_panel.anchor_left = 0.5; council_bar_panel.anchor_right = 0.5
	council_bar_panel.anchor_top = 1.0; council_bar_panel.anchor_bottom = 1.0
	council_bar_panel.offset_left = -228; council_bar_panel.offset_right = 228
	council_bar_panel.offset_top = -74; council_bar_panel.offset_bottom = -10
	council_bar_panel.z_index = 14
	council_bar_panel.add_theme_stylebox_override("panel", _ornate_box(UI_BG_PANEL, UI_BORDER_STRONG, 8, 5))
	root.add_child(council_bar_panel)
	council_bar_hb = HBoxContainer.new()
	council_bar_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	council_bar_hb.add_theme_constant_override("separation", 6)
	council_bar_panel.add_child(council_bar_hb)

	picker_banner = PanelContainer.new()
	picker_banner.anchor_left = 0.5; picker_banner.anchor_right = 0.5
	picker_banner.offset_left = -380; picker_banner.offset_right = 380
	picker_banner.offset_top = 14; picker_banner.offset_bottom = 72
	picker_banner.z_index = 60
	picker_banner.add_theme_stylebox_override("panel", _box(UI_BG_CARD, UI_BORDER_HOVER, 2, 8))
	picker_banner.visible = false
	root.add_child(picker_banner)
	var phb := HBoxContainer.new(); phb.add_theme_constant_override("separation", 10)
	picker_banner.add_child(phb)
	var plbl := Label.new(); plbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title(plbl, 19, UI_TEXT_GOLD)
	plbl.text = "CHỌN 1 TRONG 300 VƯƠNG QUỐC TRÊN BẢN ĐỒ ĐỂ KHỞI CHƠI!"
	phb.add_child(plbl)
	var rnd_b := Button.new(); rnd_b.text = "Ngẫu Nhiên"; rnd_b.icon = _ic("ui_globe")
	_sbtn(rnd_b, Color("#24364a"), Color("#34506e"), Color("#78a8d9"))
	rnd_b.pressed.connect(func():
		var rk := randi() % sim.kingdom_count
		map_view.focus_on_province(int(sim.kingdoms[rk]["capital_idx"]), 1.75)
	)
	phb.add_child(rnd_b)

	# Modal trung tâm (Báo cáo Chiến trận / Sự kiện Hoàng gia / Xác nhận Tuyên chiến)
	modal_overlay = ColorRect.new()
	modal_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal_overlay.color = Color(0, 0, 0, 0.62)
	modal_overlay.z_index = 200
	modal_overlay.visible = false
	root.add_child(modal_overlay)
	var mc := CenterContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal_overlay.add_child(mc)
	modal_box = PanelContainer.new()
	modal_box.custom_minimum_size = Vector2(560, 0)
	modal_box.add_theme_stylebox_override("panel", _ornate_box(Color(0.085, 0.08, 0.115, 0.98), UI_BORDER_HOVER, 18, 16))
	mc.add_child(modal_box)
	modal_vb = VBoxContainer.new()
	modal_vb.add_theme_constant_override("separation", 10)
	modal_box.add_child(modal_vb)

# ==============================================================================
# KEYBOARD SHORTCUTS & PUBLIC API (Tương thích WorldMapMain & Acceptance Test)
# ==============================================================================
func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed):
		return
	var ke := event as InputEventKey
	if ke.keycode == KEY_SPACE:
		sim.toggle_pause()
	elif ke.keycode == KEY_EQUAL or ke.keycode == KEY_KP_ADD:
		sim.set_speed(sim.speed_idx + 1)
	elif ke.keycode == KEY_MINUS or ke.keycode == KEY_KP_SUBTRACT:
		sim.set_speed(sim.speed_idx - 1)
	elif ke.keycode == KEY_H:
		map_view.focus_on_province(int(sim.kingdoms[sim.player_kingdom_idx]["capital_idx"]), 0.78)
	elif ke.keycode == KEY_F:
		map_view.focus_on_player_kingdom()
	elif ke.keycode == KEY_G:
		map_view.reset_camera()
	elif ke.keycode == KEY_ESCAPE:
		if _build_brush != "":
			_set_build_brush("")
		elif modal_overlay.visible:
			modal_overlay.visible = false
		else:
			_close_card()
	elif ke.ctrl_pressed and ke.keycode == KEY_F:
		_open_card("FINDER")
	elif ke.keycode == KEY_1:
		set_layer_mode("POLITICAL")
	elif ke.keycode == KEY_2:
		set_layer_mode("ECONOMY")
	elif ke.keycode == KEY_3:
		set_layer_mode("MILITARY")
	elif ke.keycode == KEY_4:
		set_layer_mode("DIPLOMACY")
	elif ke.keycode == KEY_F1:
		_toggle_nav_group("NATION")
	elif ke.keycode == KEY_F2:
		_toggle_nav_group("DOMESTIC")
	elif ke.keycode == KEY_F3:
		_toggle_nav_group("DYNASTY_GRP")
	elif ke.keycode == KEY_F4:
		_toggle_nav_group("ECONOMY")
	elif ke.keycode == KEY_F5:
		_toggle_nav_group("MILITARY")
	elif ke.keycode == KEY_F6:
		_toggle_nav_group("DIPLOMACY")
	elif ke.keycode == KEY_F7:
		_toggle_nav_group("TERRITORY")
	elif ke.keycode == KEY_F8:
		_toggle_nav_group("SYSTEM")
	elif ke.keycode == KEY_H:
		_show_shortcuts_modal()

func _toggle_nav_group(gid: String) -> void:
	if _nav_collapsed:
		_nav_collapsed = false
		_nav_panel.offset_right = 232
		_open_nav_group = gid
	else:
		_open_nav_group = "" if _open_nav_group == gid else gid
	_rebuild_left_nav()

func set_layer_mode(mkey: String) -> void:
	map_view.set_map_mode(mkey)
	for m in MegaMapView.MAP_MODES:
		if m["id"] == mkey:
			mode_toggle_btn.text = "%s ▴" % m["label"]
			break

func open_kingdom_panel(k_idx: int) -> void:
	_selected_kid = k_idx
	_open_card("COUNTRY")

func start_as_kingdom(k_idx: int) -> void:
	selection_mode = false
	picker_banner.visible = false
	sim.player_kingdom_idx = clampi(k_idx, 0, sim.kingdom_count - 1)
	var cap := int(sim.kingdoms[sim.player_kingdom_idx]["capital_idx"])
	map_view.rebuild_luts()
	map_view.focus_on_player_kingdom()
	_close_card()
	_refresh_hud()
	_toast("Ngài đã đăng cơ trị vì %s! Bấm Space để bắt đầu Thời gian thực!" % sim.kingdoms[sim.player_kingdom_idx]["title"])

func enter_kingdom_picker_mode() -> void:
	selection_mode = true
	sim.paused = true
	picker_banner.visible = true
	map_view.reset_camera()
	_refresh_hud()

func _cycle_ui_scale() -> void:
	apply_ui_settings((_ui_scale_idx + 1) % _ui_scales.size(), font_offset, high_contrast)

func apply_ui_settings(scale_idx: int, f_off: int, h_con: bool) -> void:
	_ui_scale_idx = clampi(scale_idx, 0, _ui_scales.size() - 1)
	font_offset = clampi(f_off, -2, 4)
	high_contrast = h_con
	var sc: float = _ui_scales[_ui_scale_idx]
	if get_window():
		get_window().content_scale_factor = sc
	if _theme:
		_theme.default_font_size = 16 + font_offset
	if scale_btn:
		scale_btn.text = "%d%%" % int(round(sc * 100.0))
	if left_card:
		var bg := Color(0.04, 0.04, 0.06, 0.99) if high_contrast else Color(0.08, 0.08, 0.11, 0.96)
		var brd := Color("#f2d06b") if high_contrast else Color("#c49d50")
		var st := _box(bg, brd, 2, 8)
		st.content_margin_left = 14; st.content_margin_right = 14; st.content_margin_top = 12; st.content_margin_bottom = 12
		left_card.add_theme_stylebox_override("panel", st)
	var cfg := ConfigFile.new()
	cfg.set_value("ui", "scale_idx", _ui_scale_idx)
	cfg.set_value("ui", "font_offset", font_offset)
	cfg.set_value("ui", "high_contrast", high_contrast)
	cfg.save("user://ui_settings.cfg")
	if _card_mode != "HIDDEN":
		_refresh_card()

func _load_ui_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://ui_settings.cfg") == OK:
		_ui_scale_idx = clampi(int(cfg.get_value("ui", "scale_idx", 2)), 0, _ui_scales.size() - 1)
		font_offset = clampi(int(cfg.get_value("ui", "font_offset", 0)), -2, 4)
		high_contrast = bool(cfg.get_value("ui", "high_contrast", false))

func _style_nav_btn(btn: Button, is_active: bool) -> void:
	var n := StyleBoxFlat.new()
	n.bg_color = Color(0.898, 0.757, 0.471, 0.14) if is_active else Color(0.10, 0.10, 0.135, 0.78)
	n.border_color = UI_BORDER_HOVER if is_active else UI_BORDER
	n.border_width_left = 3 if is_active else 1
	n.border_width_top = 1; n.border_width_right = 1; n.border_width_bottom = 1
	n.set_corner_radius_all(5)
	n.content_margin_left = 10; n.content_margin_right = 10
	n.content_margin_top = 8; n.content_margin_bottom = 8
	var h := StyleBoxFlat.new()
	h.bg_color = Color(0.898, 0.757, 0.471, 0.18)
	h.border_color = UI_BORDER_HOVER
	h.border_width_left = 3; h.border_width_top = 1; h.border_width_right = 1; h.border_width_bottom = 1
	h.set_corner_radius_all(5)
	h.content_margin_left = 10; h.content_margin_right = 10
	h.content_margin_top = 8; h.content_margin_bottom = 8
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_color_override("font_color", UI_TEXT_GOLD if is_active else UI_TEXT_PRIMARY)
	btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	btn.add_theme_constant_override("icon_max_width", 20)

func _rebuild_left_nav() -> void:
	if not _nav_vb:
		return
	for c in _nav_vb.get_children():
		c.queue_free()
	var top_r := HBoxContainer.new(); _nav_vb.add_child(top_r)
	var tog := Button.new()
	tog.text = "»" if _nav_collapsed else "« Thu gọn Menu"
	tog.tooltip_text = "Mở rộng Menu Điều hướng" if _nav_collapsed else "Thu gọn thành dải Icon"
	tog.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tog.add_theme_font_size_override("font_size", 13)
	_sbtn(tog, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER_STRONG, UI_TEXT_GOLD, 5)
	tog.pressed.connect(func():
		_nav_collapsed = not _nav_collapsed
		_nav_panel.offset_right = 58 if _nav_collapsed else 232
		_rebuild_left_nav()
	)
	top_r.add_child(tog)

	# Module 3: 3 nhóm nghiệp vụ sạch đẹp (KHÔNG còn tiền tố A..H!)
	var sections := [
		[
			["NATION", "QUỐC GIA", "ui_crown", "F1", [
				["Đại Điện Thiết Triều", "AUDIENCE"], ["6 Ô Chính Sách Hoàng Gia", "POLICIES"], ["Danh Bạ Quan Tướng", "OFFICER_ROSTER"],
				["Tổng Quan (7 Tab)", "OVERVIEW"], ["Cây Nhiệm Vụ (12 Mốc)", "MISSIONS"], ["4 Nhánh Di Sản Văn Minh", "LEGACY"],
				["Nội Các & Thể Chế", "GOV_CABINET"], ["Trung Tâm Nhân Sự (12 Tab)", "PERSONNEL"], ["Luật & Gia Tộc", "LAWS"],
			]],
			["DOMESTIC", "ĐỐI NỘI", "res_population", "F2", [
				["13 Tầng Lớp & Khủng Hoảng", "GOV_CABINET"], ["Bản Đồ Ổn Định", "MAP_STABILITY"],
			]],
			["DYNASTY_GRP", "HOÀNG GIA", "ui_chronicle", "F3", [
				["Gia Phả & Nhân Vật 2D", "DYNASTY"], ["Biên Niên Sử & Quan Sát", "CHRONICLE"], ["Lịch Sử & Mục Tiêu", "WORLD_HIST"],
			]],
		],
		[
			["ECONOMY", "KINH TẾ", "ui_economy", "F4", [
				["Ngân Sách & Thuế", "BUDGET"], ["Thị Trường 13 Hàng Hóa", "MARKET"], ["Xây Dựng 1-Click", "BUILD"],
			]],
			["MILITARY", "QUÂN SỰ", "res_military", "F5", [
				["Bộ Tổng Tham Mưu & AI", "MIL_CMD"], ["Quân Hàm 17 Cấp & Chuyên Môn", "PERSONNEL_MIL"],
				["Tuyển Quân & Biên Chế", "RECRUIT"], ["Học Thuyết & Phòng Thủ", "BLOCS"],
			]],
			["DIPLOMACY", "NGOẠI GIAO", "ui_diplomacy", "F6", [
				["Liên Minh & Khối Quyền Lực", "BLOCS"], ["Top 20 Cường Quốc", "TOP20"], ["Tìm Quốc Gia (Ctrl+F)", "FINDER"],
			]],
			["TERRITORY", "LÃNH THỔ", "loc_farm", "F7", [
				["Danh Sách Tỉnh & Hàng Loạt", "PROVINCES"], ["Khám Phá Thế Giới", "WORLD_HIST"],
				["Về Thủ Đô (H)", "ACT_CAP"], ["Toàn Thế Giới (G)", "ACT_WORLD"],
			]],
		],
		[
			["SYSTEM", "HỆ THỐNG", "mode_religion", "F8", [
				["Công Nghệ & Thời Đại", "TECH"], ["World Editor & Mod", "EDITOR"],
				["Cài Đặt UI & Font", "UI_SETTINGS"], ["Về Menu Chính", "ACT_MENU"],
			]],
		],
	]

	for si in range(sections.size()):
		if si > 0:
			var sep := ColorRect.new()
			sep.custom_minimum_size = Vector2(0, 1)
			sep.color = Color(0.769, 0.627, 0.353, 0.28)
			_nav_vb.add_child(sep)
		var sec_groups: Array = sections[si]
		for g in sec_groups:
			var gid: String = g[0]
			var gname: String = g[1]
			var gic: String = g[2]
			var gkey: String = g[3]
			var items: Array = g[4]
			var is_open := (_open_nav_group == gid and not _nav_collapsed)
			var gb := Button.new()
			gb.icon = _ic(gic)
			gb.alignment = HORIZONTAL_ALIGNMENT_CENTER if _nav_collapsed else HORIZONTAL_ALIGNMENT_LEFT
			gb.text = "" if _nav_collapsed else ("  %s  (%s)" % [gname, gkey])
			gb.tooltip_text = "%s (%s)" % [gname, gkey]
			gb.add_theme_font_size_override("font_size", 14)
			_style_nav_btn(gb, is_open)
			gb.pressed.connect(func(): _toggle_nav_group(gid))
			_nav_vb.add_child(gb)
			if is_open:
				for it in items:
					var it_lbl: String = it[0]
					var it_act: String = it[1]
					var sb := Button.new()
					sb.text = "   • " + it_lbl
					sb.alignment = HORIZONTAL_ALIGNMENT_LEFT
					sb.add_theme_font_size_override("font_size", 13)
					_sbtn(sb, Color(0.06, 0.06, 0.085, 0.90), Color(0.17, 0.15, 0.12, 0.95), Color(0.55, 0.45, 0.28, 0.35), UI_TEXT_PRIMARY, 5)
					sb.pressed.connect(func():
						if it_act == "ACT_CAP":
							map_view.focus_on_province(int(sim.kingdoms[sim.player_kingdom_idx]["capital_idx"]), 0.78)
						elif it_act == "ACT_WORLD":
							map_view.reset_camera()
						elif it_act == "ACT_MENU":
							back_to_classic.emit()
						elif it_act == "MAP_STABILITY":
							set_layer_mode("STABILITY")
						else:
							_open_card(it_act)
					)
					_nav_vb.add_child(sb)

func _set_build_brush(b: String) -> void:
	_build_brush = b
	brush_banner.visible = (b != "")
	if b != "":
		var names := {"farm": "Nông Trang (90 Vàng)", "market": "Thương Điếm (90 Vàng)", "fort": "Pháo Đài (90 Vàng)", "inf": "Tuyển Bộ Binh (45 Vàng)"}
		brush_lbl.text = "CỌ 1-CLICK: Nhấp thẳng lên các tỉnh của bạn để %s!" % names.get(b, b)

# ==============================================================================
# MAP INTERACTION CALLBACKS
# ==============================================================================
func _on_province_hovered(pid: int) -> void:
	if pid <= 0 or pid > sim.province_count or selection_mode:
		hover_panel.visible = false
		return
	var own := sim.prov_owner[pid]
	var occ := sim.prov_occupied_by[pid]
	var occ_txt := " · Bị %s chiếm" % sim.kingdoms[occ]["name"] if occ >= 0 else ""
	var sat_val := sim.prov_sys.prov_satisfaction[pid] if sim.prov_sys else 75.0
	hover_title_lbl.text = "%s%s" % [sim.get_province_name(pid), occ_txt]
	hover_owner_lbl.text = String(sim.kingdoms[own]["title"])
	hover_detail_lbl.text = "Địa hình: %s · Dân: %s · Hài lòng: %.0f%%" % [
		MegaSim.TERRAIN_LABELS[sim.prov_terrain[pid]], _fmt_num(sim.prov_pop[pid]), sat_val
	]
	hover_panel.visible = true
	_position_hover_tooltip()

func _on_province_clicked(pid: int) -> void:
	_selected_pid = pid
	if pid <= 0:
		_close_card()
		return
	var own := sim.prov_owner[pid]
	# Chế độ World Editor vẽ chủ quyền / địa hình trực tiếp trên bản đồ!
	if sim.exp_sys and sim.exp_sys.editor_mode:
		var emsg := sim.exp_sys.editor_paint_province(sim, pid)
		if emsg != "":
			_toast(emsg)
		return
	# Chế độ Cọ 1-Click Xây dựng / Tuyển quân trực tiếp trên bản đồ!
	if _build_brush != "" and own == sim.player_kingdom_idx:
		if _build_brush == "inf":
			var r := sim.recruit_regiment(sim.player_kingdom_idx, pid, "inf", 1)
			_toast(String(r["msg"]))
		else:
			_toast(sim.build_in_province(pid, _build_brush))
		return

	_selected_kid = own
	if selection_mode or own != sim.player_kingdom_idx:
		_open_card("COUNTRY") # Chuẩn AoH3: Click nước khác mở ngay Thẻ Quốc gia & Ngoại giao 4x3!
	else:
		_open_card("PROVINCE")

func _on_armies_selected(ids: Array) -> void:
	_selected_army_ids = ids
	_refresh_army_bar()

func _refresh_army_bar() -> void:
	if _selected_army_ids.is_empty():
		army_bar.visible = false
		if council_bar_panel:
			council_bar_panel.visible = not selection_mode
		return
	var tot_inf := 0; var tot_cav := 0; var tot_arc := 0; var tot_sg := 0; var any_auto := false
	for aid in _selected_army_ids:
		var a := sim.get_army_by_id(int(aid))
		if a.is_empty():
			continue
		tot_inf += int(a["inf"]); tot_cav += int(a["cav"]); tot_arc += int(a["arc"]); tot_sg += int(a["siege"])
		if bool(a["auto_ai"]):
			any_auto = true
	army_bar_lbl.text = "Đã chọn %d Đạo quân · Bộ:%d  Kỵ:%d  Cung:%d  Công:%d  |  Chuột phải để Hành quân / Tấn công!" % [
		_selected_army_ids.size(), tot_inf, tot_cav, tot_arc, tot_sg
	]
	army_auto_btn.text = "Tự Động Đánh: BẬT" if any_auto else "Tự Động Đánh: TẮT"
	_sbtn(army_auto_btn, Color("#245938") if any_auto else Color("#24364a"), Color("#30784b"), Color("#82cfa6") if any_auto else Color("#78a8d9"))
	army_bar.visible = true
	if council_bar_panel:
		council_bar_panel.visible = false

func _on_army_march_ordered(ids: Array, dest_pid: int) -> void:
	if sfx_sys: sfx_sys.play_march()
	for aid in ids:
		var res := sim.order_army_move(int(aid), dest_pid)
		if bool(res.get("need_war", false)):
			var tk := int(res["target_k"])
			_show_confirm_war_modal(tk, ids, dest_pid)
			return
		_toast(String(res["msg"]))

func _on_camera_moved(pos: Vector2, z: float, lod_name: String) -> void:
	if status_lbl:
		var leg_txt := ""
		for m in MegaMapView.MAP_MODES:
			if m["id"] == map_view.map_mode:
				leg_txt = String(m["legend"])
				break
		status_lbl.text = "  %s (%.0f%%) · %s  " % [lod_name, z * 100.0, leg_txt]
	if minimap_tex_rect and minimap_cam_rect and sim and minimap_panel.visible:
		var mw := minimap_tex_rect.size.x; var mh := minimap_tex_rect.size.y
		var ww := float(sim.map_width) * MegaMapView.WORLD_SCALE
		var wh := float(sim.map_height) * MegaMapView.WORLD_SCALE
		var rw := clampf((1920.0 / z / ww) * mw, 8.0, mw)
		var rh := clampf((1080.0 / z / wh) * mh, 6.0, mh)
		minimap_cam_rect.position = Vector2(clampf((pos.x / ww) * mw - rw * 0.5, 0.0, mw - rw), clampf((pos.y / wh) * mh - rh * 0.5, 0.0, mh - rh))
		minimap_cam_rect.size = Vector2(rw, rh)

# ==============================================================================
# HUD REFRESH (CLOCK, 2-LINE RESOURCES, ACTIVE WARS, OUTLINER)
# ==============================================================================
func _refresh_clock() -> void:
	if date_lbl:
		date_lbl.text = "%s · %s" % [sim.get_date_string(), MegaSim.SEASON_LABELS[MegaSim.SEASON_ORDER[sim.season_idx]]]
	if speed_lbl:
		speed_lbl.text = "%dx" % sim.speed_idx
	for pi in range(speed_pips.size()):
		if pi < sim.speed_idx:
			speed_pips[pi].color = UI_TEXT_POS if not sim.paused else UI_TEXT_GOLD
		else:
			speed_pips[pi].color = Color(0.28, 0.27, 0.25, 0.65)
	if pause_btn:
		if sim.paused:
			pause_btn.text = "⏸ Dừng"
			_sbtn(pause_btn, Color("#5e3612"), Color("#7d4919"), Color("#f59e0b"), Color("#fff7e0"), 4)
		else:
			pause_btn.text = "▸ Chạy"
			_sbtn(pause_btn, Color("#175934"), Color("#1f7846"), UI_TEXT_POS, Color("#f0fff6"), 4)
	if paused_ribbon:
		paused_ribbon.visible = sim.paused and not selection_mode
	if left_card and left_card.visible and _card_mode == "LIVE_BATTLE":
		_refresh_card()

func _show_war_banner(title: String, subtitle: String, tone: String) -> void:
	if not war_banner_panel:
		return
	var bg := Color(0.28, 0.08, 0.08, 0.95) if tone == "WAR" else (Color(0.08, 0.24, 0.14, 0.95) if tone == "WIN" else Color(0.24, 0.10, 0.08, 0.95))
	var brd := Color("#f87171") if tone == "WAR" else (UI_TEXT_POS if tone == "WIN" else Color("#f59e0b"))
	var st := _box(bg, brd, 2, 8)
	st.content_margin_left = 14; st.content_margin_right = 14
	st.content_margin_top = 7; st.content_margin_bottom = 7
	war_banner_panel.add_theme_stylebox_override("panel", st)
	war_banner_title.text = title
	war_banner_sub.text = subtitle
	war_banner_panel.visible = true
	_war_banner_timer = 4.2
	if sfx_sys:
		if tone == "WIN":
			sfx_sys.play_siege_drum()
		else:
			sfx_sys.play_war_horn()

func _on_battle_clicked(bpid: int) -> void:
	_live_battle_pid = bpid
	_open_card("LIVE_BATTLE")

func _refresh_hud() -> void:
	_refresh_clock()
	var pk := sim.player_kingdom_idx
	var k: Dictionary = sim.kingdoms[pk]
	top_coa_btn.icon = HeraldryGenerator.get_coat_of_arms(pk, Color(k["color"]))

	var bud := sim.forecast_monthly_budget(pk)
	_set_res_cell("gold", _fmt_num(sim.k_gold[pk]), int(bud["net_gold"]), sim.get_budget_breakdown_tooltip(pk))
	_set_res_cell("food", _fmt_num(sim.k_food[pk]), int(bud["net_food"]),
		"KHO LƯƠNG THỰC\nHiện có: %s\nThay đổi/tháng: %+d (Sản lượng nông nghiệp trừ tiêu thụ dân & quân)" % [_fmt_num(sim.k_food[pk]), int(bud["net_food"])])
	_set_res_cell("mp", _fmt_num(sim.k_manpower[pk]), int(bud["net_manpower"]),
		"NHÂN LỰC DỰ BỊ\nHiện có: %s\nBổ sung/tháng: %+d (Dùng để tuyển và bổ sung trung đoàn)" % [_fmt_num(sim.k_manpower[pk]), int(bud["net_manpower"])])
	_set_res_cell("iron", _fmt_num(sim.k_iron[pk]), int(bud["net_iron"]),
		"KHO SẮT & KHÍ CỤ\nHiện có: %s\nKhai thác/tháng: %+d (Từ mỏ & vùng núi cao)" % [_fmt_num(sim.k_iron[pk]), int(bud["net_iron"])])
	_set_res_cell("legacy", _fmt_num(int(round(sim.k_legacy_pts[pk]))), int(round(float(bud["net_legacy"]))),
		"ĐIỂM CÔNG NGHỆ & DI SẢN\nHiện có: %.0f · Cấp Công nghệ: %d\nTích lũy/tháng: %+d" % [sim.k_legacy_pts[pk], sim.k_tech_level[pk], int(round(float(bud["net_legacy"])))])
	_set_res_cell("diplo", _fmt_num(int(round(sim.k_diplo_pts[pk]))), 2,
		"ĐIỂM NGOẠI GIAO\nHiện có: %.0f\nHồi phục/tháng: +2 (Dùng ký hiệp ước, liên minh, đàm phán)" % sim.k_diplo_pts[pk])
	_set_res_cell("army", _fmt_num(sim.k_soldiers[pk]), 0,
		"TỔNG QUÂN LỰC\nĐang tại ngũ: %s binh sĩ trên %d đạo quân" % [_fmt_num(sim.k_soldiers[pk]), sim.get_armies_of_kingdom(pk).size()])

	# Active Wars & Domestic Crisis Strip
	for c in war_strip.get_children():
		c.queue_free()
	if sim.pol_sys:
		var cw_risk := sim.pol_sys.get_civil_war_risk(pk)
		if cw_risk >= 35.0:
			var cwb := Button.new()
			cwb.icon = _ic("res_unrest")
			cwb.text = "Nguy cơ Nội chiến: %.0f%%!" % cw_risk
			cwb.add_theme_font_size_override("font_size", 13)
			_sbtn(cwb, Color("#7a3214"), Color("#a6451b"), Color("#ffcf4d"))
			cwb.pressed.connect(func(): _open_card("COURT"))
			war_strip.add_child(cwb)
	for ek in sim.get_war_enemies(pk):
		var ws := sim.get_war_score(pk, ek)
		var wb := Button.new()
		wb.icon = HeraldryGenerator.get_coat_of_arms(ek, Color(sim.kingdoms[ek]["color"]))
		wb.text = "Chiến tranh: %s (%+.0f%%)" % [sim.kingdoms[ek]["name"], ws]
		wb.add_theme_font_size_override("font_size", 13)
		_sbtn(wb, Color("#6e1f1f"), Color("#942b2b"), Color("#f2d06b"))
		var target_e := ek
		wb.pressed.connect(func(): _open_peace_conference(target_e))
		war_strip.add_child(wb)

	# v2.5 EU4-Style 1-Click Smart Alert Chips (Thiết Triều / Chính Sách / Di Sản / Đại Thần Rảnh)
	if sim.court_pol_sys and not selection_mode:
		for al in sim.court_pol_sys.get_active_alerts(sim):
			var ab := Button.new()
			ab.icon = _ic(String(al["icon"]))
			ab.text = String(al["label"])
			ab.add_theme_font_size_override("font_size", 12)
			_sbtn(ab, al["bg"], UI_BG_BTN_HOV, al["brd"], UI_TEXT_PRIMARY, 3)
			var act_s := String(al["action"])
			ab.pressed.connect(func(): _open_card(act_s))
			war_strip.add_child(ab)

	# v2.5 KoH2-Style 6-Portrait Royal Council Quick Bar
	if council_bar_panel and council_bar_hb and sim.court_pol_sys:
		council_bar_panel.visible = (not selection_mode) and (not army_bar.visible)
		for c in council_bar_hb.get_children():
			c.queue_free()
		var cps := sim.court_pol_sys
		cps.sync_council_seats(sim)
		for si in range(6):
			var seat: Dictionary = RoyalCourtPolicySys.COUNCIL_SEATS[si]
			var cid := cps.council_cids[si]
			var task: Dictionary = cps.council_tasks[si]
			var is_busy := not task.is_empty()
			var loy := sim.dyn_sys.c_loyalty[cid] if (cid >= 0 and sim.dyn_sys) else 70.0
			var cname := sim.dyn_sys.c_name[cid] if (cid >= 0 and sim.dyn_sys) else "(Trống)"
			var sbtn := Button.new()
			sbtn.custom_minimum_size = Vector2(66, 54)
			var st_txt := ("Đang công tác: %s (còn %d tháng)" % [RoyalCourtPolicySys.COUNCIL_TASKS[task["task_id"]]["label"], int(task["months_left"])]) if is_busy else "Đang rảnh — Nhấn để phái công tác 1 chạm!"
			sbtn.tooltip_text = "%s: %s\nTrung thành: %.0f%%\n%s" % [String(seat["title"]), cname, loy, st_txt]
			var brd_c := UI_TEXT_NEG if loy < 40.0 else (UI_TEXT_GOLD if is_busy else UI_TEXT_POS)
			_sbtn(sbtn, Color("#1c1a12") if is_busy else Color("#12161d"), UI_BG_BTN_HOV, brd_c, UI_TEXT_PRIMARY, 2)
			var seat_i := si
			sbtn.pressed.connect(func(): _show_council_dispatch_modal(seat_i))

			var svb := VBoxContainer.new()
			svb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			svb.offset_left = 3; svb.offset_right = -3; svb.offset_top = 2; svb.offset_bottom = -2
			svb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			svb.alignment = BoxContainer.ALIGNMENT_CENTER
			svb.add_theme_constant_override("separation", 1)
			sbtn.add_child(svb)

			var av := TextureRect.new()
			av.mouse_filter = Control.MOUSE_FILTER_IGNORE
			av.custom_minimum_size = Vector2(32, 32)
			av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			av.texture = sim.dyn_sys.get_avatar_for_char(sim, cid) if (cid >= 0 and sim.dyn_sys) else _ic(String(seat["icon"]))
			svb.add_child(av)

			var rl := Label.new()
			rl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			rl.clip_text = true
			rl.text = ("%dth" % int(task["months_left"])) if is_busy else String(seat["title"]).split(" ")[0]
			rl.add_theme_font_size_override("font_size", 10)
			rl.add_theme_color_override("font_color", UI_TEXT_GOLD if is_busy else UI_TEXT_PRIMARY)
			svb.add_child(rl)
			council_bar_hb.add_child(sbtn)

	# MODULE 4: CARD 1 — ĐẠO QUÂN CỦA BẠN
	if army_outliner_box:
		for c in army_outliner_box.get_children():
			c.queue_free()
		var my_armies := sim.get_armies_of_kingdom(pk)
		var ahb := HBoxContainer.new()
		ahb.add_theme_constant_override("separation", 6)
		var aic := TextureRect.new()
		aic.texture = _ic("res_military")
		aic.custom_minimum_size = Vector2(18, 18)
		aic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		aic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ahb.add_child(aic)
		var oh := Label.new(); oh.text = "ĐẠO QUÂN CỦA BẠN (%d)" % my_armies.size()
		oh.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_title(oh, 14, UI_TEXT_GOLD)
		ahb.add_child(oh)
		army_outliner_box.add_child(ahb)

		if my_armies.is_empty():
			var empty_l := Label.new()
			empty_l.text = "Chưa có đạo quân nào — mở Quân Sự để tuyển."
			empty_l.add_theme_font_size_override("font_size", 12)
			empty_l.add_theme_color_override("font_color", UI_TEXT_MUTED)
			army_outliner_box.add_child(empty_l)
		else:
			for a in my_armies:
				var aid := int(a["id"])
				var apid := int(a["pid"])
				var gcid := int(a.get("general_cid", -1))
				var is_ret := bool(a.get("retreating", false))
				var tot_s := _fmt_num(MegaSim.get_army_total(a))
				var mor_val := clampf(float(a["morale"]), 0.0, 100.0)
				var g_rank := "Thống Soái"
				if gcid >= 0 and sim.merit_sys and sim.merit_sys.char_records.has(gcid):
					var r_idx := int(sim.merit_sys.char_records[gcid].get("mil_rank", 15))
					g_rank = String(MeritocracyRankSys.MIL_RANKS_17[clampi(r_idx, 0, MeritocracyRankSys.MIL_RANKS_17.size() - 1)]["name"])

				# Điểm 3: Thẻ Chân dung Tướng lĩnh 2D chọn nhanh góc trên phải!
				var card_btn := Button.new()
				card_btn.custom_minimum_size = Vector2(0, 54)
				card_btn.tooltip_text = "Nhấn để tập trung & chọn đạo quân của %s (%s)\nSĩ khí: %.0f%% · Bộ:%d Kỵ:%d Cung:%d Công:%d" % [
					String(a["general_name"]), g_rank, mor_val, int(a["inf"]), int(a["cav"]), int(a["arc"]), int(a["siege"])
				]
				_sbtn(card_btn, Color("#241c1c") if is_ret else Color("#121f18"), Color("#1e3628"), Color("#e2e8f0") if is_ret else Color("#4d8c66"), UI_TEXT_PRIMARY, 4)
				card_btn.pressed.connect(func():
					map_view.selected_army_ids = [aid]
					_on_armies_selected([aid])
					map_view.focus_on_province(apid, 1.45)
				)
				var chb := HBoxContainer.new()
				chb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				chb.offset_left = 6; chb.offset_right = -6; chb.offset_top = 4; chb.offset_bottom = -4
				chb.mouse_filter = Control.MOUSE_FILTER_IGNORE
				chb.add_theme_constant_override("separation", 8)
				card_btn.add_child(chb)

				var av := TextureRect.new()
				av.mouse_filter = Control.MOUSE_FILTER_IGNORE
				av.custom_minimum_size = Vector2(40, 44)
				av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				if gcid >= 0 and sim.dyn_sys:
					av.texture = sim.dyn_sys.get_avatar_for_char(sim, gcid)
				else:
					av.texture = _ic("res_military")
				chb.add_child(av)

				var ivb := VBoxContainer.new()
				ivb.mouse_filter = Control.MOUSE_FILTER_IGNORE
				ivb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				ivb.add_theme_constant_override("separation", 1)
				var g_lbl := Label.new()
				g_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				g_lbl.clip_text = true
				var is_gd := bool(a.get("is_guard", false))
				g_lbl.text = ("★ " + String(a.get("guard_name", a["general_name"]))) if is_gd else String(a["general_name"])
				_title(g_lbl, 13, Color("#ffd700") if is_gd else UI_TEXT_GOLD)
				ivb.add_child(g_lbl)

				var sub_lbl := Label.new()
				sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				sub_lbl.clip_text = true
				var s_days := int(a.get("supply_days", 30))
				var tac_short := String(MegaSim.TACTIC_DEFS.get(String(a.get("tactic", "phalanx")), {}).get("short", "Thuẫn"))
				var sup_s := " · ⚠ %dd" % s_days if s_days <= 8 else " · %s" % tac_short
				var tag_s := " · 🏳 RÚT LUI" if is_ret else (" · AUTO" if bool(a["auto_ai"]) else "")
				sub_lbl.text = "%s lính · %s%s%s" % [tot_s, g_rank, sup_s, tag_s]
				sub_lbl.add_theme_font_size_override("font_size", 11)
				sub_lbl.add_theme_color_override("font_color", UI_TEXT_NEG if s_days <= 8 else UI_TEXT_PRIMARY)
				ivb.add_child(sub_lbl)

				var mor_bg := ColorRect.new()
				mor_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
				mor_bg.custom_minimum_size = Vector2(0, 4)
				mor_bg.color = Color(0.18, 0.18, 0.22, 0.9)
				var mor_fill := ColorRect.new()
				mor_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
				mor_fill.anchor_right = mor_val / 100.0
				mor_fill.anchor_bottom = 1.0
				mor_fill.color = UI_TEXT_POS if mor_val >= 55.0 else (Color("#f59e0b") if mor_val >= 25.0 else UI_TEXT_NEG)
				mor_bg.add_child(mor_fill)
				ivb.add_child(mor_bg)
				chb.add_child(ivb)
				army_outliner_box.add_child(card_btn)

	# MODULE 4: CARD 2 — MỤC TIÊU (Có ProgressBar + Nút Thu gọn + Highlight Phần thưởng)
	if mission_outliner_panel and mission_outliner_box:
		for c in mission_outliner_box.get_children():
			c.queue_free()
		mission_outliner_panel.visible = not sim.active_missions.is_empty()
		if not sim.active_missions.is_empty():
			var m: Dictionary = sim.active_missions[0]
			var mhdr := HBoxContainer.new()
			mhdr.add_theme_constant_override("separation", 6)
			var mh := Label.new()
			mh.text = "MỤC TIÊU"
			mh.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_title(mh, 14, UI_TEXT_GOLD)
			mhdr.add_child(mh)
			var mtog := Button.new()
			mtog.text = "+" if _mission_collapsed else "−"
			mtog.tooltip_text = "Mở rộng / Thu gọn Mục tiêu"
			mtog.custom_minimum_size = Vector2(24, 22)
			mtog.add_theme_font_size_override("font_size", 13)
			_sbtn(mtog, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER, UI_TEXT_GOLD, 1)
			mtog.pressed.connect(func():
				_mission_collapsed = not _mission_collapsed
				_refresh_hud()
			)
			mhdr.add_child(mtog)
			mission_outliner_box.add_child(mhdr)

			if not _mission_collapsed:
				var mtitle := Label.new()
				mtitle.text = String(m["title"])
				_title(mtitle, 14, UI_TEXT_PRIMARY)
				mission_outliner_box.add_child(mtitle)

				var md := Label.new()
				md.text = String(m["desc"])
				md.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				md.add_theme_font_size_override("font_size", 12)
				md.add_theme_color_override("font_color", UI_TEXT_MUTED)
				mission_outliner_box.add_child(md)

				var prog_val := int(m["progress"])
				var goal_val := maxi(1, int(m["goal"]))
				var pb := ProgressBar.new()
				pb.min_value = 0; pb.max_value = float(goal_val); pb.value = float(prog_val)
				pb.show_percentage = false
				pb.custom_minimum_size = Vector2(0, 18)
				var pb_bg := StyleBoxFlat.new()
				pb_bg.bg_color = Color(0.14, 0.14, 0.18, 0.95)
				pb_bg.border_color = UI_BORDER
				pb_bg.set_border_width_all(1); pb_bg.set_corner_radius_all(4)
				var pb_fill := StyleBoxFlat.new()
				pb_fill.bg_color = Color("#d4a442") if prog_val < goal_val else UI_TEXT_POS
				pb_fill.set_corner_radius_all(3)
				pb.add_theme_stylebox_override("background", pb_bg)
				pb.add_theme_stylebox_override("fill", pb_fill)
				var pb_lbl := Label.new()
				pb_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				pb_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				pb_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				pb_lbl.text = "%d / %d" % [prog_val, goal_val]
				pb_lbl.add_theme_font_size_override("font_size", 12)
				pb_lbl.add_theme_color_override("font_color", Color("#ffffff"))
				pb.add_child(pb_lbl)
				mission_outliner_box.add_child(pb)

				var rew_hb := HBoxContainer.new()
				rew_hb.add_theme_constant_override("separation", 5)
				var gic := TextureRect.new()
				gic.texture = _ic("res_gold")
				gic.custom_minimum_size = Vector2(16, 16)
				gic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				# v2.6: Sổ Tay Biến Cố Quốc Gia (Victoria 3 Journal Entries) ngay dưới Mục tiêu
				if sim.court_pol_sys:
					var j_sep := HSeparator.new()
					mission_outliner_box.add_child(j_sep)
					var jh := Label.new()
					jh.text = "SỔ TAY BIẾN CỐ (JOURNAL)"
					_title(jh, 12, Color("#78a8d9"))
					mission_outliner_box.add_child(jh)
					var shown_j := 0
					for je in sim.court_pol_sys.journal_entries:
						if bool(je["completed"]):
							continue
						if not bool(je["active"]) and String(je["id"]) == "j_wonder":
							var wb := Button.new()
							wb.text = "Khởi công Kỳ Quan Hoàng Gia (250V)"
							wb.add_theme_font_size_override("font_size", 11)
							_sbtn(wb, Color("#2c2414"), Color("#47391e"), Color("#d4ad54"), UI_TEXT_GOLD, 2)
							wb.pressed.connect(func(): _toast(String(sim.court_pol_sys.start_royal_wonder(sim)["msg"])))
							mission_outliner_box.add_child(wb)
							continue
						if not bool(je["active"]) or shown_j >= 2:
							continue
						shown_j += 1
						var jl := Label.new()
						jl.text = "• %s (%d/%d)" % [String(je["title"]), int(je["progress"]), int(je["target"])]
						jl.tooltip_text = "%s\nThưởng: %s" % [String(je["desc"]), String(je["reward"])]
						jl.mouse_filter = Control.MOUSE_FILTER_PASS
						jl.add_theme_font_size_override("font_size", 11)
						jl.add_theme_color_override("font_color", UI_TEXT_PRIMARY)
						mission_outliner_box.add_child(jl)
				gic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				rew_hb.add_child(gic)
				var rew_l := Label.new()
				rew_l.text = "Thưởng: +%s Vàng" % _fmt_num(int(m["reward_gold"]))
				_title(rew_l, 13, UI_TEXT_GOLD)
				rew_hb.add_child(rew_l)
				mission_outliner_box.add_child(rew_hb)

				var m_btn_hb := HBoxContainer.new()
				m_btn_hb.add_theme_constant_override("separation", 5)
				var mt_btn := Button.new()
				mt_btn.text = "Cây Nhiệm Vụ →"
				mt_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				mt_btn.add_theme_font_size_override("font_size", 11)
				_sbtn(mt_btn, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER_STRONG, UI_TEXT_GOLD, 3)
				mt_btn.pressed.connect(func(): _open_card("MISSIONS"))
				var lg_btn := Button.new()
				lg_btn.text = "Di Sản (4 Nhánh)"
				lg_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lg_btn.add_theme_font_size_override("font_size", 11)
				_sbtn(lg_btn, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER_STRONG, UI_TEXT_GOLD, 3)
				lg_btn.pressed.connect(func(): _open_card("LEGACY"))
				m_btn_hb.add_child(mt_btn); m_btn_hb.add_child(lg_btn)
				mission_outliner_box.add_child(m_btn_hb)

	# AoH3 Bottom-Right Live War / Siege Feed
	if event_feed_panel and event_feed_box:
		for c in event_feed_box.get_children():
			c.queue_free()
		event_feed_panel.visible = (not sim.war_feed.is_empty()) and (not left_card.visible) and (not minimap_panel.visible) and (not mode_popup.visible)
		if event_feed_panel.visible:
			var fhdr := Label.new(); fhdr.text = "NHẬT KÝ CHIẾN SỰ & SỰ KIỆN"
			_title(fhdr, 11, UI_TEXT_GOLD)
			event_feed_box.add_child(fhdr)
			var lim := mini(3, sim.war_feed.size())
			for fi in range(lim):
				var ev: Dictionary = sim.war_feed[fi]
				var fb := Button.new()
				fb.alignment = HORIZONTAL_ALIGNMENT_LEFT
				fb.clip_text = true
				fb.text = "[%s] %s" % [String(ev["date"]), String(ev["text"])]
				fb.add_theme_font_size_override("font_size", 11)
				var tn := String(ev.get("tone", "INFO"))
				var bcol := Color("#3d1616") if tn in ["WAR", "LOSS"] else (Color("#143020") if tn == "WIN" else Color("#151520"))
				var brd_c := UI_TEXT_NEG if tn in ["WAR", "LOSS"] else (UI_TEXT_POS if tn == "WIN" else UI_BORDER)
				_sbtn(fb, bcol, UI_BG_BTN_HOV, brd_c, UI_TEXT_PRIMARY, 2)
				var epid := int(ev.get("pid", -1))
				if epid > 0:
					fb.pressed.connect(func(): map_view.focus_on_province(epid, 1.35))
				event_feed_box.add_child(fb)

	if left_card.visible:
		_refresh_card()
	if army_bar.visible:
		_refresh_army_bar()

func _set_res_cell(key: String, val_s: String, rate: int, tip: String) -> void:
	var c: Dictionary = res_cells[key]
	(c["val"] as Label).text = val_s
	var rl: Label = c["rate"]
	if key == "army":
		rl.text = "Quân lực"
		rl.add_theme_color_override("font_color", UI_TEXT_MUTED)
	else:
		rl.text = "%+d/th" % rate
		if rate > 0:
			rl.add_theme_color_override("font_color", UI_TEXT_POS)
		elif rate < 0:
			rl.add_theme_color_override("font_color", UI_TEXT_NEG)
		else:
			rl.add_theme_color_override("font_color", UI_TEXT_NEUTRAL)
	(c["box"] as Control).tooltip_text = tip

# ==============================================================================
# CONTEXTUAL LEFT CARD RENDERER (AoH3 Country 4x3, Province, Budget, Build, Recruit, Peace)
# ==============================================================================
func _open_card(mode: String) -> void:
	if sfx_sys:
		if mode in ["AUDIENCE", "LAWS", "CHRONICLE", "POLICIES"]:
			sfx_sys.play_parchment()
		elif mode in ["BUDGET", "MARKET", "BUILD"]:
			sfx_sys.play_coin_clink()
		elif mode in ["RECRUIT", "LIVE_BATTLE", "MIL_CMD"]:
			sfx_sys.play_sword_clash()
		else:
			sfx_sys.play_click()
	if _card_mode != "HIDDEN" and _card_mode != mode:
		_card_history.append(_card_mode)
		if _card_history.size() > 10:
			_card_history.remove_at(0)
	_card_mode = mode
	left_card.offset_left = -720 if mode in ["MISSIONS", "LEGACY", "POLICIES", "OFFICER_ROSTER", "TECH"] else (-640 if mode in ["LAWS", "AUDIENCE"] else -560)
	left_card.visible = true
	left_card.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(left_card, "modulate:a", 1.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if outliner_panel: outliner_panel.visible = false
	if event_feed_panel: event_feed_panel.visible = false
	_refresh_card()

func _go_back_card() -> void:
	if not _card_history.is_empty():
		_card_mode = String(_card_history.pop_back())
		left_card.visible = true
		if outliner_panel: outliner_panel.visible = false
		_refresh_card()
	else:
		_close_card()

func _close_card() -> void:
	_card_mode = "HIDDEN"
	left_card.visible = false
	if outliner_panel: outliner_panel.visible = true
	if event_feed_panel: event_feed_panel.visible = (not sim.war_feed.is_empty()) and (not minimap_panel.visible) and (not mode_popup.visible)

func _open_peace_conference(enemy_k: int) -> void:
	_peace_target_k = enemy_k
	_peace_demands = sim.get_occupied_provinces(sim.player_kingdom_idx, enemy_k)
	_peace_vassalize = false
	_peace_gold = mini(200, sim.k_gold[enemy_k] / 2)
	_open_card("PEACE")

func _refresh_card() -> void:
	for c in card_body.get_children():
		c.queue_free()
	match _card_mode:
		"OVERVIEW": MegaExpansionUI.build_kingdom_overview_7tab_panel(self, card_body)
		"UI_SETTINGS": MegaExpansionUI.build_ui_settings_panel(self, card_body)
		"PERSONNEL": MegaExpansionUI.build_personnel_meritocracy_panel(self, card_body, false)
		"PERSONNEL_MIL": MegaExpansionUI.build_personnel_meritocracy_panel(self, card_body, true)
		"COURT": _render_court_card()
		"DYNASTY": _render_dynasty_card(sim.player_kingdom_idx)
		"DYNASTY_EXT": _render_dynasty_card(_selected_kid if _selected_kid >= 0 else sim.player_kingdom_idx)
		"COUNTRY": _render_country_card(_selected_kid if _selected_kid >= 0 else sim.player_kingdom_idx)
		"PROVINCE": MegaExpansionUI.build_province_12tab_panel(self, card_body, _selected_pid)
		"PROVINCES": MegaExpansionUI.build_kingdom_provinces_panel(self, card_body)
		"MARKET": MegaExpansionUI.build_market_trade_panel(self, card_body)
		"LAWS": MegaExpansionUI.build_council_laws_crisis_panel(self, card_body)
		"BLOCS": MegaExpansionUI.build_doctrine_blocs_panel(self, card_body)
		"WORLD_HIST": MegaExpansionUI.build_exploration_history_obj_panel(self, card_body)
		"GOV_CABINET": MegaExpansionUI.build_gov_cabinet_panel(self, card_body)
		"MIL_CMD": MegaExpansionUI.build_military_command_panel(self, card_body)
		"BUDGET": _render_budget_card()
		"BUILD": _render_build_card()
		"RECRUIT": _render_recruit_card()
		"TECH": _render_tech_card()
		"EDITOR": _render_editor_card()
		"PEACE": _render_peace_card()
		"TOP20": _render_top20_card()
		"CHRONICLE": _render_chronicle_card()
		"FINDER": _render_finder_card()
		"LIVE_BATTLE": _render_live_battle_card()
		"MISSIONS": _render_mission_tree_card()
		"LEGACY": _render_legacy_tree_card()
		"AUDIENCE": _render_audience_card()
		"POLICIES": _render_policies_card()
		"OFFICER_ROSTER": _render_officer_roster_card()

func _show_council_dispatch_modal(seat_idx: int) -> void:
	if not sim.court_pol_sys:
		return
	var cps := sim.court_pol_sys
	var seat: Dictionary = RoyalCourtPolicySys.COUNCIL_SEATS[seat_idx]
	var cid := cps.council_cids[seat_idx]
	var task: Dictionary = cps.council_tasks[seat_idx]
	var cname := sim.dyn_sys.c_name[cid] if (cid >= 0 and sim.dyn_sys) else "(Chưa bổ nhiệm)"
	_open_modal("HỘI ĐỒNG HOÀNG GIA · %s" % String(seat["title"]).to_upper())

	var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 12); modal_vb.add_child(hb)
	var av := TextureRect.new(); av.custom_minimum_size = Vector2(72, 80)
	av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	av.texture = sim.dyn_sys.get_avatar_for_char(sim, cid) if (cid >= 0 and sim.dyn_sys) else _ic(String(seat["icon"]))
	hb.add_child(av)
	var il := Label.new(); il.size_flags_horizontal = Control.SIZE_EXPAND_FILL; il.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if cid >= 0 and sim.dyn_sys:
		var st := DynastyCharSys.unpack_stats(sim.dyn_sys.c_stats[cid])
		il.text = "%s (%d tuổi)\nQuản trị: %d · Quân sự: %d · Ngoại giao: %d · Mưu lược: %d\nTrung thành: %.0f%% · Tính cách: %s" % [
			cname, sim.dyn_sys.c_age[cid], st[0], st[1], st[2], st[3], sim.dyn_sys.c_loyalty[cid], DynastyCharSys.TRAIT_NAMES[sim.dyn_sys.c_trait[cid]]
		]
	else:
		il.text = "Ghế %s hiện đang trống." % String(seat["title"])
	il.add_theme_font_size_override("font_size", 14); il.add_theme_color_override("font_color", UI_TEXT_PRIMARY)
	hb.add_child(il)

	if not task.is_empty():
		var tdef: Dictionary = RoyalCourtPolicySys.COUNCIL_TASKS[task["task_id"]]
		var bl := Label.new()
		bl.text = "Đang thi hành nhiệm vụ: %s (Còn %d / %d tháng)\n%s" % [tdef["label"], int(task["months_left"]), int(task["total_months"]), tdef["desc"]]
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bl.add_theme_font_size_override("font_size", 14); bl.add_theme_color_override("font_color", UI_TEXT_GOLD)
		modal_vb.add_child(bl)
	else:
		var def_tid := String(seat["task"])
		var tdef: Dictionary = RoyalCourtPolicySys.COUNCIL_TASKS[def_tid]
		var db := Button.new()
		db.text = "PHÁI ĐI: %s (-%d Vàng · %d Tháng)\n%s" % [String(tdef["label"]).to_upper(), int(tdef["cost"]), int(tdef["months"]), String(tdef["desc"])]
		db.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; db.add_theme_font_size_override("font_size", 14)
		_sbtn(db, Color("#1a4d30"), Color("#246b43"), UI_TEXT_POS, Color("#ffffff"), 8)
		db.pressed.connect(func():
			var r := cps.dispatch_councilor(sim, seat_idx, def_tid)
			_toast(String(r["msg"]))
			modal_overlay.visible = false
			_refresh_hud()
		)
		modal_vb.add_child(db)
		# v3.5: Nhiệm vụ đặc biệt cho Trùm Tình Báo (seat 4): Đốt Kho Lương Địch!
		if seat_idx == 4:
			var sdef: Dictionary = RoyalCourtPolicySys.COUNCIL_TASKS["sabotage_supply"]
			var sb := Button.new()
			sb.text = "PHÁ HOẠI QUÂN SỰ: %s (-%d Vàng · %d Tháng)\n%s" % [String(sdef["label"]).to_upper(), int(sdef["cost"]), int(sdef["months"]), String(sdef["desc"])]
			sb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; sb.add_theme_font_size_override("font_size", 14)
			_sbtn(sb, Color("#521b1b"), Color("#752626"), Color("#f87171"), Color("#ffffff"), 8)
			sb.pressed.connect(func():
				var r := cps.dispatch_councilor(sim, seat_idx, "sabotage_supply")
				_toast(String(r["msg"]))
				modal_overlay.visible = false
				_refresh_hud()
			)
			modal_vb.add_child(sb)

	var bot := HBoxContainer.new(); bot.add_theme_constant_override("separation", 8); modal_vb.add_child(bot)
	var chg := Button.new(); chg.text = "Thay Người Từ Danh Bạ Quan Tướng →"; chg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sbtn(chg, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER_STRONG, UI_TEXT_GOLD, 6)
	chg.pressed.connect(func(): modal_overlay.visible = false; _open_card("OFFICER_ROSTER"))
	var cls := Button.new(); cls.text = "Đóng"
	_sbtn(cls, Color("#241b1c"), Color("#5c2424"), UI_BORDER, UI_TEXT_PRIMARY, 6)
	cls.pressed.connect(func(): modal_overlay.visible = false)
	bot.add_child(chg); bot.add_child(cls)

func _render_audience_card() -> void:
	card_title.text = "ĐẠI ĐIỆN THIẾT TRIỀU HẰNG MÙA"
	card_subtitle.text = "Nghe tâu trình — Quyết định của Ngài sẽ để lại hậu quả thật!"
	if not sim.court_pol_sys:
		return
	var pets := sim.court_pol_sys.seasonal_petitions
	if pets.is_empty():
		var el := Label.new()
		el.text = "Đã hoàn tất toàn bộ bản tấu trong mùa này!\nCác bản tấu mới sẽ được trình lên vào đầu mùa tiếp theo."
		el.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		el.add_theme_font_size_override("font_size", 15); el.add_theme_color_override("font_color", UI_TEXT_GOLD)
		card_body.add_child(el)
		return
	var pet: Dictionary = pets[0]
	var cnt_l := Label.new(); cnt_l.text = "Bản tấu đang chờ xử lý: %d" % pets.size()
	_title(cnt_l, 13, UI_TEXT_GOLD); card_body.add_child(cnt_l)

	var pan := PanelContainer.new()
	var pst := _box(Color(0.09, 0.08, 0.11, 0.96), UI_BORDER_HOVER, 2, 8)
	pst.content_margin_left = 12; pst.content_margin_right = 12; pst.content_margin_top = 10; pst.content_margin_bottom = 10
	pan.add_theme_stylebox_override("panel", pst)
	var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 8); pan.add_child(vb)

	var phb := HBoxContainer.new(); phb.add_theme_constant_override("separation", 10)
	var pcid := int(pet["petitioner_cid"])
	var av := TextureRect.new(); av.custom_minimum_size = Vector2(68, 76)
	av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	av.texture = sim.dyn_sys.get_avatar_for_char(sim, pcid) if (pcid >= 0 and sim.dyn_sys) else _ic("ui_crown")
	phb.add_child(av)
	var tvb := VBoxContainer.new(); tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var pl := Label.new(); pl.text = "%s · %s" % [String(pet["name"]), String(pet["role"])]
	_title(pl, 15, UI_TEXT_GOLD); tvb.add_child(pl)
	var tl := Label.new(); tl.text = String(pet["title"]); tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title(tl, 14, UI_TEXT_PRIMARY); tvb.add_child(tl)
	phb.add_child(tvb); vb.add_child(phb)

	var sl := Label.new(); sl.text = String(pet["story"]); sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sl.add_theme_font_size_override("font_size", 14); sl.add_theme_color_override("font_color", Color("#eae0cc"))
	vb.add_child(sl)
	var pet_pid := int(pet.get("pid", -1))
	if pet_pid > 0:
		var foc_b := Button.new()
		foc_b.text = "📍 Định vị tỉnh %s trên Bản Đồ (Đồn trú: %d · Bất ổn: %.0f%%)" % [sim.get_province_name(pet_pid), sim.prov_garrison[pet_pid], sim.prov_unrest[pet_pid]]
		foc_b.clip_text = true; foc_b.add_theme_font_size_override("font_size", 12)
		_sbtn(foc_b, Color("#1f2e24"), Color("#2c4534"), Color("#78c49a"), Color("#d6ffe3"), 4)
		foc_b.pressed.connect(func(): map_view.focus_on_province(pet_pid, 2.2))
		vb.add_child(foc_b)

	var opts: Array = pet["options"]
	for oi in range(opts.size()):
		var ob := Button.new()
		ob.text = "%d. %s" % [oi + 1, String(opts[oi]["label"])]
		ob.alignment = HORIZONTAL_ALIGNMENT_LEFT; ob.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ob.add_theme_font_size_override("font_size", 13)
		_sbtn(ob, Color("#1a2433"), Color("#293b54"), UI_BORDER_STRONG, UI_TEXT_PRIMARY, 7)
		var opt_i := oi
		ob.pressed.connect(func():
			var res := sim.court_pol_sys.resolve_petition(sim, 0, opt_i)
			_show_outcome_reveal_modal(res)
			_refresh_hud()
		)
		vb.add_child(ob)
	card_body.add_child(pan)

func _render_policies_card() -> void:
	if not sim.court_pol_sys:
		return
	var cps := sim.court_pol_sys
	card_title.text = "6 Ô CHÍNH SÁCH HOÀNG GIA (%d / %d)" % [cps.active_policies.size(), RoyalCourtPolicySys.MAX_POLICY_SLOTS]
	card_subtitle.text = "Tổng chi phí duy trì: -%d Vàng/tháng · Bấm vào chính sách để Ban hành hoặc Bãi bỏ!" % cps.get_total_policy_upkeep()

	var cols := HBoxContainer.new(); cols.add_theme_constant_override("separation", 8); card_body.add_child(cols)
	for cat in ["Kinh Tế", "Quân Sự", "Trị An"]:
		var cvb := VBoxContainer.new(); cvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cvb.add_theme_constant_override("separation", 5)
		var ch := Label.new(); ch.text = cat.to_upper(); ch.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_title(ch, 13, UI_TEXT_GOLD); cvb.add_child(ch)
		for p in RoyalCourtPolicySys.POLICY_DEFS:
			if String(p["cat"]) != cat:
				continue
			var pid_s := String(p["id"])
			var on := cps.has_policy(pid_s)
			var pb := Button.new()
			pb.alignment = HORIZONTAL_ALIGNMENT_LEFT; pb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			pb.text = "%s %s (-%dV/th)\n  %s" % ["✓ ĐANG BẬT:" if on else "○", String(p["title"]), int(p["upkeep"]), String(p["effect"])]
			pb.add_theme_font_size_override("font_size", 11)
			_sbtn(pb, Color("#133020") if on else UI_BG_BTN, UI_BG_BTN_HOV, UI_TEXT_POS if on else UI_BORDER, UI_TEXT_POS if on else UI_TEXT_PRIMARY, 5)
			pb.pressed.connect(func():
				var r := cps.toggle_policy(sim, pid_s)
				_toast(String(r["msg"]))
				_refresh_hud()
			)
			cvb.add_child(pb)
		cols.add_child(cvb)

func _render_officer_roster_card() -> void:
	if not sim.dyn_sys:
		return
	var ds := sim.dyn_sys
	var pk := sim.player_kingdom_idx
	card_title.text = "DANH BẠ QUAN TƯỚNG TRIỀU ĐÌNH"
	card_subtitle.text = "Sắp xếp nhân tài theo năng lực thật (Quản trị · Quân sự · Ngoại giao · Mưu lược · Trung thành)"

	var shb := HBoxContainer.new(); shb.add_theme_constant_override("separation", 5); card_body.add_child(shb)
	for sk in [["adm", "Quản Trị"], ["mar", "Quân Sự"], ["dip", "Ngoại Giao"], ["int", "Mưu Lược"], ["loy", "Trung Thành"]]:
		var sb := Button.new(); sb.text = sk[1]; sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.add_theme_font_size_override("font_size", 12)
		var k_str: String = String(sk[0])
		var is_cur: bool = (_roster_sort_key == k_str)
		_sbtn(sb, Color("#2b2312") if is_cur else UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER_HOVER if is_cur else UI_BORDER, UI_TEXT_GOLD if is_cur else UI_TEXT_PRIMARY, 4)
		sb.pressed.connect(func(): _roster_sort_key = k_str; _refresh_card())
		shb.add_child(sb)

	var list: Array[int] = ds.get_kingdom_characters(pk, 48)
	list.sort_custom(func(a: int, b: int) -> bool:
		var sa := DynastyCharSys.unpack_stats(ds.c_stats[a])
		var sb_arr := DynastyCharSys.unpack_stats(ds.c_stats[b])
		match _roster_sort_key:
			"adm": return sa[0] > sb_arr[0]
			"mar": return sa[1] > sb_arr[1]
			"dip": return sa[2] > sb_arr[2]
			"int": return sa[3] > sb_arr[3]
			_: return ds.c_loyalty[a] > ds.c_loyalty[b]
	)

	var lim := mini(18, list.size())
	for idx in range(lim):
		var cid := list[idx]
		var st := DynastyCharSys.unpack_stats(ds.c_stats[cid])
		var row := PanelContainer.new()
		var rst := _box(Color(0.09, 0.09, 0.12, 0.92), UI_BORDER, 1, 6)
		rst.content_margin_left = 8; rst.content_margin_right = 8; rst.content_margin_top = 5; rst.content_margin_bottom = 5
		row.add_theme_stylebox_override("panel", rst)
		var rhb := HBoxContainer.new(); rhb.add_theme_constant_override("separation", 8); row.add_child(rhb)
		var av := TextureRect.new(); av.custom_minimum_size = Vector2(34, 38)
		av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		av.texture = ds.get_avatar_for_char(sim, cid)
		rhb.add_child(av)
		var il := Label.new(); il.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var surn := ds.c_surname[cid] if cid < ds.c_surname.size() else ""
		il.text = "%s (Họ %s · %s · %d tuổi)\nQT:%d  QS:%d  NG:%d  ML:%d  ·  Trung thành: %.0f%%  ·  %s" % [
			ds.c_name[cid], surn, DynastyCharSys.ROLE_NAMES[ds.c_role[cid]], ds.c_age[cid],
			st[0], st[1], st[2], st[3], ds.c_loyalty[cid], DynastyCharSys.TRAIT_NAMES[ds.c_trait[cid]]
		]
		il.add_theme_font_size_override("font_size", 11); il.add_theme_color_override("font_color", UI_TEXT_PRIMARY)
		rhb.add_child(il)
		var prof_b := Button.new(); prof_b.text = "Hồ Sơ"
		prof_b.add_theme_font_size_override("font_size", 11)
		_sbtn(prof_b, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER_STRONG, UI_TEXT_GOLD, 3)
		var target_c := cid
		prof_b.pressed.connect(func(): MegaExpansionUI.show_character_profile_modal(self, target_c))
		rhb.add_child(prof_b)
		card_body.add_child(row)

func _render_mission_tree_card() -> void:
	sim._update_mission_progress()
	card_title.text = "CÂY NHIỆM VỤ QUỐC GIA"
	card_subtitle.text = "Hoàn thành các mốc theo 3 nhánh chiến lược để nhận Vàng & Điểm Di Sản."
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 8)
	card_body.add_child(cols)
	for br in ["Kinh Tế", "Quân Sự", "Triều Chính"]:
		var cvb := VBoxContainer.new()
		cvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cvb.add_theme_constant_override("separation", 6)
		var bh := Label.new(); bh.text = br.to_upper()
		bh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_title(bh, 14, UI_TEXT_GOLD)
		cvb.add_child(bh)
		var nodes: Array = []
		for m in sim.mission_tree:
			if String(m["branch"]) == br:
				nodes.append(m)
		for ni in range(nodes.size()):
			var m: Dictionary = nodes[ni]
			if ni > 0:
				var arr_l := Label.new(); arr_l.text = "↓"
				arr_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				arr_l.add_theme_font_size_override("font_size", 14)
				arr_l.add_theme_color_override("font_color", UI_TEXT_GOLD)
				cvb.add_child(arr_l)
			var claimed := bool(m["claimed"])
			var unlocked := sim.is_mission_unlocked(m)
			var ready := unlocked and (not claimed) and int(m["progress"]) >= int(m["goal"])
			var pan := PanelContainer.new()
			var pbg := Color("#132b1c") if claimed else (Color("#2b2312") if ready else (Color("#12121a") if unlocked else Color("#0c0c10")))
			var pbrd := UI_TEXT_POS if claimed else (UI_BORDER_HOVER if ready else (UI_BORDER_STRONG if unlocked else Color(0.3, 0.28, 0.25, 0.4)))
			var pst := _box(pbg, pbrd, 2 if ready else 1, 6)
			pst.content_margin_left = 7; pst.content_margin_right = 7; pst.content_margin_top = 6; pst.content_margin_bottom = 6
			pan.add_theme_stylebox_override("panel", pst)
			var nvb := VBoxContainer.new(); nvb.add_theme_constant_override("separation", 3)
			pan.add_child(nvb)
			var tl := Label.new(); tl.text = String(m["title"]); tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_title(tl, 12, UI_TEXT_POS if claimed else (UI_TEXT_GOLD if unlocked else UI_TEXT_MUTED))
			nvb.add_child(tl)
			var dl := Label.new(); dl.text = String(m["desc"]); dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			dl.add_theme_font_size_override("font_size", 11)
			dl.add_theme_color_override("font_color", UI_TEXT_PRIMARY if unlocked else UI_TEXT_MUTED)
			nvb.add_child(dl)
			var pl := Label.new()
			pl.text = "✓ Đã hoàn thành" if claimed else ("Tiến độ: %s / %s · +%dV +%dDS" % [_fmt_num(int(m["progress"])), _fmt_num(int(m["goal"])), int(m["reward_gold"]), int(m["reward_legacy"])])
			pl.add_theme_font_size_override("font_size", 11)
			pl.add_theme_color_override("font_color", UI_TEXT_POS if (claimed or ready) else UI_TEXT_GOLD)
			nvb.add_child(pl)
			if ready:
				var cb := Button.new(); cb.text = "NHẬN THƯỞNG ✦"
				cb.add_theme_font_size_override("font_size", 11)
				_sbtn(cb, Color("#1f6339"), Color("#2c8750"), UI_TEXT_POS, Color("#ffffff"), 3)
				var mid_str := String(m["id"])
				cb.pressed.connect(func():
					var r := sim.claim_mission_node(mid_str)
					_toast(String(r["msg"]))
					_refresh_hud()
				)
				nvb.add_child(cb)
			cvb.add_child(pan)
		cols.add_child(cvb)

func _render_legacy_tree_card() -> void:
	var pk := sim.player_kingdom_idx
	card_title.text = "DI SẢN VĂN MINH (4 NHÁNH)"
	card_subtitle.text = "Điểm Di Sản hiện có: %.0f · Mở khóa các thưởng vĩnh viễn cho Vương quốc!" % sim.k_legacy_pts[pk]
	var grid := GridContainer.new(); grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10); grid.add_theme_constant_override("v_separation", 10)
	card_body.add_child(grid)
	for br in ["Hành Chính", "Kinh Tế", "Quân Sự", "Ngoại Giao"]:
		var bpan := PanelContainer.new()
		bpan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bst := _box(Color(0.08, 0.08, 0.11, 0.94), UI_BORDER_STRONG, 1, 7)
		bst.content_margin_left = 8; bst.content_margin_right = 8; bst.content_margin_top = 8; bst.content_margin_bottom = 8
		bpan.add_theme_stylebox_override("panel", bst)
		var bvb := VBoxContainer.new(); bvb.add_theme_constant_override("separation", 5)
		bpan.add_child(bvb)
		var bh := Label.new(); bh.text = "NHÁNH " + br.to_upper()
		_title(bh, 13, UI_TEXT_GOLD)
		bvb.add_child(bh)
		for l in MegaSim.LEGACY_DEFS:
			if String(l["branch"]) != br:
				continue
			var lid := String(l["id"])
			var owned := sim.has_legacy(pk, lid)
			var req := String(l["req"])
			var can_buy := (not owned) and (req == "" or sim.has_legacy(pk, req)) and sim.k_legacy_pts[pk] >= float(l["cost"])
			var btn := Button.new()
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.text = "%s %s (%d DS)\n   %s" % ["✓" if owned else ("✦" if can_buy else "🔒"), String(l["title"]), int(l["cost"]), String(l["effect"])]
			btn.add_theme_font_size_override("font_size", 11)
			btn.disabled = owned
			_sbtn(btn, Color("#143020") if owned else (Color("#292112") if can_buy else Color("#121218")), UI_BG_BTN_HOV, UI_TEXT_POS if owned else (UI_BORDER_HOVER if can_buy else UI_BORDER), UI_TEXT_POS if owned else UI_TEXT_PRIMARY, 5)
			btn.pressed.connect(func():
				var r := sim.unlock_legacy(pk, lid)
				_toast(String(r["msg"]))
				_refresh_hud()
			)
			bvb.add_child(btn)
		grid.add_child(bpan)

func _render_live_battle_card() -> void:
	var target_b: Dictionary = {}
	for b in sim.active_battles:
		if int(b["pid"]) == _live_battle_pid:
			target_b = b
			break
	if target_b.is_empty():
		card_title.text = "TRẬN ĐÁNH ĐÃ KẾT THÚC"
		card_subtitle.text = "Không còn giao tranh tại tỉnh này."
		return
	var atk := sim.get_army_by_id(int(target_b["atk_id"]))
	var def := sim.get_army_by_id(int(target_b["def_id"]))
	if atk.is_empty() or def.is_empty():
		_close_card()
		return
	var ak := int(target_b["atk_k"])
	var dk := int(target_b["def_k"])
	var atk_tot := MegaSim.get_army_total(atk)
	var def_tot := MegaSim.get_army_total(def)
	card_title.text = "CHIẾN TRẬN %s" % sim.get_province_name(_live_battle_pid).to_upper()
	card_subtitle.text = "Ngày thứ %d · Địa hình: %s · Pháo đài cấp %d" % [
		int(target_b["days"]), MegaSim.TERRAIN_LABELS[sim.prov_terrain[_live_battle_pid]], sim.prov_fort[_live_battle_pid]
	]

	# Thanh kéo co quân số lớn
	var pb := ProgressBar.new()
	pb.min_value = 0; pb.max_value = float(maxi(1, atk_tot + def_tot)); pb.value = float(atk_tot)
	pb.show_percentage = false; pb.custom_minimum_size = Vector2(0, 22)
	var bg_s := StyleBoxFlat.new(); bg_s.bg_color = Color("#b91c1c"); bg_s.set_corner_radius_all(4)
	var fl_s := StyleBoxFlat.new(); fl_s.bg_color = Color("#15803d"); fl_s.set_corner_radius_all(4)
	pb.add_theme_stylebox_override("background", bg_s)
	pb.add_theme_stylebox_override("fill", fl_s)
	var pbl := Label.new()
	pbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; pbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pbl.text = "%s (%s)   ⚔   %s (%s)" % [_fmt_num(atk_tot), sim.kingdoms[ak]["name"], _fmt_num(def_tot), sim.kingdoms[dk]["name"]]
	pbl.add_theme_font_size_override("font_size", 13)
	pb.add_child(pbl)
	card_body.add_child(pb)

	# v3.3: Hiển thị khắc chế 4 Chiến Thuật trong trận + Đổi thế trận trực tiếp!
	var atk_t := String(atk.get("tactic", "phalanx"))
	var def_t := String(def.get("tactic", "phalanx"))
	var atk_m := MegaSim.get_tactic_multiplier(atk_t, def_t)
	var def_m := MegaSim.get_tactic_multiplier(def_t, atk_t)
	var tac_l := Label.new()
	var atk_tag := " (+20% KHẮC CHẾ!)" if atk_m > 1.05 else (" (-15% bị khắc)" if atk_m < 0.95 else "")
	var def_tag := " (+20% KHẮC CHẾ!)" if def_m > 1.05 else (" (-15% bị khắc)" if def_m < 0.95 else "")
	tac_l.text = "Thế trận: Công [%s%s]  vs  Thủ [%s%s]" % [
		String(MegaSim.TACTIC_DEFS[atk_t]["short"]), atk_tag,
		String(MegaSim.TACTIC_DEFS[def_t]["short"]), def_tag
	]
	tac_l.add_theme_font_size_override("font_size", 12)
	tac_l.add_theme_color_override("font_color", UI_TEXT_GOLD)
	card_body.add_child(tac_l)
	var player_a_id := int(atk["id"]) if ak == sim.player_kingdom_idx else (int(def["id"]) if dk == sim.player_kingdom_idx else -1)
	if player_a_id > 0:
		var bthb := HBoxContainer.new(); bthb.add_theme_constant_override("separation", 4); card_body.add_child(bthb)
		var cur_pt := atk_t if ak == sim.player_kingdom_idx else def_t
		for tk in ["phalanx", "cavalry_charge", "envelopment", "ambush"]:
			var td: Dictionary = MegaSim.TACTIC_DEFS[tk]
			var btb := Button.new()
			btb.text = String(td["short"]); btb.clip_text = true; btb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btb.tooltip_text = "%s\n%s" % [String(td["label"]), String(td["desc"])]
			btb.add_theme_font_size_override("font_size", 11)
			_sbtn(btb, Color("#3f3112") if cur_pt == tk else Color("#181922"), Color("#574318"), UI_TEXT_GOLD if cur_pt == tk else UI_BORDER, UI_TEXT_PRIMARY, 2)
			var tid_s: String = tk
			btb.pressed.connect(func(): _toast(String(sim.set_army_tactic(player_a_id, tid_s)["msg"])); _refresh_card())
			bthb.add_child(btb)

	# Đội hình 2 tuyến của 2 phe + Chân dung 2D Tướng lĩnh
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 10)
	card_body.add_child(cols)
	for side in [["PHE TẤN CÔNG", atk, ak, Color("#14261c")], ["PHE PHÒNG THỦ", def, dk, Color("#291416")]]:
		var s_army: Dictionary = side[1]
		var s_k: int = side[2]
		var pan := PanelContainer.new()
		pan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pst := _box(side[3], UI_BORDER_STRONG, 1, 7)
		pst.content_margin_left = 8; pst.content_margin_right = 8; pst.content_margin_top = 8; pst.content_margin_bottom = 8
		pan.add_theme_stylebox_override("panel", pst)
		var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 4)
		pan.add_child(vb)
		var hdr := Label.new(); hdr.text = "%s · %s" % [side[0], sim.kingdoms[s_k]["name"]]
		_title(hdr, 13, UI_TEXT_GOLD)
		vb.add_child(hdr)
		var ghb := HBoxContainer.new(); ghb.add_theme_constant_override("separation", 6)
		var gav := TextureRect.new(); gav.custom_minimum_size = Vector2(44, 48); gav.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; gav.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var gcid := int(s_army.get("general_cid", -1))
		gav.texture = sim.dyn_sys.get_avatar_for_char(sim, gcid) if (gcid >= 0 and sim.dyn_sys) else _ic("res_military")
		ghb.add_child(gav)
		var gl := Label.new()
		gl.text = "%s\nCông +%d · Thủ +%d\nSĩ khí: %.0f%%" % [String(s_army["general_name"]), int(s_army["general_atk"]), int(s_army["general_def"]), float(s_army["morale"])]
		gl.add_theme_font_size_override("font_size", 12)
		gl.add_theme_color_override("font_color", UI_TEXT_PRIMARY)
		ghb.add_child(gl)
		vb.add_child(ghb)
		var fl := Label.new()
		fl.text = "Tiền tuyến: Bộ %s · Kỵ %s\nHậu tuyến: Cung %s · Công %s" % [_fmt_num(int(s_army["inf"])), _fmt_num(int(s_army["cav"])), _fmt_num(int(s_army["arc"])), _fmt_num(int(s_army["siege"]))]
		fl.add_theme_font_size_override("font_size", 12)
		fl.add_theme_color_override("font_color", UI_TEXT_MUTED)
		vb.add_child(fl)
		cols.add_child(pan)

func _render_country_card(kid: int) -> void:
	var k: Dictionary = sim.kingdoms[kid]
	var pk := sim.player_kingdom_idx
	var is_mine := (kid == pk)
	var dip := sim.get_diplo(pk, kid)
	var at_war := sim.is_at_war(pk, kid)

	card_title.text = k["title"]
	card_subtitle.text = "%d tỉnh · %d lính · Công nghệ Cấp %d%s" % [
		sim.k_prov_count[kid], sim.k_soldiers[kid], sim.k_tech_level[kid],
		" · Chư hầu của %s" % sim.kingdoms[sim.k_vassal_of[kid]]["name"] if sim.k_vassal_of[kid] >= 0 else ""
	]

	# 2D Procedural Avatar Riêng Biệt của Quốc Vương nước này (KHÔNG dùng chung ảnh tĩnh!) + Quốc huy
	var hhb := HBoxContainer.new(); hhb.add_theme_constant_override("separation", 10)
	var ruler_cid := sim.dyn_sys.k_ruler_id[kid] if (sim.dyn_sys and kid < sim.dyn_sys.k_ruler_id.size()) else -1
	var ruler_btn := Button.new()
	ruler_btn.custom_minimum_size = Vector2(88, 92)
	ruler_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ruler_btn.expand_icon = true
	ruler_btn.add_theme_constant_override("icon_max_width", 78)
	if ruler_cid >= 0 and sim.dyn_sys:
		ruler_btn.icon = sim.dyn_sys.get_avatar_for_char(sim, ruler_cid)
		ruler_btn.tooltip_text = "Nhấn để xem Hồ Sơ %s" % sim.dyn_sys.c_name[ruler_cid]
		ruler_btn.pressed.connect(func(): MegaExpansionUI.show_character_profile_modal(self, ruler_cid))
	_sbtn(ruler_btn, Color("#0d0c12"), Color("#242030"), Color("#d4ad54"), Color("#fff"), 3)
	ruler_btn.add_theme_constant_override("icon_max_width", 78)
	hhb.add_child(ruler_btn)

	var mvb := VBoxContainer.new(); mvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var chb := HBoxContainer.new(); chb.add_theme_constant_override("separation", 8)
	var cr := TextureRect.new(); cr.texture = HeraldryGenerator.get_coat_of_arms(kid, Color(k["color"]))
	cr.custom_minimum_size = Vector2(44, 52); cr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; cr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	chb.add_child(cr)
	var ruler_str := ("Vua: %s (%d tuổi)" % [sim.dyn_sys.c_name[ruler_cid], sim.dyn_sys.c_age[ruler_cid]]) if (ruler_cid >= 0 and sim.dyn_sys) else "Quốc vương"
	var il := Label.new()
	il.text = "%s\nVăn hóa: %s\nTôn giáo: %s\nQuan hệ: %+d (%s)" % [
		ruler_str, MegaSim.CULTURE_LABELS[sim.k_culture[kid]], MegaSim.RELIGION_LABELS[sim.k_religion[kid]],
		int(dip["rel"]), String(dip["status"])
	]
	il.add_theme_font_size_override("font_size", 12)
	il.add_theme_color_override("font_color", Color("#eae0cc"))
	chb.add_child(il); mvb.add_child(chb)
	var ext_dyn := Button.new()
	ext_dyn.text = "Xem Hoàng Tộc & Nhân Vật %s →" % k["name"]
	ext_dyn.add_theme_font_size_override("font_size", 12)
	_sbtn(ext_dyn, Color("#242030"), Color("#38314a"), Color("#b59048"))
	ext_dyn.pressed.connect(func():
		_selected_kid = kid
		_open_card("DYNASTY_EXT")
	)
	mvb.add_child(ext_dyn)
	hhb.add_child(mvb)
	card_body.add_child(hhb)

	if selection_mode or not is_mine:
		var play_b := Button.new()
		play_b.text = "ĐĂNG CƠ TRỊ VÌ %s (%d TỈNH) ▸" % [String(k["name"]).to_upper(), sim.k_prov_count[kid]]
		play_b.icon = _ic("ui_crown"); play_b.add_theme_font_size_override("font_size", 15)
		_sbtn(play_b, Color("#7d2222"), Color("#a62e2e"), Color("#f2d06b"), Color("#fff9e6"), 8)
		play_b.pressed.connect(func(): start_as_kingdom(kid))
		card_body.add_child(play_b)

	if not is_mine:
		# LƯỚI HÀNH ĐỘNG NGOẠI GIAO 4x3 (Icon ở trên, Chữ gọn ở dưới — y hệt AoH3!)
		var grid := GridContainer.new(); grid.columns = 3
		grid.add_theme_constant_override("h_separation", 6); grid.add_theme_constant_override("v_separation", 6)
		card_body.add_child(grid)

		var war_cb := func():
			if at_war:
				_open_peace_conference(kid)
			else:
				_show_declare_war_modal(kid)
		var actions := [
			["Hòa Ước" if at_war else "Tuyên Chiến", "res_military", Color("#6e1f1f") if not at_war else Color("#245938"), war_cb],
			["Cải Thiện", "ui_diplomacy", Color("#1e2b3d"), func(): _toast(sim.diplo_action(pk, kid, "improve"))],
			["Phỉ Báng", "res_unrest", Color("#331d1d"), func(): _toast(sim.diplo_action(pk, kid, "insult"))],
			["Liên Minh", "ui_crown", Color("#1f3a2c"), func(): _toast(sim.diplo_action(pk, kid, "alliance"))],
			["Phòng Thủ", "loc_fortress", Color("#1e2b3d"), func(): _toast(sim.diplo_action(pk, kid, "def_pact"))],
			["Không Xâm Phạm", "mode_stability", Color("#1e2b3d"), func(): _toast(sim.diplo_action(pk, kid, "non_agg"))],
			["Thương Mại", "loc_trade", Color("#3b2f16"), func(): _toast(sim.diplo_action(pk, kid, "trade"))],
			["Qua Đường", "ui_globe", Color("#1e2b3d"), func(): _toast(sim.diplo_action(pk, kid, "access"))],
			["Tặng 100 Vàng", "res_gold", Color("#3b2f16"), func(): _toast(sim.diplo_action(pk, kid, "gift"))],
			["Gián Điệp", "ui_search", Color("#2d1f3a"), func(): _toast(sim.diplo_action(pk, kid, "spy"))],
			["Xem %s" % sim.get_province_name(_selected_pid if (_selected_pid > 0 and sim.prov_owner[_selected_pid] == kid) else int(k["capital_idx"])), "mode_terrain", Color("#22202b"), func(): _selected_pid = (_selected_pid if (_selected_pid > 0 and sim.prov_owner[_selected_pid] == kid) else int(k["capital_idx"])); _open_card("PROVINCE")],
			["Nhảy Thủ Đô", "ui_capital", Color("#22202b"), func(): map_view.focus_on_province(int(k["capital_idx"]), 2.0)],
		]
		for act in actions:
			var b := Button.new()
			b.text = act[0]
			b.icon = _ic(act[1])
			b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.add_theme_font_size_override("font_size", 13)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size = Vector2(0, 58)
			_sbtn(b, act[2], Color(act[2]).lightened(0.18), Color("#7a653b"), Color("#f5ebd4"), 5)
			b.pressed.connect(act[3])
			grid.add_child(b)
		# v3.8 + v4.2: Điểm Đánh giá Liên minh công khai, Kẻ thù truyền kiếp, Quốc hôn, Đe dọa & Mạng lưới Gián điệp!
		if sim.grand_dip_sys:
			var gds := sim.grand_dip_sys
			var ev := gds.evaluate_alliance_acceptance(sim, pk, kid)
			var spy_p := gds.get_spy_network(pk, kid)
			var ai_p_str: String = String(NavalTechSocietySys.AI_PERSONALITY_NAMES[sim.naval_tech_sys.k_ai_personality[kid]]) if (sim.naval_tech_sys and kid < sim.naval_tech_sys.k_ai_personality.size()) else "Cân Bằng"
			var dip_meta := Label.new()
			dip_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			dip_meta.text = "Liên minh: %s (%+d điểm) · Tin cậy: %.0f · Ân tình: %.0f · Gián điệp: %.0f%% · AI: %s" % [
				"ĐỒNG Ý" if bool(ev["accept"]) else "TỪ CHỐI", int(ev["score"]),
				gds.get_trust(pk, kid), gds.get_favors(pk, kid), spy_p, ai_p_str
			]
			dip_meta.tooltip_text = "CHI TIẾT ĐÁNH GIÁ LIÊN MINH:\n" + "\n".join(ev["reasons"])
			dip_meta.mouse_filter = Control.MOUSE_FILTER_PASS
			dip_meta.add_theme_font_size_override("font_size", 12)
			dip_meta.add_theme_color_override("font_color", UI_TEXT_POS if bool(ev["accept"]) else Color("#fbbf24"))
			card_body.add_child(dip_meta)

			var adv_hb := HBoxContainer.new(); adv_hb.add_theme_constant_override("separation", 5); card_body.add_child(adv_hb)
			var is_riv := kid in (gds.k_rivals.get(pk, []) as Array)
			var b_riv := Button.new(); b_riv.text = "Hủy Địch" if is_riv else "Kẻ Thù"; b_riv.clip_text = true; b_riv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_sbtn(b_riv, Color("#4a1b1b"), Color("#6b2626"), Color("#f87171"), Color("#fff"), 4)
			b_riv.pressed.connect(func(): _toast(String(gds.set_rival(sim, pk, kid)["msg"])); _refresh_card())
			var b_mar := Button.new(); b_mar.text = "Quốc Hôn (100V)"; b_mar.clip_text = true; b_mar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_sbtn(b_mar, Color("#3a203b"), Color("#542d57"), Color("#e879f9"), Color("#fff"), 4)
			b_mar.pressed.connect(func(): _toast(String(sim.naval_tech_sys.arrange_royal_marriage(sim, pk, kid)["msg"])); _refresh_card())
			var b_thr := Button.new(); b_thr.text = "Đe Dọa (Đòi Đất)"; b_thr.clip_text = true; b_thr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_sbtn(b_thr, Color("#4a2d14"), Color("#6e431e"), Color("#fb923c"), Color("#fff"), 4)
			b_thr.pressed.connect(func(): _toast(String(gds.threaten_war_for_province(sim, pk, kid)["msg"])); _refresh_card())
			adv_hb.add_child(b_riv); adv_hb.add_child(b_mar); adv_hb.add_child(b_thr)

			if spy_p >= 25.0:
				var spy_hb := HBoxContainer.new(); spy_hb.add_theme_constant_override("separation", 4); card_body.add_child(spy_hb)
				for sa in [["fabricate_claim", "Tạo Cớ (25%)"], ["fund_rebels", "Bơm Loạn (40%)"], ["steal_tech", "Trộm Tech (50%)"], ["assassinate_gen", "Ám Sát (65%)"]]:
					var sb_c := Button.new(); sb_c.text = String(sa[1]); sb_c.clip_text = true; sb_c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sb_c.add_theme_font_size_override("font_size", 11)
					_sbtn(sb_c, Color("#261936"), Color("#3b2654"), Color("#c084fc"), Color("#f3e8ff"), 3)
					var act_c: String = String(sa[0])
					sb_c.pressed.connect(func(): _toast(String(gds.execute_covert_action(sim, pk, kid, act_c)["msg"])); _refresh_card())
					spy_hb.add_child(sb_c)

		var p_enemies := sim.get_war_enemies(pk)
		var diplo_k := sim.get_diplo(pk, kid)
		if String(diplo_k.get("status", "")) == "ALLIANCE" and not p_enemies.is_empty():
			for ek in p_enemies:
				if not sim.is_at_war(kid, ek):
					var call_b := Button.new()
					call_b.text = "📯 Gọi %s Tham Chiến Chống %s!" % [k["name"], sim.kingdoms[ek]["name"]]
					call_b.clip_text = true; call_b.add_theme_font_size_override("font_size", 13)
					_sbtn(call_b, Color("#5c1d1d"), Color("#822828"), Color("#f2d06b"), Color("#fff7d6"), 6)
					var ek_t := ek
					call_b.pressed.connect(func():
						var r := sim.call_ally_to_war(pk, kid, ek_t)
						if bool(r["ok"]) and sfx_sys: sfx_sys.play_war_horn()
						_toast(String(r["msg"])); _refresh_card()
					)
					card_body.add_child(call_b)
	else:
		var bb := Button.new(); bb.text = "Mở Ngân Sách & Thuế Suất →"; bb.icon = _ic("ui_economy")
		_sbtn(bb, Color("#3b2f16"), Color("#57441f"), Color("#d4ad54"), Color("#fff"), 8)
		bb.pressed.connect(func(): _open_card("BUDGET"))
		card_body.add_child(bb)

func _render_province_card(pid: int) -> void:
	if pid <= 0 or pid > sim.province_count:
		return
	var own := sim.prov_owner[pid]
	var k: Dictionary = sim.kingdoms[own]
	var is_mine := (own == sim.player_kingdom_idx)
	card_title.text = "%s · %s" % [sim.get_province_name(pid), MegaSim.LOCATION_LABELS[sim.prov_loc[pid]]]
	card_subtitle.text = "%s · %s · Dân số: %s" % [k["title"], MegaSim.TERRAIN_LABELS[sim.prov_terrain[pid]], _fmt_num(sim.prov_pop[pid])]

	# Tranh minh họa địa hình 16:9
	var bwrap := PanelContainer.new(); bwrap.add_theme_stylebox_override("panel", _box(Color("#0e0d12"), Color("#b59048"), 2, 7))
	var bimg := TextureRect.new(); bimg.texture = _get_terrain_banner(sim.prov_terrain[pid])
	bimg.custom_minimum_size = Vector2(0, 145)
	bimg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bimg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bwrap.add_child(bimg); card_body.add_child(bwrap)

	var res_name := String(MegaSim.SURPLUS_DEFS[sim.get_province_resource_idx(pid)]["name"])
	var st_lbl := Label.new()
	st_lbl.text = "Thịnh vượng: %.1f/100 · Bất ổn: %.1f%% · Đồn trú: %d/%d lính\nĐặc sản: %s · Nông: C%d · Thương: C%d · Pháo đài: C%d" % [
		sim.prov_prosperity[pid], sim.prov_unrest[pid], sim.prov_garrison[pid], sim.get_max_garrison(pid),
		res_name, sim.prov_farm[pid], sim.prov_market[pid], sim.prov_fort[pid]
	]
	st_lbl.tooltip_text = sim.get_province_tax_breakdown(pid)
	st_lbl.mouse_filter = Control.MOUSE_FILTER_PASS
	st_lbl.add_theme_font_size_override("font_size", 13)
	card_body.add_child(st_lbl)

	if is_mine:
		var bc := 76 if sim.has_capital_surplus(sim.player_kingdom_idx, 1) else 90
		for pair in [
			["farm", "Nâng Nông Trang (%d Vàng · +16 Lương/th)" % bc, "loc_farm"],
			["market", "Nâng Thương Điếm (%d Vàng · +10 Vàng/th)" % bc, "loc_trade"],
			["fort", "Nâng Pháo Đài (%d Vàng · +20%% Thủ & +Đồn trú)" % bc, "loc_fortress"],
		]:
			var b := Button.new(); b.text = pair[1]; b.icon = _ic(pair[2]); b.add_theme_font_size_override("font_size", 14)
			_sbtn(b, Color("#1f4232"), Color("#2b5c46"), Color("#78c49a"), Color("#fff"), 7)
			var kind: String = pair[0]
			b.pressed.connect(func(): _toast(sim.build_in_province(pid, kind)))
			card_body.add_child(b)

		var rec_b := Button.new(); rec_b.text = "Tuyển +100 Bộ Binh tại đây (45 Vàng)"; rec_b.icon = _ic("res_military")
		_sbtn(rec_b, Color("#24364a"), Color("#34506e"), Color("#78a8d9"), Color("#fff"), 7)
		rec_b.pressed.connect(func(): _toast(String(sim.recruit_regiment(sim.player_kingdom_idx, pid, "inf", 1)["msg"])))
		card_body.add_child(rec_b)

		# v4.4–v4.6: Thuế Riêng Tỉnh (#34), Hải Cảng Đóng Tàu (#18), Tiêu Thổ (#24) & Cách Ly Dịch (#35)
		if sim.naval_tech_sys:
			var nts := sim.naval_tech_sys
			var cur_pm := nts.prov_tax_mode[pid] if pid < nts.prov_tax_mode.size() else 1
			var thb := HBoxContainer.new(); thb.add_theme_constant_override("separation", 4); card_body.add_child(thb)
			for pm_spec in [[0, "Miễn Thuế"], [1, "Thuế Chuẩn"], [2, "Thuế Cao (+30%)"]]:
				var pm_i := int(pm_spec[0])
				var pmb := Button.new(); pmb.text = String(pm_spec[1]); pmb.clip_text = true; pmb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; pmb.add_theme_font_size_override("font_size", 11)
				_sbtn(pmb, Color("#3f3112") if cur_pm == pm_i else Color("#181922"), Color("#574318"), UI_TEXT_GOLD if cur_pm == pm_i else UI_BORDER, UI_TEXT_PRIMARY, 3)
				pmb.pressed.connect(func(): _toast(String(nts.set_province_tax_mode(sim, pid, pm_i)["msg"])); _refresh_card())
				thb.add_child(pmb)
			if sim.prov_coastal[pid] == 1:
				var nb_hb := HBoxContainer.new(); nb_hb.add_theme_constant_override("separation", 4); card_body.add_child(nb_hb)
				for sh in [["light", "⚓ Thuyền Nhẹ (70V)"], ["heavy", "⚓ Chiến Hạm (140V)"]]:
					var sh_k: String = String(sh[0])
					var shb := Button.new(); shb.text = String(sh[1]); shb.clip_text = true; shb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; shb.add_theme_font_size_override("font_size", 11)
					_sbtn(shb, Color("#173654"), Color("#224f7a"), Color("#7dd3fc"), Color("#ffffff"), 4)
					shb.pressed.connect(func(): _toast(String(nts.build_fleet_ship(sim, sim.player_kingdom_idx, pid, sh_k)["msg"])); _refresh_card())
					nb_hb.add_child(shb)
			var sc_b := Button.new(); sc_b.text = "🔥 Tiêu Thổ Kháng Chiến (Đốt kho lương 12 th)"; sc_b.clip_text = true; sc_b.add_theme_font_size_override("font_size", 11)
			_sbtn(sc_b, Color("#4a1b1b"), Color("#6b2626"), Color("#f87171"), Color("#ffdede"), 4)
			sc_b.pressed.connect(func(): _toast(String(nts.scorch_earth_province(sim, sim.player_kingdom_idx, pid)["msg"])); _refresh_card())
			card_body.add_child(sc_b)
			if nts.epidemic_provs.has(pid):
				var qb := Button.new(); qb.text = "⚕ Ban Lệnh Cách Ly & Phát Thuốc (80 Vàng)"; qb.add_theme_font_size_override("font_size", 12)
				_sbtn(qb, Color("#14422a"), Color("#1e613e"), UI_TEXT_POS, Color("#ffffff"), 5)
				qb.pressed.connect(func(): _toast(String(nts.quarantine_epidemic(sim, sim.player_kingdom_idx, pid)["msg"])); _refresh_card())
				card_body.add_child(qb)

	var kb := Button.new(); kb.text = "Xem Quốc Gia %s →" % k["name"]; kb.icon = HeraldryGenerator.get_coat_of_arms(own, Color(k["color"]))
	_sbtn(kb, Color("#3b2f16"), Color("#57441f"), Color("#d4ad54"), Color("#fff"), 7)
	kb.pressed.connect(func(): open_kingdom_panel(own))
	card_body.add_child(kb)

func _render_court_card() -> void:
	var pk := sim.player_kingdom_idx
	if not sim.pol_sys:
		return
	var ps := sim.pol_sys
	var cw_risk := ps.get_civil_war_risk(pk)
	var qg := GridContainer.new(); qg.columns = 2; card_body.add_child(qg)
	for qspec in [["GOV_CABINET", "9 Bộ Trưởng & Hội Đồng"], ["MIL_CMD", "Chỉ Huy Quân & Mặt Trận"], ["LAWS", "Luật · Gia Tộc · Cảnh Báo"], ["BLOCS", "Học Thuyết & Liên Minh"], ["MARKET", "Thị Trường 13 Hàng Hóa"], ["WORLD_HIST", "Khám Phá & Mục Tiêu"]]:
		var qk: String = qspec[0]
		var qb := Button.new(); qb.text = qspec[1]; qb.add_theme_font_size_override("font_size", 12)
		_sbtn(qb, Color("#262030"), Color("#3b314a"), Color("#b59048"))
		qb.pressed.connect(func(): _open_card(qk))
		qg.add_child(qb)
	card_title.text = "Sảnh Thiết Triều & Đối Nội"
	card_subtitle.text = "%s · Nguy cơ Nội chiến: %.0f%% · Hiệu quả Thuế: %.0f%%" % [
		sim.kingdoms[pk]["title"], cw_risk, ps.get_tax_efficiency_mult(pk) * 100.0
	]

	# Tranh nền Sảnh Thiết Triều
	if ResourceLoader.exists("res://assets/ui/royal_court_bg.jpg"):
		var bwrap := PanelContainer.new(); bwrap.add_theme_stylebox_override("panel", _box(Color("#0e0d12"), Color("#d4ad54"), 2, 7))
		var bimg := TextureRect.new(); bimg.texture = load("res://assets/ui/royal_court_bg.jpg") as Texture2D
		bimg.custom_minimum_size = Vector2(0, 125)
		bimg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bimg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bwrap.add_child(bimg); card_body.add_child(bwrap)

	# 3 Trụ cột Đối nội + v4.5: Nội chiến thực chiến, Âm mưu Triều đình & Đại Hội Diên Hồng!
	var p3 := Label.new()
	p3.text = "Chính danh: %.0f/100   ·   Tham nhũng: %.1f%%   ·   Quyền tự trị: %.1f%%" % [
		ps.k_legitimacy[pk], ps.k_corruption[pk], ps.k_autonomy[pk]
	]
	p3.add_theme_font_size_override("font_size", 14)
	p3.add_theme_color_override("font_color", Color("#ffe38a"))
	if sim.naval_tech_sys:
		var nts := sim.naval_tech_sys
		var diet_b := Button.new(); diet_b.text = "🏛 Triệu Tập Đại Hội Diên Hồng (4 Phe Phái · 5 năm/lần)"; diet_b.clip_text = true; diet_b.add_theme_font_size_override("font_size", 12)
		_sbtn(diet_b, Color("#3b2f16"), Color("#5c4820"), UI_TEXT_GOLD, Color("#fff7d6"), 6)
		diet_b.pressed.connect(func(): _toast(String(nts.summon_royal_diet(sim, pk)["msg"])); _refresh_card())
		card_body.add_child(diet_b)
		for reb in nts.active_rebellions:
			if int(reb["kid"]) != pk: continue
			var rid := int(reb["id"])
			var rl := Label.new(); rl.text = "🔥 NỔI LOẠN: %s (%d quân)" % [String(reb["leader_name"]), int(reb["strength"])]; rl.add_theme_color_override("font_color", UI_TEXT_NEG); card_body.add_child(rl)
			var rhb := HBoxContainer.new(); rhb.add_theme_constant_override("separation", 4); card_body.add_child(rhb)
			for rm in [["suppress", "Dẹp Loạn (70V)"], ["negotiate", "Miễn Thuế"], ["pacify", "Chiêu An (110V)"]]:
				var rb_m := Button.new(); rb_m.text = String(rm[1]); rb_m.clip_text = true; rb_m.size_flags_horizontal = Control.SIZE_EXPAND_FILL; rb_m.add_theme_font_size_override("font_size", 11)
				_sbtn(rb_m, Color("#4a1b1b"), Color("#6b2626"), UI_TEXT_GOLD, Color("#fff"), 3)
				var rm_k: String = String(rm[0])
				rb_m.pressed.connect(func(): _toast(String(nts.handle_rebellion(sim, rid, rm_k)["msg"])); _refresh_card())
				rhb.add_child(rb_m)
		for pl in nts.active_plots:
			if int(pl["kid"]) != pk: continue
			var pl_id := int(pl["id"])
			var pl_l := Label.new(); pl_l.text = "🗡 ÂM MƯU: %s" % String(pl["desc"]); pl_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; pl_l.add_theme_color_override("font_color", Color("#fbbf24")); card_body.add_child(pl_l)
			var phb := HBoxContainer.new(); phb.add_theme_constant_override("separation", 4); card_body.add_child(phb)
			for pm_a in [["imprison", "Bắt Giam"], ["seize", "Tịch Thu (+180V)"], ["pardon", "Ân Xá"]]:
				var pb_a := Button.new(); pb_a.text = String(pm_a[1]); pb_a.clip_text = true; pb_a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; pb_a.add_theme_font_size_override("font_size", 11)
				_sbtn(pb_a, Color("#2b1e36"), Color("#422d54"), Color("#c084fc"), Color("#fff"), 3)
				var pm_k: String = String(pm_a[0])
				pb_a.pressed.connect(func(): _toast(String(nts.resolve_court_plot(sim, pl_id, pm_k)["msg"])); _refresh_card())
				phb.add_child(pb_a)
	card_body.add_child(p3)

	# 4 Phe phái Quyền lực
	var fh := Label.new(); fh.text = "4 PHE PHÁI QUYỀN LỰC TRONG NƯỚC"; _title(fh, 16, Color("#f2d06b")); card_body.add_child(fh)
	var loy: Array = ps.k_faction_loy[pk]
	var inf: Array = ps.k_faction_inf[pk]
	for fi in range(4):
		var lv := float(loy[fi]); var iv := float(inf[fi])
		var fl := Label.new()
		fl.text = "• %s — Trung thành: %.0f%%  |  Ảnh hưởng: %.0f%%" % [PoliticsCivilWarSys.FACTION_NAMES[fi], lv, iv]
		fl.add_theme_font_size_override("font_size", 14)
		fl.add_theme_color_override("font_color", Color("#ff8a7a") if lv < 35.0 else (Color("#82e096") if lv >= 60.0 else Color("#f0e4c8")))
		card_body.add_child(fl)

	# 5 Ghế Đại thần Triều đình
	var ch := Label.new(); ch.text = "HỘI ĐỒNG 5 ĐẠI THẦN (Đổi: 60 Vàng)"; _title(ch, 16, Color("#f2d06b")); card_body.add_child(ch)
	for ci in range(ps.player_council.size()):
		var m: Dictionary = ps.player_council[ci]
		var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 6)
		var pr := TextureRect.new()
		var m_dna := AvatarGenerator2D.make_dna(90000 + pk * 10 + ci, pk, sim.k_culture[pk] % 7, -1)
		pr.texture = AvatarGenerator2D.get_avatar(m_dna, 4 + ci, ci == 2, 34 + ci * 5, Color(sim.kingdoms[pk]["color"]), sim.k_culture[pk] % 7)
		pr.custom_minimum_size = Vector2(40, 42); pr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hb.add_child(pr)
		var ml := Label.new(); ml.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ml.text = "%s: %s (★%d/5)\n%s" % [m["title"], m["name"], int(m["skill"]), m["bonus"]]
		ml.add_theme_font_size_override("font_size", 13); hb.add_child(ml)
		var rb := Button.new(); rb.text = "Đổi"; rb.add_theme_font_size_override("font_size", 13)
		_sbtn(rb, Color("#24364a"), Color("#34506e"), Color("#78a8d9"))
		var ridx := ci
		rb.pressed.connect(func(): _toast(String(ps.replace_minister(sim, ridx)["msg"])))
		hb.add_child(rb); card_body.add_child(hb)

	# 6 Sắc lệnh Hoàng gia (có đánh đổi thật!)
	var dh := Label.new()
	dh.text = "6 SẮC LỆNH ĐỐI NỘI (%s)" % ("Sẵn sàng ban hành" if ps.k_decree_cd[pk] == 0 else "Chờ %d tháng" % ps.k_decree_cd[pk])
	_title(dh, 16, Color("#f2d06b")); card_body.add_child(dh)
	for dec in PoliticsCivilWarSys.DECREES:
		var db := Button.new()
		db.alignment = HORIZONTAL_ALIGNMENT_LEFT
		db.text = "%s (%d Vàng)\n%s" % [dec["title"], int(dec["cost_gold"]), dec["desc"]]
		db.add_theme_font_size_override("font_size", 13)
		_sbtn(db, Color("#221e2b"), Color("#383047"), Color("#b59048"), Color("#f5ebd4"), 6)
		var did: String = dec["id"]
		db.pressed.connect(func(): _toast(String(ps.enact_decree(sim, pk, did)["msg"])))
		card_body.add_child(db)

func _render_budget_card() -> void:
	var pk := sim.player_kingdom_idx
	var bud := sim.forecast_monthly_budget(pk)
	card_title.text = "Ngân Sách, Thị Trường & Nợ Công"
	card_subtitle.text = "%s · Lãi ròng: %+d Vàng / tháng" % [sim.kingdoms[pk]["title"], int(bud["net_gold"])]
	var mk_b := Button.new(); mk_b.text = "Mở Trung Tâm Thị Trường 13 Hàng Hóa & Cứu Trợ Lương Thực →"
	mk_b.add_theme_font_size_override("font_size", 13)
	_sbtn(mk_b, Color("#243a2e"), Color("#345443"), Color("#82cfa6"))
	mk_b.pressed.connect(func(): _open_card("MARKET"))
	card_body.add_child(mk_b)

	var sum := Label.new()
	sum.text = "THU: Thuế +%d · Thương mại +%d · Triều cống %+d\nCHI: Quân phí -%d · Lãi nợ -%d · Hàng hóa -%d · Nghiên cứu -%d" % [
		int(bud["tax_gold"]), int(bud["trade_gold"]), int(bud["vassal_gold"]),
		int(bud["army_upkeep"]), int(bud.get("debt_interest", 0)), int(bud["goods_cost"]), int(bud["research_cost"])
	]
	sum.add_theme_font_size_override("font_size", 14)
	card_body.add_child(sum)

	# Nợ công & Ngân hàng Hoàng gia
	if sim.econ_sys:
		var es := sim.econ_sys
		var dl := Label.new()
		dl.text = "Nợ công: %d Vàng (Lãi: -%d/th) · Lạm phát: %.1f%%" % [es.k_debt[pk], es.get_monthly_interest(pk), es.k_inflation[pk]]
		dl.add_theme_font_size_override("font_size", 14)
		dl.add_theme_color_override("font_color", Color("#ff9e8a") if es.k_debt[pk] > 0 else Color("#82e096"))
		card_body.add_child(dl)
		var dhb := HBoxContainer.new(); dhb.add_theme_constant_override("separation", 6); card_body.add_child(dhb)
		var b_loan := Button.new(); b_loan.text = "Vay +300 Vàng"; b_loan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_sbtn(b_loan, Color("#4a2d18"), Color("#6b4022"), Color("#d4ad54"))
		b_loan.pressed.connect(func(): _toast(String(es.take_loan(sim, pk, 300)["msg"])))
		var b_rep := Button.new(); b_rep.text = "Trả 300 Vàng Nợ"; b_rep.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_sbtn(b_rep, Color("#1f4232"), Color("#2c5e48"), Color("#78c49a"))
		b_rep.pressed.connect(func(): _toast(String(es.repay_loan(sim, pk, 300)["msg"])))
		dhb.add_child(b_loan); dhb.add_child(b_rep)
		# v4.3–v4.6: Cân bằng Quốc gia (Quá tải · Kiệt quệ · Liên minh · Phá sản · Chợ Đen)
		if sim.grand_dip_sys:
			var gds := sim.grand_dip_sys
			var oe_p := gds.get_overextension_pct(sim, pk)
			var we_p := gds.k_war_exhaustion[pk] if pk < gds.k_war_exhaustion.size() else 0.0
			var al_c := gds.get_alliance_count(sim, pk)
			var al_m := gds.get_max_alliances(sim, pk)
			var bal_l := Label.new()
			bal_l.text = "Quá tải Hành chính: %.0f%% (%d/%d tỉnh) · Kiệt quệ Chiến tranh: %.0f%% · Liên minh: %d/%d" % [
				oe_p, sim.k_prov_count[pk], gds.get_admin_capacity(sim, pk), we_p, al_c, al_m
			]
			bal_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			bal_l.add_theme_font_size_override("font_size", 12)
			bal_l.add_theme_color_override("font_color", UI_TEXT_NEG if (oe_p > 20.0 or we_p > 35.0) else UI_TEXT_GOLD)
			card_body.add_child(bal_l)
			var bm_hb := HBoxContainer.new(); bm_hb.add_theme_constant_override("separation", 5); card_body.add_child(bm_hb)
			if sim.naval_tech_sys:
				var b_bm1 := Button.new(); b_bm1.text = "Chợ Đen: +260 Lương (115V)"; b_bm1.clip_text = true; b_bm1.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b_bm1.add_theme_font_size_override("font_size", 11)
				_sbtn(b_bm1, Color("#291e2b"), Color("#3f2e42"), Color("#c084fc"), Color("#fff"), 3)
				b_bm1.pressed.connect(func(): _toast(String(sim.naval_tech_sys.buy_black_market(sim, pk, "food")["msg"])); _refresh_card())
				var b_bm2 := Button.new(); b_bm2.text = "Chợ Đen: +70 Sắt (115V)"; b_bm2.clip_text = true; b_bm2.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b_bm2.add_theme_font_size_override("font_size", 11)
				_sbtn(b_bm2, Color("#291e2b"), Color("#3f2e42"), Color("#c084fc"), Color("#fff"), 3)
				b_bm2.pressed.connect(func(): _toast(String(sim.naval_tech_sys.buy_black_market(sim, pk, "iron")["msg"])); _refresh_card())
				bm_hb.add_child(b_bm1); bm_hb.add_child(b_bm2)
			if es.k_debt[pk] > 0:
				var b_bk := Button.new(); b_bk.text = "⚠ Tuyên Bố Phá Sản (Xóa sạch nợ, -35% Sĩ khí 24 tháng)"; b_bk.clip_text = true; b_bk.add_theme_font_size_override("font_size", 11)
				_sbtn(b_bk, Color("#5c1919"), Color("#822222"), Color("#f87171"), Color("#ffdede"), 4)
				b_bk.pressed.connect(func(): _toast(String(gds.declare_bankruptcy(sim, pk)["msg"])); _refresh_card())
				card_body.add_child(b_bk)

		# Thị trường 6 Hàng hóa chiến lược & Giá cung-cầu
		var gh := Label.new(); gh.text = "THỊ TRƯỜNG HÀNG HÓA & GIÁ CUNG–CẦU"; _title(gh, 15, Color("#f2d06b")); card_body.add_child(gh)
		var g_arr: Array = es.k_goods_output[pk]
		var g_lines := ""
		for gi in range(6):
			g_lines += "%s: %d (Giá %.2f)   " % [EconomyTradeSys.GOODS_LABELS[gi], int(g_arr[gi]), es.market_prices[gi]]
			if gi % 2 == 1:
				g_lines += "\n"
		var glbl := Label.new(); glbl.text = g_lines.strip_edges()
		glbl.add_theme_font_size_override("font_size", 13); card_body.add_child(glbl)

	# v2.8: THẶNG DƯ TÀI NGUYÊN THỦ ĐÔ (IMPERATOR: ROME CAPITAL SURPLUS)
	var sh := Label.new(); sh.text = "THẶNG DƯ TÀI NGUYÊN THỦ ĐÔ (≥ 2 tỉnh kích hoạt thưởng toàn quốc)"; _title(sh, 14, Color("#f2d06b")); card_body.add_child(sh)
	var scounts := sim.get_capital_surplus_counts(pk)
	var sgrid := GridContainer.new(); sgrid.columns = 3; sgrid.add_theme_constant_override("h_separation", 6); sgrid.add_theme_constant_override("v_separation", 4)
	card_body.add_child(sgrid)
	for sd in MegaSim.SURPLUS_DEFS:
		var idx_s := int(sd["idx"])
		var cnt_s := scounts[idx_s]
		var on_s := (cnt_s >= 2)
		var sp := PanelContainer.new()
		sp.add_theme_stylebox_override("panel", _box(Color("#152b1f") if on_s else Color("#14131a"), UI_TEXT_POS if on_s else Color("#3b3745"), 1, 5))
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp.tooltip_text = "%s (%d tỉnh)\n%s" % [String(sd["name"]), cnt_s, String(sd["bonus"])]
		var sl := Label.new()
		sl.text = "%s %s (%d)" % ["✓" if on_s else "○", String(sd["name"]), cnt_s]
		sl.add_theme_font_size_override("font_size", 12)
		sl.add_theme_color_override("font_color", UI_TEXT_POS if on_s else UI_TEXT_MUTED)
		sp.add_child(sl)
		sgrid.add_child(sp)

	var tl := Label.new(); tl.text = "MỨC THUẾ SUẤT"; _title(tl, 16, Color("#f2d06b")); card_body.add_child(tl)
	var tnames := ["Thuế Thấp (9% · -Bất ổn)", "Thuế Vừa (15% · Cân bằng)", "Thuế Cao (23% · +Bất ổn)", "Thuế Khắc Nghiệt (31%)"]
	for ti in range(4):
		var tb := Button.new(); tb.text = tnames[ti]; tb.icon = _ic("ui_economy"); tb.add_theme_font_size_override("font_size", 14)
		_sbtn(tb, Color("#523d1c") if sim.k_tax_level[pk] == ti else Color("#1c1b26"), Color("#6b4f24"), Color("#d4ad54"))
		var idx := ti
		tb.pressed.connect(func(): sim.set_player_tax(idx))
		card_body.add_child(tb)

	# Thanh trượt Đầu tư Hàng hóa & Nghiên cứu (chuẩn AoH3!)
	var gl := Label.new(); gl.text = "Đầu tư Hàng hóa (Tăng Thịnh vượng & Dân số): %.0f%%" % (sim.k_budget_goods[pk] * 100.0)
	gl.add_theme_font_size_override("font_size", 14); card_body.add_child(gl)
	var gs := HSlider.new(); gs.min_value = 0.0; gs.max_value = 0.30; gs.step = 0.03; gs.value = sim.k_budget_goods[pk]
	gs.value_changed.connect(func(v: float): sim.set_budget_sliders(pk, v, sim.k_budget_research[pk]))
	card_body.add_child(gs)

	var rl := Label.new(); rl.text = "Đầu tư Nghiên cứu Công nghệ & Di Sản: %.0f%%" % (sim.k_budget_research[pk] * 100.0)
	rl.add_theme_font_size_override("font_size", 14); card_body.add_child(rl)
	var rs := HSlider.new(); rs.min_value = 0.0; rs.max_value = 0.30; rs.step = 0.03; rs.value = sim.k_budget_research[pk]
	rs.value_changed.connect(func(v: float): sim.set_budget_sliders(pk, sim.k_budget_goods[pk], v))
	card_body.add_child(rs)

func _render_build_card() -> void:
	card_title.text = "Xây Dựng Siêu Nhanh (1-Click)"
	card_subtitle.text = "Bật Cọ để click thẳng trên bản đồ HOẶC bấm Top 5 tỉnh sinh lời nhất!"

	var bl := Label.new(); bl.text = "CỌ CLICK TRỰC TIẾP TRÊN BẢN ĐỒ"; _title(bl, 15, Color("#f2d06b")); card_body.add_child(bl)
	var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 6); card_body.add_child(hb)
	for pair in [["farm", "Nông trang", "loc_farm"], ["market", "Thương điếm", "loc_trade"], ["fort", "Pháo đài", "loc_fortress"]]:
		var b := Button.new(); b.text = pair[1]; b.icon = _ic(pair[2]); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bk: String = pair[0]
		_sbtn(b, Color("#245938") if _build_brush == bk else Color("#1c1b26"), Color("#30784b"), Color("#82cfa6"))
		b.pressed.connect(func(): _set_build_brush("" if _build_brush == bk else bk); _refresh_card())
		hb.add_child(b)

	var bcost_m := 76 if sim.has_capital_surplus(sim.player_kingdom_idx, 1) else 90
	var sl := Label.new(); sl.text = "TOP 5 TỈNH SINH LỜI NHẤT (XÂY THƯƠNG ĐIẾM %d VÀNG)" % bcost_m; _title(sl, 15, Color("#f2d06b")); card_body.add_child(sl)
	for item in sim.get_best_build_provinces(sim.player_kingdom_idx, "market", 5):
		var b := Button.new()
		b.text = "%s (%s · Dân %s · Cấp %d) → Nâng ngay" % [sim.get_province_name(int(item["pid"])), item["loc"], _fmt_num(int(item["pop"])), int(item["lv"])]
		b.icon = _ic("loc_trade"); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 13)
		_sbtn(b, Color("#1f4232"), Color("#2c5e48"), Color("#78c49a"))
		var tpid := int(item["pid"])
		b.pressed.connect(func(): _toast(sim.build_in_province(tpid, "market")))
		card_body.add_child(b)

func _render_recruit_card() -> void:
	var pk := sim.player_kingdom_idx
	var spawn_pid := _selected_pid if (_selected_pid > 0 and sim.prov_owner[_selected_pid] == pk) else int(sim.kingdoms[pk]["capital_idx"])
	card_title.text = "Tuyển Quân & Chiến Thuật"
	card_subtitle.text = "Tại %s (Click tỉnh khác để đổi)" % sim.get_province_name(spawn_pid)

	for ukey in ["inf", "cav", "arc", "siege"]:
		var u: Dictionary = MegaSim.UNIT_COSTS[ukey]
		var b := Button.new()
		b.text = "Tuyển +100 %s (%d Vàng · %d Sắt · %d Nhân lực)" % [u["label"], int(u["gold"]), int(u["iron"]), int(u["mp"])]
		b.icon = _ic("res_military"); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 14)
		_sbtn(b, Color("#24364a"), Color("#34506e"), Color("#78a8d9"), Color("#fff"), 8)
		var uk: String = ukey
		b.pressed.connect(func(): _toast(String(sim.recruit_regiment(pk, spawn_pid, uk, 1)["msg"])))
		card_body.add_child(b)

	var rb := Button.new(); rb.text = "Bật Cọ Click Bản Đồ Tuyển Bộ Binh"; rb.icon = _ic("ui_capital")
	_sbtn(rb, Color("#3b2f16"), Color("#57441f"), Color("#d4ad54"), Color("#fff"), 7)
	rb.pressed.connect(func(): _set_build_brush("inf"))
	card_body.add_child(rb)

	# v2.7: QUẢN LÝ 4 CHIẾN THUẬT ĐỘI HÌNH, TIẾP TẾ LƯƠNG & CẬN VỆ HOÀNG GIA
	var my_armies := sim.get_armies_of_kingdom(pk)
	if not my_armies.is_empty():
		var th := Label.new(); th.text = "THẾ TRẬN 4 CHIẾN THUẬT, TIẾP TẾ & CẬN VỆ (%d đạo quân)" % my_armies.size()
		_title(th, 14, UI_TEXT_GOLD); card_body.add_child(th)
		for a in my_armies:
			var aid := int(a["id"])
			var cur_tac := String(a.get("tactic", "phalanx"))
			var s_days := int(a.get("supply_days", 30))
			var is_gd := bool(a.get("is_guard", false))
			var ap := PanelContainer.new()
			ap.add_theme_stylebox_override("panel", _box(Color("#1f1b10") if is_gd else Color("#14131c"), Color("#ffd700") if is_gd else UI_BORDER, 1, 6))
			var avb := VBoxContainer.new(); avb.add_theme_constant_override("separation", 4); ap.add_child(avb)
			var al := Label.new()
			al.text = "%s%s · %d lính · Lương: %d/30 ngày · Tại %s" % [
				"★ CẬN VỆ: " if is_gd else "", String(a.get("guard_name", a["general_name"])) if is_gd else String(a["general_name"]),
				MegaSim.get_army_total(a), s_days, sim.get_province_name(int(a["pid"]))
			]
			al.add_theme_font_size_override("font_size", 12)
			al.add_theme_color_override("font_color", UI_TEXT_NEG if s_days <= 8 else (Color("#ffd700") if is_gd else UI_TEXT_PRIMARY))
			avb.add_child(al)
			var thb := HBoxContainer.new(); thb.add_theme_constant_override("separation", 4); avb.add_child(thb)
			for tk in ["phalanx", "cavalry_charge", "envelopment", "ambush"]:
				var td: Dictionary = MegaSim.TACTIC_DEFS[tk]
				var tb := Button.new()
				tb.text = String(td["short"])
				tb.clip_text = true
				tb.custom_minimum_size = Vector2(0, 26)
				tb.tooltip_text = "%s\n%s" % [String(td["label"]), String(td["desc"])]
				tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				tb.add_theme_font_size_override("font_size", 11)
				_sbtn(tb, Color("#3f3112") if cur_tac == tk else Color("#181922"), Color("#574318"), UI_TEXT_GOLD if cur_tac == tk else UI_BORDER, UI_TEXT_PRIMARY, 2)
				var t_id: String = tk
				var a_id := aid
				tb.pressed.connect(func(): _toast(String(sim.set_army_tactic(a_id, t_id)["msg"])); _refresh_card())
				thb.add_child(tb)
			if not is_gd:
				var gb := Button.new()
				gb.text = "★ Tùy Chỉnh & Phong Cận Vệ Hoàng Gia (220V · 60 Sắt)"
				gb.clip_text = true
				gb.add_theme_font_size_override("font_size", 11)
				_sbtn(gb, Color("#38280e"), Color("#543c16"), Color("#ffd700"), Color("#ffe88a"), 2)
				var a_id2 := aid
				gb.pressed.connect(func(): _show_royal_guard_modal(a_id2))
				avb.add_child(gb)
			# v4.4: Luyện quân (★ Cựu Binh), Tách Đôi & Hợp Nhất Quân (#21–#23)
			if sim.naval_tech_sys:
				var nts := sim.naval_tech_sys
				var ohb := HBoxContainer.new(); ohb.add_theme_constant_override("separation", 4); avb.add_child(ohb)
				var vet_s := float(a.get("veterancy", 0.0))
				var is_dr := bool(a.get("drilling", false))
				var b_dr := Button.new(); b_dr.text = ("★%.1f Tắt Luyện" % vet_s) if is_dr else ("★%.1f Luyện Quân" % vet_s); b_dr.clip_text = true; b_dr.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b_dr.add_theme_font_size_override("font_size", 11)
				_sbtn(b_dr, Color("#1f4232") if is_dr else Color("#1c1e29"), Color("#2c5e48"), UI_TEXT_POS if is_dr else UI_BORDER, Color("#fff"), 2)
				var aid_d := aid
				b_dr.pressed.connect(func(): _toast(String(nts.toggle_army_drill(sim, aid_d)["msg"])); _refresh_card())
				var b_sp := Button.new(); b_sp.text = "Tách Đôi"; b_sp.clip_text = true; b_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b_sp.add_theme_font_size_override("font_size", 11)
				_sbtn(b_sp, Color("#1c2433"), Color("#2a374f"), Color("#78a8d9"), Color("#fff"), 2)
				b_sp.pressed.connect(func(): _toast(String(nts.split_army(sim, aid_d)["msg"])); _refresh_card())
				var b_mg := Button.new(); b_mg.text = "Hợp Nhất"; b_mg.clip_text = true; b_mg.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b_mg.add_theme_font_size_override("font_size", 11)
				_sbtn(b_mg, Color("#1c2433"), Color("#2a374f"), Color("#78a8d9"), Color("#fff"), 2)
				var apid_m := int(a["pid"])
				b_mg.pressed.connect(func(): _toast(String(nts.merge_armies_at_province(sim, pk, apid_m)["msg"])); _refresh_card())
				ohb.add_child(b_dr); ohb.add_child(b_sp); ohb.add_child(b_mg)
			card_body.add_child(ap)

	# v4.3: 3 ĐOÀN LÍNH ĐÁNH THUÊ CỨU QUỐC (#15) & ĐÒI TIỀN CHUỘC TƯỚNG (#25)
	if sim.grand_dip_sys:
		var mh_m := Label.new(); mh_m.text = "LÍNH ĐÁNH THUÊ CỨU QUỐC (Xuất trận ngay, không tốn Nhân lực)"; _title(mh_m, 13, UI_TEXT_GOLD); card_body.add_child(mh_m)
		for mc in GrandDiplomacyBalanceSys.MERC_COMPANIES:
			var mid_s: String = String(mc["id"])
			var mb := Button.new(); mb.text = "⚔ %s (%dV) — %s" % [String(mc["name"]), int(mc["cost"]), String(mc["desc"])]
			mb.clip_text = true; mb.add_theme_font_size_override("font_size", 11)
			_sbtn(mb, Color("#332214"), Color("#4d331e"), Color("#fb923c"), Color("#fff3e0"), 4)
			mb.pressed.connect(func(): _toast(String(sim.grand_dip_sys.hire_mercenary(sim, pk, mid_s)["msg"])); _refresh_card())
			card_body.add_child(mb)
	if sim.naval_tech_sys:
		for cg in sim.naval_tech_sys.captured_generals:
			if int(cg["captor_k"]) == pk:
				var cgid := int(cg["id"])
				var rb_c := Button.new(); rb_c.text = "💰 Đòi %d Vàng tiền chuộc Tướng %s!" % [int(cg["ransom"]), String(cg["name"])]
				rb_c.clip_text = true; rb_c.add_theme_font_size_override("font_size", 12)
				_sbtn(rb_c, Color("#3b2f16"), Color("#5c4820"), UI_TEXT_GOLD, Color("#fff"), 5)
				rb_c.pressed.connect(func(): _toast(String(sim.naval_tech_sys.ransom_captured_general(sim, cgid)["msg"])); _refresh_card())
				card_body.add_child(rb_c)

func _render_tech_card() -> void:
	var pk := sim.player_kingdom_idx
	var cost := 35.0 + float(sim.k_tech_level[pk]) * 25.0
	var age := sim.exp_sys.get_current_age() if sim.exp_sys else {"name": "Kỷ Nguyên Phong Kiến", "desc": ""}
	card_title.text = "Thời Đại, Văn Hóa & Hải Quân"
	card_subtitle.text = "%s · Tech Cấp %d · Điểm: %.1f" % [age["name"], sim.k_tech_level[pk], sim.k_legacy_pts[pk]]

	var up_b := Button.new()
	up_b.text = "Thăng Cấp Công Nghệ Lên Cấp %d (Tốn %.0f Điểm)" % [sim.k_tech_level[pk] + 1, cost]
	up_b.icon = _ic("mode_religion"); up_b.add_theme_font_size_override("font_size", 14)
	_sbtn(up_b, Color("#3b2f16"), Color("#5c4820"), Color("#f2d06b"), Color("#fff"), 8)
	up_b.pressed.connect(func(): _toast(String(sim.upgrade_technology(pk)["msg"])))
	card_body.add_child(up_b)

	# v4.7: CÂY CÔNG NGHỆ 3 NHÁNH (18 MỤC) & CHẾ ĐỘ QUAN SÁT OBSERVER MODE (#37, #39)
	if sim.naval_tech_sys:
		var nts := sim.naval_tech_sys
		var age_lbl: String = String(NavalTechSocietySys.AGE_NAMES[nts.get_current_age_index(pk)])
		var obs_b := Button.new()
		obs_b.text = "👁 Chế Độ Quan Sát Thế Giới (Observer 5x): %s" % ("ĐANG BẬT" if sim.observer_mode else "TẮT")
		obs_b.clip_text = true; obs_b.add_theme_font_size_override("font_size", 12)
		_sbtn(obs_b, Color("#1f4232") if sim.observer_mode else Color("#1c2433"), Color("#2c5e48"), Color("#7dd3fc"), Color("#fff"), 5)
		obs_b.pressed.connect(func(): sim.observer_mode = not sim.observer_mode; _toast("Chế độ Quan sát: %s" % ("BẬT" if sim.observer_mode else "TẮT")); _refresh_card())
		card_body.add_child(obs_b)
		var th_18 := Label.new(); th_18.text = "CÂY CÔNG NGHỆ 3 NHÁNH (18 MỤC) · %s · Tầm tiếp tế: %d chặng" % [age_lbl.to_upper(), nts.get_supply_range(pk)]
		_title(th_18, 13, UI_TEXT_GOLD); card_body.add_child(th_18)
		var tgrid := GridContainer.new(); tgrid.columns = 3; tgrid.add_theme_constant_override("h_separation", 5); tgrid.add_theme_constant_override("v_separation", 4); card_body.add_child(tgrid)
		for td in NavalTechSocietySys.TECH_TREE_18:
			var tid_s: String = String(td["id"])
			var owned_t := nts.has_tech(pk, tid_s)
			var tb18 := Button.new()
			tb18.text = "%s %s (%d)" % ["✓" if owned_t else "○", String(td["title"]), int(td["cost"])]
			tb18.tooltip_text = "[%s · Tầng %d]\n%s" % [String(td["branch"]), int(td["tier"]), String(td["desc"])]
			tb18.clip_text = true; tb18.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tb18.add_theme_font_size_override("font_size", 11)
			tb18.disabled = owned_t
			_sbtn(tb18, Color("#143020") if owned_t else Color("#181922"), Color("#292b3b"), UI_TEXT_POS if owned_t else UI_BORDER, UI_TEXT_POS if owned_t else UI_TEXT_PRIMARY, 3)
			tb18.pressed.connect(func(): _toast(String(nts.unlock_tech_node(sim, pk, tid_s)["msg"])); _refresh_card())
			tgrid.add_child(tb18)

	if sim.exp_sys:
		var es := sim.exp_sys
		# 5 Nhánh Di sản Văn minh
		var lh := Label.new(); lh.text = "5 NHÁNH DI SẢN VĂN MINH (40 ĐIỂM/NHÁNH)"; _title(lh, 15, Color("#f2d06b")); card_body.add_child(lh)
		for ldef in es.legacy_defs:
			var lid: String = ldef["id"]
			var done := lid in es.unlocked_legacies
			var lb := Button.new(); lb.alignment = HORIZONTAL_ALIGNMENT_LEFT; lb.add_theme_font_size_override("font_size", 13)
			lb.text = "%s%s — %s" % ["[✓] " if done else "", ldef["name"], ldef["desc"]]
			_sbtn(lb, Color("#1f4232") if done else Color("#1c1b26"), Color("#34506e"), Color("#82cfa6") if done else Color("#7a653b"))
			lb.pressed.connect(func(): _toast(String(es.unlock_legacy(sim, lid)["msg"])))
			card_body.add_child(lb)

		# Văn hóa, Tôn giáo & Giáo dục
		var eh := Label.new(); eh.text = "GIÁO DỤC & TÔN GIÁO (Biết chữ: %.1f%%)" % es.k_literacy[pk]; _title(eh, 15, Color("#f2d06b")); card_body.add_child(eh)
		var ub := Button.new(); ub.text = "Xây Đại Học Viện (160 Vàng · +12% Biết chữ, +15 Điểm)"; ub.icon = _ic("mode_culture")
		_sbtn(ub, Color("#24364a"), Color("#34506e"), Color("#78a8d9"), Color("#fff"), 7)
		ub.pressed.connect(func(): _toast(String(es.build_university(sim, pk)["msg"])))
		card_body.add_child(ub)
		for ti in range(3):
			var tb := Button.new(); tb.text = ExpansionModSys.TOLERANCE_LABELS[ti]; tb.alignment = HORIZONTAL_ALIGNMENT_LEFT; tb.add_theme_font_size_override("font_size", 13)
			_sbtn(tb, Color("#523d1c") if es.k_tolerance[pk] == ti else Color("#1a1924"), Color("#6b4f24"), Color("#d4ad54"))
			var tidx := ti
			tb.pressed.connect(func(): _toast(es.set_tolerance_policy(sim, pk, tidx)))
			card_body.add_child(tb)

		# Hải quân & Thám hiểm Di tích
		var nh := Label.new(); nh.text = "HẢI QUÂN (%d TÀU) & THÁM HIỂM (%d DI TÍCH)" % [es.k_ships[pk], es.k_ruins_found[pk]]
		_title(nh, 15, Color("#f2d06b")); card_body.add_child(nh)
		var sh_b := Button.new(); sh_b.text = "Đóng +3 Chiến Thuyền (110 Vàng · 30 Sắt)"; sh_b.icon = _ic("loc_port")
		_sbtn(sh_b, Color("#1e364a"), Color("#2c506e"), Color("#78b8e0"), Color("#fff"), 7)
		sh_b.pressed.connect(func(): _toast(String(es.build_warship(sim, pk)["msg"])))
		card_body.add_child(sh_b)
		var ex_b := Button.new(); ex_b.text = "Cử Đoàn Thám Hiểm Đại Dương (130 Vàng · ≥2 Tàu)"; ex_b.icon = _ic("ui_globe")
		_sbtn(ex_b, Color("#3b2f16"), Color("#5c4820"), Color("#f2d06b"), Color("#fff"), 7)
		ex_b.pressed.connect(func(): _toast(String(es.launch_expedition(sim, pk)["msg"])))
		card_body.add_child(ex_b)

func _render_editor_card() -> void:
	if not sim.exp_sys:
		return
	var es := sim.exp_sys
	card_title.text = "World Editor, Kịch Bản & Mod"
	card_subtitle.text = "Chỉnh sửa bản đồ trực tiếp · Lịch sử Rẽ nhánh · Kế thừa · Mods"

	var eb := Button.new()
	eb.text = "Chế Độ Cọ World Editor: %s" % ("ĐANG BẬT (Nhấp tỉnh để đổi chủ)" if es.editor_mode else "TẮT")
	eb.icon = _ic("ui_layers"); eb.add_theme_font_size_override("font_size", 14)
	_sbtn(eb, Color("#245938") if es.editor_mode else Color("#24364a"), Color("#347a4f"), Color("#f2d06b"), Color("#fff"), 8)
	eb.pressed.connect(func():
		es.editor_mode = not es.editor_mode
		es.editor_paint_kid = sim.player_kingdom_idx
		es.editor_paint_terrain = -1
		_refresh_card()
	)
	card_body.add_child(eb)

	var vb := Button.new(); vb.text = "Kiểm Định Toàn Vẹn Thế Giới (WorldValidator)"
	_sbtn(vb, Color("#1f4232"), Color("#2c5e48"), Color("#78c49a"))
	vb.pressed.connect(func():
		var vr := es.validate_mega_world(sim)
		_toast("WorldValidator OK: %d tỉnh · %d quốc gia · 0 lỗi!" % [int(vr["checked_provinces"]), int(vr["checked_kingdoms"])] if bool(vr["ok"]) else "Phát hiện lỗi dữ liệu!")
	)
	card_body.add_child(vb)

	var ah := Label.new(); ah.text = "LỊCH SỬ RẼ NHÁNH & KẾ THỪA"; _title(ah, 15, Color("#f2d06b")); card_body.add_child(ah)
	var a1 := Button.new(); a1.text = "Preset: Thời Đại Siêu Đế Chế (Hợp nhất tiểu quốc)"
	_sbtn(a1, Color("#3b2f16"), Color("#5c4820"), Color("#d4ad54"))
	a1.pressed.connect(func(): _toast(es.apply_alt_history_preset(sim, "age_of_empires")))
	card_body.add_child(a1)
	var a2 := Button.new(); a2.text = "Preset: Đại Loạn Chiến Toàn Cầu (25 cuộc chiến)"
	_sbtn(a2, Color("#6e1f1f"), Color("#942b2b"), Color("#e08b82"))
	a2.pressed.connect(func(): _toast(es.apply_alt_history_preset(sim, "total_chaos")))
	card_body.add_child(a2)
	var leg_b := Button.new(); leg_b.text = "Xuất Thế Giới Kế Thừa (Legacy Campaign Snapshot)"
	_sbtn(leg_b, Color("#24364a"), Color("#34506e"), Color("#78a8d9"))
	leg_b.pressed.connect(func(): _toast(String(es.export_legacy_campaign(sim)["msg"])))
	card_body.add_child(leg_b)

	var mh := Label.new(); mh.text = "QUẢN LÝ MOD (user://mods/) & THÀNH TỰU (%d)" % es.achievements.size()
	_title(mh, 15, Color("#f2d06b")); card_body.add_child(mh)
	var ml := Label.new()
	ml.text = "Mod đang nạp: %d (Đặt thư mục chứa manifest.json & events.json vào user://mods/)" % es.loaded_mods.size()
	ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; ml.add_theme_font_size_override("font_size", 13)
	card_body.add_child(ml)
	var rescan := Button.new(); rescan.text = "Quét Lại Thư Mục Mod"
	_sbtn(rescan, Color("#22202b"), Color("#363345"), Color("#b59048"))
	rescan.pressed.connect(func(): es.scan_and_load_mods(sim); _toast("Đã quét lại user://mods/ (%d mod)." % es.loaded_mods.size()); _refresh_card())
	card_body.add_child(rescan)

func _render_peace_card() -> void:
	var pk := sim.player_kingdom_idx
	var ek := _peace_target_k
	if ek < 0 or not sim.is_at_war(pk, ek):
		_close_card()
		return
	var ws := sim.get_war_score(pk, ek)
	var cost := float(_peace_demands.size()) * 7.0 + (45.0 if _peace_vassalize else 0.0) + float(_peace_gold) * 0.05
	card_title.text = "Hội Nghị Hòa Bình"
	card_subtitle.text = "Đàm phán với %s · Warscore: %+.0f%% · Chi phí đòi: %.0f" % [sim.kingdoms[ek]["title"], ws, cost]

	var occ := sim.get_occupied_provinces(pk, ek)
	var info := Label.new()
	info.text = "Số tỉnh bạn đang chiếm đóng: %d tỉnh.\nChọn các tỉnh muốn sáp nhập vĩnh viễn:" % occ.size()
	info.add_theme_font_size_override("font_size", 14); card_body.add_child(info)
	if not occ.is_empty():
		var qsel := Button.new()
		qsel.text = "⚡ Chọn nhanh tối đa tỉnh chiếm đóng (trong mức %.0f điểm)" % maxf(0.0, ws)
		qsel.clip_text = true; qsel.add_theme_font_size_override("font_size", 12)
		_sbtn(qsel, Color("#2c2414"), Color("#45381e"), UI_TEXT_GOLD, UI_TEXT_GOLD, 4)
		qsel.pressed.connect(func():
			_peace_demands.clear()
			var max_cnt := int(maxf(0.0, ws) / 7.0)
			for i_o in range(mini(occ.size(), max_cnt)):
				_peace_demands.append(occ[i_o])
			_refresh_card()
		)
		card_body.add_child(qsel)

	for pid in occ:
		var cb := CheckBox.new()
		cb.text = "Sáp nhập %s (%s · 7 điểm)" % [sim.get_province_name(pid), MegaSim.LOCATION_LABELS[sim.prov_loc[pid]]]
		cb.button_pressed = (pid in _peace_demands)
		cb.add_theme_font_size_override("font_size", 14)
		var p_id := pid
		cb.toggled.connect(func(on: bool):
			if on and not (p_id in _peace_demands): _peace_demands.append(p_id)
			elif not on: _peace_demands.erase(p_id)
			_refresh_card()
		)
		card_body.add_child(cb)

	var vcb := CheckBox.new()
	vcb.text = "Bắt làm Chư Hầu (Nộp 20% triều cống · 45 điểm)"
	vcb.button_pressed = _peace_vassalize; vcb.add_theme_font_size_override("font_size", 14)
	vcb.toggled.connect(func(on: bool): _peace_vassalize = on; _refresh_card())
	card_body.add_child(vcb)

	var send_b := Button.new()
	send_b.text = "KÝ HÒA ƯỚC (Sáp nhập %d tỉnh · +%d Vàng)" % [_peace_demands.size(), _peace_gold]
	send_b.icon = _ic("ui_diplomacy"); send_b.add_theme_font_size_override("font_size", 15)
	_sbtn(send_b, Color("#245938"), Color("#347a4f"), Color("#f2d06b"), Color("#fff"), 9)
	send_b.pressed.connect(func():
		var r := sim.sign_peace_treaty(pk, ek, _peace_demands, _peace_vassalize, _peace_gold)
		_toast(String(r["msg"]))
		if bool(r["ok"]): _close_card()
	)
	card_body.add_child(send_b)

class _PowerChartControl extends Control:
	var snaps: Array = []
	var player_name: String = ""
	var font_ref: Font = null

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.06, 0.06, 0.09, 0.96), true)
		draw_rect(r, Color(0.77, 0.63, 0.35, 0.55), false, 1.2)
		var pad_l := 34.0; var pad_r := 14.0; var pad_t := 24.0; var pad_b := 22.0
		var gw := maxf(20.0, size.x - pad_l - pad_r)
		var gh := maxf(20.0, size.y - pad_t - pad_b)
		if font_ref:
			draw_string(font_ref, Vector2(10, 16), "BIỂU ĐỒ LÃNH THỔ THEO NĂM:  ■ %s (Vàng)   ■ Cường Quốc #1 (Đỏ)" % player_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#e5c178"))
		for gi in range(4):
			var gy := pad_t + gh * float(gi) / 3.0
			draw_line(Vector2(pad_l, gy), Vector2(pad_l + gw, gy), Color(1.0, 1.0, 1.0, 0.10), 1.0)
		if snaps.is_empty():
			return
		var max_v := 10.0
		for s in snaps:
			max_v = maxf(max_v, maxf(float(s["p_provs"]), float(s["top_provs"])))
		if font_ref:
			draw_string(font_ref, Vector2(4, pad_t + 5), "%d" % int(max_v), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#a8a29e"))
			draw_string(font_ref, Vector2(4, pad_t + gh), "0", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#a8a29e"))
			draw_string(font_ref, Vector2(pad_l, size.y - 6), "Năm %d" % int(snaps[0]["year"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#a8a29e"))
			draw_string(font_ref, Vector2(pad_l + gw - 48, size.y - 6), "Năm %d" % int(snaps[snaps.size() - 1]["year"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#a8a29e"))
		var cnt := snaps.size()
		var pts_p := PackedVector2Array()
		var pts_t := PackedVector2Array()
		for i in range(cnt):
			var fx := (float(i) / float(maxi(1, cnt - 1))) if cnt > 1 else 0.5
			var x := pad_l + fx * gw
			var yp := pad_t + gh * (1.0 - float(snaps[i]["p_provs"]) / max_v)
			var yt := pad_t + gh * (1.0 - float(snaps[i]["top_provs"]) / max_v)
			pts_p.append(Vector2(x, yp))
			pts_t.append(Vector2(x, yt))
		if cnt == 1:
			draw_circle(pts_t[0], 4.5, Color("#f87171"))
			draw_circle(pts_p[0], 4.5, Color("#f2d06b"))
		else:
			draw_polyline(pts_t, Color("#f87171"), 2.0, true)
			draw_polyline(pts_p, Color("#f2d06b"), 2.4, true)

func _render_top20_card() -> void:
	card_title.text = "Top 20 Đại Cường Quốc"
	card_subtitle.text = "Xếp hạng toàn cầu theo Lãnh thổ, Quân lực & Biểu đồ Lịch sử"
	if sim.hist_sys and not sim.hist_sys.yearly_snapshots.is_empty():
		var chart := _PowerChartControl.new()
		chart.custom_minimum_size = Vector2(0, 128)
		chart.snaps = sim.hist_sys.yearly_snapshots
		chart.player_name = String(sim.kingdoms[sim.player_kingdom_idx]["name"])
		chart.font_ref = get_theme_default_font()
		card_body.add_child(chart)
	var rank := 1
	for item in sim.get_top_great_powers(20):
		var ki := int(item["idx"])
		var k: Dictionary = sim.kingdoms[ki]
		var b := Button.new(); b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.icon = HeraldryGenerator.get_coat_of_arms(ki, Color(k["color"]))
		b.text = "#%d %s — %d tỉnh · %d lính" % [rank, k["title"], int(item["provs"]), int(item["soldiers"])]
		b.add_theme_font_size_override("font_size", 14)
		_sbtn(b, Color("#1a1924"), Color("#2c2a3d"), Color(k["color"]))
		b.pressed.connect(func(): map_view.focus_on_province(int(k["capital_idx"]), 1.85))
		card_body.add_child(b); rank += 1

func _render_dynasty_card(kid: int) -> void:
	if not sim.dyn_sys:
		return
	var ds := sim.dyn_sys
	var tree := ds.get_dynasty_tree_data(kid)
	card_title.text = "Gia Phả 2D & Nhân Vật"
	card_subtitle.text = "%s · Toàn cầu: %d nhân vật sống trên %d nước" % [tree["dynasty_name"], ds.alive_count, sim.kingdom_count]

	# 1. CÂY GIA PHẢ HOÀNG TỘC (Vua + Hoàng Hậu -> Các Con & Trữ Quân)
	var ruler_id := int(tree["ruler"])
	var spouse_id := int(tree["spouse"])
	var heir_id := int(tree["heir"])

	var rhb := HBoxContainer.new(); rhb.add_theme_constant_override("separation", 8); card_body.add_child(rhb)
	if ruler_id >= 0:
		rhb.add_child(_make_char_mini_card(ruler_id, true, false))
	if spouse_id >= 0 and ds.c_alive[spouse_id] == 1:
		rhb.add_child(_make_char_mini_card(spouse_id, false, false))
	elif kid == sim.player_kingdom_idx:
		var mb := Button.new(); mb.text = "+ Cử Hành Quốc Hôn"; mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_sbtn(mb, Color("#4a2d3a"), Color("#6b3f52"), Color("#e8a2c4"))
		mb.pressed.connect(func(): _toast(String(ds.arrange_royal_marriage(sim, kid)["msg"])))
		rhb.add_child(mb)

	var ch_lbl := Label.new(); ch_lbl.text = "THẾ HỆ KẾ VỊ (CON CÁI, CHÁU & TRỮ QUÂN)"; _title(ch_lbl, 15, Color("#f2d06b")); card_body.add_child(ch_lbl)
	var ch_grid := GridContainer.new(); ch_grid.columns = 2; ch_grid.add_theme_constant_override("h_separation", 6); ch_grid.add_theme_constant_override("v_separation", 6)
	card_body.add_child(ch_grid)
	for cid in tree["children"]:
		ch_grid.add_child(_make_char_mini_card(int(cid), false, int(cid) == heir_id))
	for gcid in tree.get("grandchildren", []):
		ch_grid.add_child(_make_char_mini_card(int(gcid), false, int(gcid) == heir_id))

	# Bản sắc Quốc gia & Quốc hiệu động (Cải Quốc Hiệu có điều kiện!)
	if sim.mil_sys and kid < sim.mil_sys.k_tradition.size():
		var ms := sim.mil_sys
		var tr_idx := ms.k_tradition[kid] % maxi(1, ms.traditions.size())
		var tr_s := String(ms.traditions[tr_idx]["label"]) if not ms.traditions.is_empty() else "Hoàng Triều"
		var gv_s := String(ms.gov_types[ms.k_gov_type[kid] % maxi(1, ms.gov_types.size())]) if not ms.gov_types.is_empty() else "Quân Chủ"
		var id_h := Label.new(); id_h.text = "BẢN SẮC QUỐC GIA & QUỐC HIỆU ĐỘNG"; _title(id_h, 15, Color("#f2d06b")); card_body.add_child(id_h)
		var id_l := Label.new()
		id_l.text = "• Quốc hiệu: %s (Thành lập năm %d)\n• Thể chế: %s · Truyền thống: %s\n• Khẩu hiệu: “%s”" % [
			sim.kingdoms[kid]["title"], ms.k_founded_year[kid], gv_s, tr_s, ms.k_motto[kid]
		]
		id_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; id_l.add_theme_font_size_override("font_size", 12)
		card_body.add_child(id_l)
		if kid == sim.player_kingdom_idx:
			var thb := HBoxContainer.new(); card_body.add_child(thb)
			for pref in ["Đại Vương Quốc", "Đế Quốc", "Liên Bang"]:
				var p_str: String = pref
				var tb := Button.new(); tb.text = "Xưng " + p_str; tb.add_theme_font_size_override("font_size", 12)
				_sbtn(tb, Color("#3a2a14"), Color("#543d1e"), Color("#d4ad54"))
				tb.pressed.connect(func():
					var r := ms.propose_title_change(sim, kid, p_str)
					_toast(String(r.get("error", "Đã cải quốc hiệu thành %s!" % r.get("new_title", ""))))
					_refresh_card()
				)
				thb.add_child(tb)
			var pbtn := Button.new(); pbtn.text = "Mở Bảng So Sánh Toàn Bộ Tỉnh (%d Tỉnh)" % sim.k_prov_count[kid]
			pbtn.add_theme_font_size_override("font_size", 13)
			_sbtn(pbtn, Color("#1e3044"), Color("#2c4764"), Color("#78a8d9"))
			pbtn.pressed.connect(func(): _open_card("PROVINCES"))
			card_body.add_child(pbtn)

	# Lịch sử các Triều đại (giữ nguyên triều đại đã kết thúc!)
	var dhist: Array = tree.get("dynasty_history", [])
	if not dhist.is_empty():
		var dhh := Label.new(); dhh.text = "LỊCH SỬ TRIỀU ĐẠI (%d)" % dhist.size(); _title(dhh, 14, Color("#f2d06b")); card_body.add_child(dhh)
		for dr in dhist:
			var end_s := "Đương nhiệm" if int(dr["ended_year"]) < 0 else ("Kết thúc %d (%s)" % [int(dr["ended_year"]), String(dr["end_reason"])])
			var dl := Label.new()
			dl.text = "• %s (Từ %d · %s · %d đời vua)" % [dr["name"], int(dr["founded_year"]), end_s, (dr["rulers"] as Array).size()]
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; dl.add_theme_font_size_override("font_size", 12)
			card_body.add_child(dl)

	# 2. 6 LUẬT KẾ VỊ CẤU HÌNH ĐƯỢC
	var lh := Label.new(); lh.text = "LUẬT KẾ VỊ HIỆN HÀNH"; _title(lh, 15, Color("#f2d06b")); card_body.add_child(lh)
	var cur_law := int(tree["law_idx"])
	for li in range(DynastyCharSys.SUCCESSION_LAWS.size()):
		var lb := Button.new(); lb.text = DynastyCharSys.SUCCESSION_LAWS[li]; lb.alignment = HORIZONTAL_ALIGNMENT_LEFT; lb.add_theme_font_size_override("font_size", 13)
		_sbtn(lb, Color("#523d1c") if cur_law == li else Color("#1a1924"), Color("#6b4f24"), Color("#d4ad54"))
		var law_i := li
		lb.pressed.connect(func(): _toast(ds.set_succession_law(kid, law_i)); _refresh_card())
		card_body.add_child(lb)

	# 3. BỘ MÁY CHỨC VỤ NGOÀI NHÀ VUA (Thống đốc, Đại sứ, Quý tộc, Thương nhân/Học giả...)
	var oh := Label.new(); oh.text = "BỘ MÁY CHỨC VỤ & NHÂN VẬT QUỐC GIA (%d)" % (tree["officials"] as Array).size()
	_title(oh, 15, Color("#f2d06b")); card_body.add_child(oh)
	for oid in tree["officials"]:
		var cid := int(oid)
		var st := DynastyCharSys.unpack_stats(ds.c_stats[cid])
		var ob := Button.new(); ob.alignment = HORIZONTAL_ALIGNMENT_LEFT; ob.add_theme_font_size_override("font_size", 13)
		ob.text = "%s %s (%d tuổi · %s · Lòng trung: %.0f%%)\nQT:%d  QS:%d  NG:%d  ML:%d" % [
			DynastyCharSys.ROLE_NAMES[ds.c_role[cid]], ds.c_name[cid], ds.c_age[cid],
			DynastyCharSys.TRAIT_NAMES[ds.c_trait[cid]], ds.c_loyalty[cid], st[0], st[1], st[2], st[3]
		]
		ob.icon = ds.get_avatar_for_char(sim, cid)
		_sbtn(ob, Color("#181721"), Color("#2c293a"), Color("#6b5936"))
		ob.add_theme_constant_override("icon_max_width", 40)
		ob.pressed.connect(func(): MegaExpansionUI.show_character_profile_modal(self, cid))
		card_body.add_child(ob)

func _make_char_mini_card(cid: int, is_ruler: bool, is_heir: bool) -> Button:
	var ds := sim.dyn_sys
	var b := Button.new(); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 13)
	var badge := " [VUA]" if is_ruler else (" [★ TRỮ QUÂN]" if is_heir else "")
	var alive_s := "" if ds.c_alive[cid] == 1 else " (Đã mất)"
	b.text = "%s%s%s\n%s · %d tuổi · %s" % [
		ds.c_name[cid], badge, alive_s, DynastyCharSys.ROLE_NAMES[ds.c_role[cid]], ds.c_age[cid], DynastyCharSys.TRAIT_NAMES[ds.c_trait[cid]]
	]
	b.icon = ds.get_avatar_for_char(sim, cid)
	_sbtn(b, Color("#3b2d18") if (is_ruler or is_heir) else Color("#1c1b26"), Color("#544022"), Color("#f2d06b") if (is_ruler or is_heir) else Color("#7a653b"), Color("#fff5d8"), 6)
	b.add_theme_constant_override("icon_max_width", 46)
	b.pressed.connect(func(): MegaExpansionUI.show_character_profile_modal(self, cid))
	return b

func _show_character_profile_modal(cid: int) -> void:
	var ds := sim.dyn_sys
	if cid < 0 or cid >= ds.char_count:
		return
	var st := DynastyCharSys.unpack_stats(ds.c_stats[cid])
	_open_modal("%s %s" % [DynastyCharSys.ROLE_NAMES[ds.c_role[cid]], ds.c_name[cid]])
	var info := Label.new()
	info.text = "Tuổi: %d · Trạng thái: %s · Lòng trung thành: %.0f%%\nTính cách: %s · Tham vọng: %s\nChỉ số: Quản trị %d | Quân sự %d | Ngoại giao %d | Mưu lược %d" % [
		ds.c_age[cid], "Còn sống" if ds.c_alive[cid] == 1 else "Đã qua đời", ds.c_loyalty[cid],
		DynastyCharSys.TRAIT_NAMES[ds.c_trait[cid]], DynastyCharSys.AMBITION_NAMES[ds.c_ambition[cid]],
		st[0], st[1], st[2], st[3]
	]
	info.add_theme_font_size_override("font_size", 15); modal_vb.add_child(info)
	var mh := Label.new(); mh.text = "KÝ ỨC & TIỂU SỬ NHÂN VẬT"; _title(mh, 16, Color("#f2d06b")); modal_vb.add_child(mh)
	var mems: Array = ds.c_memories.get(cid, ["Chưa có biến cố đặc biệt nào được ghi nhận."])
	for mtxt in mems:
		var ml := Label.new(); ml.text = "• " + String(mtxt); ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ml.add_theme_font_size_override("font_size", 14); modal_vb.add_child(ml)
	var ok := Button.new(); ok.text = "Đóng Hồ Sơ"; _sbtn(ok, Color("#24364a"), Color("#34506e"), Color("#d4ad54"), Color("#fff"), 8)
	ok.pressed.connect(func(): modal_overlay.visible = false)
	modal_vb.add_child(ok)

func _render_chronicle_card() -> void:
	card_title.text = "Biên Niên Sử, Timeline & Observer"
	card_subtitle.text = "Lịch sử thực tế · Tua lại Bản đồ Lịch sử · Chế độ Quan sát 300 AI"

	if sim.evt_sys:
		var obs_on := sim.evt_sys.observer_mode
		var ob := Button.new()
		ob.text = "Chế Độ Quan Sát (Observer 300 AI): %s" % ("ĐANG BẬT" if obs_on else "TẮT")
		ob.icon = _ic("ui_globe"); ob.add_theme_font_size_override("font_size", 14)
		_sbtn(ob, Color("#245938") if obs_on else Color("#24364a"), Color("#347a4f"), Color("#f2d06b"), Color("#fff"), 8)
		ob.pressed.connect(func():
			sim.evt_sys.observer_mode = not sim.evt_sys.observer_mode
			if sim.evt_sys.observer_mode:
				sim.paused = false; sim.set_speed(5)
			_toast("Đã %s Chế Độ Quan Sát 300 AI!" % ("BẬT" if sim.evt_sys.observer_mode else "TẮT"))
			_refresh_card()
		)
		card_body.add_child(ob)

		# Historical Timeline Timelapse Snapshots
		var th := Label.new(); th.text = "HISTORICAL TIMELINE (XEM LẠI BẢN ĐỒ THEO NĂM)"; _title(th, 15, Color("#f2d06b")); card_body.add_child(th)
		var thb := HBoxContainer.new(); thb.add_theme_constant_override("separation", 6); card_body.add_child(thb)
		var snaps := sim.evt_sys.owner_snapshots
		for si in range(maxi(0, snaps.size() - 5), snaps.size()):
			var sn: Dictionary = snaps[si]
			var sb := Button.new(); sb.text = "Năm %d" % int(sn["year"]); sb.add_theme_font_size_override("font_size", 13)
			_sbtn(sb, Color("#3b2f16"), Color("#5c4820"), Color("#d4ad54"))
			var owners_copy: PackedInt32Array = sn["prov_owner"]
			var yr := int(sn["year"])
			sb.pressed.connect(func():
				map_view.preview_historical_owners(owners_copy)
				_toast("Đang xem lại Bản đồ Chính trị Năm %d (Bấm 'Hiện tại' để quay về)!" % yr)
			)
			thb.add_child(sb)
		var live_b := Button.new(); live_b.text = "Quay lại Bản đồ Hiện tại"; live_b.add_theme_font_size_override("font_size", 13)
		_sbtn(live_b, Color("#1f4232"), Color("#2c5e48"), Color("#78c49a"))
		live_b.pressed.connect(func(): map_view.clear_historical_preview(); _toast("Đã quay lại bản đồ hiện tại!"))
		card_body.add_child(live_b)

	var lh := Label.new(); lh.text = "BIÊN NIÊN SỬ THẾ GIỚI"; _title(lh, 15, Color("#f2d06b")); card_body.add_child(lh)
	for line in sim.chronicle:
		var l := Label.new(); l.text = "• " + String(line)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.add_theme_font_size_override("font_size", 14)
		card_body.add_child(l)

func _render_finder_card() -> void:
	card_title.text = "Tìm Nhanh Quốc Gia & Tỉnh"
	card_subtitle.text = "Nhập tên nước hoặc số tỉnh (vd: Valoria, Seros, 2935)"
	var inp := LineEdit.new(); inp.placeholder_text = "Nhập từ khóa..."; inp.add_theme_font_size_override("font_size", 15)
	card_body.add_child(inp)
	var res_vb := VBoxContainer.new(); res_vb.add_theme_constant_override("separation", 4); card_body.add_child(res_vb)
	inp.text_changed.connect(func(txt: String):
		for c in res_vb.get_children(): c.queue_free()
		for item in sim.search_world(txt):
			var b := Button.new(); b.text = item["label"]; b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			_sbtn(b, Color("#1a1924"), Color("#2c2a3d"), Color("#7a653b"))
			var tp := int(item["pid"])
			b.pressed.connect(func(): map_view.focus_on_province(tp, 2.0))
			res_vb.add_child(b)
	)
	inp.grab_focus()

# ==============================================================================
# MODALS: BATTLE REPORT, ROYAL EVENTS, WAR CONFIRM & AI PEACE OFFER
# ==============================================================================
func _open_modal(title_txt: String) -> void:
	for c in modal_vb.get_children():
		c.queue_free()
	var t := Label.new(); t.text = title_txt; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title(t, 26, Color("#ffe8a6"))
	modal_vb.add_child(t)
	modal_vb.add_child(HSeparator.new())
	modal_overlay.visible = true

func _show_save_load_modal() -> void:
	_open_modal("QUẢN LÝ LƯU / TẢI GAME (4 Ô LƯU ZSTD v13)")
	var slots := sim.list_save_slots()
	var slot_labels := {"mega_autosave": "Tự Động Lưu (Autosave)", "slot_1": "Ô Lưu 1", "slot_2": "Ô Lưu 2", "slot_3": "Ô Lưu 3"}
	for s in slots:
		var sname := String(s["slot"])
		var exists := bool(s["exists"])
		var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 8)
		var info := Label.new(); info.size_flags_horizontal = Control.SIZE_EXPAND_FILL; info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if exists:
			info.text = "%s\n%s · %s · %d tỉnh (%.1f KB)" % [String(slot_labels.get(sname, sname)), String(s["kingdom"]), String(s["date"]), int(s["provs"]), float(s["kb"])]
		else:
			info.text = "%s\n(Trống — Chưa có bản lưu)" % String(slot_labels.get(sname, sname))
		info.add_theme_font_size_override("font_size", 13)
		info.add_theme_color_override("font_color", UI_TEXT_GOLD if exists else UI_TEXT_MUTED)
		row.add_child(info)
		var b_save := Button.new(); b_save.text = "Lưu"; b_save.custom_minimum_size = Vector2(64, 34)
		_sbtn(b_save, Color("#1f4232"), Color("#2c5e48"), UI_TEXT_POS, Color("#ffffff"), 4)
		var sn_s := sname
		b_save.pressed.connect(func():
			var r := sim.save_delta_compressed(sn_s)
			_toast("Đã lưu vào %s (%.1f KB · %.1f ms)" % [String(slot_labels.get(sn_s, sn_s)), float(r.get("kb", 0)), float(r.get("ms", 0))])
			_show_save_load_modal()
		)
		row.add_child(b_save)
		var b_load := Button.new(); b_load.text = "Tải"; b_load.custom_minimum_size = Vector2(64, 34); b_load.disabled = not exists
		_sbtn(b_load, Color("#24364a"), Color("#34506e"), Color("#78a8d9"), Color("#ffffff"), 4)
		b_load.pressed.connect(func():
			var r := sim.load_delta_compressed(sn_s)
			modal_overlay.visible = false
			_toast("Đã tải %s (%.1f ms)" % [String(slot_labels.get(sn_s, sn_s)), float(r.get("ms", 0))] if bool(r["ok"]) else String(r.get("error", "")))
			_refresh_hud()
		)
		row.add_child(b_load)
		modal_vb.add_child(row)
	var cls := Button.new(); cls.text = "Đóng"; cls.add_theme_font_size_override("font_size", 14)
	_sbtn(cls, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER, UI_TEXT_PRIMARY, 6)
	cls.pressed.connect(func(): modal_overlay.visible = false)
	modal_vb.add_child(cls)

func _show_shortcuts_modal() -> void:
	_open_modal("HƯỚNG DẪN ĐIỀU KHIỂN & PHÍM TẮT (NHẤN H)")
	var txt := Label.new()
	txt.text = (
		"• Space: Tạm dừng / Chạy thời gian thực\n" +
		"• Chuột trái / Chạm: Chọn Tỉnh hoặc Đạo quân\n" +
		"• Chuột phải: Ra lệnh hành quân A* (vẽ tuyến tiếp tế vàng)\n" +
		"• Giữ chuột trái/giữa kéo hoặc WASD: Di chuyển bản đồ\n" +
		"• Cuộn chuột / 2 ngón tay: Zoom xuyên 5 tầng (World → Closeup)\n" +
		"• Phím 1 / 2 / 3 / 4: Đổi chế độ Bản đồ (Chính trị / Kinh tế / Quân sự / Ngoại giao)\n" +
		"• F1 – F8: Mở nhanh 8 nhóm chức năng Quốc gia\n" +
		"• Ctrl + F: Tìm nhanh Vương quốc hoặc tên Tỉnh tiếng Việt\n" +
		"• Esc: Đóng bảng / Tắt cọ xây dựng"
	)
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.add_theme_font_size_override("font_size", 14)
	modal_vb.add_child(txt)
	var cls := Button.new(); cls.text = "Đã Hiểu"; cls.add_theme_font_size_override("font_size", 14)
	_sbtn(cls, Color("#245938"), Color("#347a4f"), UI_TEXT_GOLD, Color("#ffffff"), 7)
	cls.pressed.connect(func(): modal_overlay.visible = false)
	modal_vb.add_child(cls)

func _show_royal_guard_modal(aid: int) -> void:
	var a := sim.get_army_by_id(aid)
	if a.is_empty():
		return
	_open_modal("THÀNH LẬP QUÂN ĐOÀN CẬN VỆ HOÀNG GIA")
	var sub := Label.new()
	sub.text = "Đặt tên danh hiệu & chọn tối đa 3 Đặc tính tinh nhuệ cho quân đoàn %s (Chi phí: 220 Vàng · 60 Sắt):" % String(a["general_name"])
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 14)
	modal_vb.add_child(sub)
	var name_in := LineEdit.new()
	name_in.text = "Thiên Tử Cận Vệ Quân"
	name_in.placeholder_text = "Nhập tên Quân đoàn Cận Vệ..."
	name_in.add_theme_font_size_override("font_size", 15)
	modal_vb.add_child(name_in)
	var picked: Array[String] = ["ironclad", "forced_march", "unbreakable"]
	var cbs: Dictionary = {}
	for tk in ["ironclad", "forced_march", "siege_master", "unbreakable"]:
		var td: Dictionary = MegaSim.GUARD_TRAIT_DEFS[tk]
		var cb := CheckBox.new()
		cb.text = "%s — %s" % [String(td["label"]), String(td["desc"])]
		cb.button_pressed = (tk in picked)
		cb.add_theme_font_size_override("font_size", 14)
		var t_key: String = tk
		cb.toggled.connect(func(on: bool):
			if on:
				if not (t_key in picked):
					if picked.size() >= 3:
						var drop: String = picked[0]
						picked.remove_at(0)
						if cbs.has(drop):
							(cbs[drop] as CheckBox).set_pressed_no_signal(false)
					picked.append(t_key)
			else:
				picked.erase(t_key)
		)
		cbs[tk] = cb
		modal_vb.add_child(cb)
	var bhb := HBoxContainer.new(); bhb.add_theme_constant_override("separation", 10); modal_vb.add_child(bhb)
	var ok_b := Button.new(); ok_b.text = "★ Phong Cận Vệ (220V · 60 Sắt)"; ok_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok_b.add_theme_font_size_override("font_size", 14)
	_sbtn(ok_b, Color("#4a3610"), Color("#6b4f18"), Color("#ffd700"), Color("#fff7d6"), 8)
	ok_b.pressed.connect(func():
		var res := sim.form_royal_guard(aid, name_in.text, picked)
		modal_overlay.visible = false
		if bool(res["ok"]) and sfx_sys:
			sfx_sys.play_war_horn()
		_toast(String(res["msg"]))
		_refresh_hud()
		_refresh_card()
	)
	var can_b := Button.new(); can_b.text = "Hủy"; can_b.add_theme_font_size_override("font_size", 14)
	_sbtn(can_b, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER, UI_TEXT_PRIMARY, 8)
	can_b.pressed.connect(func(): modal_overlay.visible = false)
	bhb.add_child(ok_b); bhb.add_child(can_b)

func _show_battle_report_modal(rep: Dictionary) -> void:
	_open_modal("CHIẾN THẮNG!" if bool(rep["player_won"]) else "THẤT BẠI TRÊN CHIẾN TRƯỜNG")
	var body := Label.new()
	body.text = "Địa điểm: %s (%s)\nBên Thắng: %s\nBên Thua: %s\n\nTổn thất Công (%s): -%d lính (còn %d)\nTổn thất Thủ (%s): -%d lính (còn %d)" % [
		String(rep.get("prov_name", sim.get_province_name(int(rep["pid"])))), rep["terrain"], rep["winner"], rep["loser"],
		rep["atk_name"], int(rep["atk_loss"]), int(rep["atk_left"]),
		rep["def_name"], int(rep["def_loss"]), int(rep["def_left"])
	]
	body.add_theme_font_size_override("font_size", 16); modal_vb.add_child(body)
	var ok := Button.new(); ok.text = "Tiếp Tục Chiến Dịch"; ok.add_theme_font_size_override("font_size", 15)
	_sbtn(ok, Color("#245938"), Color("#347a4f"), Color("#f2d06b"), Color("#fff"), 9)
	ok.pressed.connect(func(): modal_overlay.visible = false)
	modal_vb.add_child(ok)

func _show_royal_event_modal(evt: Dictionary) -> void:
	sim.paused = true
	_refresh_clock()
	_open_modal(String(evt["title"]))

	# Nhãn Tầng Cốt Truyện & Sắc Thái Cảm Xúc (20 Sắc Thái)
	if evt.has("tier") or evt.has("tones"):
		var t_key := String(evt.get("tier", "ROYAL"))
		var t_lbl: String = String(NarrativeDirectorSys.TIER_LABELS.get(t_key, t_key))
		var t_parts: Array[String] = [t_lbl]
		for tn in evt.get("tones", []):
			t_parts.append(String(NarrativeDirectorSys.TONE_LABELS.get(String(tn), String(tn))))
		var badge := Label.new()
		badge.text = " · ".join(t_parts)
		badge.add_theme_font_size_override("font_size", 13)
		badge.add_theme_color_override("font_color", Color("#f2d06b"))
		modal_vb.add_child(badge)

	var img_p := String(evt.get("image", ""))
	if img_p != "" and ResourceLoader.exists(img_p):
		var tr := TextureRect.new(); tr.texture = load(img_p) as Texture2D
		tr.custom_minimum_size = Vector2(0, 170)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		modal_vb.add_child(tr)

	# Hiển thị Avatar 2D của các nhân vật liên quan trực tiếp trong sự kiện!
	var actors: Array[int] = []
	var pcid := int(evt.get("primary_cid", -1))
	var scid := int(evt.get("secondary_cid", -1))
	if pcid >= 0: actors.append(pcid)
	if scid >= 0 and scid != pcid: actors.append(scid)
	if not actors.is_empty() and sim.dyn_sys:
		var ahb := HBoxContainer.new(); ahb.add_theme_constant_override("separation", 12)
		modal_vb.add_child(ahb)
		for acid in actors:
			if acid < sim.dyn_sys.char_count:
				var chip := HBoxContainer.new(); chip.add_theme_constant_override("separation", 6)
				var av := TextureRect.new()
				av.texture = sim.dyn_sys.get_avatar_for_char(sim, acid)
				av.custom_minimum_size = Vector2(44, 44)
				av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				chip.add_child(av)
				var al := Label.new()
				al.text = "%s\n%s · %s" % [sim.dyn_sys.c_name[acid], DynastyCharSys.ROLE_NAMES[sim.dyn_sys.c_role[acid]], DynastyCharSys.TRAIT_NAMES[sim.dyn_sys.c_trait[acid]]]
				al.add_theme_font_size_override("font_size", 12)
				al.add_theme_color_override("font_color", Color("#e8dec6"))
				chip.add_child(al); ahb.add_child(chip)

	var dl := Label.new(); dl.text = String(evt["desc"]); dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.add_theme_font_size_override("font_size", 15); modal_vb.add_child(dl)
	# CHỈ HIỂN THỊ LỰA CHỌN NHẬP VAI — KHÔNG TIẾT LỘ TRƯỚC KẾT QUẢ!
	var opts: Array = evt["options"]
	for oi in range(opts.size()):
		var opt: Dictionary = opts[oi]
		var ob := Button.new(); ob.text = String(opt["label"]); ob.add_theme_font_size_override("font_size", 14)
		ob.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_sbtn(ob, Color("#24364a"), Color("#34506e"), Color("#d4ad54"), Color("#fff"), 9)
		var odict: Dictionary = opt
		var ev_copy: Dictionary = evt
		var o_idx := oi
		ob.pressed.connect(func():
			if bool(ev_copy.get("narrative_engine", false)) and sim.nar_sys:
				var res := sim.nar_sys.resolve_narrative_choice(sim, ev_copy, o_idx)
				_show_outcome_reveal_modal({"title": String(ev_copy["title"]), "story": String(res["outcome_text"]), "changes": res["effects"]})
			elif sim.evt_sys:
				var outcome := sim.evt_sys.resolve_event_option(sim, ev_copy, odict)
				_show_outcome_reveal_modal(outcome)
			else:
				_toast(sim.resolve_royal_event(odict))
				modal_overlay.visible = false
		)
		modal_vb.add_child(ob)

func _show_outcome_reveal_modal(outcome: Dictionary) -> void:
	_open_modal(String(outcome.get("title", "KẾT QUẢ QUYẾT ĐỊNH")))
	var st := Label.new(); st.text = String(outcome.get("story", ""))
	st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; st.add_theme_font_size_override("font_size", 16)
	modal_vb.add_child(st)
	var changes: Array = outcome.get("changes", [])
	if not changes.is_empty():
		var cl := Label.new()
		cl.text = "HỆ QUẢ THỰC TẾ:\n• " + "\n• ".join(PackedStringArray(changes))
		cl.add_theme_font_size_override("font_size", 15)
		cl.add_theme_color_override("font_color", Color("#ffe38a"))
		modal_vb.add_child(cl)
	var ok := Button.new(); ok.text = "Đã Rõ — Tiếp Tục Trị Quốc"; ok.add_theme_font_size_override("font_size", 15)
	_sbtn(ok, Color("#245938"), Color("#347a4f"), Color("#f2d06b"), Color("#fff"), 9)
	ok.pressed.connect(func(): modal_overlay.visible = false)
	modal_vb.add_child(ok)

func _show_declare_war_modal(target_k: int, ids: Array = [], dest_pid: int = -1) -> void:
	var pk := sim.player_kingdom_idx
	var k_me: Dictionary = sim.kingdoms[pk]
	var k_en: Dictionary = sim.kingdoms[target_k]
	var dip := sim.get_diplo(pk, target_k)
	_open_modal("TUYÊN CHIẾN: %s ⚔ %s" % [String(k_me["name"]).to_upper(), String(k_en["name"]).to_upper()])

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 14)
	modal_vb.add_child(cols)

	for side in [["PHE CỦA NGÀI", pk, Color("#13261c"), UI_TEXT_POS], ["ĐỐI THỦ", target_k, Color("#2b1416"), UI_TEXT_NEG]]:
		var kid: int = side[1]
		var kd: Dictionary = sim.kingdoms[kid]
		var pan := PanelContainer.new()
		pan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pst := _box(side[2], UI_BORDER_STRONG, 1, 7)
		pst.content_margin_left = 10; pst.content_margin_right = 10; pst.content_margin_top = 10; pst.content_margin_bottom = 10
		pan.add_theme_stylebox_override("panel", pst)
		var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 6)
		pan.add_child(vb)

		var hdr := Label.new(); hdr.text = "%s · %s" % [side[0], kd["title"]]
		_title(hdr, 14, side[3])
		vb.add_child(hdr)

		var rhb := HBoxContainer.new(); rhb.add_theme_constant_override("separation", 8)
		var rcid := sim.dyn_sys.k_ruler_id[kid] if (sim.dyn_sys and kid < sim.dyn_sys.k_ruler_id.size()) else -1
		var av := TextureRect.new(); av.custom_minimum_size = Vector2(54, 60)
		av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		av.texture = sim.dyn_sys.get_avatar_for_char(sim, rcid) if (rcid >= 0 and sim.dyn_sys) else _ic("ui_crown")
		rhb.add_child(av)
		var coa := TextureRect.new(); coa.custom_minimum_size = Vector2(34, 42)
		coa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; coa.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		coa.texture = HeraldryGenerator.get_coat_of_arms(kid, Color(kd["color"]))
		rhb.add_child(coa)
		var rl := Label.new()
		var rname := sim.dyn_sys.c_name[rcid] if (rcid >= 0 and sim.dyn_sys) else "Quốc Vương"
		var rdyn := sim.dyn_sys.dynasty_names[sim.dyn_sys.c_dynasty[rcid]] if (rcid >= 0 and sim.dyn_sys and sim.dyn_sys.c_dynasty[rcid] < sim.dyn_sys.dynasty_names.size()) else "Hoàng Tộc"
		rl.text = "%s\n%s" % [rname, rdyn]
		rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rl.add_theme_font_size_override("font_size", 12)
		rl.add_theme_color_override("font_color", UI_TEXT_GOLD)
		rhb.add_child(rl)
		vb.add_child(rhb)

		var stat_l := Label.new()
		stat_l.text = "• Lãnh thổ: %d tỉnh\n• Quân lực: %s binh sĩ\n• Nhân lực dự bị: %s\n• Ngân khố: %s Vàng · Công nghệ Cấp %d" % [
			sim.k_prov_count[kid], _fmt_num(sim.k_soldiers[kid]), _fmt_num(sim.k_manpower[kid]), _fmt_num(sim.k_gold[kid]), sim.k_tech_level[kid]
		]
		stat_l.add_theme_font_size_override("font_size", 12)
		stat_l.add_theme_color_override("font_color", UI_TEXT_PRIMARY)
		vb.add_child(stat_l)
		cols.add_child(pan)

	var note_l := Label.new()
	var target_prov_txt := (" · Đích tiến công: %s" % sim.get_province_name(dest_pid)) if dest_pid > 0 else ""
	note_l.text = "Quan hệ hiện tại: %+d (%s)%s\nCảnh báo: Tuyên chiến sẽ chấm dứt mọi hiệp ước thương mại với %s." % [
		int(dip["rel"]), String(dip["status"]), target_prov_txt, k_en["title"]
	]
	note_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_l.add_theme_font_size_override("font_size", 13)
	note_l.add_theme_color_override("font_color", UI_TEXT_MUTED)
	modal_vb.add_child(note_l)

	var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 10); modal_vb.add_child(hb)
	var yes := Button.new(); yes.text = "⚔ KHAI CHIẾN NGAY!"; yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yes.add_theme_font_size_override("font_size", 15)
	_sbtn(yes, Color("#7d1c1c"), Color("#a82424"), UI_BORDER_HOVER, Color("#ffffff"), 9)
	yes.pressed.connect(func():
		var msg := sim.declare_war(pk, target_k)
		if dest_pid > 0 and not ids.is_empty():
			for aid in ids:
				sim.order_army_move(int(aid), dest_pid)
		modal_overlay.visible = false
		_toast(msg)
		_refresh_hud()
	)
	var no := Button.new(); no.text = "Hủy Bỏ"; no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	no.add_theme_font_size_override("font_size", 15)
	_sbtn(no, UI_BG_BTN, UI_BG_BTN_HOV, UI_BORDER_STRONG, UI_TEXT_PRIMARY, 9)
	no.pressed.connect(func(): modal_overlay.visible = false)
	hb.add_child(yes); hb.add_child(no)

func _show_confirm_war_modal(target_k: int, ids: Array, dest_pid: int) -> void:
	_show_declare_war_modal(target_k, ids, dest_pid)

func _on_ai_peace_offer(offer: Dictionary) -> void:
	var fk := int(offer["from_k"])
	_toast("%s đang thua thế (Warscore %+.0f%%) và xin đàm phán Hòa ước! Bấm huy hiệu Chiến tranh để đòi đất!" % [sim.kingdoms[fk]["title"], float(offer["war_score"])])

func _toast(msg: String) -> void:
	toast_lbl.text = msg
	toast_panel.visible = true
	get_tree().create_timer(3.5).timeout.connect(func():
		if toast_lbl.text == msg:
			toast_lbl.text = ""
			toast_panel.visible = false
	)

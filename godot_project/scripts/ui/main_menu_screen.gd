extends Control
class_name MainMenuScreen
## MÀN HÌNH MAIN MENU PHONG CÁCH AGE OF HISTORY 3 — KINGDOMS: THE AGE OF CROWNS
## - Nền toàn màn hình là bức tranh kinh thành trung cổ rực rỡ (main_menu_bg.jpg)
## - Cột Menu Hoàng Gia bên trái gồm đủ 10 chức năng hoạt động thật (Be Vietnam Pro + Cormorant Garamond)
## - Panel phải linh hoạt mở: Trò Chơi Mới 5 Bước, Quản Lý Save, Kịch Bản, Thành Tựu, Thiết Lập 5 Tab, Hướng Dẫn, Giới Thiệu

signal start_campaign(kingdom_id: String)
signal start_campaign_config(cfg: Dictionary)
signal continue_saved
signal load_save_slot(slot_name: String)
signal open_mega_world
signal start_observer

const GAME_VERSION := "4.0.0"
const BUILD_NUMBER := "2026.12.19"

const DIFFICULTIES := [
	{"id": 0, "label": "Rất Dễ",      "gold_mult": 1.6, "food_mult": 1.5, "ai_agg": 0.6, "desc": "+60% Ngân khố khởi đầu, AI hiền hòa, phù hợp làm quen."},
	{"id": 1, "label": "Dễ",          "gold_mult": 1.3, "food_mult": 1.25,"ai_agg": 0.8, "desc": "+30% Ngân khố khởi đầu, phát triển thuận lợi."},
	{"id": 2, "label": "Bình Thường", "gold_mult": 1.0, "food_mult": 1.0, "ai_agg": 1.0, "desc": "Trải nghiệm cân bằng chuẩn Grand Strategy."},
	{"id": 3, "label": "Khó",         "gold_mult": 0.8, "food_mult": 0.85,"ai_agg": 1.25,"desc": "-20% Ngân khố khởi đầu, các cường quốc AI tham vọng mạnh."},
	{"id": 4, "label": "Rất Khó",     "gold_mult": 0.6, "food_mult": 0.7, "ai_agg": 1.5, "desc": "Thử thách sinh tồn khắc nghiệt trên 300+ vương quốc."},
]
const SCENARIOS := [
	{"id": "origin_1000",  "name": "Khởi Nguyên Năm 1000",    "year": 1000, "desc": "300+ Vương quốc & 11.136 Tỉnh bước vào Kỷ nguyên Tranh bá 7 Đại lục.", "kidx": 0, "diff": 2},
	{"id": "great_war",    "name": "Đại Chiến Lục Địa",       "year": 1050, "desc": "Các đại cường quốc căng thẳng cao độ, chiến tranh bùng nổ sớm.", "kidx": 1, "diff": 3},
	{"id": "imperial_age", "name": "Kỷ Nguyên Đế Chế",        "year": 1120, "desc": "Thương mại toàn cầu phát triển mạnh, cuộc đua công nghệ & đế chế.", "kidx": 2, "diff": 2},
	{"id": "peace_sandbox","name": "Thái Bình & Đối Nội",     "year": 1000, "desc": "Tập trung xây dựng tỉnh, luật pháp, triều đại và kinh tế chuyên sâu.", "kidx": 0, "diff": 1},
]

var _bg_tex: Texture2D
var _body_font: Font
var _bold_font: Font
var _display_font: Font
var _continue_btn: Button
var _right_panel: PanelContainer
var _right_title: Label
var _right_body: VBoxContainer
var _right_mode: String = ""

# 5-Step New Game Wizard state
var _ng_step := 0
var _ng_world_idx := 0
var _ng_kidx := 0
var _ng_pick_on_map := true
var _ng_diff_idx := 2
var _ng_ai_dev := 1 # 0=Chậm, 1=Chuẩn, 2=Nhanh
var _ng_evt_freq := 1 # 0=Ít, 1=Chuẩn, 2=Nhiều
var _ng_speed := 2
var _settings_tab := 0
var _settings_cfg := ConfigFile.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg_tex = load("res://assets/ui/main_menu_bg.jpg")
	_body_font = _load_font("res://assets/fonts/BeVietnamPro-Regular.ttf")
	_bold_font = _load_font("res://assets/fonts/BeVietnamPro-Bold.ttf")
	_display_font = _load_font("res://assets/fonts/CormorantGaramond-Bold.ttf")
	_load_settings()

	var th := Theme.new()
	if _body_font:
		th.default_font = _body_font
		th.default_font_size = 16
	theme = th
	_build_ui()
	refresh()

func _load_font(path: String) -> Font:
	if ResourceLoader.exists(path):
		var f := load(path)
		if f is Font:
			return f as Font
	var ff := FontFile.new()
	if ff.load_dynamic_font(path) == OK:
		return ff
	return null

func _load_settings() -> void:
	_settings_cfg.load("user://game_settings.cfg")

func _save_settings() -> void:
	_settings_cfg.save("user://game_settings.cfg")

func _panel_style(bg: Color, border: Color, bw: int = 2, r: int = 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(r)
	s.shadow_color = Color(0, 0, 0, 0.65)
	s.shadow_size = 12
	return s

func _style_btn(btn: Button, bg: Color, hover: Color, border: Color, txt: Color = Color("#f8eed6"), pad_v: int = 10) -> void:
	var n := _panel_style(bg, border, 1, 6)
	n.content_margin_left = 16; n.content_margin_right = 16
	n.content_margin_top = pad_v; n.content_margin_bottom = pad_v
	n.shadow_size = 3
	var h := _panel_style(hover, Color("#f2d06b"), 2, 6)
	h.content_margin_left = 16; h.content_margin_right = 16
	h.content_margin_top = pad_v; h.content_margin_bottom = pad_v
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_color_override("font_color", txt)
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))

func _lbl(parent: Node, txt: String, sz: int = 16, col: Color = Color("#efe7d8"), bold: bool = false) -> Label:
	var l := Label.new()
	l.text = txt
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if bold and _bold_font:
		l.add_theme_font_override("font", _bold_font)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

func _mbtn(parent: Node, txt: String, bg: Color, brd: Color, cb: Callable, sz: int = 16) -> Button:
	var b := Button.new()
	b.text = txt
	if _bold_font:
		b.add_theme_font_override("font", _bold_font)
	b.add_theme_font_size_override("font_size", sz)
	_style_btn(b, bg, bg.lightened(0.15), brd, Color("#fff7e4"), 9)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func _build_ui() -> void:
	# 1. Toàn màn hình nền Kinh Thành Trung Cổ
	var bg := TextureRect.new()
	bg.texture = _bg_tex
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Lớp phủ tối nhẹ phía trái để nổi bật chữ & giữ trọn vẻ đẹp lâu đài phía phải
	var left_shade := ColorRect.new()
	left_shade.anchor_left = 0.0; left_shade.anchor_right = 0.44
	left_shade.anchor_top = 0.0; left_shade.anchor_bottom = 1.0
	left_shade.color = Color(0.04, 0.035, 0.05, 0.72)
	add_child(left_shade)

	# 2. Cột Menu Hoàng Gia bên trái (Chuẩn bố cục Age of History 3 — 10 nút đầy đủ)
	var menu_card := PanelContainer.new()
	menu_card.offset_left = 36; menu_card.offset_top = 28
	menu_card.offset_right = 456
	menu_card.anchor_bottom = 1.0; menu_card.offset_bottom = -28
	var mcst := _panel_style(Color(0.07, 0.062, 0.085, 0.90), Color("#d4ad54"), 2, 12)
	mcst.content_margin_left = 24; mcst.content_margin_right = 24
	mcst.content_margin_top = 22; mcst.content_margin_bottom = 18
	menu_card.add_theme_stylebox_override("panel", mcst)
	add_child(menu_card)

	var mvb := VBoxContainer.new()
	mvb.add_theme_constant_override("separation", 8)
	menu_card.add_child(mvb)

	var tag := _lbl(mvb, "GRAND STRATEGY · MEDIEVAL WORLD SIMULATION", 12, Color("#e0b860"), true)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var title := Label.new()
	title.text = "KINGDOMS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _display_font: title.add_theme_font_override("font", _display_font)
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color("#ffefc2"))
	mvb.add_child(title)
	var sub := _lbl(mvb, "THE AGE OF CROWNS", 17, Color("#d4ad54"), true)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mvb.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mvb.add_child(scroll)
	var bvb := VBoxContainer.new()
	bvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bvb.add_theme_constant_override("separation", 8)
	scroll.add_child(bvb)

	# 10 Nút chính bắt buộc hoạt động 100%
	_continue_btn = _mbtn(bvb, "▸  TIẾP TỤC CHIẾN DỊCH", Color("#1e4432"), Color("#82cfa6"), func(): continue_saved.emit(), 17)
	_mbtn(bvb, "⚔  TRÒ CHƠI MỚI (5 BƯỚC)", Color("#6e1e1e"), Color("#f2d06b"), func(): _ng_step = 0; _open_right("NEW_GAME"), 17)
	_mbtn(bvb, "📂  TẢI TRÒ CHƠI (SAVE MANAGER)", Color("#1c2436"), Color("#78a8d9"), func(): _open_right("LOAD"), 16)
	_mbtn(bvb, "👁  QUAN SÁT THẾ GIỚI (OBSERVER)", Color("#222c3c"), Color("#8cb8e0"), func(): start_observer.emit(), 16)
	_mbtn(bvb, "📜  KỊCH BẢN LỊCH SỬ", Color("#262030"), Color("#b59048"), func(): _open_right("SCENARIOS"), 16)
	_mbtn(bvb, "🏆  THÀNH TỰU & DI SẢN", Color("#262218"), Color("#d4ad54"), func(): _open_right("ACHIEVEMENTS"), 16)
	_mbtn(bvb, "⚙  THIẾT LẬP (5 TAB)", Color("#1b1a24"), Color("#8c7342"), func(): _open_right("SETTINGS"), 16)
	_mbtn(bvb, "📖  HƯỚNG DẪN CHƠI (PC & MOBILE)", Color("#1b1a24"), Color("#8c7342"), func(): _open_right("GUIDE"), 16)
	_mbtn(bvb, "ℹ  GIỚI THIỆU & PHIÊN BẢN", Color("#1b1a24"), Color("#8c7342"), func(): _open_right("ABOUT"), 16)
	_mbtn(bvb, "✕  THOÁT GAME", Color("#33181a"), Color("#a85858"), func():
		if OS.has_feature("web"):
			_open_right("WEB_EXIT")
		else:
			get_tree().quit()
	, 16)

	var ver_lbl := _lbl(mvb, "Phiên bản %s · Build %s · Save v12 · 300+ Vương quốc" % [GAME_VERSION, BUILD_NUMBER], 12, Color("#b8ad94"))
	ver_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# 3. Panel Phải linh hoạt (Chỉ hiện khi chọn Trò chơi mới / Tải game / Thiết lập / ...)
	_right_panel = PanelContainer.new()
	_right_panel.offset_left = 486; _right_panel.offset_top = 42
	_right_panel.anchor_right = 1.0; _right_panel.offset_right = -42
	_right_panel.anchor_bottom = 1.0; _right_panel.offset_bottom = -42
	var rpst := _panel_style(Color(0.075, 0.07, 0.10, 0.94), Color("#d4ad54"), 2, 12)
	rpst.content_margin_left = 26; rpst.content_margin_right = 26
	rpst.content_margin_top = 22; rpst.content_margin_bottom = 22
	_right_panel.add_theme_stylebox_override("panel", rpst)
	_right_panel.visible = false
	add_child(_right_panel)

	var rvb := VBoxContainer.new(); rvb.add_theme_constant_override("separation", 12)
	_right_panel.add_child(rvb)
	var rhb := HBoxContainer.new(); rvb.add_child(rhb)
	_right_title = _lbl(rhb, "", 24, Color("#ffe8a6"), true)
	_right_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mbtn(rhb, "✕ Đóng", Color("#3a1e1e"), Color("#d96a62"), func(): _right_panel.visible = false, 15)
	rvb.add_child(HSeparator.new())
	var rscroll := ScrollContainer.new(); rscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rvb.add_child(rscroll)
	_right_body = VBoxContainer.new()
	_right_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_body.add_theme_constant_override("separation", 10)
	rscroll.add_child(_right_body)

func refresh() -> void:
	var has_save := FileAccess.file_exists("user://saves/mega_autosave.7ksave")
	if _continue_btn:
		_continue_btn.disabled = not has_save
		_continue_btn.tooltip_text = "Tiếp tục chiến dịch gần nhất" if has_save else "Chưa có chiến dịch nào được lưu — hãy chọn Trò Chơi Mới!"

func _open_right(mode: String) -> void:
	_right_mode = mode
	_right_panel.visible = true
	_refresh_right()

func _refresh_right() -> void:
	for c in _right_body.get_children():
		c.queue_free()
	match _right_mode:
		"NEW_GAME": _build_new_game_wizard()
		"LOAD": _build_save_manager()
		"SCENARIOS": _build_scenarios()
		"ACHIEVEMENTS": _build_achievements()
		"SETTINGS": _build_settings_5tab()
		"GUIDE": _build_guide()
		"ABOUT": _build_about()
		"WEB_EXIT":
			_right_title.text = "Thoát Trò Chơi (Phiên Bản Web)"
			_lbl(_right_body, "Bạn đang chơi trên trình duyệt Web. Hãy bấm Lưu Game trước khi đóng tab trình duyệt để bảo toàn tiến trình trong bộ nhớ trình duyệt!", 16)

# ==============================================================================
# TRÒ CHƠI MỚI — 5 BƯỚC CHUẨN GRAND STRATEGY
# ==============================================================================
func _build_new_game_wizard() -> void:
	var steps := ["1. Chọn Thế Giới", "2. Chọn Quốc Gia", "3. Độ Khó", "4. Thiết Lập Thế Giới", "5. Xác Nhận"]
	_right_title.text = "Trò Chơi Mới — %s" % steps[_ng_step]
	var shb := HBoxContainer.new(); shb.add_theme_constant_override("separation", 6); _right_body.add_child(shb)
	for i in range(steps.size()):
		var si := i
		_mbtn(shb, steps[i], Color("#322714") if _ng_step == i else Color("#16151e"), Color("#f2d06b") if _ng_step == i else Color("#5c4e36"), func():
			_ng_step = si; _refresh_right()
		, 14)

	match _ng_step:
		0:
			_lbl(_right_body, "Chọn quy mô & kịch bản thế giới khởi đầu:", 16, Color("#f2d06b"), true)
			for wi in range(3):
				var wlabels := [
					"Đại Thế Giới 7 Đại Lục (300+ Vương quốc · 11.136 Tỉnh · Chuẩn)",
					"Thế Giới Tranh Bá Kịch Tính (300+ Vương quốc · Khởi tranh sớm)",
					"Thế Giới Mở Rộng Sandbox (Hỗ trợ Mod & World Editor đầy đủ)"
				]
				var idx := wi
				_mbtn(_right_body, ("%s " % ["★" if _ng_world_idx == wi else "○"]) + wlabels[wi], Color("#223a2c") if _ng_world_idx == wi else Color("#181722"), Color("#82cfa6") if _ng_world_idx == wi else Color("#6e5d3e"), func():
					_ng_world_idx = idx; _refresh_right()
				, 15)
		1:
			_lbl(_right_body, "Chọn phương thức chọn Quốc gia của bạn:", 16, Color("#f2d06b"), true)
			_mbtn(_right_body, "%s Chọn Trực Tiếp 1 Trong 300+ Vương Quốc Trên Bản Đồ 8K (Khuyên dùng)" % ("★" if _ng_pick_on_map else "○"), Color("#223a2c") if _ng_pick_on_map else Color("#181722"), Color("#f2d06b"), func():
				_ng_pick_on_map = true; _refresh_right()
			, 15)
			_lbl(_right_body, "Hoặc chọn nhanh một Cường Quốc khởi đầu tiêu biểu:", 15, Color("#d0c7b0"))
			var presets := [
				[0, "Vương Quốc Valoria · Trung tâm lục địa · Kinh tế & Quân sự cân bằng (Dễ)"],
				[1, "Đế Chế Ironhold · Núi cao nhiều mỏ sắt · Bộ binh giáp nặng (Bình thường)"],
				[2, "Thương Bang Aurelia · Duyên hải thương cảng giàu có (Dễ)"],
				[3, "Hãn Quốc Frostmark · Phương Bắc băng giá · Thử thách sinh tồn (Khó)"],
			]
			for p in presets:
				var pk_i: int = p[0]
				var act := (not _ng_pick_on_map and _ng_kidx == pk_i)
				_mbtn(_right_body, ("%s " % ["★" if act else "○"]) + String(p[1]), Color("#223a2c") if act else Color("#181722"), Color("#82cfa6") if act else Color("#6e5d3e"), func():
					_ng_pick_on_map = false; _ng_kidx = pk_i; _refresh_right()
				, 14)
		2:
			_lbl(_right_body, "Chọn Độ Khó Thực Tế (tác động trực tiếp ngân khố, lương thực & AI):", 16, Color("#f2d06b"), true)
			for d in DIFFICULTIES:
				var did: int = d["id"]
				var act := (_ng_diff_idx == did)
				_mbtn(_right_body, "%s %s — %s" % ["★" if act else "○", d["label"], d["desc"]], Color("#223a2c") if act else Color("#181722"), Color("#82cfa6") if act else Color("#6e5d3e"), func():
					_ng_diff_idx = did; _refresh_right()
				, 15)
		3:
			_lbl(_right_body, "Thiết Lập Tham Số Mô Phỏng Thế Giới:", 16, Color("#f2d06b"), true)
			var ai_lbls := ["Chậm", "Chuẩn", "Nhanh & Hiếu Chiến"]
			_mbtn(_right_body, "Mức độ phát triển AI: %s (Nhấn đổi)" % ai_lbls[_ng_ai_dev], Color("#1e2434"), Color("#78a8d9"), func():
				_ng_ai_dev = (_ng_ai_dev + 1) % 3; _refresh_right()
			, 15)
			var ev_lbls := ["Thưa", "Cân Bằng (8 Tầng)", "Kịch Tính Cao"]
			_mbtn(_right_body, "Mật độ Sự kiện & Cốt truyện: %s (Nhấn đổi)" % ev_lbls[_ng_evt_freq], Color("#1e2434"), Color("#78a8d9"), func():
				_ng_evt_freq = (_ng_evt_freq + 1) % 3; _refresh_right()
			, 15)
			_mbtn(_right_body, "Tốc độ Thời gian thực mặc định: %dx (Nhấn đổi)" % _ng_speed, Color("#1e2434"), Color("#78a8d9"), func():
				_ng_speed = 1 + (_ng_speed % 5); _refresh_right()
			, 15)
		4:
			var dinfo: Dictionary = DIFFICULTIES[_ng_diff_idx]
			_lbl(_right_body, "XÁC NHẬN THIẾT LẬP CHIẾN DỊCH:", 18, Color("#ffe8a6"), true)
			_lbl(_right_body, "• Thế giới: Đại Thế Giới 300+ Vương Quốc · 11.136 Tỉnh\n• Quốc gia: %s\n• Độ khó: %s (%s)\n• Tốc độ mặc định: %dx · Save tương thích: v12" % [
				"Chọn trực tiếp trên Bản đồ 8K" if _ng_pick_on_map else "Cường Quốc #%d" % (_ng_kidx + 1),
				dinfo["label"], dinfo["desc"], _ng_speed
			], 16)
			_mbtn(_right_body, "⚔  KHỞI HÀNH NGAY!", Color("#245938"), Color("#f2d06b"), func():
				if _ng_pick_on_map:
					open_mega_world.emit()
				else:
					start_campaign_config.emit({
						"kidx": _ng_kidx, "diff": _ng_diff_idx, "ai_dev": _ng_ai_dev, "evt_freq": _ng_evt_freq, "speed": _ng_speed,
					})
			, 18)

	var nav := HBoxContainer.new(); nav.add_theme_constant_override("separation", 10); _right_body.add_child(nav)
	if _ng_step > 0:
		_mbtn(nav, "← Quay lại", Color("#22202c"), Color("#8c7342"), func(): _ng_step -= 1; _refresh_right(), 15)
	if _ng_step < 4:
		_mbtn(nav, "Tiếp tục →", Color("#244c3c"), Color("#82cfa6"), func(): _ng_step += 1; _refresh_right(), 15)

# ==============================================================================
# QUẢN LÝ SAVE (TẢI / ĐỔI TÊN / XÓA)
# ==============================================================================
func _build_save_manager() -> void:
	_right_title.text = "Quản Lý Bản Lưu Chiến Dịch (Save v12)"
	var dir := DirAccess.open("user://saves")
	var slots: Array[String] = []
	if dir:
		dir.list_dir_begin()
		var fn := dir.get_next()
		while fn != "":
			if fn.ends_with(".7ksave"):
				slots.append(fn.replace(".7ksave", ""))
			fn = dir.get_next()
		dir.list_dir_end()
	if slots.is_empty():
		_lbl(_right_body, "Chưa có bản lưu nào trong thư mục user://saves/. Hãy bắt đầu Trò Chơi Mới và bấm nút Lưu trên thanh trên cùng!", 16, Color("#c8bfa8"))
		return
	for sl in slots:
		var slot_name: String = sl
		var p := "user://saves/%s.7ksave" % slot_name
		var sz_kb := float(FileAccess.get_file_as_bytes(p).size()) / 1024.0
		var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 8); _right_body.add_child(row)
		var lb := _lbl(row, "💾 %s  (%.1f KB · ZSTD)" % [slot_name, sz_kb], 16, Color("#ffe8a6"), true)
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_mbtn(row, "Tải", Color("#1e4432"), Color("#82cfa6"), func(): load_save_slot.emit(slot_name), 15)
		_mbtn(row, "Xóa", Color("#4a1e1e"), Color("#d96a62"), func():
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
			refresh(); _refresh_right()
		, 15)

func _build_scenarios() -> void:
	_right_title.text = "Kịch Bản Lịch Sử"
	for sc in SCENARIOS:
		var s: Dictionary = sc
		_lbl(_right_body, "📜 %s (Năm %d)" % [s["name"], int(s["year"])], 18, Color("#ffe8a6"), true)
		_lbl(_right_body, String(s["desc"]), 15, Color("#d8d0be"))
		_mbtn(_right_body, "Chơi Kịch Bản Này →", Color("#244c3c"), Color("#82cfa6"), func():
			start_campaign_config.emit({"kidx": int(s["kidx"]), "diff": int(s["diff"]), "speed": 2})
		, 15)

func _build_achievements() -> void:
	_right_title.text = "Thành Tựu & Di Sản Triều Đại"
	var achs := [
		["👑 Minh Quân Lập Quốc", "Đạt Chính danh ≥ 90 và Hài lòng thủ đô ≥ 85."],
		["⚖ Hiền Tài Trị Quốc", "Tuyển dụng dân thường qua Khoa thi và bổ nhiệm làm Tể Tướng."],
		["🗡 Nguyên Soái Bách Chiến", "Thăng cấp một binh sĩ từ cấp cơ sở lên Nguyên Soái."],
		["🏛 Cải Cách Toàn Diện", "Thông qua thành công ít nhất 5 Bộ Luật Quốc Gia qua Hội đồng."],
		["🌍 Đại Đế 7 Đại Lục", "Sở hữu trên 100 tỉnh và thiết lập Khối Quyền Lực."],
	]
	for a in achs:
		_lbl(_right_body, "%s — %s" % [a[0], a[1]], 15, Color("#efe7d8"))

func _build_settings_5tab() -> void:
	_right_title.text = "Thiết Lập Hệ Thống (Lưu Tự Động)"
	var tabs := ["Đồ Họa", "Giao Diện", "Âm Thanh", "Điều Khiển", "Game"]
	var thb := HBoxContainer.new(); thb.add_theme_constant_override("separation", 6); _right_body.add_child(thb)
	for i in range(tabs.size()):
		var ti := i
		_mbtn(thb, tabs[i], Color("#322714") if _settings_tab == i else Color("#16151e"), Color("#f2d06b") if _settings_tab == i else Color("#5c4e36"), func():
			_settings_tab = ti; _refresh_right()
		, 14)
	match _settings_tab:
		0:
			var q := int(_settings_cfg.get_value("gfx", "quality", 2))
			var ql := ["Thấp (Tiết kiệm pin Mobile)", "Trung Bình", "Cao (PC Chuẩn)"]
			_mbtn(_right_body, "Chất lượng Đồ họa & Bản đồ: %s" % ql[q], Color("#1e2434"), Color("#78a8d9"), func():
				_settings_cfg.set_value("gfx", "quality", (q + 1) % 3); _save_settings(); _refresh_right()
			, 15)
			var fps := int(_settings_cfg.get_value("gfx", "max_fps", 60))
			_mbtn(_right_body, "Giới hạn FPS: %d FPS (30 / 60 / 120)" % fps, Color("#1e2434"), Color("#78a8d9"), func():
				var nf := 60 if fps == 30 else (120 if fps == 60 else 30)
				Engine.max_fps = nf
				_settings_cfg.set_value("gfx", "max_fps", nf); _save_settings(); _refresh_right()
			, 15)
		1:
			var sc := float(_settings_cfg.get_value("ui", "scale", 1.0))
			_mbtn(_right_body, "UI Scale: %d%% (80% / 100% / 125% / 150%)" % int(round(sc * 100.0)), Color("#1e2434"), Color("#78a8d9"), func():
				var arr := [0.8, 1.0, 1.25, 1.5]
				var nsc: float = arr[(arr.find(sc) + 1) % arr.size()] if sc in arr else 1.0
				get_window().content_scale_factor = nsc
				_settings_cfg.set_value("ui", "scale", nsc); _save_settings(); _refresh_right()
			, 15)
		2:
			var muted := bool(_settings_cfg.get_value("audio", "muted", false))
			_mbtn(_right_body, "Âm Thanh & Nhạc Nền: %s" % ["ĐANG TẮT" if muted else "ĐANG BẬT"], Color("#1e2434"), Color("#78a8d9"), func():
				AudioServer.set_bus_mute(0, not muted)
				_settings_cfg.set_value("audio", "muted", not muted); _save_settings(); _refresh_right()
			, 15)
		3:
			_lbl(_right_body, "• PC: Kéo chuột giữa/phải hoặc WASD để di chuyển · Cuộn chuột để Zoom · Space Tạm dừng · Phím H về Thủ đô · Phím G Toàn thế giới.\n• Mobile / Cảm ứng: 1 ngón kéo bản đồ · Chạm chọn tỉnh · Chạm 2 lần tập trung · 2 ngón phóng to/thu nhỏ · Nút Thu gọn Menu.", 15)
		4:
			var asv := bool(_settings_cfg.get_value("game", "autosave", true))
			_mbtn(_right_body, "Tự động lưu mỗi năm: %s" % ["BẬT" if asv else "TẮT"], Color("#1e2434"), Color("#78a8d9"), func():
				_settings_cfg.set_value("game", "autosave", not asv); _save_settings(); _refresh_right()
			, 15)
			var pevt := bool(_settings_cfg.get_value("game", "pause_on_event", true))
			_mbtn(_right_body, "Tự tạm dừng khi có Sự kiện Hoàng gia: %s" % ["BẬT" if pevt else "TẮT"], Color("#1e2434"), Color("#78a8d9"), func():
				_settings_cfg.set_value("game", "pause_on_event", not pevt); _save_settings(); _refresh_right()
			, 15)

func _build_guide() -> void:
	_right_title.text = "Hướng Dẫn Nhanh (PC · Mobile · Web)"
	_lbl(_right_body, "1. BẢN ĐỒ & CAMERA:\n   • PC: Cuộn chuột Zoom 5 cấp độ · WASD / Kéo chuột di chuyển · H (Thủ đô) · F (Lãnh thổ) · G (Toàn cầu).\n   • Mobile: 1 ngón kéo · 2 ngón phóng to/thu nhỏ · Chạm 1 lần chọn tỉnh · Chạm 2 lần tập trung.\n\n2. QUẢN LÝ ĐỐI NỘI & NHÂN SỰ:\n   • Mở Thanh 8 Nhóm bên trái → A. QUỐC GIA để điều hành Nội các 9 Bộ, 12 Bộ Luật, Tòa Án, 8 Thể Chế và Trung Tâm Nhân Sự (10 cách tuyển nhân tài, Nhận con nuôi, Truyền ngôi sống).\n\n3. QUÂN ĐỘI 3 CHẾ ĐỘ & 17 QUÂN HÀM:\n   • Mở D. QUÂN SỰ → chuyển mượt Thủ công / AI / Kết hợp, xem Nhật ký giải thích AI, và quản lý đúng 17 cấp quân hàm có hạn mức quân số cứng (Ngũ trưởng ≤ 5 → Vạn hộ ≤ 10.000 → Nguyên Soái).", 15)

func _build_about() -> void:
	_right_title.text = "Giới Thiệu & Quản Lý Phiên Bản"
	_lbl(_right_body, "KINGDOMS: THE AGE OF CROWNS\nPhiên bản: %s (Build %s)\nEngine: Godot 4.5.1 (GL Compatibility — Tương thích PC / Android / WebGL 2.0)\nSave Schema: v12 (Tương thích ngược v5–v12 · Nén ZSTD)\n\nCHANGELOG v1.5.0:\n• Main Menu mới lấy cảm hứng AoH3 với 10 nút đầy đủ, Trò chơi mới 5 bước, Save Manager & Thiết lập 5 Tab.\n• Hỗ trợ Cảm ứng Mobile (1 ngón kéo, 2 ngón pinch-zoom, Safe Area, Chế độ tiết kiệm pin).\n• Hỗ trợ Xuất bản Web HTML5/WebAssembly (Single-threaded) + PWA & Render Static Site.\n• Font Be Vietnam Pro (OFL 1.1) + UI Scale 80%–150% + 17 Cấp Quân Hàm & Meritocracy." % [GAME_VERSION, BUILD_NUMBER], 15)

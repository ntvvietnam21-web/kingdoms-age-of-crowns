extends RefCounted
class_name MegaExpansionUI
## Giao diện Chuyên Sâu cho Master Expansion:
## 1. Bảng Quản Lý Tỉnh 12 Tab (Tổng quan, Dân cư, Kinh tế, Đầu tư, Công trình, Tài nguyên, Quân sự 19 binh chủng, Giáo dục, Văn hóa/Lễ hội, Lòng dân/Thống đốc, Thương mại, Lịch sử)
## 2. Bảng So Sánh Toàn Bộ Tỉnh & Lệnh Hàng Loạt Toàn Vương Quốc
## 3. Hồ Sơ Quốc Gia, Quốc Hiệu Động, Cây Gia Phả Đa Thế Hệ & Hồ Sơ Nhân Vật với Avatar 2D Hợp Thành

const PROV_TABS := [
	"Tổng quan", "Dân cư", "Kinh tế", "Đầu tư", "Công trình", "Tài nguyên",
	"Quân sự", "Giáo dục", "Văn hóa", "Lòng dân", "Thương mại", "Lịch sử"
]

static var active_prov_tab := 0
static var active_recruit_method := "conscript"
static var prov_sort_key := "pop" # pop | sat | unrest | edu

static func _lbl(parent: Node, txt: String, sz: int = 15, col: Color = Color("#efe7d8")) -> Label:
	var l := Label.new()
	l.text = txt
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", maxi(14, sz + 2))
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

static func _btn(screen: MegaWorldScreen, parent: Node, txt: String, bg: Color, brd: Color, cb: Callable, disabled: bool = false) -> Button:
	var b := Button.new()
	b.text = txt
	b.clip_text = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.disabled = disabled
	b.add_theme_font_size_override("font_size", 15 + screen.font_offset)
	screen._sbtn(b, bg, bg.lightened(0.14), brd, Color("#fff7e6"), 6)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

# ==============================================================================
# 1. BẢNG QUẢN LÝ TỈNH 12 TAB CHUYÊN SÂU
# ==============================================================================
static func build_province_12tab_panel(screen: MegaWorldScreen, body: VBoxContainer, pid: int) -> void:
	var sim := screen.sim
	var ps := sim.prov_sys
	var own := sim.prov_owner[pid]
	var is_mine := (own == sim.player_kingdom_idx)
	var k: Dictionary = sim.kingdoms[own]
	var pname := sim.get_province_name(pid)
	# Banner tranh minh họa địa hình tỉnh (Đề xuất Đồ họa v2.0!)
	var t_tex := screen._get_terrain_banner(sim.prov_terrain[pid])
	if t_tex:
		var ban := TextureRect.new()
		ban.texture = t_tex
		ban.custom_minimum_size = Vector2(0, 96)
		ban.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ban.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		body.add_child(ban)
	var ter_s: String = MegaSim.TERRAIN_LABELS[sim.prov_terrain[pid] % MegaSim.TERRAIN_LABELS.size()]
	var loc_s: String = MegaSim.LOCATION_LABELS[sim.prov_loc[pid] % MegaSim.LOCATION_LABELS.size()]
	var stg := ps.prov_unrest_stage[pid] if ps else 0

	screen.card_title.text = "%s (%s)" % [pname, loc_s]
	screen.card_subtitle.text = "%s · %s · Dân: %d" % [k["title"], ter_s, sim.prov_pop[pid]]

	# Sticky Header: Quốc kỳ + 4 chỉ số cốt lõi + Nút chuyển tỉnh lân cận & về Thủ đô
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	body.add_child(hdr)
	var coa_tr := TextureRect.new()
	coa_tr.texture = HeraldryGenerator.get_coat_of_arms(own, Color(k["color"]))
	coa_tr.custom_minimum_size = Vector2(36, 42)
	coa_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coa_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hdr.add_child(coa_tr)

	var hvb := VBoxContainer.new()
	hvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hvb)
	if ps:
		var sat_col := Color("#88e0a4") if ps.prov_satisfaction[pid] >= 60.0 else (Color("#f0c446") if ps.prov_satisfaction[pid] >= 40.0 else Color("#f06c64"))
		_lbl(hvb, "Hài lòng: %.0f/100 · Ổn định: %.0f · Trung thành: %.0f" % [ps.prov_satisfaction[pid], ps.prov_stability[pid], ps.prov_loyalty[pid]], 12, sat_col)
		_lbl(hvb, "Trạng thái: %s · Trí tuệ: %.0f · Văn hóa: %.0f" % [ProvinceDeepSys.UNREST_STAGE_LABELS[stg], ps.prov_edu[pid], ps.prov_culture_lvl[pid]], 12, Color("#d4c6a4"))

	var nav_hb := HBoxContainer.new()
	nav_hb.add_theme_constant_override("separation", 6)
	body.add_child(nav_hb)
	_btn(screen, nav_hb, "Về Thủ Đô", Color("#1e3044"), Color("#6ea4d4"), func():
		var cap := int(sim.kingdoms[sim.player_kingdom_idx]["capital_idx"])
		screen.map_view.focus_on_province(cap, 1.4)
	)
	var nbs: PackedInt32Array = sim.prov_neighbors[pid]
	if not nbs.is_empty():
		var next_nb := int(nbs[0])
		_btn(screen, nav_hb, "Lân cận: %s →" % sim.get_province_name(next_nb), Color("#262230"), Color("#8c7342"), func():
			screen.map_view.focus_on_province(next_nb, 1.4)
		)
	_btn(screen, nav_hb, "Hồ sơ %s" % k["name"], Color("#362614"), Color("#d4ad54"), func():
		screen._selected_kid = own
		screen._open_card("COUNTRY")
	)

	# Thanh 12 Tab (Lưới 3x4 gọn gàng, 100% không tràn viền!)
	var tgrid := GridContainer.new()
	tgrid.columns = 3
	tgrid.add_theme_constant_override("h_separation", 4)
	tgrid.add_theme_constant_override("v_separation", 4)
	body.add_child(tgrid)
	for ti in range(PROV_TABS.size()):
		var is_act := (ti == active_prov_tab)
		var tb := Button.new()
		tb.text = PROV_TABS[ti]
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.add_theme_font_size_override("font_size", 11)
		screen._sbtn(tb, Color("#3a2e16") if is_act else Color("#181620"), Color("#4d3e20"), Color("#f2d06b") if is_act else Color("#5c4d32"), Color("#fff8e0") if is_act else Color("#cfc2a6"), 3)
		var idx := ti
		tb.pressed.connect(func():
			active_prov_tab = idx
			screen._refresh_card()
		)
		tgrid.add_child(tb)

	if not ps:
		return

	# Nội dung từng Tab trong 12 Tab
	match active_prov_tab:
		0: _tab_overview(screen, body, pid, is_mine)
		1: _tab_population(screen, body, pid)
		2: _tab_economy(screen, body, pid, is_mine)
		3: _tab_investments(screen, body, pid, is_mine)
		4: _tab_buildings(screen, body, pid, is_mine)
		5: _tab_resources(screen, body, pid)
		6: _tab_military(screen, body, pid, is_mine)
		7: _tab_education(screen, body, pid, is_mine)
		8: _tab_culture(screen, body, pid, is_mine)
		9: _tab_politics_satisfaction(screen, body, pid, is_mine)
		10: _tab_trade(screen, body, pid)
		11: _tab_history(screen, body, pid)

static func _tab_overview(screen: MegaWorldScreen, body: VBoxContainer, pid: int, is_mine: bool) -> void:
	var sim := screen.sim
	var ps := sim.prov_sys
	var sp := ps.prov_spec[pid]
	var sp_lbl := String(ps.specializations[sp]["label"]) if sp < ps.specializations.size() else "Cân Bằng"
	var sp_desc := String(ps.specializations[sp]["desc"]) if sp < ps.specializations.size() else ""
	_lbl(body, "ĐỊNH HƯỚNG PHÁT TRIỂN: %s" % sp_lbl.to_upper(), 13, Color("#f2d06b"))
	_lbl(body, sp_desc, 12, Color("#d4c8ae"))
	_lbl(body, "Thịnh vượng: %.0f/100 · Mức sống: %.0f/100 · An ninh: %.0f/100 · Ven biển: %s" % [
		sim.prov_prosperity[pid], ps.prov_living_std[pid], ps.prov_security[pid], "Có (Đóng tàu/Hải thương)" if sim.prov_coastal[pid] == 1 else "Nội địa"
	], 12, Color("#c9bea6"))
	if is_mine:
		_lbl(body, "CHUYỂN ĐỔI CHUYÊN MÔN HÓA (60 Vàng — có điều kiện địa hình):", 12, Color("#f2d06b"))
		var g := GridContainer.new(); g.columns = 2
		g.add_theme_constant_override("h_separation", 4); g.add_theme_constant_override("v_separation", 4)
		body.add_child(g)
		for s in ps.specializations:
			var sid := int(s["id"])
			var sname := String(s["label"])
			_btn(screen, g, ("✓ " if sid == sp else "") + sname, Color("#243a2e") if sid == sp else Color("#1c1a24"), Color("#82cfa6") if sid == sp else Color("#6e5d3e"), func():
				var res := ps.set_specialization(sim, pid, sid)
				screen._toast(String(res.get("error", "Đã chuyển chuyên môn sang %s!" % sname)))
				screen._refresh_card()
			)

static func _tab_population(screen: MegaWorldScreen, body: VBoxContainer, pid: int) -> void:
	var bd := screen.sim.prov_sys.get_pop_breakdown(screen.sim, pid)
	_lbl(body, "CƠ CẤU DÂN CƯ & LỰC LƯỢNG LAO ĐỘNG", 13, Color("#f2d06b"))
	_lbl(body, "• Tổng dân số: %d · Trưởng thành: %d · Độ tuổi quân dịch: %d\n• Tổng lao động: %d · Mức sống: %.0f/100 · Nhu cầu lương: %d/th" % [
		bd["total"], bd["adult"], bd["eligible_mil"], bd["workforce"], float(bd["living_std"]), bd["food_need"]
	], 12, Color("#efe4c8"))
	_lbl(body, "PHÂN BỔ NGÀNH NGHỀ:\n• Nông nghiệp: %d\n• Công nghiệp & Khai khoáng: %d\n• Thương mại & Dịch vụ: %d\n• Hành chính: %d · Học giả: %d\n• Đang tại ngũ (từ tỉnh): %d · Dự bị: %d\n• Thất nghiệp: %d" % [
		bd["agri"], bd["ind"], bd["trade"], bd["admin"], bd["scholars"], bd["military"], bd["reserve"], bd["unemployed"]
	], 12, Color("#c8e6cf"))

static func _tab_economy(screen: MegaWorldScreen, body: VBoxContainer, pid: int, is_mine: bool) -> void:
	var sim := screen.sim
	var ps := sim.prov_sys
	var inc := int(float(sim.prov_pop[pid]) / 380.0 + float(sim.prov_market[pid]) * 8.0 + float(sim.prov_farm[pid]) * 6.0)
	var tax_names := ["Theo Quốc Gia", "Thuế Nhẹ (+Hài lòng)", "Thuế Chuẩn", "Thuế Cao (-Hài lòng)", "Thuế Hà Khắc"]
	var t_idx := ps.prov_tax_override[pid]
	_lbl(body, "KINH TẾ & THUẾ ĐỊA PHƯƠNG", 13, Color("#f2d06b"))
	_lbl(body, "• Ước tính thu ngân sách tỉnh: +%d Vàng/tháng\n• Chế độ thuế hiện tại: %s\n• Thịnh vượng: %.0f/100 · Mức sống: %.0f/100" % [
		inc, tax_names[t_idx % tax_names.size()], sim.prov_prosperity[pid], ps.prov_living_std[pid]
	], 12, Color("#efe4c8"))
	if is_mine:
		_lbl(body, "ĐIỀU CHỈNH THUẾ RIÊNG CHO TỈNH NÀY:", 12, Color("#f2d06b"))
		for ti in range(tax_names.size()):
			var idx := ti
			_btn(screen, body, ("● " if idx == t_idx else "○ ") + tax_names[ti], Color("#2b2618") if idx == t_idx else Color("#181620"), Color("#d4ad54"), func():
				ps.set_prov_tax_override(sim, pid, idx)
				screen._refresh_card()
			)

static func _tab_investments(screen: MegaWorldScreen, body: VBoxContainer, pid: int, is_mine: bool) -> void:
	var sim := screen.sim
	var ps := sim.prov_sys
	_lbl(body, "DỰ ÁN ĐẦU TƯ ĐANG THI CÔNG TẠI TỈNH", 13, Color("#f2d06b"))
	var has_any := false
	for inv in ps.active_investments:
		if int(inv["pid"]) != pid:
			continue
		has_any = true
		var done := int(inv["total_months"]) - int(inv["months_left"])
		var row := HBoxContainer.new(); body.add_child(row)
		_lbl(row, "%s (%d/%d tháng%s)" % [inv["label"], done, int(inv["total_months"]), " · TẠM DỪNG" if bool(inv["paused"]) else ""], 12, Color("#88e0a4"))
		var iid := int(inv["id"])
		if is_mine:
			_btn(screen, row, "Dừng/Chạy", Color("#263042"), Color("#78a8d9"), func():
				ps.toggle_pause_investment(iid); screen._refresh_card()
			)
			_btn(screen, row, "Hủy", Color("#4a1e1e"), Color("#d96a62"), func():
				ps.cancel_investment(sim, iid); screen._refresh_card()
			)
	if not has_any:
		_lbl(body, "Chưa có dự án đầu tư nào đang chạy tại tỉnh này.", 12, Color("#9e947e"))
	if is_mine:
		_lbl(body, "KHỞI CÔNG DỰ ÁN MỚI (10 Loại — Có Tiến Độ & Bảo Trì):", 12, Color("#f2d06b"))
		for d in ps.investment_defs:
			var did := String(d["id"])
			_btn(screen, body, "%s (%d Vàng · %d th) — %s" % [d["label"], int(d["cost"]), int(d["months"]), d["effect"]], Color("#1c2e24"), Color("#6db892"), func():
				var res := ps.start_investment(sim, pid, did)
				screen._toast(String(res.get("error", "Đã khởi công %s!" % d["label"])))
				screen._refresh_card()
			)

static func _tab_buildings(screen: MegaWorldScreen, body: VBoxContainer, pid: int, is_mine: bool) -> void:
	var sim := screen.sim
	var ins := sim.infra_sys
	_lbl(body, "KHÍ HẬU, NÔNG NGHIỆP & HẠ TẦNG TỈNH", 13, Color("#f2d06b"))
	if ins:
		var fb := ins.get_province_food_balance(sim, pid)
		_lbl(body, "• Khí hậu: %s · Độ màu mỡ: %d%% · Lượng mưa: %d%% · Thiên tai: %s\n• Lương thực: +%d / -%d (Hao hụt %d) · Kho tỉnh: %d · Phát triển: %.0f/100" % [
			InfraEnvSys.CLIMATE_LABELS[ins.prov_climate[pid]], ins.prov_fertility[pid], ins.prov_rainfall[pid],
			InfraEnvSys.DISASTER_LABELS[ins.prov_disaster[pid]], int(fb["prod"]), int(fb["cons"]), int(fb["loss"]),
			int(fb["stock"]), ins.get_province_development(sim, pid)
		], 12, Color("#d4e8c4"))
		if is_mine:
			_btn(screen, body, "Mở Kho Dự Trữ Cứu Trợ (+180 Lương · +8 Hài lòng)", Color("#2a3a1f"), Color("#98d878"), func():
				var r := ins.relief_open_granary(sim, pid)
				screen._toast(String(r.get("msg", r.get("error", "")))); screen._refresh_card()
			)
	_lbl(body, "DANH MỤC 24 CÔNG TRÌNH 6 NHÓM (Có Điều Kiện & Bảo Trì):", 13, Color("#f2d06b"))
	if ins:
		for bdef in ins.building_defs:
			var bid := String(bdef["id"])
			var cur := ins.get_building_level(sim, pid, bid)
			var chk := ins.can_build_catalog(sim, pid, bid)
			var ok := is_mine and bool(chk["ok"])
			var b := _btn(screen, body, "[%s] %s (Cấp %d/%d) · %dV/%dS" % [bdef["group"], bdef["label"], cur, int(bdef["max_lvl"]), int(chk.get("gold", bdef["gold"])), int(chk.get("iron", bdef["iron"]))], Color("#1c2e24") if ok else Color("#201c24"), Color("#7ec78f") if ok else Color("#5c5244"), func():
				var r := ins.build_catalog_building(sim, pid, bid)
				screen._toast(String(r.get("error", "Đã xây %s Cấp %d!" % [bdef["label"], int(r.get("level", cur + 1))])))
				screen._refresh_card()
			, not ok)
			b.tooltip_text = "%s\n%s" % [bdef["effect"], "" if ok else String(chk.get("error", ""))]

static func _tab_resources(screen: MegaWorldScreen, body: VBoxContainer, pid: int) -> void:
	var sim := screen.sim
	var ridx := MegaMapView.get_province_resource_idx(sim.prov_terrain[pid], sim.prov_loc[pid], pid)
	var rname := String(MegaMapView.RESOURCE_NAMES[ridx])
	_lbl(body, "TÀI NGUYÊN & SẢN XUẤT ĐỊA PHƯƠNG", 13, Color("#f2d06b"))
	_lbl(body, "• Tài nguyên chủ lực: %s\n• Địa hình: %s\n• Sản lượng Lương thực ước tính: +%d/th\n• Sản lượng Sắt/Khoáng sản: +%d/th" % [
		rname, MegaSim.TERRAIN_LABELS[sim.prov_terrain[pid] % MegaSim.TERRAIN_LABELS.size()],
		14 + sim.prov_farm[pid] * 12, (6 if sim.prov_terrain[pid] in [2, 5] else 2) + (8 if sim.prov_loc[pid] == 7 else 0)
	], 13, Color("#efe4c8"))

static func _tab_military(screen: MegaWorldScreen, body: VBoxContainer, pid: int, is_mine: bool) -> void:
	var sim := screen.sim
	var ps := sim.prov_sys
	var ms := sim.mil_sys
	var lim := ps.get_recruitment_limits(sim, pid, active_recruit_method)
	_lbl(body, "QUÂN SỰ & GIỚI HẠN TUYỂN QUÂN TỈNH", 13, Color("#f2d06b"))
	_lbl(body, "• Đang tại ngũ từ tỉnh này: %d / %d (Trần %.0f%% dân đủ tuổi)\n• Giới hạn chu kỳ tháng này: %d lính (Được phép: %d)\n• Quân dự bị địa phương: %d · Pháo đài: Cấp %d" % [
		int(lim["active"]), int(lim["max_active"]), ps.max_active_origin_ratio * 100.0,
		int(lim["monthly_cap"]), int(lim["allowed_now"]), ps.prov_reserve_pool[pid], sim.prov_fort[pid]
	], 12, Color("#efe4c8"))
	if String(lim["blocked_reason"]) != "":
		_lbl(body, "⚠ %s" % lim["blocked_reason"], 12, Color("#f27970"))
	if is_mine and ms:
		_lbl(body, "HÌNH THỨC TUYỂN QUÂN:", 12, Color("#f2d06b"))
		var mhb := GridContainer.new(); mhb.columns = 2; body.add_child(mhb)
		for mk in ["volunteer", "conscript", "special", "emergency"]:
			var mdef: Dictionary = ps.recruit_methods.get(mk, {"label": mk})
			var mkey: String = String(mk)
			_btn(screen, mhb, String(mdef["label"]), Color("#3a2c14") if mk == active_recruit_method else Color("#181620"), Color("#d4ad54"), func():
				active_recruit_method = mkey; screen._refresh_card()
			)
		_lbl(body, "CHỌN BINH CHỦNG (19 Loại — Công nghệ Cấp %d):" % sim.k_tech_level[sim.player_kingdom_idx], 12, Color("#f2d06b"))
		for u in ms.unit_types:
			var uid := String(u["id"])
			var chk := ms.can_recruit_unit(sim, sim.player_kingdom_idx, pid, uid, active_recruit_method)
			var ok := bool(chk["ok"])
			var tag := "%s [%s · CN%d · %dV/%dS/%dl]" % [u["label"], u["branch"], int(u["tech"]), int(u["gold"]), int(u["iron"]), int(u["mp"])]
			var b := _btn(screen, body, tag, Color("#1f3a2a") if ok else Color("#241e22"), Color("#7ec78f") if ok else Color("#5e4d4d"), func():
				var res := ms.recruit_unit(sim, sim.player_kingdom_idx, pid, uid, active_recruit_method)
				screen._toast(String(res.get("error", "Đã tuyển %s tại %s!" % [u["label"], sim.get_province_name(pid)])))
				screen._refresh_card()
			, not ok)
			b.tooltip_text = "%s\n%s" % [u["role"], "" if ok else String(chk.get("error", ""))]

static func _tab_education(screen: MegaWorldScreen, body: VBoxContainer, pid: int, is_mine: bool) -> void:
	var ps := screen.sim.prov_sys
	_lbl(body, "TRÍ TUỆ, GIÁO DỤC & LAN TRUYỀN TRI THỨC", 13, Color("#f2d06b"))
	_lbl(body, "• Chỉ số Trí Tuệ tỉnh: %.1f / 100\n• Trường Học: Cấp %d · Thư Viện: Cấp %d · Học Viện: Cấp %d\n• Tác động: +%.1f%% Năng suất lao động & Tăng tốc Nghiên cứu quốc gia." % [
		ps.prov_edu[pid], ps.prov_school[pid], ps.prov_library[pid], ps.prov_academy[pid], ps.prov_edu[pid] * 0.25
	], 12, Color("#c8e2f5"))
	if is_mine:
		_btn(screen, body, "Đầu tư Trường Học & Thư Viện (170 Vàng · 8 tháng)", Color("#1e3044"), Color("#78a8d9"), func():
			var res := ps.start_investment(screen.sim, pid, "edu")
			screen._toast(String(res.get("error", "Đã khởi công Trường Học & Thư Viện!")))
			screen._refresh_card()
		)
		_btn(screen, body, "Xây Viện Nghiên Cứu (240 Vàng · 12 tháng)", Color("#2a2244"), Color("#a688e0"), func():
			var res := ps.start_investment(screen.sim, pid, "research")
			screen._toast(String(res.get("error", "Đã khởi công Viện Nghiên Cứu!")))
			screen._refresh_card()
		)

static func _tab_culture(screen: MegaWorldScreen, body: VBoxContainer, pid: int, is_mine: bool) -> void:
	var sim := screen.sim
	var ps := sim.prov_sys
	_lbl(body, "VĂN HÓA & TỔ CHỨC LỄ HỘI (Có Hồi Chiêu & Điều Kiện)", 13, Color("#f2d06b"))
	_lbl(body, "• Mức phát triển Văn hóa: %.0f/100 · Hồi chiêu lễ hội: %s" % [
		ps.prov_culture_lvl[pid], "Sẵn sàng" if sim.turn >= ps.prov_festival_cd[pid] else ("Còn %d tháng" % (ps.prov_festival_cd[pid] - sim.turn))
	], 12, Color("#efe4c8"))
	if is_mine:
		for f in ps.festival_defs:
			var fid := String(f["id"])
			_btn(screen, body, "%s (%d Vàng · +%.0f Hài lòng · Hồi %d th)" % [f["label"], int(f["cost"]), float(f["sat"]), int(f["cd_months"])], Color("#382618"), Color("#e0b254"), func():
				var res := ps.host_festival(sim, pid, fid)
				screen._toast(String(res.get("msg", res.get("error", ""))))
				screen._refresh_card()
			)

static func _tab_politics_satisfaction(screen: MegaWorldScreen, body: VBoxContainer, pid: int, is_mine: bool) -> void:
	var sim := screen.sim
	var ps := sim.prov_sys
	_lbl(body, "PHÂN TÍCH LÒNG DÂN & BẤT ỔN 5 CẤP", 13, Color("#f2d06b"))
	_lbl(body, "• Hài lòng: %.0f · Ổn định: %.0f · Trung thành: %.0f · An ninh: %.0f · Bất ổn: %.0f" % [
		ps.prov_satisfaction[pid], ps.prov_stability[pid], ps.prov_loyalty[pid], ps.prov_security[pid], sim.prov_unrest[pid]
	], 12, Color("#efe4c8"))
	_lbl(body, "NGUYÊN NHÂN BIẾN ĐỘNG HÀI LÒNG:", 12, Color("#d4ad54"))
	for it in ps.get_satisfaction_breakdown(sim, pid):
		var v := float(it["val"])
		_lbl(body, "  %s: %+.1f" % [it["label"], v], 12, Color("#88e0a4") if v >= 0.0 else Color("#f27970"))

	# Thống đốc địa phương
	var gcid := ps.prov_governor_cid[pid]
	if gcid >= 0 and sim.dyn_sys and gcid < sim.dyn_sys.char_count and sim.dyn_sys.c_alive[gcid] == 1:
		var gbtn := _btn(screen, body, "Thống đốc: %s (Xem Hồ Sơ)" % sim.dyn_sys.c_name[gcid], Color("#222638"), Color("#9cb6e0"), func():
			show_character_profile_modal(screen, gcid)
		)
		gbtn.icon = sim.dyn_sys.get_avatar_for_char(sim, gcid)
	elif is_mine and sim.dyn_sys:
		_btn(screen, body, "Bổ nhiệm Thống đốc mới cho tỉnh", Color("#1e3044"), Color("#78a8d9"), func():
			var offs := sim.dyn_sys.get_kingdom_officers(sim.player_kingdom_idx)
			if not offs.is_empty():
				ps.assign_governor(sim, pid, int(offs[pid % offs.size()]))
				screen._refresh_card()
		)
	if is_mine:
		_lbl(body, "CHÍNH SÁCH RIÊNG CỦA TỈNH:", 12, Color("#f2d06b"))
		var pols := ["Khuyến Nông", "Học Bổng Địa Phương", "Miễn Thuế Thương Hội", "Trợ Cấp An Sinh (-2V/th)", "Mở Rộng Tự Trị"]
		for bi in range(pols.size()):
			var on := (ps.prov_policy_flags[pid] & (1 << bi)) != 0
			var bidx := bi
			_btn(screen, body, ("%s " % ["[BẬT]" if on else "[TẮT]"]) + pols[bi], Color("#1e3828") if on else Color("#181620"), Color("#82cfa6") if on else Color("#6e5d3e"), func():
				ps.toggle_prov_policy(sim, pid, bidx); screen._refresh_card()
			)

static func _tab_trade(screen: MegaWorldScreen, body: VBoxContainer, pid: int) -> void:
	var sim := screen.sim
	_lbl(body, "THƯƠNG MẠI & HẠ TẦNG GIAO THƯƠNG", 13, Color("#f2d06b"))
	_lbl(body, "• Thương Điểm: Cấp %d/5 · Láng giềng bộ: %d · Hải tuyến: %d\n• Lợi thế cảng biển: %s" % [
		sim.prov_market[pid], (sim.prov_neighbors[pid] as PackedInt32Array).size(), (sim.prov_sea[pid] as PackedInt32Array).size(),
		"Tỉnh duyên hải (thông thương quốc tế)" if sim.prov_coastal[pid] == 1 else "Nội địa"
	], 12, Color("#efe4c8"))

static func _tab_history(screen: MegaWorldScreen, body: VBoxContainer, pid: int) -> void:
	var ps := screen.sim.prov_sys
	_lbl(body, "BIÊN NIÊN SỬ RIÊNG CỦA TỈNH %s" % screen.sim.get_province_name(pid).to_upper(), 13, Color("#f2d06b"))
	var arr: Array = ps.prov_history.get(pid, [])
	if arr.is_empty():
		_lbl(body, "Năm 1000: Vùng đất %s trực thuộc %s." % [screen.sim.get_province_name(pid), screen.sim.kingdoms[screen.sim.prov_owner[pid]]["title"]], 12, Color("#d4c8ae"))
	else:
		for line in arr:
			_lbl(body, "• " + String(line), 12, Color("#e8dec6"))

# ==============================================================================
# 2. BẢNG SO SÁNH TOÀN BỘ TỈNH & LỆNH HÀNG LOẠT TOÀN VƯƠNG QUỐC
# ==============================================================================
static func build_kingdom_provinces_panel(screen: MegaWorldScreen, body: VBoxContainer) -> void:
	var sim := screen.sim
	var ps := sim.prov_sys
	var pk := sim.player_kingdom_idx
	screen.card_title.text = "Quản Lý Toàn Bộ Tỉnh (%d Tỉnh)" % sim.k_prov_count[pk]
	screen.card_subtitle.text = "So sánh · Sắp xếp · Nhấn vào tỉnh để di chuyển Camera"

	var shb := HBoxContainer.new(); body.add_child(shb)
	for spec in [["pop", "Dân số"], ["sat", "Hài lòng"], ["unrest", "Bất ổn"], ["edu", "Trí tuệ"]]:
		var sk: String = spec[0]
		_btn(screen, shb, spec[1], Color("#3a2c14") if prov_sort_key == sk else Color("#181620"), Color("#d4ad54"), func():
			prov_sort_key = sk; screen._refresh_card()
		)
	if ps:
		var bhb := HBoxContainer.new(); body.add_child(bhb)
		_btn(screen, bhb, "Đầu tư Nông nghiệp (5 tỉnh)", Color("#1f3a28"), Color("#7ec78f"), func():
			var r := ps.batch_invest_kingdom(sim, pk, "agri", 5)
			screen._toast("Đã khởi công Nông nghiệp tại %d tỉnh!" % int(r["count"]))
			screen._refresh_card()
		)
		_btn(screen, bhb, "Đầu tư Giáo dục (5 tỉnh)", Color("#1e3044"), Color("#78a8d9"), func():
			var r := ps.batch_invest_kingdom(sim, pk, "edu", 5)
			screen._toast("Đã khởi công Giáo dục tại %d tỉnh!" % int(r["count"]))
			screen._refresh_card()
		)

	var pids: Array[int] = []
	for pid in range(1, sim.province_count + 1):
		if sim.prov_owner[pid] == pk:
			pids.append(pid)
	pids.sort_custom(func(a: int, b: int) -> bool:
		if prov_sort_key == "sat" and ps: return ps.prov_satisfaction[a] > ps.prov_satisfaction[b]
		if prov_sort_key == "unrest": return sim.prov_unrest[a] > sim.prov_unrest[b]
		if prov_sort_key == "edu" and ps: return ps.prov_edu[a] > ps.prov_edu[b]
		return sim.prov_pop[a] > sim.prov_pop[b]
	)
	for i in range(mini(pids.size(), 45)):
		var pid := pids[i]
		var sat := ps.prov_satisfaction[pid] if ps else 65.0
		var edu := ps.prov_edu[pid] if ps else 20.0
		_btn(screen, body, "%s · Dân %d · HL %.0f · BÔ %.0f · TT %.0f" % [sim.get_province_name(pid), sim.prov_pop[pid], sat, sim.prov_unrest[pid], edu], Color("#191822"), Color("#6e5d3e"), func():
			screen.map_view.focus_on_province(pid, 1.8)
		)

# ==============================================================================
# 3. HỒ SƠ NHÂN VẬT CHI TIẾT (AVATAR 2D LỚN, TIỂU SỬ, GIA ĐÌNH, KÝ ỨC)
# ==============================================================================
static func show_character_profile_modal(screen: MegaWorldScreen, cid: int) -> void:
	var sim := screen.sim
	if not sim.dyn_sys:
		return
	var prof := sim.dyn_sys.get_character_profile(sim, cid)
	if prof.is_empty():
		return
	for ch in screen.modal_vb.get_children():
		ch.queue_free()

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	screen.modal_vb.add_child(top)

	var av := TextureRect.new()
	av.texture = sim.dyn_sys.get_avatar_for_char(sim, cid)
	av.custom_minimum_size = Vector2(96, 96)
	av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top.add_child(av)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(info)
	var t := _lbl(info, "%s — %s" % [prof["name"], prof["role"]], 20, Color("#fae8bc"))
	screen._title(t, 20)
	var status_s := "Còn sống (%d tuổi · Sinh năm %d)" % [int(prof["age"]), int(prof["birth_year"])] if bool(prof["alive"]) else "Đã qua đời (%d–%d)" % [int(prof["birth_year"]), int(prof["death_year"])]
	_lbl(info, "%s · %s\n%s · Uy tín: %.0f/100" % [prof["kingdom_title"], prof["dynasty"], status_s, float(prof["prestige"])], 13, Color("#d4c6a4"))
	var st: Array = prof["stats"]
	_lbl(info, "Xuất thân: %s · Quê quán: %s\nTính cách: %s · Tham vọng: %s · Quản trị %d | Quân sự %d | Ngoại giao %d | Mưu lược %d" % [
		prof.get("background", "Quý Tộc"), prof.get("origin_place", "Kinh Đô"),
		prof["trait"], prof["ambition"], int(st[0]), int(st[1]), int(st[2]), int(st[3])
	], 13, Color("#98d8b4"))
	if int(prof["reign_start"]) >= 0:
		var re := "Hiện tại" if int(prof["reign_end"]) < 0 else ("Năm %d" % int(prof["reign_end"]))
		_lbl(info, "Thời gian trị vì: Năm %d → %s" % [int(prof["reign_start"]), re], 13, Color("#ffe066"))

	# Mạng lưới Quan hệ Nhân vật (Bạn thân, Đối thủ, Người yêu, Kẻ thù, Món nợ ân tình) với Avatar 2D!
	if sim.rel_sys:
		var rels := sim.rel_sys.get_character_relations(cid, 5)
		if not rels.is_empty():
			_lbl(screen.modal_vb, "MẠNG LƯỚI QUAN HỆ (%d):" % rels.size(), 13, Color("#f2d06b"))
			for r in rels:
				var ocid := int(r["other_cid"])
				if ocid >= 0 and ocid < sim.dyn_sys.char_count:
					var t_arr: Array[String] = []
					for tg in r["tags"]:
						t_arr.append(String(CharacterRelationshipSys.TAG_LABELS.get(String(tg), String(tg))))
					var hist_arr: Array = r["history"]
					var why := (" · " + String(hist_arr[0])) if not hist_arr.is_empty() else ""
					var rb := _btn(screen, screen.modal_vb, "%s [%s · %+.0f]%s" % [sim.dyn_sys.c_name[ocid], ", ".join(t_arr), float(r["affinity"]), why], Color("#1a1c28"), Color("#7c6a46"), func():
						show_character_profile_modal(screen, ocid)
					)
					rb.icon = sim.dyn_sys.get_avatar_for_char(sim, ocid)
					rb.add_theme_constant_override("icon_max_width", 32)

	_lbl(screen.modal_vb, "LỊCH SỬ CÁ NHÂN & KÝ ỨC:", 13, Color("#f2d06b"))
	var mems: Array = prof["memories"]
	if mems.is_empty():
		_lbl(screen.modal_vb, "• Chưa có ghi chép biến cố đặc biệt.", 12, Color("#a89f8c"))
	else:
		for m in mems:
			_lbl(screen.modal_vb, "• " + String(m), 12, Color("#efe4c8"))

	_btn(screen, screen.modal_vb, "Đóng Hồ Sơ", Color("#3a2414"), Color("#d4ad54"), func():
		screen.modal_overlay.visible = false
	)
	screen.modal_overlay.visible = true

# ==============================================================================
# 4. MARKET & TRADE CENTER (SYS 03 + SYS 04 + SYS 01 AUTO-MANAGE)
# ==============================================================================
static func build_market_trade_panel(screen: MegaWorldScreen, body: VBoxContainer) -> void:
	var sim := screen.sim
	var ins := sim.infra_sys
	var pk := sim.player_kingdom_idx
	screen.card_title.text = "Thị Trường 13 Hàng Hóa & Giao Thương"
	screen.card_subtitle.text = "Cung-Cầu thực tế · Biến động giá 12 tháng · Cứu trợ Lương thực"
	if not ins:
		return
	var ahb := HBoxContainer.new(); body.add_child(ahb)
	_btn(screen, ahb, "Nhập Khẩu Khẩn Cấp (+300 Lương)", Color("#2a3a1f"), Color("#98d878"), func():
		var r := ins.relief_emergency_import(sim, pk)
		screen._toast(String(r.get("msg", r.get("error", "")))); screen._refresh_card()
	)
	var am_labels := ["Thủ công", "Tự cân bằng Lương", "Tự phát triển Tỉnh"]
	var cur_am := ins.k_auto_manage[pk]
	_btn(screen, ahb, "Tự Động: " + am_labels[cur_am % 3], Color("#1e3044"), Color("#78a8d9"), func():
		ins.k_auto_manage[pk] = (ins.k_auto_manage[pk] + 1) % 3
		screen._toast("Chế độ quản lý vùng: " + am_labels[ins.k_auto_manage[pk]])
		screen._refresh_card()
	)
	_lbl(body, "BẢNG GIÁ 13 NHÓM HÀNG HÓA (Giá · Cung/Cầu · Xu hướng):", 13, Color("#f2d06b"))
	for i in range(ins.good_defs.size()):
		var gd: Dictionary = ins.good_defs[i]
		var px := ins.good_prices[i]
		var bp := float(gd["base_price"])
		var diff_pct := ((px - bp) / maxf(1.0, bp)) * 100.0
		var hist: Array = ins.price_history[i] if i < ins.price_history.size() else [px]
		var col := Color("#88e0a4") if diff_pct <= 5.0 else (Color("#f0c446") if diff_pct <= 25.0 else Color("#f27970"))
		_lbl(body, "• %s: %.1f Vàng (%+.0f%%) · Cung %.0f / Cầu %.0f · %d tháng dữ liệu" % [
			gd["label"], px, diff_pct, ins.good_supply[i], ins.good_demand[i], hist.size()
		], 12, col)

# ==============================================================================
# 5. HỘI ĐỒNG CỐ VẤN, GIA TỘC QUÝ TỘC, 5 NHÓM LUẬT & CẢNH BÁO KHỦNG HOẢNG (PHASE 2)
# ==============================================================================
static func build_council_laws_crisis_panel(screen: MegaWorldScreen, body: VBoxContainer) -> void:
	var sim := screen.sim
	var ls := sim.law_sys
	var pk := sim.player_kingdom_idx
	screen.card_title.text = "Luật Pháp, Gia Tộc & Cảnh Báo Sớm"
	screen.card_subtitle.text = "Hội đồng Bỏ phiếu · 4 Gia tộc Quý tộc · 7 Tầng lớp · %d Thông báo chưa đọc" % (ls.get_unread_count() if ls else 0)
	if not ls:
		return

	_lbl(body, "ĐỀ XUẤT THỰC TẾ TỪ HỘI ĐỒNG CỐ VẤN:", 13, Color("#f2d06b"))
	for prop in ls.get_data_driven_advisor_proposals(sim, pk):
		_lbl(body, "• [%s] %s → %s" % [prop["advisor"], prop["issue"], prop["advice"]], 12, Color("#efe4c8"))

	if not ls.active_warnings.is_empty():
		_lbl(body, "⚠ CẢNH BÁO SỚM KHỦNG HOẢNG (%d):" % ls.active_warnings.size(), 13, Color("#f27970"))
		for w in ls.active_warnings:
			_lbl(body, "• [%s] %s — %s (%s)" % [w["sev"], w["title"], w["cause"], w["advice"]], 12, Color("#ffaca6"))

	_lbl(body, "4 GIA TỘC QUÝ TỘC TRONG NƯỚC:", 13, Color("#f2d06b"))
	var hs := ls.get_houses(sim, pk)
	for hi in range(hs.size()):
		var h: Dictionary = hs[hi]
		var idx := hi
		_btn(screen, body, "%s · TT %.0f · AH %.0f%% · %d Đất (80V)" % [
			h["name"], float(h["loyalty"]), float(h["influence"]), int(h["estates"])
		], Color("#261d24"), Color("#c98a5e"), func():
			var r := ls.negotiate_house(sim, pk, idx)
			screen._toast(String(r["msg"])); screen._refresh_card()
		)

	# v2.6: TIẾN TRÌNH LẬP PHÁP 3 GIAI ĐOẠN (VICTORIA 3 STYLE: DỰ THẢO -> TRANH LUẬN -> NGỰ PHÊ)
	for ar in ls.active_reforms:
		if int(ar["kid"]) != pk:
			continue
		var stg := int(ar.get("stage", 1))
		var stg_names: PackedStringArray = ["Dự Thảo", "Tranh Luận", "Ngự Phê"]
		var stg_lbl: String = stg_names[clampi(stg - 1, 0, 2)]
		_lbl(body, "⚖ ĐANG LẬP PHÁP: %s — Giai đoạn %d/3 (%s) · Thông qua %d%% | Tranh luận %d%% | Cản trở %d%% (%d/3)" % [
			String(ar["label"]), stg, stg_lbl, int(ar.get("pass_pct", 50)), int(ar.get("debate_pct", 30)), int(ar.get("stall_pct", 20)), int(ar.get("stalls", 0))
		], 12, Color("#f2d06b"))
		var deb: Dictionary = ar.get("pending_debate", {})
		if not deb.is_empty():
			_lbl(body, "  ↳ %s: %s" % [String(deb["title"]), String(deb["desc"])], 11, Color("#ffcf70"))
			var g_idx := int(ar["group_idx"])
			_btn(screen, body, "Nhượng bộ 60 Vàng (+18% Thông qua & lên Giai đoạn)", Color("#2e2414"), Color("#d4ad54"), func():
				var r := ls.resolve_law_debate(sim, pk, g_idx, "concede")
				screen._toast(String(r["msg"])); screen._refresh_card()
			)
			_btn(screen, body, "Dùng Uy quyền Nhà Vua (-6 Chính danh · Ép lên Giai đoạn)", Color("#3d1c1c"), Color("#f27970"), func():
				var r := ls.resolve_law_debate(sim, pk, g_idx, "decree")
				screen._toast(String(r["msg"])); screen._refresh_card()
			)
			_btn(screen, body, "Tiếp tục Thương thuyết Triều đình (+10% Thông qua)", Color("#1b2b3d"), Color("#78a8d9"), func():
				var r := ls.resolve_law_debate(sim, pk, g_idx, "talk")
				screen._toast(String(r["msg"])); screen._refresh_card()
			)

	_lbl(body, "5 NHÓM LUẬT & CẢI CÁCH CHÍNH TRỊ (Lập Pháp 3 Giai Đoạn):", 13, Color("#f2d06b"))
	var cur_l: Array = ls.k_laws.get(pk, [0, 0, 0, 0, 0])
	for gi in range(ls.law_groups.size()):
		var grp: Dictionary = ls.law_groups[gi]
		_lbl(body, "▸ " + String(grp["label"]), 12, Color("#d4ad54"))
		var opts: Array = grp["options"]
		for oi in range(opts.size()):
			var opt: Dictionary = opts[oi]
			var active := (int(cur_l[gi]) == oi)
			var g_i := gi; var o_i := oi
			_btn(screen, body, ("%s %s (%dV · %d th)" % ["✓" if active else "○", opt["label"], int(opt["cost"]), int(opt["months"])]), Color("#223a2c") if active else Color("#181620"), Color("#82cfa6") if active else Color("#6e5d3e"), func():
				var r := ls.propose_law_reform(sim, pk, g_i, o_i)
				screen._toast(String(r["msg"])); screen._refresh_card()
			)

	_lbl(body, "7 TẦNG LỚP XÃ HỘI:", 13, Color("#f2d06b"))
	var cls_s := ""
	for sc in ls.get_social_classes_status(sim, pk):
		cls_s += "%s: %.0f  ·  " % [sc["name"], float(sc["sat"])]
	_lbl(body, cls_s, 12, Color("#c8e6cf"))

	_lbl(body, "TRUNG TÂM THÔNG BÁO (%d chưa đọc):" % ls.get_unread_count(), 13, Color("#f2d06b"))
	_btn(screen, body, "Đánh dấu tất cả đã đọc", Color("#1e3044"), Color("#78a8d9"), func():
		ls.mark_all_notifications_read(); screen._refresh_card()
	)
	for i in range(mini(6, ls.notifications.size())):
		var nf: Dictionary = ls.notifications[i]
		_lbl(body, "%s [%s] %s: %s" % ["●" if not bool(nf["read"]) else "○", nf["cat"], nf["date"], nf["text"]], 11, Color("#fff3d4") if not bool(nf["read"]) else Color("#8f8776"))

# ==============================================================================
# 6. HỌC THUYẾT QUÂN SỰ & KHỐI QUYỀN LỰC LIÊN MINH (PHASE 3)
# ==============================================================================
static func build_doctrine_blocs_panel(screen: MegaWorldScreen, body: VBoxContainer) -> void:
	var sim := screen.sim
	var bs := sim.bloc_sys
	var pk := sim.player_kingdom_idx
	screen.card_title.text = "Học Thuyết Quân Sự & Khối Quyền Lực"
	screen.card_subtitle.text = "8 Học thuyết (Hồi chiêu 36 th) · Hiệp ước có thời hạn · Liên minh đa quốc gia"
	if not bs:
		return
	var cur_d := bs.k_doctrine[pk]
	_lbl(body, "8 HỌC THUYẾT QUÂN SỰ (Phòng thủ Thủ đô: %.0f điểm):" % bs.get_province_defense_rating(sim, int(sim.kingdoms[pk]["capital_idx"])), 13, Color("#f2d06b"))
	for d in bs.doctrines:
		var did := int(d["id"])
		var act := (did == cur_d)
		_btn(screen, body, ("%s %s (%dV) — %s" % ["★" if act else "○", d["label"], int(d["cost"]), d["desc"]]), Color("#2e2614") if act else Color("#181620"), Color("#f2d06b") if act else Color("#6e5d3e"), func():
			var r := bs.change_doctrine(sim, pk, did)
			screen._toast(String(r["msg"])); screen._refresh_card()
		)
	_lbl(body, "KHỐI QUYỀN LỰC & LIÊN MINH ĐA QUỐC GIA (%d khối):" % bs.power_blocs.size(), 13, Color("#f2d06b"))
	_btn(screen, body, "+ Sáng Lập Liên Minh Vương Quốc Mới", Color("#1f3a2a"), Color("#82cfa6"), func():
		var r := bs.create_bloc(sim, pk, "Liên Minh " + String(sim.kingdoms[pk]["name"]), "DEFENSE", [pk])
		screen._toast(String(r["msg"])); screen._refresh_card()
	)
	for bl in bs.power_blocs:
		var m_names: Array[String] = []
		for mk in (bl["members"] as Array):
			if int(mk) < sim.kingdoms.size():
				m_names.append(String(sim.kingdoms[int(mk)]["name"]))
		_lbl(body, "• %s [%s] · %d thành viên: %s" % [bl["name"], bl["type"], m_names.size(), ", ".join(m_names)], 12, Color("#efe4c8"))

# ==============================================================================
# 7. KHÁM PHÁ THẾ GIỚI, LỊCH SỬ CẤU TRÚC & MỤC TIÊU CHIẾN THẮNG (PHASE 4)
# ==============================================================================
static func build_exploration_history_obj_panel(screen: MegaWorldScreen, body: VBoxContainer) -> void:
	var sim := screen.sim
	var hs := sim.hist_sys
	var pk := sim.player_kingdom_idx
	screen.card_title.text = "Khám Phá, Lịch Sử & Mục Tiêu Dài Hạn"
	screen.card_subtitle.text = "5 Loại Đoàn Thám Hiểm · Biên Niên Sử Cấu Trúc · Đa Điều Kiện Thắng + Sandbox"
	if not hs:
		return
	_lbl(body, "5 LOẠI ĐOÀN THÁM HIỂM (Mở Khóa Lục Địa & Di Tích):", 13, Color("#f2d06b"))
	for ed in hs.expedition_defs:
		var eid := String(ed["id"])
		_btn(screen, body, "%s (%dV · %d ngày) — %s" % [ed["label"], int(ed["cost"]), int(ed["days"]), ed["desc"]], Color("#1e3044"), Color("#78a8d9"), func():
			var r := hs.launch_expedition(sim, pk, eid)
			screen._toast(String(r["msg"])); screen._refresh_card()
		)
	_lbl(body, "4 ĐƯỜNG CHIẾN THẮNG (Vẫn Chơi Sandbox Vô Thời Hạn):", 13, Color("#f2d06b"))
	for vp in hs.evaluate_victory_progress(sim, pk):
		var col := Color("#88e0a4") if bool(vp["done"]) else Color("#efe4c8")
		_lbl(body, "• %s: %d / %d (%s)" % [vp["label"], int(vp["cur"]), int(vp["target"]), vp["desc"]], 12, col)
	_lbl(body, "LỊCH SỬ THẾ GIỚI CẤU TRÚC (%d bản ghi):" % hs.history_events.size(), 13, Color("#f2d06b"))
	for i in range(mini(10, hs.history_events.size())):
		var he: Dictionary = hs.history_events[i]
		_lbl(body, "• Năm %d [%s] %s: %s" % [int(he["year"]), he["cat"], he["title"], he["result"]], 11, Color("#d4c8ae"))

# ==============================================================================
# 8. BỘ MÁY CHÍNH QUYỀN 9 BỘ TRƯỞNG, HỌP HỘI ĐỒNG, NGÂN SÁCH 9 MỤC & TÌNH BÁO
# ==============================================================================
static func build_gov_cabinet_panel(screen: MegaWorldScreen, body: VBoxContainer) -> void:
	var sim := screen.sim
	var gs := sim.gov_sys
	if not gs:
		return
	screen.card_title.text = "Chính Quyền Trung Ương & Hội Đồng"
	var pk := sim.player_kingdom_idx
	screen.card_subtitle.text = "9 Bộ Trưởng · 12 Luật · Tòa Án · 13 Tầng Lớp · Hoàng Cung%s" % (" · ⚠ PHÁ SẢN!" if gs.is_bankrupt else "")

	var gtab := int(screen.get_meta("gov_hub_tab", 0))
	var tnames := ["Nội Các", "Hội Đồng", "Ngân Sách", "Luật & Tòa", "13 Tầng Lớp", "Hoàng Cung", "Thể Chế"]
	var tgrid := GridContainer.new(); tgrid.columns = 3; body.add_child(tgrid)
	for ti in range(tnames.size()):
		var t_idx := ti
		var act := (gtab == ti)
		_btn(screen, tgrid, tnames[ti], Color("#322714") if act else Color("#16151e"), Color("#f2d06b") if act else Color("#66563b"), func():
			screen.set_meta("gov_hub_tab", t_idx); screen._refresh_card()
		)

	match gtab:
		0: # NỘI CÁC 9 BỘ TRƯỞNG (Avatar 2D + Quan điểm + Rủi ro + Thưởng / Kỷ luật / Luân chuyển / Đổi)
			if sim.law_sys:
				var chains := sim.law_sys.get_cascading_crisis_chains(sim, pk)
				if not chains.is_empty():
					_lbl(body, "⚠ CHUỖI KHỦNG HOẢNG LIÊN NGÀNH:", 12, Color("#f27970"))
					for ch in chains:
						_lbl(body, "• [%d/%d] %s" % [int(ch["stage"]), int(ch["max_stage"]), ch["name"]], 11, Color("#ffb0a8"))
			_lbl(body, "BỘ MÁY 9 BỘ TRƯỞNG TRUNG ƯƠNG:", 13, Color("#f2d06b"))
			for i in range(gs.cabinet.size()):
				var c: Dictionary = gs.cabinet[i]
				var cid := int(c["cid"])
				var cname := sim.dyn_sys.c_name[cid] if (sim.dyn_sys and cid >= 0) else "Trống"
				var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 4); body.add_child(row)
				if sim.dyn_sys and cid >= 0:
					var av := TextureRect.new()
					av.texture = sim.dyn_sys.get_avatar_for_char(sim, cid)
					av.custom_minimum_size = Vector2(32, 32)
					av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					row.add_child(av)
				var lb := _lbl(row, "%s: %s\n%s · Hiệu suất %.0f%% · Rủi ro %.0f%%" % [c["title"], cname, c.get("stance", "Cải Cách"), float(c["performance"]), float(c.get("mistake_risk", 10.0))], 11, Color("#efe4c8"))
				lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var idx := i
				_btn(screen, row, "Thưởng", Color("#1f3a28"), Color("#7ec78f"), func():
					screen._toast(String(gs.promote_minister(sim, idx)["msg"])); screen._refresh_card()
				)
				_btn(screen, row, "Phạt", Color("#4a261e"), Color("#d9826c"), func():
					screen._toast(String(gs.discipline_minister(sim, idx)["msg"])); screen._refresh_card()
				)
				_btn(screen, row, "Chuyển", Color("#2a2238"), Color("#b895e0"), func():
					screen._toast(String(gs.transfer_minister(sim, idx, (idx + 1) % gs.cabinet.size())["msg"])); screen._refresh_card()
				)
				_btn(screen, row, "Đổi", Color("#1e3044"), Color("#78a8d9"), func():
					screen._toast(String(gs.replace_minister(sim, idx)["msg"])); screen._refresh_card()
				)
		1: # HỘI ĐỒNG HOÀNG GIA (5 Cuộc Họp + Biên bản Phản biện)
			_lbl(body, "TỔ CHỨC HỌP HỘI ĐỒNG HOÀNG GIA (Có Phản Biện Thực Tế):", 13, Color("#f2d06b"))
			var mg := GridContainer.new(); mg.columns = 2; body.add_child(mg)
			for m in GovernanceCabinetSys.MEETING_TYPES:
				var mid := String(m["id"])
				var b := _btn(screen, mg, "%s (%dV)" % [m["label"], int(m["cost"])], Color("#262030"), Color("#b59048"), func():
					var r := gs.hold_council_meeting(sim, mid)
					screen._toast(String(r["msg"])); screen._refresh_card()
				)
				b.tooltip_text = String(m["desc"])
			if not gs.last_meeting_minutes.is_empty():
				_lbl(body, "BIÊN BẢN CUỘC HỌP GẦN NHẤT:", 12, Color("#f2d06b"))
				for ln in gs.last_meeting_minutes:
					_lbl(body, "  " + String(ln), 11, Color("#d8e8c8"))
		2: # NGÂN SÁCH 9 CẤP, 4 SẮC THUẾ, VAY / TRẢ NỢ & TRỢ CẤP KHẨN CẤP
			var debt := int(sim.econ_sys.k_debt[pk]) if (sim.econ_sys and pk < sim.econ_sys.k_debt.size()) else 0
			_lbl(body, "TÀI CHÍNH QUỐC GIA · Nợ công: %d Vàng · Dự phòng: %d%%" % [debt, int(gs.budget_alloc["reserve"])], 13, Color("#f2d06b"))
			var fin_r := HBoxContainer.new(); body.add_child(fin_r)
			_btn(screen, fin_r, "Vay +300V", Color("#2a2416"), Color("#e0b860"), func():
				screen._toast(String(gs.take_state_loan(sim, 300)["msg"])); screen._refresh_card()
			)
			_btn(screen, fin_r, "Trả nợ -200V", Color("#1e3628"), Color("#7ec78f"), func():
				screen._toast(String(gs.repay_state_loan(sim, 200)["msg"])); screen._refresh_card()
			)
			_btn(screen, fin_r, "Trợ cấp (90V)", Color("#1e2d42"), Color("#78a8d9"), func():
				screen._toast(String(gs.issue_emergency_subsidy(sim)["msg"])); screen._refresh_card()
			)
			var bg := GridContainer.new(); bg.columns = 3; body.add_child(bg)
			for bk in GovernanceCabinetSys.BUDGET_KEYS:
				var k_s: String = bk
				_btn(screen, bg, "%s: %d%% (+)" % [GovernanceCabinetSys.BUDGET_LABELS[bk], int(gs.budget_alloc[bk])], Color("#181822"), Color("#8c7342"), func():
					gs.adjust_budget(k_s, 3); screen._refresh_card()
				)
			_lbl(body, "4 SẮC THUẾ QUỐC GIA (Nhấn để đổi Nhẹ / Chuẩn / Cao):", 13, Color("#f2d06b"))
			var tg := GridContainer.new(); tg.columns = 2; body.add_child(tg)
			var tlvls := ["Nhẹ", "Chuẩn", "Cao"]
			for tk in GovernanceCabinetSys.TAX_KEYS:
				var k_t: String = tk
				_btn(screen, tg, "%s: %s" % [GovernanceCabinetSys.TAX_LABELS[tk], tlvls[int(gs.tax_policies[tk])]], Color("#262218"), Color("#d4ad54"), func():
					screen._toast(gs.cycle_tax_policy(sim, k_t)); screen._refresh_card()
				)
		3: # 12 BỘ LUẬT QUỐC GIA & TÒA ÁN TƯ PHÁP
			_lbl(body, "TÒA ÁN TỐI CAO · Uy tín pháp luật: %.0f/100" % gs.judicial_trust, 13, Color("#f2d06b"))
			for cs in gs.judicial_cases:
				var csid := int(cs["id"])
				if not bool(cs["resolved"]):
					_lbl(body, "⚖ %s: %s" % [cs["title"], cs["detail"]], 11, Color("#f5dfb0"))
					var jrow := HBoxContainer.new(); body.add_child(jrow)
					_btn(screen, jrow, "Công Minh", Color("#1f3a28"), Color("#82cfa6"), func():
						screen._toast(String(gs.adjudicate_case(sim, csid, 0)["msg"])); screen._refresh_card()
					)
					_btn(screen, jrow, "Hòa Giải (25V)", Color("#1e2e40"), Color("#78a8d9"), func():
						screen._toast(String(gs.adjudicate_case(sim, csid, 1)["msg"])); screen._refresh_card()
					)
					_btn(screen, jrow, "Bao Che (+65V)", Color("#4a201c"), Color("#e08070"), func():
						screen._toast(String(gs.adjudicate_case(sim, csid, 2)["msg"])); screen._refresh_card()
					)
				else:
					_lbl(body, "✓ %s — Đã tuyên: %s" % [cs["title"], cs["ruling_label"]], 11, Color("#9bb8a0"))
			if sim.law_sys:
				_lbl(body, "12 BỘ LUẬT QUỐC GIA (Cải cách qua Bỏ phiếu Hội đồng):", 13, Color("#f2d06b"))
				var cur_laws: Array = sim.law_sys.k_laws.get(pk, [])
				for gi in range(sim.law_sys.law_groups.size()):
					var grp: Dictionary = sim.law_sys.law_groups[gi]
					var opts: Array = grp["options"]
					var cur_o := int(cur_laws[gi]) if gi < cur_laws.size() else 0
					var next_o := (cur_o + 1) % opts.size()
					var g_idx := gi
					_btn(screen, body, "%s: [%s] → Đổi sang %s (%dV)" % [grp["label"], opts[cur_o]["label"], opts[next_o]["label"], int(opts[next_o]["cost"])], Color("#1b1a24"), Color("#8c7342"), func():
						screen._toast(String(sim.law_sys.propose_law_reform(sim, pk, g_idx, next_o)["msg"])); screen._refresh_card()
					)
		4: # 13 TẦNG LỚP XÃ HỘI & ĐÔ THỊ HÓA / BẤT BÌNH ĐẲNG / DI CƯ
			if sim.law_sys:
				var mac := sim.law_sys.get_macro_social_metrics(sim, pk)
				_lbl(body, "Đô thị hóa: %.1f%% · Thất nghiệp: %.1f%% · Bất bình đẳng (Gini): %.1f · Nhà ở: %.0f%%\nDi cư: %s" % [
					float(mac["urban_pct"]), float(mac["unemployment_pct"]), float(mac["gini"]), float(mac["housing_pct"]), mac["migration"]
				], 11, Color("#d8e6f2"))
				_lbl(body, "13 TẦNG LỚP XÃ HỘI:", 13, Color("#f2d06b"))
				for sc in sim.law_sys.get_social_classes_status(sim, pk):
					var sat := float(sc["sat"])
					var col := Color("#82cfa6") if sat >= 60.0 else (Color("#e8c468") if sat >= 42.0 else Color("#f27970"))
					_lbl(body, "• %-18s | Tỷ trọng %4.1f%% | Hài lòng: %4.0f%%" % [sc["name"], float(sc["share"]), sat], 11, col)
		5: # HOÀNG CUNG, 4 NGHI LỄ & TÌNH BÁO NỘI BỘ
			_lbl(body, "HOÀNG CUNG & NGHI LỄ TRIỀU ĐÌNH (Uy tín Hoàng cung: %.0f/100):" % gs.palace_prestige, 13, Color("#f2d06b"))
			var pg := GridContainer.new(); pg.columns = 2; body.add_child(pg)
			for pc in GovernanceCabinetSys.PALACE_CEREMONIES:
				var pcid := String(pc["id"])
				var pb := _btn(screen, pg, "%s (%dV)" % [pc["label"], int(pc["cost"])], Color("#2e2030"), Color("#d4ad54"), func():
					screen._toast(String(gs.hold_palace_ceremony(sim, pcid)["msg"])); screen._refresh_card()
				)
				pb.tooltip_text = String(pc["desc"])
			_lbl(body, "TÌNH BÁO NỘI BỘ (Phân biệt Đã Xác Minh vs Tin Đồn):", 13, Color("#f2d06b"))
			for ir in gs.intel_reports:
				var tag := "[ĐÃ XÁC MINH %d%%]" % int(ir["accuracy"]) if bool(ir["verified"]) else "[TIN ĐỒN %d%%]" % int(ir["accuracy"])
				var rid := int(ir["id"])
				if not bool(ir["investigated"]):
					_btn(screen, body, "%s %s — Điều Tra (35V)" % [tag, ir["title"]], Color("#3a241c"), Color("#e0985c"), func():
						screen._toast(String(gs.investigate_intel_report(sim, rid)["msg"])); screen._refresh_card()
					)
				else:
					_lbl(body, "• %s %s: %s" % [tag, ir["title"], ir["detail"]], 11, Color("#c8e6cf"))
		_: # 8 THỂ CHẾ CHÍNH QUYỀN (GIAI ĐOẠN 3)
			_lbl(body, "THỂ CHẾ HIỆN HÀNH: %s" % gs.get_gov_type_label(pk), 14, Color("#ffe8a6"))
			_lbl(body, "Chọn cải cách Thể chế Chính quyền (áp dụng hiệu ứng thực tế hàng tháng & ghi Biên Niên Sử):", 12, Color("#c8c0ad"))
			for gi in range(GovernanceCabinetSys.GOV_TYPES.size()):
				var gdef: Dictionary = GovernanceCabinetSys.GOV_TYPES[gi]
				var cur := (pk < gs.k_gov_type.size() and int(gs.k_gov_type[pk]) == gi)
				var g_idx := gi
				var gb := _btn(screen, body, "%s %s (%dV) — %s" % ["★" if cur else "○", gdef["label"], int(gdef["cost"]), gdef["desc"]], Color("#223a2c") if cur else Color("#181722"), Color("#82cfa6") if cur else Color("#7a653b"), func():
					screen._toast(String(gs.change_government_type(sim, g_idx)["msg"])); screen._refresh_card()
				, cur)
				gb.alignment = HORIZONTAL_ALIGNMENT_LEFT

# ==============================================================================
# 9. BỘ TỔNG THAM MƯU: 5 TAB (3 CHẾ ĐỘ, 6 CẤP & QUYỀN AI, MẶT TRẬN, BIÊN CHẾ, HẬU CẦN)
# ==============================================================================
static func build_military_command_panel(screen: MegaWorldScreen, body: VBoxContainer) -> void:
	var sim := screen.sim
	var cs := sim.cmd_sys
	var pk := sim.player_kingdom_idx
	if not cs:
		return
	screen.card_title.text = "Bộ Tổng Tham Mưu & Mặt Trận"
	screen.card_subtitle.text = "Chế độ: %s · %d Mặt trận · %d Lính" % [MilitaryCommandSys.CMD_MODE_LABELS[cs.kingdom_cmd_mode], cs.fronts.size(), sim.k_soldiers[pk]]

	var mtab := int(screen.get_meta("mil_hub_tab", 0))
	var mnames := ["3 Chế Độ", "6 Cấp & AI", "Mặt Trận", "Biên Chế", "Hậu Cần"]
	var mgrid := GridContainer.new(); mgrid.columns = 3; body.add_child(mgrid)
	for ti in range(mnames.size()):
		var t_idx := ti
		var act := (mtab == ti)
		_btn(screen, mgrid, mnames[ti], Color("#322714") if act else Color("#16151e"), Color("#f2d06b") if act else Color("#66563b"), func():
			screen.set_meta("mil_hub_tab", t_idx); screen._refresh_card()
		)

	match mtab:
		0: # 3 CHẾ ĐỘ ĐIỀU KHIỂN & GIÀNH LẠI QUYỀN TỨC THÌ
			_lbl(body, "CHỌN CHẾ ĐỘ ĐIỀU KHIỂN QUÂN ĐỘI:", 13, Color("#f2d06b"))
			for cm in MilitaryCommandSys.CMD_MODES:
				var mode_s: String = String(cm)
				var act: bool = (cs.kingdom_cmd_mode == mode_s)
				_btn(screen, body, ("%s %s" % ["★" if act else "○", MilitaryCommandSys.CMD_MODE_LABELS[cm]]), Color("#223a2c") if act else Color("#181620"), Color("#82cfa6") if act else Color("#6e5d3e"), func():
					screen._toast(cs.set_kingdom_command_mode(sim, mode_s)); screen._refresh_card()
				)
			if cs.kingdom_cmd_mode != "MANUAL":
				_btn(screen, body, "⚡ GIÀNH LẠI TOÀN QUYỀN CHỈ HUY TỨC THÌ (MANUAL)", Color("#7a2222"), Color("#f2d06b"), func():
					screen._toast(cs.reclaim_all_command(sim)); screen._refresh_card()
				)
			_lbl(body, "QUYỀN HẠN GIAO CHO AI (Trần ngân sách: %d Vàng):" % int(cs.authority["budget_limit"]), 13, Color("#f2d06b"))
			var ag := GridContainer.new(); ag.columns = 2; body.add_child(ag)
			for aspec in [["allow_move", "Tự Điều Động"], ["allow_defend", "Phòng Thủ Biên Giới"], ["allow_retreat", "Tự Rút Quân"], ["allow_recruit", "Tự Tuyển Quân"]]:
				var ak: String = aspec[0]
				var on := bool(cs.authority[ak])
				_btn(screen, ag, ("%s " % ["[BẬT]" if on else "[KHÓA]"]) + String(aspec[1]), Color("#1e3828") if on else Color("#381e1e"), Color("#82cfa6") if on else Color("#d96a62"), func():
					cs.toggle_authority_flag(ak); screen._refresh_card()
				)
			_btn(screen, body, "Mức Tự Chủ AI: %s (Nhấn để đổi)" % MilitaryCommandSys.AI_AUTONOMY_LABELS[cs.ai_autonomy_level], Color("#1e2d42"), Color("#78a8d9"), func():
				screen._toast(cs.cycle_ai_autonomy()); screen._refresh_card()
			)
			if not cs.ai_decision_log.is_empty():
				_lbl(body, "NHẬT KÝ GIẢI THÍCH QUYẾT ĐỊNH CỦA AI:", 12, Color("#f2d06b"))
				for li in range(mini(5, cs.ai_decision_log.size())):
					var lg: Dictionary = cs.ai_decision_log[li]
					_lbl(body, "• [%s] %s: %s — %s" % [lg["date"], lg["army"], lg["action"], lg["reason"]], 11, Color("#cde2f2"))
		1: # PHÂN CẤP 6 CẤP CHỈ HUY & TỜ TRÌNH XIN Ý KIẾN AI
			_lbl(body, "PHÂN CẤP 6 CẤP CHỈ HUY QUÂN ĐỘI:", 13, Color("#f2d06b"))
			for h in cs.command_hierarchy:
				var ridx := int(h["rank_idx"])
				var cid := int(h["cid"])
				var cname := sim.dyn_sys.c_name[cid] if (sim.dyn_sys and cid >= 0) else "Chưa bổ nhiệm"
				var row := HBoxContainer.new(); body.add_child(row)
				if sim.dyn_sys and cid >= 0:
					var av := TextureRect.new()
					av.texture = sim.dyn_sys.get_avatar_for_char(sim, cid)
					av.custom_minimum_size = Vector2(28, 28)
					av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					row.add_child(av)
				var lb := _lbl(row, "%s (%s): %s" % [h["title"], h["area"], cname], 11, Color("#efe4c8"))
				lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_btn(screen, row, "Đổi Tướng", Color("#1e3044"), Color("#78a8d9"), func():
					screen._toast(String(cs.reassign_commander_rank(sim, ridx)["msg"])); screen._refresh_card()
				)
			_lbl(body, "TỜ TRÌNH AI XIN Ý KIẾN NHÀ VUA (Không tự vượt quyền):", 13, Color("#f2d06b"))
			var has_open := false
			for rq in cs.pending_ai_requests:
				if not bool(rq["resolved"]):
					has_open = true
					var rqid := int(rq["id"])
					_lbl(body, "📜 %s (%dV): %s" % [rq["title"], int(rq["cost"]), rq["detail"]], 11, Color("#ffe3a8"))
					var rr := HBoxContainer.new(); body.add_child(rr)
					_btn(screen, rr, "Phê Duyệt", Color("#1f3a28"), Color("#82cfa6"), func():
						screen._toast(String(cs.resolve_ai_request(sim, rqid, true)["msg"])); screen._refresh_card()
					)
					_btn(screen, rr, "Từ Chối", Color("#4a1e1e"), Color("#d96a62"), func():
						screen._toast(String(cs.resolve_ai_request(sim, rqid, false)["msg"])); screen._refresh_card()
					)
			if not has_open:
				_lbl(body, "• Hiện chưa có tờ trình quân sự nào cần phê duyệt.", 11, Color("#a8c0a8"))
		2: # MẶT TRẬN CHIẾN LƯỢC
			_lbl(body, "QUẢN LÝ MẶT TRẬN CHIẾN LƯỢC (%d):" % cs.fronts.size(), 13, Color("#f2d06b"))
			_btn(screen, body, "+ Thành Lập Mặt Trận Phòng Thủ Biên Giới Mới", Color("#1f3a2a"), Color("#82cfa6"), func():
				var enemies := sim.get_war_enemies(pk)
				var ek := int(enemies[0]) if not enemies.is_empty() else -1
				screen._toast(String(cs.create_front(sim, "Mặt Trận Chiến Lược #%d" % (cs.fronts.size() + 1), ek, "DEFEND")["msg"]))
				screen._refresh_card()
			)
			for fr in cs.fronts:
				var fid := int(fr["id"])
				var row := HBoxContainer.new(); body.add_child(row)
				var lb := _lbl(row, "%s · %s\nTa %d vs Địch %d · Nguy hiểm: %s · Tiến độ %.0f%%" % [
					fr["name"], MilitaryCommandSys.FRONT_OBJ_LABELS.get(String(fr["objective"]), ""),
					int(fr.get("friendly_str", 0)), int(fr.get("enemy_str", 0)),
					String(fr.get("danger", "THẤP")), float(fr.get("progress", 50.0))
				], 11, Color("#d4e8c4"))
				lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_btn(screen, row, "Mục Tiêu", Color("#2e2614"), Color("#d4ad54"), func():
					cs.cycle_front_objective(sim, fid); screen._refresh_card()
				)
				_btn(screen, row, "Giải thể", Color("#4a1e1e"), Color("#d96a62"), func():
					cs.disband_front(sim, fid); screen._refresh_card()
				)
		3: # ARMY BUILDER: BIÊN CHẾ 5 CẤP, TÁCH/GỘP, LÍNH ĐÁNH THUÊ & DỰ BỊ
			_lbl(body, "ARMY BUILDER · BIÊN CHẾ & LÍNH ĐÁNH THUÊ:", 13, Color("#f2d06b"))
			var cap := int(sim.kingdoms[pk]["capital_idx"])
			var top_b := HBoxContainer.new(); body.add_child(top_b)
			_btn(screen, top_b, "+ Thuê Đánh Thuê (180V · 400 lính)", Color("#3a2816"), Color("#e0b860"), func():
				screen._toast(String(cs.hire_mercenary_company(sim, cap)["msg"])); screen._refresh_card()
			)
			_btn(screen, top_b, "Gộp Quân Tại Thủ Đô", Color("#1e3044"), Color("#78a8d9"), func():
				screen._toast(String(cs.merge_armies_at_province(sim, cap)["msg"])); screen._refresh_card()
			)
			for a in sim.get_armies_of_kingdom(pk):
				var aid := int(a["id"])
				var tot := MegaSim.get_army_total(a)
				var tier := MilitaryCommandSys.get_army_org_tier(tot)
				var is_ai := cs.is_army_ai_controlled(aid)
				var is_res := bool(cs.army_reserve_flags.get(aid, false))
				var row := HBoxContainer.new(); body.add_child(row)
				var lb := _lbl(row, "%s %s (%d lính · %s%s)" % [tier, a.get("general_name", a.get("general", "")), tot, "AI" if is_ai else "TAY", " · DỰ BỊ" if is_res else ""], 11, Color("#efe4c8"))
				lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_btn(screen, row, "Tách", Color("#2a2238"), Color("#b895e0"), func():
					screen._toast(String(cs.split_army(sim, aid)["msg"])); screen._refresh_card()
				)
				_btn(screen, row, "Dự bị", Color("#262218"), Color("#d4ad54"), func():
					cs.toggle_army_reserve(sim, aid); screen._refresh_card()
				)
				_btn(screen, row, "AI/Tay", Color("#24364a"), Color("#78a8d9"), func():
					cs.set_army_command_mode(sim, aid, "MANUAL" if is_ai else "AI"); screen._refresh_card()
				)
		_: # HẬU CẦN, TIẾP TẾ & CẢNH BÁO CHIẾN TRƯỜNG
			_lbl(body, "HẬU CẦN & CẢNH BÁO CHIẾN TRƯỜNG:", 13, Color("#f2d06b"))
			for a in sim.get_armies_of_kingdom(pk):
				var sup := float(a.get("supply", 100.0))
				var mor := float(a.get("morale", 100.0))
				var col := Color("#82cfa6") if sup >= 65.0 else Color("#f27970")
				_lbl(body, "• %s — Tiếp tế: %.0f%% · Sĩ khí: %.0f%% · Đóng tại: %s" % [a.get("general_name", a.get("general", "")), sup, mor, sim.get_province_name(int(a["pid"]))], 11, col)
			if not cs.military_alerts.is_empty():
				_lbl(body, "CẢNH BÁO KHẨN:", 12, Color("#f27970"))
				for al in cs.military_alerts:
					_lbl(body, String(al), 11, Color("#ffaca6"))

# ==============================================================================
# 10. TRANG TỔNG QUAN QUỐC GIA 7 TAB (GIAI ĐOẠN 1 UI/UX REDESIGN)
# ==============================================================================
static func build_kingdom_overview_7tab_panel(screen: MegaWorldScreen, body: VBoxContainer) -> void:
	var sim := screen.sim
	var pk := sim.player_kingdom_idx
	var k: Dictionary = sim.kingdoms[pk]
	var cap_idx := int(k["capital_idx"])
	var bud := sim.forecast_monthly_budget(pk)
	var ruler_cid := sim.dyn_sys.k_ruler_id[pk] if (sim.dyn_sys and pk < sim.dyn_sys.k_ruler_id.size()) else -1
	var heir_cid := sim.dyn_sys.find_heir(pk) if sim.dyn_sys else -1
	var ruler_name := sim.dyn_sys.c_name[ruler_cid] if (sim.dyn_sys and ruler_cid >= 0) else "Quốc Vương"
	var ruler_age := int(sim.dyn_sys.c_age[ruler_cid]) if (sim.dyn_sys and ruler_cid >= 0) else 35
	var heir_name := sim.dyn_sys.c_name[heir_cid] if (sim.dyn_sys and heir_cid >= 0) else "Chưa có người kế vị"
	var dyn_id := sim.dyn_sys.c_dynasty[ruler_cid] if (sim.dyn_sys and ruler_cid >= 0 and ruler_cid < sim.dyn_sys.c_dynasty.size()) else -1
	var dyn_name: String = String(sim.dyn_sys.dynasty_names[dyn_id]) if (sim.dyn_sys and dyn_id >= 0 and dyn_id < sim.dyn_sys.dynasty_names.size()) else "Hoàng Triều"

	var total_pop := 0
	for pid in range(1, sim.province_count + 1):
		if sim.prov_owner[pid] == pk:
			total_pop += sim.prov_pop[pid]
	var leg := sim.pol_sys.k_legitimacy[pk] if sim.pol_sys else 75.0
	var cap_sat := sim.prov_sys.prov_satisfaction[cap_idx] if sim.prov_sys else 70.0

	screen.card_title.text = String(k["title"])
	screen.card_subtitle.text = "Triều đại %s · Thủ đô: %s · %d Tỉnh" % [dyn_name, sim.get_province_name(cap_idx), sim.k_prov_count[pk]]

	# Header: Quốc huy + Chân dung 2D Quốc vương + Thông số chủ chốt
	var hdr := HBoxContainer.new(); hdr.add_theme_constant_override("separation", 10); body.add_child(hdr)
	var coa := TextureRect.new()
	coa.texture = HeraldryGenerator.get_coat_of_arms(pk, Color(k["color"]))
	coa.custom_minimum_size = Vector2(68, 72)
	coa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; coa.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hdr.add_child(coa)
	if sim.dyn_sys and ruler_cid >= 0:
		var rb := Button.new()
		rb.custom_minimum_size = Vector2(72, 72)
		rb.icon = sim.dyn_sys.get_avatar_for_char(sim, ruler_cid)
		rb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER; rb.expand_icon = true
		rb.tooltip_text = "Nhấn để xem Hồ sơ %s" % ruler_name
		screen._sbtn(rb, Color("#121118"), Color("#262234"), Color("#d4ad54"), Color("#fff"), 2)
		rb.add_theme_constant_override("icon_max_width", 64)
		rb.pressed.connect(func(): show_character_profile_modal(screen, ruler_cid))
		hdr.add_child(rb)
	var hinfo := VBoxContainer.new(); hinfo.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hdr.add_child(hinfo)
	_lbl(hinfo, "%s (%d tuổi · Trị vì %d năm)" % [ruler_name, ruler_age, maxi(1, sim.year - 995)], 15, Color("#ffe8a6"))
	_lbl(hinfo, "Kế vị: %s" % heir_name, 13, Color("#d4e6f2"))
	_lbl(hinfo, "Dân số: %d · Quân lực: %d lính" % [total_pop, sim.k_soldiers[pk]], 13, Color("#c8e6cf"))

	# 7 Tab chuyên biệt theo đúng UI/UX Redesign Plan
	var otab := int(screen.get_meta("overview_7tab", 0))
	var otabs := ["Tổng quan", "Đối nội", "Kinh tế", "Quân sự", "Ngoại giao", "Hoàng gia", "Lịch sử"]
	var tgrid := GridContainer.new(); tgrid.columns = 4; body.add_child(tgrid)
	for ti in range(otabs.size()):
		var t_idx := ti
		var act := (otab == ti)
		_btn(screen, tgrid, otabs[ti], Color("#322714") if act else Color("#16151e"), Color("#f2d06b") if act else Color("#66563b"), func():
			screen.set_meta("overview_7tab", t_idx); screen._refresh_card()
		)

	match otab:
		0: # TỔNG QUAN & VẤN ĐỀ QUỐC GIA CẦN GIẢI QUYẾT
			_lbl(body, "TÌNH HÌNH TỔNG THỂ QUỐC GIA:", 14, Color("#f2d06b"))
			_lbl(body, "• Ngân khố: %d Vàng (Ròng: %+d/tháng · Thu +%d / Chi -%d)" % [
				sim.k_gold[pk], int(bud["net_gold"]), int(bud["tax_gold"]) + int(bud["trade_gold"]), int(bud["army_upkeep"]) + int(bud["goods_cost"]) + int(bud["research_cost"])
			], 14, Color("#ffe9a8"))
			_lbl(body, "• Chính danh / Ổn định: %.0f/100 · Hài lòng Thủ đô: %.0f/100" % [leg, cap_sat], 14, Color("#82cfa6") if leg >= 55.0 else Color("#f27970"))
			_lbl(body, "• Công nghệ Cấp %d · Điểm Ngoại giao: %.0f · Chiến tranh: %d mặt trận" % [sim.k_tech_level[pk], sim.k_diplo_pts[pk], sim.get_war_enemies(pk).size()], 14, Color("#d8e6f2"))
			_lbl(body, "CÁC VẤN ĐỀ QUỐC GIA CẦN GIẢI QUYẾT:", 14, Color("#f2d06b"))
			if sim.law_sys and not sim.law_sys.active_warnings.is_empty():
				for w in sim.law_sys.active_warnings:
					_lbl(body, "⚠ %s — %s" % [w["title"], w["advice"]], 13, Color("#ffb0a8"))
			else:
				_lbl(body, "✓ Vương quốc hiện đang vận hành ổn định, chưa có khủng hoảng khẩn cấp.", 13, Color("#82cfa6"))
			_btn(screen, body, "Mở Trung Tâm Nội Các & Tòa Án →", Color("#222036"), Color("#b59048"), func(): screen._open_card("GOV_CABINET"))
		1: # ĐỐI NỘI
			_lbl(body, "TỔNG QUAN ĐỐI NỘI & XÃ HỘI:", 14, Color("#f2d06b"))
			if sim.law_sys:
				var mac := sim.law_sys.get_macro_social_metrics(sim, pk)
				_lbl(body, "• Đô thị hóa: %.1f%% · Thất nghiệp: %.1f%% · Gini: %.1f · Nhà ở: %.0f%%" % [
					float(mac["urban_pct"]), float(mac["unemployment_pct"]), float(mac["gini"]), float(mac["housing_pct"])
				], 14, Color("#efe7d8"))
				_lbl(body, "• Số Bộ Luật đang thi hành: %d · Số Tầng lớp xã hội: 13" % sim.law_sys.law_groups.size(), 14, Color("#c8e6cf"))
			_btn(screen, body, "Mở Nội Các 9 Bộ & Tòa Án →", Color("#223228"), Color("#82cfa6"), func(): screen._open_card("GOV_CABINET"))
			_btn(screen, body, "Mở Sảnh Thiết Triều & 4 Phe Phái →", Color("#262030"), Color("#b59048"), func(): screen._open_card("COURT"))
		2: # KINH TẾ
			_lbl(body, "TỔNG QUAN KINH TẾ & NGÂN SÁCH:", 14, Color("#f2d06b"))
			_lbl(body, "• Thuế: +%d · Thương mại: +%d · Quân phí: -%d · Nghiên cứu: -%d" % [
				int(bud["tax_gold"]), int(bud["trade_gold"]), int(bud["army_upkeep"]), int(bud["research_cost"])
			], 14, Color("#ffe9a8"))
			_btn(screen, body, "Mở Ngân Sách & Thị Trường 13 Hàng Hóa →", Color("#243022"), Color("#82cfa6"), func(): screen._open_card("MARKET"))
			_btn(screen, body, "Mở Phân Bổ Ngân Sách 9 Hạng Mục →", Color("#2a2416"), Color("#d4ad54"), func(): screen._open_card("BUDGET"))
		3: # QUÂN SỰ
			var cmode: String = String(MilitaryCommandSys.CMD_MODE_LABELS[sim.cmd_sys.kingdom_cmd_mode]) if sim.cmd_sys else "Manual"
			_lbl(body, "TỔNG QUAN QUÂN LỰC:", 14, Color("#f2d06b"))
			_lbl(body, "• Quân số: %d lính (%d Đạo quân) · Chế độ: %s" % [sim.k_soldiers[pk], sim.get_armies_of_kingdom(pk).size(), cmode], 14, Color("#efe7d8"))
			_btn(screen, body, "Mở Bộ Tổng Tham Mưu, AI & Mặt Trận →", Color("#3a1e1e"), Color("#e08878"), func(): screen._open_card("MIL_CMD"))
			_btn(screen, body, "Mở Tuyển Quân & Học Thuyết →", Color("#1e2e40"), Color("#78a8d9"), func(): screen._open_card("BLOCS"))
		4: # NGOẠI GIAO
			_lbl(body, "QUAN HỆ NGOẠI GIAO & KHỐI QUYỀN LỰC:", 14, Color("#f2d06b"))
			_lbl(body, "• Điểm Ngoại giao: %.0f · Số nước đang chiến tranh: %d" % [sim.k_diplo_pts[pk], sim.get_war_enemies(pk).size()], 14, Color("#d8e6f2"))
			_btn(screen, body, "Mở Liên Minh, Hiệp Ước & Khối Quyền Lực →", Color("#1e3044"), Color("#78a8d9"), func(): screen._open_card("BLOCS"))
			_btn(screen, body, "Mở Top 20 Cường Quốc & Tìm Quốc Gia →", Color("#262218"), Color("#d4ad54"), func(): screen._open_card("TOP20"))
		5: # HOÀNG GIA
			_lbl(body, "HOÀNG GIA & TRIỀU ĐẠI %s:" % dyn_name, 14, Color("#f2d06b"))
			_lbl(body, "• Quốc vương: %s · Người kế vị: %s" % [ruler_name, heir_name], 14, Color("#ffe8a6"))
			_btn(screen, body, "Mở Cây Gia Phả & Nhân Vật 2D →", Color("#2e2030"), Color("#d4ad54"), func(): screen._open_card("DYNASTY"))
		_: # LỊCH SỬ
			_lbl(body, "BIÊN NIÊN SỬ & DI SẢN QUỐC GIA:", 14, Color("#f2d06b"))
			_btn(screen, body, "Mở Biên Niên Sử & Dòng Thời Gian →", Color("#222634"), Color("#9ab6e0"), func(): screen._open_card("CHRONICLE"))
			_btn(screen, body, "Mở Lịch Sử Thế Giới & Mục Tiêu Chiến Thắng →", Color("#1f3a28"), Color("#82cfa6"), func(): screen._open_card("WORLD_HIST"))

# ==============================================================================
# 11. CÀI ĐẶT GIAO DIỆN: UI SCALE (80–150%), CỠ CHỮ ĐỘC LẬP & TƯƠNG PHẢN CAO
# ==============================================================================
static func build_ui_settings_panel(screen: MegaWorldScreen, body: VBoxContainer) -> void:
	screen.card_title.text = "Cài Đặt Giao Diện & Khả Năng Đọc"
	screen.card_subtitle.text = "Font Be Vietnam Pro · UI Scale 80%–150% · Cỡ chữ độc lập · Tương phản cao"

	_lbl(body, "TỶ LỆ GIAO DIỆN (UI SCALE):", 14, Color("#f2d06b"))
	var sg := GridContainer.new(); sg.columns = 3; body.add_child(sg)
	for si in range(screen._ui_scales.size()):
		var sc: float = screen._ui_scales[si]
		var idx := si
		var act := (screen._ui_scale_idx == si)
		_btn(screen, sg, "%d%%" % int(round(sc * 100.0)), Color("#223a2c") if act else Color("#181722"), Color("#82cfa6") if act else Color("#6e5d3e"), func():
			screen.apply_ui_settings(idx, screen.font_offset, screen.high_contrast)
		)

	_lbl(body, "TÙY CHỈNH CỠ CHỮ ĐỘC LẬP (Hiện tại: %+d px):" % screen.font_offset, 14, Color("#f2d06b"))
	var fg := HBoxContainer.new(); body.add_child(fg)
	for fo in [-2, 0, 2, 4]:
		var fval: int = fo
		var act := (screen.font_offset == fval)
		_btn(screen, fg, "%+d px" % fval, Color("#223a2c") if act else Color("#181722"), Color("#82cfa6") if act else Color("#6e5d3e"), func():
			screen.apply_ui_settings(screen._ui_scale_idx, fval, screen.high_contrast)
		)

	_lbl(body, "CHẾ ĐỘ GIAO DIỆN DỄ ĐỌC & TƯƠNG PHẢN CAO:", 14, Color("#f2d06b"))
	_btn(screen, body, "Tương Phản Cao: %s" % ["ĐANG BẬT" if screen.high_contrast else "TẮT"], Color("#245938") if screen.high_contrast else Color("#242230"), Color("#f2d06b"), func():
		screen.apply_ui_settings(screen._ui_scale_idx, screen.font_offset, not screen.high_contrast)
	)
	_lbl(body, "Mọi thay đổi được lưu tự động vào user://ui_settings.cfg và không ảnh hưởng file Save chiến dịch.", 13, Color("#b8b0a0"))

	_lbl(body, "KINGDOM OBSERVER — CHẾ ĐỘ QUAN SÁT THẾ GIỚI TỰ VẬN HÀNH:", 14, Color("#f2d06b"))
	_btn(screen, body, "Chế Độ Quan Sát Thế Giới (Observer): %s" % ["ĐANG BẬT" if screen.sim.observer_mode else "TẮT"], Color("#243652") if screen.sim.observer_mode else Color("#242230"), Color("#78a8d9"), func():
		screen.sim.observer_mode = not screen.sim.observer_mode
		screen._toast("Đã BẬT Chế độ Quan sát Thế giới (toàn bộ 300+ quốc gia do AI tự vận hành)!" if screen.sim.observer_mode else "Đã TẮT Chế độ Quan sát — Bạn tiếp tục trực tiếp trị vì!")
		screen._refresh_card()
	)
	if screen.sim.observer_mode:
		_btn(screen, body, "Dừng Quan Sát & Nhập Vai Quốc Gia Đang Chọn Ngay!", Color("#245938"), Color("#82cfa6"), func():
			screen.sim.observer_mode = false
			var tk := screen._selected_kid if screen._selected_kid >= 0 else screen.sim.player_kingdom_idx
			screen.start_as_kingdom(tk)
		)

# ==============================================================================
# 12. TRUNG TÂM QUẢN LÝ NHÂN SỰ (MERITOCRACY), NHẬN CON NUÔI & QUÂN HÀM 17 CẤP
# ==============================================================================
static func build_personnel_meritocracy_panel(screen: MegaWorldScreen, body: VBoxContainer, open_mil_default: bool = false) -> void:
	var sim := screen.sim
	var ms := sim.merit_sys
	var ds := sim.dyn_sys
	var pk := sim.player_kingdom_idx
	if not ms or not ds:
		return
	screen.card_title.text = "Trung Tâm Nhân Sự & Quân Chế 17 Cấp"
	screen.card_subtitle.text = "10 Phương thức Tuyển chọn · Nhận Con Nuôi · Truyền Ngôi Sống · 17 Quân Hàm (Hạn mức cứng)"

	var ptab := int(screen.get_meta("pers_tab", 3 if open_mil_default else 0))
	var pnames := ["Tuyển Nhân Tài", "Hoàng Gia & Kế Vị", "12 Bộ Dân Sự", "Quân Hàm 17 Cấp", "Chuyên Môn QĐ", "Lịch Sử Sự Nghiệp"]
	var tgrid := GridContainer.new(); tgrid.columns = 3; body.add_child(tgrid)
	for ti in range(pnames.size()):
		var t_idx := ti
		var act := (ptab == ti)
		_btn(screen, tgrid, pnames[ti], Color("#322714") if act else Color("#16151e"), Color("#f2d06b") if act else Color("#66563b"), func():
			screen.set_meta("pers_tab", t_idx); screen._refresh_card()
		)

	match ptab:
		0: # 10 PHƯƠNG THỨC TUYỂN CHỌN NHÂN TÀI (Dân thường độc lập Quý tộc!)
			_lbl(body, "10 PHƯƠNG THỨC TUYỂN CHỌN NHÂN TÀI (Đánh giá năng lực độc lập với xuất thân):", 13, Color("#f2d06b"))
			var rg := GridContainer.new(); rg.columns = 2; body.add_child(rg)
			for rm in MeritocracyRankSys.RECRUIT_METHODS:
				var mid: String = String(rm["id"])
				var rb := _btn(screen, rg, "%s (%dV)" % [rm["label"], int(rm["cost"])], Color("#1f2e28") if not bool(rm["is_mil"]) else Color("#2e2020"), Color("#82cfa6") if not bool(rm["is_mil"]) else Color("#e09878"), func():
					screen._toast(String(ms.recruit_talent(sim, mid)["msg"])); screen._refresh_card()
				)
				rb.tooltip_text = String(rm["desc"])
		1: # HOÀNG GIA, NHẬN CON NUÔI, KẾ VỊ NGOÀI HUYẾT THỐNG & TRUYỀN NGÔI KHI CÒN SỐNG
			var ruler := ds.k_ruler_id[pk]
			var heir := ms.designated_heir_cid if (ms.designated_heir_cid >= 0 and ds.c_alive[ms.designated_heir_cid] == 1) else ds.find_heir(pk)
			_lbl(body, "Quốc vương: %s · Người kế vị hiện tại: %s" % [ds.c_name[ruler], ds.c_name[heir] if heir >= 0 else "Chưa có"], 13, Color("#ffe8a6"))
			_btn(screen, body, "Luật Kế Vị Ngoài Huyết Thống / Con Nuôi: %s" % ["CHO PHÉP" if ms.allow_non_bloodline_heir else "CẤM"], Color("#1e3628") if ms.allow_non_bloodline_heir else Color("#3a1e1e"), Color("#f2d06b"), func():
				ms.allow_non_bloodline_heir = not ms.allow_non_bloodline_heir; screen._refresh_card()
			)
			var ab_r := HBoxContainer.new(); body.add_child(ab_r)
			_btn(screen, ab_r, "Truyền Ngôi Sống", Color("#3a2816"), Color("#f2d06b"), func():
				screen._toast(String(ms.abdicate_and_pass_throne(sim, "ABDICATE")["msg"])); screen._refresh_card()
			)
			_btn(screen, ab_r, "Đồng Trị Vì", Color("#1e2d42"), Color("#78a8d9"), func():
				screen._toast(String(ms.abdicate_and_pass_throne(sim, "CO_RULER")["msg"])); screen._refresh_card()
			)
			_btn(screen, ab_r, "Chỉ Định Nhiếp Chính", Color("#2a2238"), Color("#b895e0"), func():
				screen._toast(String(ms.abdicate_and_pass_throne(sim, "REGENCY")["msg"])); screen._refresh_card()
			)
			_lbl(body, "NHẬN CON NUÔI HOÀNG GIA / CHỈ ĐỊNH KẾ VỊ (Từ nhân tài trong vương quốc):", 13, Color("#f2d06b"))
			var chars := ds.get_kingdom_characters(pk, 12)
			for c_id in chars:
				var cid := int(c_id)
				if cid == ruler: continue
				var rec := ms.get_record(sim, cid)
				var row := HBoxContainer.new(); body.add_child(row)
				var lb := _lbl(row, "%s (%s · %s)" % [ds.c_name[cid], MeritocracyRankSys.ORIGIN_CLASSES[int(rec["origin_idx"])], rec["royal_status"]], 12, Color("#efe4c8"))
				lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_btn(screen, row, "Nhận Nuôi", Color("#223a2c"), Color("#82cfa6"), func():
					screen._toast(String(ms.adopt_into_royal_family(sim, cid)["msg"])); screen._refresh_card()
				)
				_btn(screen, row, "Kế Vị", Color("#3a2a14"), Color("#f2d06b"), func():
					screen._toast(String(ms.designate_custom_heir(sim, cid)["msg"])); screen._refresh_card()
				)
		2: # 12 BỘ CHUYÊN MÔN DÂN SỰ & 13 HÀNH ĐỘNG NHÂN SỰ
			_lbl(body, "12 BỘ CHUYÊN MÔN DÂN SỰ (Kiểm tra năng lực tối thiểu, không ưu tiên quý tộc bất tài):", 13, Color("#f2d06b"))
			for mi in range(MeritocracyRankSys.CIVIL_MINISTRIES_12.size()):
				var cid := ms.civil_posts[mi] if mi < ms.civil_posts.size() else -1
				var cname := ds.c_name[cid] if (cid >= 0 and cid < ds.char_count) else "Trống"
				var row := HBoxContainer.new(); body.add_child(row)
				var lb := _lbl(row, "%s: %s" % [MeritocracyRankSys.CIVIL_MINISTRIES_12[mi], cname], 12, Color("#efe4c8"))
				lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				if cid >= 0:
					_btn(screen, row, "Thưởng", Color("#1f3a28"), Color("#82cfa6"), func():
						screen._toast(String(ms.award_medal_or_title(sim, cid, "Huân Tước")["msg"])); screen._refresh_card()
					)
					_btn(screen, row, "Giáng", Color("#4a201c"), Color("#e08070"), func():
						screen._toast(String(ms.demote_character(sim, cid)["msg"])); screen._refresh_card()
					)
					_btn(screen, row, "Hưu", Color("#242430"), Color("#a8b0c0"), func():
						screen._toast(String(ms.retire_character(sim, cid)["msg"])); screen._refresh_card()
					)
		3: # SƠ ĐỒ 17 CẤP QUÂN HÀM BẮT BUỘC & THĂNG CẤP ĐÚNG THỨ TỰ
			_lbl(body, "MÔ HÌNH QUÂN CHẾ: %s" % MeritocracyRankSys.ARMY_MODELS[ms.army_model_idx]["label"], 13, Color("#ffe8a6"))
			_btn(screen, body, "Đổi Mô Hình Quân Chế (Chuyên nghiệp / Nghĩa vụ / Phong kiến / Địa phương / Hỗn hợp)", Color("#1e2d42"), Color("#78a8d9"), func():
				screen._toast(ms.cycle_army_model(sim)); screen._refresh_card()
			)
			_lbl(body, "SĨ QUAN & TƯỚNG LĨNH (17 Cấp bậc · Hạn mức quân số cứng 5/10/50/100/500/1000/10000):", 13, Color("#f2d06b"))
			for c_id in ds.get_kingdom_characters(pk, 12):
				var cid := int(c_id)
				var rec := ms.get_record(sim, cid)
				var rinfo := MeritocracyRankSys.get_rank_info(int(rec["mil_rank"]))
				var cap_s := ms.get_rank_max_troops(sim, cid)
				var row := HBoxContainer.new(); body.add_child(row)
				var lb := _lbl(row, "%s · %s (Tối đa %d quân · Công trạng %d)" % [ds.c_name[cid], rinfo["name"], cap_s, int(rec["merit"])], 12, Color("#efe4c8"))
				lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_btn(screen, row, "Thăng Cấp", Color("#1f3a28"), Color("#82cfa6"), func():
					screen._toast(String(ms.promote_military_rank(sim, cid, false)["msg"])); screen._refresh_card()
				)
				_btn(screen, row, "Đặc Cách", Color("#3a2816"), Color("#f2d06b"), func():
					screen._toast(String(ms.promote_military_rank(sim, cid, true)["msg"])); screen._refresh_card()
				)
		4: # 6 NHÁNH CHỨC VỤ CHUYÊN MÔN QUÂN ĐỘI
			_lbl(body, "6 NHÁNH CHỨC VỤ CHUYÊN MÔN QUÂN ĐỘI:", 13, Color("#f2d06b"))
			for sp in MeritocracyRankSys.MIL_SPECIALISTS:
				var sid: String = String(sp["id"])
				var cid := int(ms.specialist_posts.get(sid, -1))
				var cname := ds.c_name[cid] if (cid >= 0 and cid < ds.char_count) else "Trống"
				_lbl(body, "• %s (%s): %s — %s" % [sp["title"], sp["branch"], cname, sp["desc"]], 12, Color("#d4e8c4"))
		_: # LỊCH SỬ THĂNG CẤP, BỔ NHIỆM, NHẬN NUÔI & TRUYỀN NGÔI
			_lbl(body, "LỊCH SỬ NHÂN SỰ, THĂNG CẤP, NHẬN NUÔI & KẾ VỊ:", 13, Color("#f2d06b"))
			if ms.personnel_history.is_empty():
				_lbl(body, "• Chưa có biến động nhân sự mới.", 12, Color("#b8b0a0"))
			for h in ms.personnel_history:
				_lbl(body, "• " + String(h), 12, Color("#efe7d8"))

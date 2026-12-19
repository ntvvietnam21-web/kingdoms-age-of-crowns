extends RefCounted
class_name RoyalCourtPolicySys
## v2.5 MODULE: HỒN CỐT ĐỐI NỘI (Chắt lọc từ Knights of Honor II + Yes, Your Grace + Nobunaga + EU4)
## - Thanh Hội Đồng 6 Chân Dung 2D chọn nhanh + Phái Đại thần đi công tác nhiều tháng
## - Đại Điện Thiết Triều hằng mùa (sinh bản tấu từ dữ liệu tỉnh/nhân vật thật, ẩn kết quả trước khi chọn!)
## - 6 Ô Chính Sách Hoàng Gia (18 Chính sách chia 3 nhóm Kinh Tế / Quân Sự / Trị An, tác động mô phỏng thật)
## - Dải Cảnh Báo 1-Click thông minh (EU4 style)

const COUNCIL_SEATS := [
	{"idx": 0, "role_id": 4,  "title": "Tể Tướng",       "icon": "ui_crown",      "task": "tax_audit",   "task_lbl": "Chỉnh Đốn Thuế & Luật"},
	{"idx": 1, "role_id": 5,  "title": "Thống Soái",     "icon": "res_military",  "task": "drill_army",  "task_lbl": "Luyện Quân Tinh Nhuệ"},
	{"idx": 2, "role_id": 6,  "title": "Quan Tài Chính", "icon": "ui_economy",    "task": "trade_envoy", "task_lbl": "Mở Rộng Thương Hội"},
	{"idx": 3, "role_id": 7,  "title": "Đại Giáo Chủ",   "icon": "mode_religion", "task": "pacify_folk", "task_lbl": "Tuần Du An Dân"},
	{"idx": 4, "role_id": 8,  "title": "Trùm Tình Báo",  "icon": "ui_search",     "task": "anti_corrupt","task_lbl": "Thanh Trừng Tham Nhũng"},
	{"idx": 5, "role_id": 10, "title": "Đại Sứ",         "icon": "ui_diplomacy",  "task": "diplo_tour",  "task_lbl": "Sứ Bộ Ngoại Giao"},
]

const COUNCIL_TASKS := {
	"tax_audit":   {"label": "Chỉnh Đốn Thuế Khóa",    "months": 2, "cost": 35, "desc": "Hoàn tất sau 2 tháng: +160 Vàng ngân khố, -4% Tham nhũng."},
	"drill_army":  {"label": "Thao Diễn Luyện Quân",   "months": 2, "cost": 40, "desc": "Hoàn tất sau 2 tháng: +18 Sĩ khí toàn quân & +220 Nhân lực."},
	"trade_envoy": {"label": "Phái Đoàn Thương Sứ",    "months": 3, "cost": 45, "desc": "Hoàn tất sau 3 tháng: +260 Vàng thương mại & +12 Điểm Di sản."},
	"pacify_folk": {"label": "Tuần Du An Dân",         "months": 2, "cost": 30, "desc": "Hoàn tất sau 2 tháng: Giảm bất ổn các tỉnh & +8 Hài lòng dân."},
	"anti_corrupt":{"label": "Thanh Trừng Quan Tham",  "months": 2, "cost": 35, "desc": "Hoàn tất sau 2 tháng: -8% Tham nhũng & +6 Trung thành triều đình."},
	"sabotage_supply":{"label": "Đốt Kho Lương Địch",  "months": 2, "cost": 45, "desc": "Hoàn tất sau 2 tháng: Cắt sạch lương thảo (0 ngày) & -18 Sĩ khí quân địch đang giao chiến!"},
	"diplo_tour":  {"label": "Sứ Bộ Hòa Hảo Lân Bang", "months": 2, "cost": 30, "desc": "Hoàn tất sau 2 tháng: +12 Điểm Ngoại giao & +15 Quan hệ láng giềng."},
}

const MAX_POLICY_SLOTS := 6
const POLICY_DEFS := [
	# Nhóm 1: KINH TẾ
	{"id": "pol_agri",   "cat": "Kinh Tế", "upkeep": 14, "title": "Khuyến Nông Toàn Quốc",  "effect": "+18% Sản lượng Lương thực hàng tháng"},
	{"id": "pol_trade",  "cat": "Kinh Tế", "upkeep": 18, "title": "Thương Cảng Tự Do",      "effect": "+20% Doanh thu Thương mại"},
	{"id": "pol_mine",   "cat": "Kinh Tế", "upkeep": 15, "title": "Khai Khoáng Hoàng Gia",  "effect": "+25% Sản lượng Sắt & Nguyên liệu"},
	{"id": "pol_tax",    "cat": "Kinh Tế", "upkeep": 12, "title": "Sổ Đinh Minh Bạch",      "effect": "+12% Hiệu suất Thuế & -3% Tham nhũng"},
	{"id": "pol_guild",  "cat": "Kinh Tế", "upkeep": 16, "title": "Bảo Hộ Phường Thợ",      "effect": "+10% Thịnh vượng tỉnh & +10% Thuế"},
	{"id": "pol_granary","cat": "Kinh Tế", "upkeep": 14, "title": "Kho Dự Trữ Thường Bình", "effect": "Ngăn nạn đói mùa đông & +12% Lương thực"},
	# Nhóm 2: QUÂN SỰ
	{"id": "pol_drill",  "cat": "Quân Sự", "upkeep": 20, "title": "Kỷ Luật Thép Thường Trực","effect": "+12% Sức tấn công Quân đội"},
	{"id": "pol_levy",   "cat": "Quân Sự", "upkeep": 16, "title": "Ngụ Binh Ư Nông",        "effect": "+25% Tốc độ bổ sung Nhân lực"},
	{"id": "pol_fort",   "cat": "Quân Sự", "upkeep": 18, "title": "Cố Thủ Biên Ải",         "effect": "+15% Phòng thủ trong chiến trận"},
	{"id": "pol_siege",  "cat": "Quân Sự", "upkeep": 22, "title": "Công Binh Phá Thành",    "effect": "+20% Tốc độ Vây thành địch"},
	{"id": "pol_supply", "cat": "Quân Sự", "upkeep": 16, "title": "Quân Nhu Tiết Kiệm",     "effect": "-15% Chi phí duy trì Quân đội"},
	{"id": "pol_cav",    "cat": "Quân Sự", "upkeep": 18, "title": "Kỵ Binh Tinh Nhuệ",      "effect": "+10% Sức mạnh tấn công & Tốc độ hành quân"},
	# Nhóm 3: TRỊ AN & HỌC THUẬT
	{"id": "pol_exam",   "cat": "Trị An",  "upkeep": 16, "title": "Mở Rộng Khoa Cử",        "effect": "+25% Tích lũy Điểm Di Sản & Nghiên cứu"},
	{"id": "pol_patrol", "cat": "Trị An",  "upkeep": 14, "title": "Tuần Tra Trị An",        "effect": "Giảm -1.5 Bất ổn toàn quốc mỗi tháng"},
	{"id": "pol_clean",  "cat": "Trị An",  "upkeep": 18, "title": "Ngự Sử Đàn Liêm Chính",  "effect": "Giảm -1.2% Tham nhũng mỗi tháng"},
	{"id": "pol_fest",   "cat": "Trị An",  "upkeep": 15, "title": "Lễ Hội Bốn Mùa",         "effect": "+1.5 Hài lòng dân toàn tỉnh mỗi tháng"},
	{"id": "pol_envoy",  "cat": "Trị An",  "upkeep": 15, "title": "Lễ Bộ Ngoại Giao",       "effect": "+1.5 Điểm Ngoại giao mỗi tháng"},
	{"id": "pol_acad",   "cat": "Trị An",  "upkeep": 20, "title": "Quốc Tử Giám Hoàng Gia", "effect": "+30% Điểm Công nghệ & Học thuật"},
]

# State cho Vương quốc người chơi
var council_cids: Array[int] = [-1, -1, -1, -1, -1, -1]
var council_tasks: Array = [] # size 6: {task_id, months_left, total_months} or {}
var active_policies: Array[String] = [] # tối đa 6 policy IDs
var seasonal_petitions: Array = [] # [{id, petitioner_cid, name, role, title, story, pid, options: Array}]
var journal_entries: Array = [] # v2.6 Victoria 3 Style Sổ Tay Biến Cố Quốc Gia
var _next_pet_id := 1

func init_for_world(sim: MegaSim) -> void:
	council_cids = [-1, -1, -1, -1, -1, -1]
	council_tasks.clear()
	for _i in range(6):
		council_tasks.append({})
	active_policies = ["pol_agri", "pol_patrol"] # Khởi đầu 2 chính sách cơ bản (còn 4 ô trống để người chơi tự chọn!)
	seasonal_petitions.clear()
	_next_pet_id = 1
	_init_journal_entries()
	sync_council_seats(sim)
	generate_seasonal_petitions(sim)

func _init_journal_entries() -> void:
	journal_entries = [
		{"id": "j_stability", "title": "Ổn Định Xã Tắc", "desc": "Giữ bất ổn Thủ đô < 25% trong 6 tháng liên tiếp", "progress": 0, "target": 6, "active": true, "completed": false, "reward": "+15 Di Sản, +8 Chính danh"},
		{"id": "j_granary", "title": "Kho Lương Trù Phú", "desc": "Tích trữ đạt 900 Lương thực toàn quốc", "progress": 0, "target": 900, "active": true, "completed": false, "reward": "+120 Vàng, +5 Hài lòng"},
		{"id": "j_clean_court", "title": "Triều Đình Liêm Chính", "desc": "Hạ Tham nhũng xuống dưới 12%", "progress": 0, "target": 100, "active": true, "completed": false, "reward": "+150 Vàng, +10 Trung thành"},
		{"id": "j_wonder", "title": "Kỳ Quan Hoàng Gia", "desc": "Khởi công Đại Kỳ Quan (250 Vàng) và hoàn thành 100%", "progress": 0, "target": 100, "active": false, "completed": false, "reward": "+30 Di Sản, +15 Chính danh, +10 Thịnh vượng"},
	]

func start_royal_wonder(sim: MegaSim) -> Dictionary:
	var pk := sim.player_kingdom_idx
	for je in journal_entries:
		if String(je["id"]) == "j_wonder":
			if bool(je["completed"]):
				return {"ok": false, "msg": "Kỳ Quan Hoàng Gia đã hoàn thành!"}
			if bool(je["active"]):
				return {"ok": false, "msg": "Kỳ Quan Hoàng Gia đang được xây dựng (%d%%)." % int(je["progress"])}
			if sim.k_gold[pk] < 250:
				return {"ok": false, "msg": "Cần 250 Vàng để khởi công Kỳ Quan Hoàng Gia."}
			sim.k_gold[pk] -= 250
			je["active"] = true
			je["progress"] = 10
			sim._log("ĐẠI CÔNG TRÌNH: Khởi công Kỳ Quan Hoàng Gia tại Thủ đô!")
			sim.push_war_feed("Khởi công Kỳ Quan Hoàng Gia (10%)", int(sim.kingdoms[pk]["capital_idx"]), "WIN")
			sim.state_updated.emit()
			return {"ok": true, "msg": "Đã khởi công Kỳ Quan Hoàng Gia (-250 Vàng, tiến độ tăng mỗi tháng)!"}
	return {"ok": false, "msg": "Không tìm thấy dự án Kỳ Quan."}

func sync_council_seats(sim: MegaSim) -> void:
	if not sim.dyn_sys:
		return
	var pk := sim.player_kingdom_idx
	var ds := sim.dyn_sys
	var used: Dictionary = {}
	for si in range(6):
		var cur := council_cids[si]
		if cur >= 0 and cur < ds.char_count and ds.c_alive[cur] == 1 and ds.c_kid[cur] == pk:
			used[cur] = true
		else:
			council_cids[si] = -1
	for si in range(6):
		if council_cids[si] >= 0:
			continue
		var want_role := int(COUNCIL_SEATS[si]["role_id"])
		var found := -1
		for cid in range(ds.char_count):
			if ds.c_alive[cid] == 1 and ds.c_kid[cid] == pk and ds.c_role[cid] == want_role and not used.has(cid):
				found = cid
				break
		if found < 0:
			for cid in range(ds.char_count):
				if ds.c_alive[cid] == 1 and ds.c_kid[cid] == pk and ds.c_role[cid] >= 4 and not used.has(cid):
					found = cid
					break
		if found >= 0:
			council_cids[si] = found
			used[found] = true

func assign_councilor_to_seat(sim: MegaSim, seat_idx: int, cid: int) -> Dictionary:
	if seat_idx < 0 or seat_idx >= 6 or not sim.dyn_sys:
		return {"ok": false, "msg": "Ghế Hội đồng không hợp lệ."}
	if cid < 0 or cid >= sim.dyn_sys.char_count or sim.dyn_sys.c_alive[cid] == 0:
		return {"ok": false, "msg": "Nhân vật không hợp lệ."}
	for i in range(6):
		if council_cids[i] == cid:
			council_cids[i] = -1
	council_cids[seat_idx] = cid
	council_tasks[seat_idx] = {}
	sim._log("BỔ NHIỆM HỘI ĐỒNG: %s nhậm chức %s!" % [sim.dyn_sys.c_name[cid], COUNCIL_SEATS[seat_idx]["title"]])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã bổ nhiệm %s giữ chức %s!" % [sim.dyn_sys.c_name[cid], COUNCIL_SEATS[seat_idx]["title"]]}

func dispatch_councilor(sim: MegaSim, seat_idx: int, task_id: String = "") -> Dictionary:
	sync_council_seats(sim)
	if seat_idx < 0 or seat_idx >= 6:
		return {"ok": false, "msg": "Ghế Hội đồng không hợp lệ."}
	var cid := council_cids[seat_idx]
	if cid < 0:
		return {"ok": false, "msg": "Ghế %s đang trống — hãy bổ nhiệm quan chức trước!" % COUNCIL_SEATS[seat_idx]["title"]}
	var cur_t: Dictionary = council_tasks[seat_idx]
	if not cur_t.is_empty():
		return {"ok": false, "msg": "%s đang công tác (còn %d tháng)!" % [sim.dyn_sys.c_name[cid], int(cur_t["months_left"])]}
	var tid := task_id if task_id != "" else String(COUNCIL_SEATS[seat_idx]["task"])
	if not COUNCIL_TASKS.has(tid):
		return {"ok": false, "msg": "Nhiệm vụ không tồn tại."}
	var tdef: Dictionary = COUNCIL_TASKS[tid]
	var pk := sim.player_kingdom_idx
	var cost := int(tdef["cost"])
	if sim.k_gold[pk] < cost:
		return {"ok": false, "msg": "Cần %d Vàng lộ phí để phái %s đi công tác." % [cost, sim.dyn_sys.c_name[cid]]}
	sim.k_gold[pk] -= cost
	council_tasks[seat_idx] = {"task_id": tid, "months_left": int(tdef["months"]), "total_months": int(tdef["months"])}
	sim.push_war_feed("Phái %s (%s) đi %s" % [sim.dyn_sys.c_name[cid], COUNCIL_SEATS[seat_idx]["title"], tdef["label"]], int(sim.kingdoms[pk]["capital_idx"]), "INFO")
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã phái %s đi '%s' (Hoàn tất sau %d tháng)!" % [sim.dyn_sys.c_name[cid], tdef["label"], int(tdef["months"])]}

func has_policy(pid_str: String) -> bool:
	return pid_str in active_policies

func get_total_policy_upkeep() -> int:
	var tot := 0
	for p in POLICY_DEFS:
		if String(p["id"]) in active_policies:
			tot += int(p["upkeep"])
	return tot

func toggle_policy(sim: MegaSim, pid_str: String) -> Dictionary:
	var pdef: Dictionary = {}
	for p in POLICY_DEFS:
		if String(p["id"]) == pid_str:
			pdef = p
			break
	if pdef.is_empty():
		return {"ok": false, "msg": "Chính sách không tồn tại."}
	if pid_str in active_policies:
		active_policies.erase(pid_str)
		sim._log("BÃI BỎ CHÍNH SÁCH: Đã dừng '%s'." % pdef["title"])
		sim.state_updated.emit()
		return {"ok": true, "msg": "Đã dừng chính sách '%s' (Tiết kiệm %d Vàng/tháng)." % [pdef["title"], int(pdef["upkeep"])]}
	if active_policies.size() >= MAX_POLICY_SLOTS:
		return {"ok": false, "msg": "Đã dùng đủ %d/%d ô Chính sách! Hãy tắt 1 chính sách cũ trước." % [MAX_POLICY_SLOTS, MAX_POLICY_SLOTS]}
	active_policies.append(pid_str)
	sim._log("BAN HÀNH CHÍNH SÁCH: '%s' (%s)." % [pdef["title"], pdef["effect"]])
	sim.push_war_feed("Ban hành chính sách: %s" % pdef["title"], int(sim.kingdoms[sim.player_kingdom_idx]["capital_idx"]), "WIN")
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã ban hành '%s' (-%d Vàng/tháng): %s!" % [pdef["title"], int(pdef["upkeep"]), pdef["effect"]]}

func monthly_tick(sim: MegaSim) -> void:
	sync_council_seats(sim)
	var pk := sim.player_kingdom_idx
	# 1. Trừ chi phí duy trì 6 Ô Chính Sách & áp dụng tác động hàng tháng thật
	var upk := get_total_policy_upkeep()
	sim.k_gold[pk] = maxi(0, sim.k_gold[pk] - upk)
	if has_policy("pol_exam"):
		sim.k_legacy_pts[pk] += 2.2
	if has_policy("pol_acad"):
		sim.k_legacy_pts[pk] += 2.8
	if has_policy("pol_envoy"):
		sim.k_diplo_pts[pk] = minf(100.0, sim.k_diplo_pts[pk] + 1.5)
	if has_policy("pol_clean") and sim.pol_sys:
		sim.pol_sys.k_corruption[pk] = maxf(0.0, sim.pol_sys.k_corruption[pk] - 1.2)
	if has_policy("pol_patrol") or has_policy("pol_fest"):
		for pid in range(1, sim.province_count + 1):
			if sim.prov_owner[pid] == pk:
				if has_policy("pol_patrol"):
					sim.prov_unrest[pid] = maxf(0.0, sim.prov_unrest[pid] - 1.5)
				if has_policy("pol_fest") and sim.prov_sys:
					sim.prov_sys.prov_satisfaction[pid] = minf(100.0, sim.prov_sys.prov_satisfaction[pid] + 1.5)

	# 2. Xử lý tiến độ công tác của 6 Đại thần Hội đồng
	for si in range(6):
		var t: Dictionary = council_tasks[si]
		if t.is_empty():
			continue
		t["months_left"] = int(t["months_left"]) - 1
		if int(t["months_left"]) <= 0:
			var tid := String(t["task_id"])
			var cid := council_cids[si]
			var cname := sim.dyn_sys.c_name[cid] if (cid >= 0 and sim.dyn_sys) else String(COUNCIL_SEATS[si]["title"])
			_complete_council_task(sim, pk, tid, cname)
			council_tasks[si] = {}

	# 3. Cập nhật Sổ Tay Biến Cố Quốc Gia (v2.6 Journal Entries)
	_tick_journal_entries(sim, pk)

func _tick_journal_entries(sim: MegaSim, pk: int) -> void:
	var cap := int(sim.kingdoms[pk]["capital_idx"])
	var corr := sim.pol_sys.k_corruption[pk] if sim.pol_sys else 10.0
	for je in journal_entries:
		if bool(je["completed"]) or not bool(je["active"]):
			continue
		var jid := String(je["id"])
		match jid:
			"j_stability":
				if sim.prov_unrest[cap] < 25.0:
					je["progress"] = mini(int(je["target"]), int(je["progress"]) + 1)
				else:
					je["progress"] = maxi(0, int(je["progress"]) - 1)
				if int(je["progress"]) >= int(je["target"]):
					je["completed"] = true
					sim.k_legacy_pts[pk] += 15.0
					if sim.pol_sys: sim.pol_sys.k_legitimacy[pk] = minf(100.0, sim.pol_sys.k_legitimacy[pk] + 8.0)
					sim._log("SỔ TAY BIẾN CỐ: Hoàn thành 'Ổn Định Xã Tắc' (+15 Di Sản, +8 Chính danh)!")
					sim.push_war_feed("Hoàn thành Biến cố: Ổn Định Xã Tắc!", cap, "WIN")
			"j_granary":
				je["progress"] = mini(int(je["target"]), sim.k_food[pk])
				if sim.k_food[pk] >= int(je["target"]):
					je["completed"] = true
					sim.k_gold[pk] += 120
					if sim.prov_sys:
						for pid in range(1, sim.province_count + 1):
							if sim.prov_owner[pid] == pk:
								sim.prov_sys.prov_satisfaction[pid] = minf(100.0, sim.prov_sys.prov_satisfaction[pid] + 5.0)
					sim._log("SỔ TAY BIẾN CỐ: Hoàn thành 'Kho Lương Trù Phú' (+120 Vàng, +5 Hài lòng)!")
					sim.push_war_feed("Hoàn thành Biến cố: Kho Lương Trù Phú!", cap, "WIN")
			"j_clean_court":
				var pct := clampi(int((30.0 - corr) / 18.0 * 100.0), 0, 100)
				je["progress"] = pct
				if corr < 12.0:
					je["completed"] = true
					je["progress"] = 100
					sim.k_gold[pk] += 150
					sim._log("SỔ TAY BIẾN CỐ: Hoàn thành 'Triều Đình Liêm Chính' (+150 Vàng)!")
					sim.push_war_feed("Hoàn thành Biến cố: Triều Đình Liêm Chính!", cap, "WIN")
			"j_wonder":
				var step := 10 + (4 if sim.k_gold[pk] > 300 else 0)
				je["progress"] = mini(100, int(je["progress"]) + step)
				if int(je["progress"]) >= 100:
					je["completed"] = true
					sim.k_legacy_pts[pk] += 30.0
					if sim.pol_sys: sim.pol_sys.k_legitimacy[pk] = minf(100.0, sim.pol_sys.k_legitimacy[pk] + 15.0)
					sim.prov_prosperity[cap] = minf(100.0, sim.prov_prosperity[cap] + 10.0)
					sim._log("KỲ QUAN HOÀNG GIA KHÁNH THÀNH tại %s (+30 Di Sản, +15 Chính danh)!" % sim.get_province_name(cap))
					sim.push_war_feed("Khánh thành Kỳ Quan Hoàng Gia!", cap, "WIN")

func _complete_council_task(sim: MegaSim, pk: int, tid: String, cname: String) -> void:
	var msg := ""
	match tid:
		"tax_audit":
			sim.k_gold[pk] += 160
			if sim.pol_sys: sim.pol_sys.k_corruption[pk] = maxf(0.0, sim.pol_sys.k_corruption[pk] - 4.0)
			msg = "%s hoàn tất Chỉnh Đốn Thuế (+160 Vàng, -4%% Tham nhũng)!" % cname
		"drill_army":
			sim.k_manpower[pk] += 220
			for a in sim.get_armies_of_kingdom(pk):
				a["morale"] = minf(100.0, float(a["morale"]) + 18.0)
			msg = "%s hoàn tất Luyện Quân (+18 Sĩ khí, +220 Nhân lực)!" % cname
		"trade_envoy":
			sim.k_gold[pk] += 260
			sim.k_legacy_pts[pk] += 12.0
			msg = "%s hoàn tất Thương Sứ (+260 Vàng, +12 Di Sản)!" % cname
		"pacify_folk":
			for pid in range(1, sim.province_count + 1):
				if sim.prov_owner[pid] == pk:
					sim.prov_unrest[pid] = maxf(0.0, sim.prov_unrest[pid] - 8.0)
					if sim.prov_sys: sim.prov_sys.prov_satisfaction[pid] = minf(100.0, sim.prov_sys.prov_satisfaction[pid] + 8.0)
			msg = "%s hoàn tất Tuần Du An Dân (-8 Bất ổn, +8 Hài lòng)!" % cname
		"anti_corrupt":
			if sim.pol_sys: sim.pol_sys.k_corruption[pk] = maxf(0.0, sim.pol_sys.k_corruption[pk] - 8.0)
			msg = "%s hoàn tất Thanh Trừng Tham Nhũng (-8%% Tham nhũng)!" % cname
		"sabotage_supply":
			var enemies := sim.get_war_enemies(pk)
			var hit_cnt := 0
			for ek in enemies:
				for ea in sim.get_armies_of_kingdom(ek):
					ea["supply_days"] = 0
					ea["supply_ok"] = false
					ea["morale"] = maxf(8.0, float(ea["morale"]) - 18.0)
					hit_cnt += 1
			if hit_cnt > 0:
				msg = "%s đốt sạch kho lương của %d đạo quân địch (0 ngày lương, -18 Sĩ khí)!" % [cname, hit_cnt]
			else:
				sim.k_legacy_pts[pk] += 12.0
				msg = "%s thu thập tình báo biên giới (+12 Điểm Di Sản)!" % cname
		"diplo_tour":
			sim.k_diplo_pts[pk] = minf(100.0, sim.k_diplo_pts[pk] + 12.0)
			for nb in sim.k_adj_kingdoms[pk]:
				var d := sim.get_diplo(pk, int(nb))
				if String(d["status"]) != "WAR":
					sim.set_diplo(pk, int(nb), int(d["rel"]) + 15, String(d["status"]))
			msg = "%s hoàn tất Sứ Bộ (+12 Ngoại giao, +15 Quan hệ láng giềng)!" % cname
	if msg != "":
		sim._log("HỘI ĐỒNG: " + msg)
		sim.push_war_feed(msg, int(sim.kingdoms[pk]["capital_idx"]), "WIN")

# ==============================================================================
# ĐẠI ĐIỆN THIẾT TRIỀU HẰNG MÙA (YES, YOUR GRACE + CK3 — SINH TỪ DỮ LIỆU THẬT!)
# ==============================================================================
func generate_seasonal_petitions(sim: MegaSim) -> void:
	seasonal_petitions.clear()
	var pk := sim.player_kingdom_idx
	var my_provs: Array[int] = []
	var worst_unrest_p := int(sim.kingdoms[pk]["capital_idx"])
	var worst_u := -1.0
	for pid in range(1, sim.province_count + 1):
		if sim.prov_owner[pid] == pk:
			my_provs.append(pid)
			if sim.prov_unrest[pid] > worst_u:
				worst_u = sim.prov_unrest[pid]
				worst_unrest_p = pid
	if my_provs.is_empty():
		return

	var p1 := worst_unrest_p
	var p2 := my_provs[(sim.turn * 7 + 3) % my_provs.size()]
	var p3 := my_provs[(sim.turn * 13 + 5) % my_provs.size()]
	var c_gov := council_cids[0] if council_cids[0] >= 0 else (sim.dyn_sys.pick_random_notable_char(pk, sim.rng) if sim.dyn_sys else -1)
	var c_mil := council_cids[1] if council_cids[1] >= 0 else c_gov
	var c_eco := council_cids[2] if council_cids[2] >= 0 else c_gov

	var n1 := sim.dyn_sys.c_name[c_gov] if (c_gov >= 0 and sim.dyn_sys) else "Thống Đốc"
	var n2 := sim.dyn_sys.c_name[c_mil] if (c_mil >= 0 and sim.dyn_sys) else "Thống Soái"
	var n3 := sim.dyn_sys.c_name[c_eco] if (c_eco >= 0 and sim.dyn_sys) else "Thương Hội Trưởng"

	seasonal_petitions.append({
		"id": _next_pet_id, "petitioner_cid": c_gov, "name": n1, "role": "Thống Đốc & Đại Diện Dân Tỉnh",
		"pid": p1, "title": "Dân tỉnh %s kêu cứu vì gánh nặng thuế & mùa vụ" % sim.get_province_name(p1),
		"story": "“Tâu Bệ Hạ! Mùa này dân chúng vùng %s đang gặp khó khăn, bất ổn địa phương đã lên %.0f%%. Bách tính khẩn cầu triều đình xuất kho cứu tế hoặc giảm sưu dịch tạm thời.”" % [sim.get_province_name(p1), sim.prov_unrest[p1]],
		"options": [
			{"label": "Xuất kho 120 Lương & 60 Vàng cứu tế ngay", "act": "relief_full"},
			{"label": "Phái Ngự sử xuống kiểm tra, chỉ giảm nhẹ thuế địa phương", "act": "relief_mid"},
			{"label": "Bác bỏ — Quốc khố đang cần cho việc lớn, lệnh quan địa phương tự lo", "act": "relief_deny"},
		],
	})
	_next_pet_id += 1

	seasonal_petitions.append({
		"id": _next_pet_id, "petitioner_cid": c_mil, "name": n2, "role": "Thống Soái Quân Đoàn",
		"pid": p2, "title": "Đề nghị gia cố phòng tuyến & tuyển mộ tại %s" % sim.get_province_name(p2),
		"story": "“Thưa Quốc Vương! Thám báo ghi nhận biến động quanh biên giới gần %s. Thần xin phép cấp ngân khố rèn vũ khí và tuyển thêm tráng đinh để giữ vững bờ cõi.”" % sim.get_province_name(p2),
		"options": [
			{"label": "Chuẩn y — Cấp 110 Vàng & 30 Sắt tăng cường phòng thủ và quân dự bị", "act": "mil_fund"},
			{"label": "Chỉ cho phép huy động dân binh tại chỗ, không xuất ngân khố", "act": "mil_militia"},
			{"label": "Từ chối — Ưu tiên hòa bình và phát triển dân sinh trước", "act": "mil_peace"},
		],
	})
	_next_pet_id += 1

	seasonal_petitions.append({
		"id": _next_pet_id, "petitioner_cid": c_eco, "name": n3, "role": "Quan Tài Chính & Thương Hội",
		"pid": p3, "title": "Thương đoàn xin mở phiên chợ lớn tại %s" % sim.get_province_name(p3),
		"story": "“Khởi tấu Bệ Hạ! Các thương buôn liên tỉnh muốn lập thương điếm mới tại %s. Nếu triều đình bảo hộ, thuế thương mại sẽ tăng mạnh, nhưng giới quý tộc địa phương đang e ngại mất ảnh hưởng.”" % sim.get_province_name(p3),
		"options": [
			{"label": "Cấp đặc quyền mở Thương Điếm mới (Chi 85 Vàng hỗ trợ hạ tầng)", "act": "eco_charter"},
			{"label": "Cho phép họp chợ tự do nhưng thu thuế thương nhân cao hơn", "act": "eco_tax"},
			{"label": "Đứng về phía Quý tộc địa phương, giữ nguyên lệ cũ", "act": "eco_nobles"},
		],
	})
	_next_pet_id += 1

func resolve_petition(sim: MegaSim, pet_idx: int, opt_idx: int) -> Dictionary:
	if pet_idx < 0 or pet_idx >= seasonal_petitions.size():
		return {"ok": false, "story": "Bản tấu đã được xử lý.", "changes": []}
	var pet: Dictionary = seasonal_petitions[pet_idx]
	var opts: Array = pet["options"]
	var act := String(opts[clampi(opt_idx, 0, opts.size() - 1)]["act"])
	var pk := sim.player_kingdom_idx
	var pid := int(pet["pid"])
	var pname := sim.get_province_name(pid)
	var story := ""
	var changes: Array[String] = []

	match act:
		"relief_full":
			sim.k_food[pk] = maxi(0, sim.k_food[pk] - 120)
			sim.k_gold[pk] = maxi(0, sim.k_gold[pk] - 60)
			sim.prov_unrest[pid] = maxf(0.0, sim.prov_unrest[pid] - 18.0)
			if sim.prov_sys: sim.prov_sys.prov_satisfaction[pid] = minf(100.0, sim.prov_sys.prov_satisfaction[pid] + 15.0)
			story = "Đoàn xe lương thực Hoàng gia kịp thời tới %s. Dân chúng cảm kích ân đức, trật tự nhanh chóng vãn hồi!" % pname
			changes = ["-120 Lương thực", "-60 Vàng", "Bất ổn %s -18%%" % pname, "Hài lòng %s +15%%" % pname]
		"relief_mid":
			sim.prov_unrest[pid] = maxf(0.0, sim.prov_unrest[pid] - 7.0)
			sim.k_legacy_pts[pk] += 5.0
			story = "Ngự sử triều đình xuống %s chấn chỉnh lại mức thu. Dân chúng tạm yên lòng và uy tín pháp độ tăng lên." % pname
			changes = ["Bất ổn %s -7%%" % pname, "+5 Điểm Di Sản"]
		"relief_deny":
			sim.prov_unrest[pid] = minf(100.0, sim.prov_unrest[pid] + 14.0)
			sim.k_gold[pk] += 45
			story = "Dân chúng %s phẫn uất trước lệnh bác bỏ. Quan địa phương thu thêm được chút tiền nhưng mầm mống bất ổn lan rộng!" % pname
			changes = ["+45 Vàng", "Bất ổn %s +14%% (Cảnh báo!)" % pname]
		"mil_fund":
			sim.k_gold[pk] = maxi(0, sim.k_gold[pk] - 110)
			sim.k_iron[pk] = maxi(0, sim.k_iron[pk] - 30)
			sim.k_manpower[pk] += 320
			sim.prov_fort[pid] = mini(5, sim.prov_fort[pid] + 1)
			story = "Công sự biên ải tại %s được gia cố kiên cố, hàng trăm tráng đinh hăng hái tòng quân!" % pname
			changes = ["-110 Vàng, -30 Sắt", "+320 Nhân lực dự bị", "Pháo đài %s +1 cấp" % pname]
		"mil_militia":
			sim.k_manpower[pk] += 150
			sim.prov_unrest[pid] = minf(100.0, sim.prov_unrest[pid] + 6.0)
			story = "Lệnh trưng tập dân binh tại %s bổ sung thêm quân dự bị nhưng khiến một số hộ nông dân than phiền." % pname
			changes = ["+150 Nhân lực", "Bất ổn %s +6%%" % pname]
		"mil_peace":
			sim.k_diplo_pts[pk] = minf(100.0, sim.k_diplo_pts[pk] + 8.0)
			if sim.prov_sys: sim.prov_sys.prov_satisfaction[pid] = minf(100.0, sim.prov_sys.prov_satisfaction[pid] + 6.0)
			story = "Quyết định giữ hòa hiếu giúp dân %s yên tâm làm ăn và nâng cao thiện cảm ngoại giao." % pname
			changes = ["+8 Điểm Ngoại Giao", "Hài lòng %s +6%%" % pname]
		"eco_charter":
			sim.k_gold[pk] = maxi(0, sim.k_gold[pk] - 85)
			sim.prov_market[pid] = mini(5, sim.prov_market[pid] + 1)
			sim.prov_prosperity[pid] = minf(100.0, sim.prov_prosperity[pid] + 8.0)
			story = "Thương điếm mới khai trương rầm rộ tại %s, thuyền buôn và thương lữ đổ về tấp nập!" % pname
			changes = ["-85 Vàng", "Thương điếm %s +1 cấp" % pname, "Thịnh vượng %s +8" % pname]
		"eco_tax":
			sim.k_gold[pk] += 135
			sim.prov_prosperity[pid] = maxf(0.0, sim.prov_prosperity[pid] - 3.0)
			story = "Ngân khố thu ngay một khoản thuế thương mại lớn, dù sức mua của thương hội giảm nhẹ." % []
			changes = ["+135 Vàng ngân khố", "Thịnh vượng %s -3" % pname]
		"eco_nobles":
			sim.k_legacy_pts[pk] += 8.0
			if sim.pol_sys:
				var fl: Array = sim.pol_sys.k_faction_loy[pk]
				fl[0] = minf(100.0, float(fl[0]) + 10.0)
			story = "Các Đại Gia Tộc hài lòng vì đặc quyền truyền thống được bảo vệ, cam kết ủng hộ Triều đình."
			changes = ["Trung thành Phe Quý Tộc +10%%", "+8 Điểm Di Sản"]

	seasonal_petitions.remove_at(pet_idx)
	sim._log("THIẾT TRIỀU (%s): %s" % [pname, story])
	sim.push_war_feed("Thiết triều: %s" % pet["title"], pid, "INFO")
	sim.lut_dirty.emit()
	sim.state_updated.emit()
	return {"ok": true, "title": "KẾT QUẢ NGỰ PHÊ — %s" % pname.to_upper(), "story": story, "changes": changes}

# ==============================================================================
# DẢI CẢNH BÁO 1-CLICK THÔNG MINH (EU4 ALERT BANNERS)
# ==============================================================================
func get_active_alerts(sim: MegaSim) -> Array:
	var pk := sim.player_kingdom_idx
	var out: Array = []
	if not seasonal_petitions.is_empty():
		out.append({"id": "AUDIENCE", "label": "Thiết Triều (%d bản tấu)" % seasonal_petitions.size(), "icon": "ui_crown", "bg": Color("#5c3a14"), "brd": Color("#f2d06b"), "action": "AUDIENCE", "pid": -1})
	if active_policies.size() < MAX_POLICY_SLOTS:
		out.append({"id": "POLICIES", "label": "Chính Sách (%d/%d ô)" % [active_policies.size(), MAX_POLICY_SLOTS], "icon": "ui_chronicle", "bg": Color("#1d2b45"), "brd": Color("#78a8d9"), "action": "POLICIES", "pid": -1})
	if sim.k_legacy_pts[pk] >= 20.0:
		var can_leg := false
		for l in MegaSim.LEGACY_DEFS:
			var lid := String(l["id"])
			var req := String(l["req"])
			if not sim.has_legacy(pk, lid) and (req == "" or sim.has_legacy(pk, req)) and sim.k_legacy_pts[pk] >= float(l["cost"]):
				can_leg = true
				break
		if can_leg:
			out.append({"id": "LEGACY", "label": "Đủ Di Sản Mở Nhánh!", "icon": "mode_religion", "bg": Color("#2a1e42"), "brd": Color("#c084fc"), "action": "LEGACY", "pid": -1})
	var idle_cnt := 0
	for si in range(6):
		if council_cids[si] >= 0 and (council_tasks[si] as Dictionary).is_empty():
			idle_cnt += 1
	if idle_cnt > 0:
		out.append({"id": "ROSTER", "label": "%d Đại Thần Đang Rảnh" % idle_cnt, "icon": "res_population", "bg": Color("#163326"), "brd": Color("#4ade80"), "action": "OFFICER_ROSTER", "pid": -1})
	if sim.law_sys:
		for ar in sim.law_sys.active_reforms:
			if int(ar["kid"]) == pk and not (ar.get("pending_debate", {}) as Dictionary).is_empty():
				out.append({"id": "LAW_DEBATE", "label": "Tranh Luận Luật: %s" % ar["label"], "icon": "ui_crown", "bg": Color("#4a2511"), "brd": Color("#fbbf24"), "action": "LAWS", "pid": -1})
				break
	for a in sim.get_armies_of_kingdom(pk):
		if int(a.get("supply_days", 30)) <= 8:
			out.append({"id": "STARVE", "label": "Đạo Quân Thiếu Lương (%d ngày)!" % int(a.get("supply_days", 0)), "icon": "res_food", "bg": Color("#5c1919"), "brd": Color("#f87171"), "action": "MILITARY", "pid": int(a["pid"])})
			break
	return out

func export_state() -> Dictionary:
	return {
		"council_cids": council_cids,
		"council_tasks": council_tasks,
		"active_policies": active_policies,
		"seasonal_petitions": seasonal_petitions,
		"journal_entries": journal_entries,
		"next_pet_id": _next_pet_id,
	}

func import_state(d: Dictionary, sim: MegaSim) -> void:
	if d.is_empty():
		init_for_world(sim)
		return
	council_cids.clear()
	for v in d.get("council_cids", [-1, -1, -1, -1, -1, -1]):
		council_cids.append(int(v))
	while council_cids.size() < 6:
		council_cids.append(-1)
	council_tasks = d.get("council_tasks", [{}, {}, {}, {}, {}, {}])
	active_policies.clear()
	for p in d.get("active_policies", []):
		active_policies.append(String(p))
	seasonal_petitions = d.get("seasonal_petitions", [])
	journal_entries = d.get("journal_entries", [])
	if journal_entries.is_empty():
		_init_journal_entries()
	_next_pet_id = int(d.get("next_pet_id", 1))
	sync_council_seats(sim)

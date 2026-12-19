extends RefCounted
class_name NavalTechSocietySys
## v4.4–v4.6 MODULE: QUÂN SỰ & HẢI QUÂN (#18–#25) · NỘI TRỊ & ÂM MƯU (#26–#33) · KINH TẾ, TECH 18 MỤC & AI 4 TÍNH CÁCH (#34–#39)

const SHIP_DEFS := {
	"light":     {"label": "Thuyền Chiến Nhẹ",   "gold": 70,  "iron": 10, "power": 12, "desc": "Cơ động nhanh, tuần tra & phong tỏa hải cảng"},
	"heavy":     {"label": "Chiến Hạm Hạng Nặng","gold": 140, "iron": 28, "power": 30, "desc": "Hỏa lực áp đảo trong hải chiến"},
	"transport": {"label": "Tàu Vận Tải",        "gold": 55,  "iron": 6,  "power": 5,  "desc": "Tiếp tế đường biển & chở quân đổ bộ"},
}

# #37: CÂY CÔNG NGHỆ 3 NHÁNH — 18 CÔNG NGHỆ & 4 THỜI ĐẠI
const TECH_TREE_18 := [
	# Nhánh QUÂN SỰ (6)
	{"id": "tm_1", "branch": "Quân Sự",    "tier": 1, "req": "",     "cost": 25, "title": "Rèn Thép Tiêu Chuẩn",   "desc": "+8% Sức mạnh Bộ binh"},
	{"id": "tm_2", "branch": "Quân Sự",    "tier": 2, "req": "tm_1", "cost": 40, "title": "Hậu Cần Chiến Dịch",    "desc": "Tăng tầm tiếp tế BFS 14 → 18 chặng"},
	{"id": "tm_3", "branch": "Quân Sự",    "tier": 3, "req": "tm_2", "cost": 60, "title": "Pháo Công Thành Nặng",  "desc": "+22% Tốc độ Vây thành"},
	{"id": "tm_4", "branch": "Quân Sự",    "tier": 4, "req": "tm_3", "cost": 85, "title": "Hải Quân Viễn Dương",   "desc": "+25% Sức chiến đấu Hạm đội"},
	{"id": "tm_5", "branch": "Quân Sự",    "tier": 5, "req": "tm_4", "cost": 115,"title": "Quân Nhu Siêu Tầm Xa",  "desc": "Tăng tầm tiếp tế BFS lên 22 chặng"},
	{"id": "tm_6", "branch": "Quân Sự",    "tier": 6, "req": "tm_5", "cost": 150,"title": "Quân Đoàn Hiện Đại",    "desc": "+15% Tấn công & Phòng thủ toàn quân"},
	# Nhánh KINH TẾ (6)
	{"id": "te_1", "branch": "Kinh Tế",    "tier": 1, "req": "",     "cost": 25, "title": "Luân Canh Ba Vụ",       "desc": "+12% Sản lượng Lương thực"},
	{"id": "te_2", "branch": "Kinh Tế",    "tier": 2, "req": "te_1", "cost": 40, "title": "Ngân Hàng & Tín Dụng",  "desc": "-20% Lãi suất nợ công & +10% Thương mại"},
	{"id": "te_3", "branch": "Kinh Tế",    "tier": 3, "req": "te_2", "cost": 60, "title": "Hải Cảng Giao Thương",  "desc": "+20% Doanh thu cảng biển"},
	{"id": "te_4", "branch": "Kinh Tế",    "tier": 4, "req": "te_3", "cost": 85, "title": "Xưởng Cơ Khí Thủy Lực", "desc": "+25% Khai thác Sắt & Công nghiệp"},
	{"id": "te_5", "branch": "Kinh Tế",    "tier": 5, "req": "te_4", "cost": 115,"title": "Chứng Khoán Thương Hội","desc": "+22% Doanh thu Thương mại toàn quốc"},
	{"id": "te_6", "branch": "Kinh Tế",    "tier": 6, "req": "te_5", "cost": 150,"title": "Kinh Tế Đế Chế",        "desc": "+18% Tổng thu nhập Ngân khố"},
	# Nhánh HÀNH CHÍNH (6)
	{"id": "ta_1", "branch": "Hành Chính", "tier": 1, "req": "",     "cost": 25, "title": "Sổ Hộ Khẩu Thống Nhất", "desc": "+8 Sức chứa Hành chính (giảm Quá tải)"},
	{"id": "ta_2", "branch": "Hành Chính", "tier": 2, "req": "ta_1", "cost": 40, "title": "Y Viện & Kiểm Dịch",    "desc": "-40% Nguy cơ & chi phí dập Dịch bệnh"},
	{"id": "ta_3", "branch": "Hành Chính", "tier": 3, "req": "ta_2", "cost": 60, "title": "Ngoại Giao Thường Trực","desc": "+1 Giới hạn Liên minh & +15% Điểm Ngoại giao"},
	{"id": "ta_4", "branch": "Hành Chính", "tier": 4, "req": "ta_3", "cost": 85, "title": "Hiến Pháp Cải Cách",    "desc": "+15 Sức chứa Hành chính & -15% Tham nhũng"},
	{"id": "ta_5", "branch": "Hành Chính", "tier": 5, "req": "ta_4", "cost": 115,"title": "Đại Học Quốc Gia",      "desc": "+30% Tốc độ tích lũy Điểm Công nghệ"},
	{"id": "ta_6", "branch": "Hành Chính", "tier": 6, "req": "ta_5", "cost": 150,"title": "Kỷ Nguyên Khai Sáng",   "desc": "+25 Sức chứa Hành chính & +15 Hài lòng dân"},
]

const AGE_NAMES := ["Kỷ Nguyên Phong Kiến", "Kỷ Nguyên Phục Hưng", "Kỷ Nguyên Đế Chế", "Kỷ Nguyên Khai Sáng"]
const AI_PERSONALITY_NAMES := ["Bành Trướng", "Thương Gia", "Phòng Thủ", "Ngoại Giao"]

# #18–#20: Hạm đội & Phong tỏa Hải cảng
var fleets: Array = []          # [{id, owner, pid, light, heavy, transport, blockading_pid}]
var _next_fleet_id := 1
var blockaded_provs: Dictionary = {} # pid -> fleet_id

# #24–#25: Tiêu thổ & Tướng địch bị bắt đòi tiền chuộc
var scorched_provs: Dictionary = {}  # pid -> months_left
var captured_generals: Array = []    # [{id, owner_k, captor_k, name, ransom_gold}]
var _next_cap_id := 1

# #26–#32: Nội chiến, Âm mưu Triều đình, Chuỗi sự kiện 3 hồi, Đại hội Diên Hồng
var active_rebellions: Array = []    # [{id, kid, pid, strength, leader_name, months}]
var active_plots: Array = []         # [{id, kid, cid, name, plot_type, desc, progress}]
var event_chain_stage: Dictionary = {} # chain_id -> int (0..3)
var last_diet_turn: int = -100
var active_diet: Dictionary = {}     # {faction_idx, goal_desc, target_turn, done}
var _next_reb_id := 1
var _next_plot_id := 1

# #34–#38: Thuế riêng từng tỉnh (0=Miễn thuế, 1=Chuẩn, 2=Cao), Dịch bệnh, Cây Công nghệ 18 mục, Tính cách AI
var prov_tax_mode: PackedByteArray = PackedByteArray()
var epidemic_provs: Dictionary = {}  # pid -> months_left
var k_techs: Dictionary = {}         # kid -> Array[String]
var k_ai_personality: PackedByteArray = PackedByteArray() # 0=Bành Trướng, 1=Thương Gia, 2=Phòng Thủ, 3=Ngoại Giao

func init_for_world(sim: MegaSim) -> void:
	fleets.clear(); _next_fleet_id = 1; blockaded_provs.clear()
	scorched_provs.clear(); captured_generals.clear(); _next_cap_id = 1
	active_rebellions.clear(); active_plots.clear(); event_chain_stage.clear()
	last_diet_turn = -100; active_diet = {}; _next_reb_id = 1; _next_plot_id = 1
	epidemic_provs.clear(); k_techs.clear()
	prov_tax_mode = PackedByteArray(); prov_tax_mode.resize(sim.province_count + 1); prov_tax_mode.fill(1)
	k_ai_personality = PackedByteArray(); k_ai_personality.resize(sim.kingdom_count)
	for k in range(sim.kingdom_count):
		k_ai_personality[k] = (k * 7 + int(sim.k_prov_count[k])) % 4
		k_techs[k] = []

func ensure_kingdom_capacity(new_kc: int) -> void:
	while k_ai_personality.size() < new_kc:
		var idx := k_ai_personality.size()
		k_ai_personality.append(idx % 4)
		k_techs[idx] = []

# ==============================================================================
# #18–#20: HẢI QUÂN, ĐÓNG TÀU, PHONG TỎA HẢI CẢNG & HẢI CHIẾN
# ==============================================================================
func build_fleet_ship(sim: MegaSim, kid: int, port_pid: int, ship_type: String) -> Dictionary:
	if port_pid <= 0 or port_pid > sim.province_count or sim.prov_owner[port_pid] != kid:
		return {"ok": false, "msg": "Chỉ đóng tàu tại tỉnh thuộc quyền kiểm soát của bạn."}
	if sim.prov_coastal[port_pid] == 0:
		return {"ok": false, "msg": "%s không phải tỉnh duyên hải / hải cảng!" % sim.get_province_name(port_pid)}
	if not SHIP_DEFS.has(ship_type):
		return {"ok": false, "msg": "Loại tàu không hợp lệ."}
	var sd: Dictionary = SHIP_DEFS[ship_type]
	if sim.k_gold[kid] < int(sd["gold"]) or sim.k_iron[kid] < int(sd["iron"]):
		return {"ok": false, "msg": "Cần %d Vàng & %d Sắt để đóng %s." % [int(sd["gold"]), int(sd["iron"]), sd["label"]]}
	sim.k_gold[kid] -= int(sd["gold"])
	sim.k_iron[kid] -= int(sd["iron"])
	var found: Dictionary = {}
	for fl in fleets:
		if int(fl["owner"]) == kid and int(fl["pid"]) == port_pid:
			found = fl; break
	if found.is_empty():
		found = {"id": _next_fleet_id, "owner": kid, "pid": port_pid, "light": 0, "heavy": 0, "transport": 0, "blockading_pid": -1}
		_next_fleet_id += 1
		fleets.append(found)
	found[ship_type] = int(found[ship_type]) + 1
	sim._log("HẢI QUÂN: %s hạ thủy 1 %s tại cảng %s!" % [sim.kingdoms[kid]["name"], sd["label"], sim.get_province_name(port_pid)])
	sim.state_updated.emit()
	return {"ok": true, "fleet_id": int(found["id"]), "msg": "Đã hạ thủy 1 %s tại %s!" % [sd["label"], sim.get_province_name(port_pid)]}

func get_fleet_power(fl: Dictionary, sim: MegaSim) -> float:
	var p := float(int(fl["light"]) * 12 + int(fl["heavy"]) * 30 + int(fl["transport"]) * 5)
	if has_tech(int(fl["owner"]), "tm_4"):
		p *= 1.25
	return p

func order_fleet_blockade(sim: MegaSim, fleet_id: int, target_port_pid: int) -> Dictionary:
	var fl: Dictionary = {}
	for f in fleets:
		if int(f["id"]) == fleet_id:
			fl = f; break
	if fl.is_empty():
		return {"ok": false, "msg": "Không tìm thấy hạm đội."}
	if target_port_pid <= 0 or target_port_pid > sim.province_count or sim.prov_coastal[target_port_pid] == 0:
		return {"ok": false, "msg": "Mục tiêu phải là tỉnh hải cảng."}
	var own := int(fl["owner"])
	var t_own := sim.prov_owner[target_port_pid]
	if t_own != own and not sim.is_at_war(own, t_own):
		return {"ok": false, "msg": "Cần ở trạng thái chiến tranh với %s để phong tỏa cảng!" % sim.kingdoms[t_own]["name"]}
	# Xóa phong tỏa cũ nếu có
	var old_b := int(fl.get("blockading_pid", -1))
	if old_b > 0 and int(blockaded_provs.get(old_b, -1)) == fleet_id:
		blockaded_provs.erase(old_b)
	fl["pid"] = target_port_pid
	fl["blockading_pid"] = target_port_pid if t_own != own else -1
	if t_own != own:
		blockaded_provs[target_port_pid] = fleet_id
		# Kiểm tra Hải chiến nếu có hạm đội địch đang đậu tại cảng này!
		for i in range(fleets.size() - 1, -1, -1):
			var ef: Dictionary = fleets[i]
			if int(ef["id"]) != fleet_id and int(ef["pid"]) == target_port_pid and sim.is_at_war(own, int(ef["owner"])):
				var my_p := get_fleet_power(fl, sim)
				var en_p := get_fleet_power(ef, sim)
				if my_p >= en_p:
					fleets.remove_at(i)
					sim._add_war_battle_score(own, int(ef["owner"]), 6.0)
					sim._log("HẢI CHIẾN: Hạm đội %s đánh chìm hạm đội %s ngoài khơi %s!" % [sim.kingdoms[own]["name"], sim.kingdoms[int(ef["owner"])]["name"], sim.get_province_name(target_port_pid)])
				else:
					fl["light"] = maxi(0, int(fl["light"]) - 1)
					fl["blockading_pid"] = -1
					blockaded_provs.erase(target_port_pid)
					sim.state_updated.emit()
					return {"ok": false, "msg": "Hạm đội bị hải quân %s đẩy lùi ngoài khơi %s!" % [sim.kingdoms[int(ef["owner"])]["name"], sim.get_province_name(target_port_pid)]}
				break
		sim._add_war_battle_score(own, t_own, 3.0)
		sim.state_updated.emit()
		return {"ok": true, "msg": "Hạm đội đã phong tỏa cảng %s (-60%% thương mại địch)!" % sim.get_province_name(target_port_pid)}
	sim.state_updated.emit()
	return {"ok": true, "msg": "Hạm đội đã cập cảng %s." % sim.get_province_name(target_port_pid)}

# ==============================================================================
# #21–#25: SAO CỰU BINH, LUYỆN QUÂN, TÁCH/GỘP QUÂN, TIÊU THỔ & ĐÒI TIỀN CHUỘC TƯỚNG
# ==============================================================================
func toggle_army_drill(sim: MegaSim, aid: int) -> Dictionary:
	var a := sim.get_army_by_id(aid)
	if a.is_empty():
		return {"ok": false, "msg": "Không tìm thấy đạo quân."}
	var cur := bool(a.get("drilling", false))
	a["drilling"] = not cur
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã %s Luyện Quân cho %s!" % ["BẬT" if not cur else "TẮT", String(a["general_name"])]}

func split_army(sim: MegaSim, aid: int) -> Dictionary:
	var a := sim.get_army_by_id(aid)
	if a.is_empty() or MegaSim.get_army_total(a) < 200:
		return {"ok": false, "msg": "Đạo quân cần ít nhất 200 lính để tách đôi."}
	var i2 := int(a["inf"]) / 2; var c2 := int(a["cav"]) / 2; var r2 := int(a["arc"]) / 2; var s2 := int(a["siege"]) / 2
	a["inf"] = int(a["inf"]) - i2; a["cav"] = int(a["cav"]) - c2; a["arc"] = int(a["arc"]) - r2; a["siege"] = int(a["siege"]) - s2
	var na := sim._spawn_army(int(a["owner"]), int(a["pid"]), i2, c2, r2, s2, "Phó Tướng " + String(a["general_name"]), maxi(1, int(a["general_atk"]) - 1), maxi(1, int(a["general_def"]) - 1), -1)
	na["morale"] = float(a["morale"])
	na["veterancy"] = float(a.get("veterancy", 0.0))
	sim._sync_kingdom_soldiers()
	sim.state_updated.emit()
	return {"ok": true, "new_id": int(na["id"]), "msg": "Đã tách đôi đạo quân thành 2 mũi tiến công tại %s!" % sim.get_province_name(int(a["pid"]))}

func merge_armies_at_province(sim: MegaSim, kid: int, pid: int) -> Dictionary:
	var at_p: Array = []
	for a in sim.armies:
		if int(a["owner"]) == kid and int(a["pid"]) == pid and not sim._is_in_battle(int(a["id"])):
			at_p.append(a)
	if at_p.size() < 2:
		return {"ok": false, "msg": "Cần ít nhất 2 đạo quân rảnh cùng đứng tại %s để hợp nhất." % sim.get_province_name(pid)}
	var main_a: Dictionary = at_p[0]
	for idx in range(1, at_p.size()):
		var sub: Dictionary = at_p[idx]
		main_a["inf"] = int(main_a["inf"]) + int(sub["inf"])
		main_a["cav"] = int(main_a["cav"]) + int(sub["cav"])
		main_a["arc"] = int(main_a["arc"]) + int(sub["arc"])
		main_a["siege"] = int(main_a["siege"]) + int(sub["siege"])
		sim.armies.erase(sub)
	sim._sync_kingdom_soldiers()
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã hợp nhất %d đạo quân thành 1 đại quân (%d lính) tại %s!" % [at_p.size(), MegaSim.get_army_total(main_a), sim.get_province_name(pid)]}

func scorch_earth_province(sim: MegaSim, kid: int, pid: int) -> Dictionary:
	if pid <= 0 or pid > sim.province_count or sim.prov_owner[pid] != kid:
		return {"ok": false, "msg": "Chỉ có thể Tiêu thổ trên tỉnh thuộc lãnh thổ mình."}
	scorched_provs[pid] = 12
	sim.prov_prosperity[pid] = maxf(0.0, sim.prov_prosperity[pid] - 18.0)
	sim.prov_unrest[pid] = minf(100.0, sim.prov_unrest[pid] + 10.0)
	sim._log("TIÊU THỔ KHÁNG CHIẾN: %s đốt kho lương tại %s (quân địch đi qua hao hụt nặng trong 12 tháng)!" % [sim.kingdoms[kid]["name"], sim.get_province_name(pid)])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã Tiêu thổ %s (12 tháng: quân địch vây thành bị cắt lương & hao quân nặng)!" % sim.get_province_name(pid)}

func record_captured_general(sim: MegaSim, captor_k: int, owner_k: int, gen_name: String) -> void:
	captured_generals.append({"id": _next_cap_id, "captor_k": captor_k, "owner_k": owner_k, "name": gen_name, "ransom": 180})
	_next_cap_id += 1
	if captor_k == sim.player_kingdom_idx:
		sim._log("BẮT SỐNG TƯỚNG ĐỊCH: Bắt giữ %s (%s) — Có thể đòi 180 Vàng tiền chuộc!" % [gen_name, sim.kingdoms[owner_k]["name"]])

func ransom_captured_general(sim: MegaSim, cap_id: int) -> Dictionary:
	for i in range(captured_generals.size()):
		var cg: Dictionary = captured_generals[i]
		if int(cg["id"]) == cap_id:
			var captor := int(cg["captor_k"])
			var owner := int(cg["owner_k"])
			var amt := int(cg["ransom"])
			var paid := mini(amt, maxi(60, sim.k_gold[owner]))
			sim.k_gold[owner] = maxi(0, sim.k_gold[owner] - paid)
			sim.k_gold[captor] += paid
			captured_generals.remove_at(i)
			sim._log("TIỀN CHUỘC TƯỚNG: %s trả +%d Vàng chuộc %s!" % [sim.kingdoms[owner]["name"], paid, cg["name"]])
			sim.state_updated.emit()
			return {"ok": true, "msg": "Đã trao trả %s và thu +%d Vàng tiền chuộc!" % [cg["name"], paid]}
	return {"ok": false, "msg": "Không tìm thấy tù binh tướng lĩnh."}

# ==============================================================================
# #26–#32: NỘI CHIẾN THỰC CHIẾN, HÔN NHÂN, ÂM MƯU TRIỀU ĐÌNH, PHONG TƯỚC & ĐẠI HỘI DIÊN HỒNG
# ==============================================================================
func trigger_rebellion_at(sim: MegaSim, kid: int, pid: int) -> Dictionary:
	if pid <= 0 or pid > sim.province_count or sim.prov_owner[pid] != kid:
		return {"ok": false, "msg": "Tỉnh không hợp lệ."}
	var str_n := clampi(int(sim.prov_pop[pid] / 12), 450, 2600)
	var reb := {"id": _next_reb_id, "kid": kid, "pid": pid, "strength": str_n, "leader_name": "Nghĩa Quân " + sim.get_province_name(pid), "months": 0}
	_next_reb_id += 1
	active_rebellions.append(reb)
	sim.prov_flags[pid] = 1
	sim._log("NỔI LOẠN THỰC CHIẾN: %s (%d quân) nổi dậy tại %s!" % [reb["leader_name"], str_n, sim.get_province_name(pid)])
	if kid == sim.player_kingdom_idx:
		sim.push_war_feed("NỔI LOẠN tại %s (%d quân)!" % [sim.get_province_name(pid), str_n], pid, "LOSS")
	sim.lut_dirty.emit()
	sim.state_updated.emit()
	return {"ok": true, "reb_id": int(reb["id"]), "msg": "Quân khởi nghĩa nổi dậy tại %s!" % sim.get_province_name(pid)}

func handle_rebellion(sim: MegaSim, reb_id: int, mode: String) -> Dictionary:
	for i in range(active_rebellions.size()):
		var r: Dictionary = active_rebellions[i]
		if int(r["id"]) == reb_id:
			var kid := int(r["kid"])
			var pid := int(r["pid"])
			match mode:
				"suppress":
					if sim.k_gold[kid] < 70 or sim.k_manpower[kid] < 200:
						return {"ok": false, "msg": "Cần 70 Vàng & 200 Nhân lực để điều quân dẹp loạn."}
					sim.k_gold[kid] -= 70; sim.k_manpower[kid] -= 200
					sim.prov_unrest[pid] = maxf(0.0, sim.prov_unrest[pid] - 35.0)
				"negotiate":
					prov_tax_mode[pid] = 0 # Miễn thuế tỉnh để xoa dịu
					sim.prov_unrest[pid] = maxf(0.0, sim.prov_unrest[pid] - 45.0)
				"pacify":
					if sim.k_gold[kid] < 110:
						return {"ok": false, "msg": "Cần 110 Vàng để phái Đại thần chiêu an."}
					sim.k_gold[kid] -= 110
					sim.prov_unrest[pid] = maxf(0.0, sim.prov_unrest[pid] - 55.0)
					if sim.pol_sys: sim.pol_sys.k_legitimacy[kid] = minf(100.0, sim.pol_sys.k_legitimacy[kid] + 5.0)
			sim.prov_flags[pid] = 0
			active_rebellions.remove_at(i)
			sim.lut_dirty.emit()
			sim.state_updated.emit()
			return {"ok": true, "msg": "Đã dập tắt cuộc nổi loạn tại %s!" % sim.get_province_name(pid)}
	return {"ok": false, "msg": "Không tìm thấy cuộc nổi loạn."}

func arrange_royal_marriage(sim: MegaSim, a: int, b: int) -> Dictionary:
	if a == b or sim.is_at_war(a, b):
		return {"ok": false, "msg": "Không thể kết thông gia khi đang chiến tranh."}
	if sim.k_gold[a] < 100 or sim.k_diplo_pts[a] < 10.0:
		return {"ok": false, "msg": "Cần 100 Vàng & 10 Điểm Ngoại giao để cử hành Quốc hôn."}
	sim.k_gold[a] -= 100; sim.k_diplo_pts[a] -= 10.0
	var d := sim.get_diplo(a, b).duplicate()
	d["rel"] = mini(100, int(d["rel"]) + 35)
	sim._save_diplo(a, b, d)
	if sim.bloc_sys:
		sim.bloc_sys.dynastic_ties.append({"a": a, "b": b, "year": sim.year, "desc": "Quốc hôn %s – %s" % [sim.kingdoms[a]["name"], sim.kingdoms[b]["name"]]})
	if sim.grand_dip_sys:
		sim.grand_dip_sys.add_trust(a, b, 15.0)
	sim._log("QUỐC HÔN: %s kết thông gia với %s (+35 Quan hệ, +15 Tin cậy)!" % [sim.kingdoms[a]["title"], sim.kingdoms[b]["title"]])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã cử hành Quốc hôn với %s (+35 Quan hệ, +15 Tin cậy)!" % sim.kingdoms[b]["title"]}

func grant_estate_to_char(sim: MegaSim, kid: int, cid: int) -> Dictionary:
	if not sim.dyn_sys or cid < 0 or cid >= sim.dyn_sys.char_count:
		return {"ok": false, "msg": "Nhân vật không hợp lệ."}
	if sim.k_gold[kid] < 65:
		return {"ok": false, "msg": "Cần 65 Vàng để ban thái ấp & phong tước."}
	sim.k_gold[kid] -= 65
	sim.dyn_sys.c_loyalty[cid] = minf(100.0, sim.dyn_sys.c_loyalty[cid] + 25.0)
	if sim.pol_sys:
		sim.pol_sys.k_autonomy[kid] = minf(100.0, sim.pol_sys.k_autonomy[kid] + 2.5)
	sim._log("PHONG TƯỚC: Ban thái ấp cho %s (+25%% Trung thành)!" % sim.dyn_sys.c_name[cid])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã phong tước & ban đất cho %s (+25%% Trung thành)!" % sim.dyn_sys.c_name[cid]}

func resolve_court_plot(sim: MegaSim, plot_id: int, action: String) -> Dictionary:
	for i in range(active_plots.size()):
		var pl: Dictionary = active_plots[i]
		if int(pl["id"]) == plot_id:
			var kid := int(pl["kid"])
			var cid := int(pl["cid"])
			var msg := ""
			match action:
				"imprison":
					if sim.dyn_sys and cid >= 0 and cid < sim.dyn_sys.char_count:
						sim.dyn_sys.c_loyalty[cid] = 15.0
					if sim.pol_sys: sim.pol_sys.k_corruption[kid] = maxf(0.0, sim.pol_sys.k_corruption[kid] - 6.0)
					msg = "Đã bắt giam kẻ chủ mưu %s (-6%% Tham nhũng)!" % pl["name"]
				"seize":
					sim.k_gold[kid] += 180
					if sim.pol_sys: sim.pol_sys.k_legitimacy[kid] = maxf(0.0, sim.pol_sys.k_legitimacy[kid] - 4.0)
					msg = "Tịch thu gia sản %s (+180 Vàng ngân khố)!" % pl["name"]
				_:
					if sim.dyn_sys and cid >= 0 and cid < sim.dyn_sys.char_count:
						sim.dyn_sys.c_loyalty[cid] = minf(100.0, sim.dyn_sys.c_loyalty[cid] + 20.0)
					msg = "Đã ân xá cho %s để thu phục nhân tâm (+20%% Trung thành)." % pl["name"]
			active_plots.remove_at(i)
			sim._log("XÉT XỬ TRIỀU ĐÌNH: " + msg)
			sim.state_updated.emit()
			return {"ok": true, "msg": msg}
	return {"ok": false, "msg": "Không tìm thấy âm mưu."}

func summon_royal_diet(sim: MegaSim, kid: int) -> Dictionary:
	if sim.turn - last_diet_turn < 60:
		return {"ok": false, "msg": "Cần chờ %d tháng nữa mới có thể triệu tập Đại Hội Diên Hồng." % (60 - (sim.turn - last_diet_turn))}
	last_diet_turn = sim.turn
	if sim.pol_sys:
		var fl: Array = sim.pol_sys.k_faction_loy[kid]
		for fi in range(4):
			fl[fi] = minf(100.0, float(fl[fi]) + 10.0)
		sim.pol_sys.k_legitimacy[kid] = minf(100.0, sim.pol_sys.k_legitimacy[kid] + 8.0)
	active_diet = {"desc": "Tăng thịnh vượng & giữ ngân khố > 500 trong 12 tháng", "target_turn": sim.turn + 12, "done": false}
	sim._log("ĐẠI HỘI DIÊN HỒNG: Triệu tập 4 Phe phái (+10 Trung thành toàn phe, +8 Chính danh)!")
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đại Hội Diên Hồng thành công rực rỡ (+10 Trung thành 4 phe, +8 Chính danh)!"}

# ==============================================================================
# #34–#37: THUẾ RIÊNG TỈNH, DỊCH BỆNH & CÁCH LY, CHỢ ĐEN & CÂY CÔNG NGHỆ 18 MỤC
# ==============================================================================
func set_province_tax_mode(sim: MegaSim, pid: int, mode: int) -> Dictionary:
	if pid <= 0 or pid > sim.province_count:
		return {"ok": false, "msg": "Tỉnh không hợp lệ."}
	prov_tax_mode[pid] = clampi(mode, 0, 2)
	var m_names: PackedStringArray = ["Miễn Thuế (-Bất ổn)", "Thuế Chuẩn", "Thuế Cao (+30% Thuế, +Bất ổn)"]
	var m_lbl: String = m_names[prov_tax_mode[pid]]
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã đặt chính sách thuế %s: %s!" % [sim.get_province_name(pid), m_lbl]}

func quarantine_epidemic(sim: MegaSim, kid: int, pid: int) -> Dictionary:
	if not epidemic_provs.has(pid):
		return {"ok": false, "msg": "Tỉnh này hiện không có dịch bệnh."}
	var cost := 48 if has_tech(kid, "ta_2") else 80
	if sim.k_gold[kid] < cost:
		return {"ok": false, "msg": "Cần %d Vàng để ban lệnh Cách ly & Phát thuốc." % cost}
	sim.k_gold[kid] -= cost
	epidemic_provs.erase(pid)
	sim._log("DẬP DỊCH: Cách ly thành công dịch bệnh tại %s (-%d Vàng)!" % [sim.get_province_name(pid), cost])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã dập tắt hoàn toàn dịch bệnh tại %s (-%d Vàng)!" % [sim.get_province_name(pid), cost]}

func buy_black_market(sim: MegaSim, kid: int, res_type: String) -> Dictionary:
	var cost := 115
	if sim.k_gold[kid] < cost:
		return {"ok": false, "msg": "Cần %d Vàng để mua hàng khẩn cấp qua Chợ Đen." % cost}
	sim.k_gold[kid] -= cost
	if sim.pol_sys:
		sim.pol_sys.k_corruption[kid] = minf(100.0, sim.pol_sys.k_corruption[kid] + 3.0)
	if res_type == "food":
		sim.k_food[kid] += 260
		sim.state_updated.emit()
		return {"ok": true, "msg": "Mua Chợ Đen: +260 Lương thực (-115 Vàng, +3%% Tham nhũng)."}
	sim.k_iron[kid] += 70
	sim.state_updated.emit()
	return {"ok": true, "msg": "Mua Chợ Đen: +70 Sắt thép (-115 Vàng, +3%% Tham nhũng)."}

func has_tech(kid: int, tid: String) -> bool:
	var arr: Array = k_techs.get(kid, [])
	return tid in arr

func get_current_age_index(kid: int) -> int:
	var cnt := (k_techs.get(kid, []) as Array).size()
	return clampi(cnt / 4, 0, 3)

func get_supply_range(kid: int) -> int:
	if has_tech(kid, "tm_5"): return 22
	if has_tech(kid, "tm_2"): return 18
	return 14

func unlock_tech_node(sim: MegaSim, kid: int, tid: String) -> Dictionary:
	var def: Dictionary = {}
	for t in TECH_TREE_18:
		if String(t["id"]) == tid:
			def = t; break
	if def.is_empty():
		return {"ok": false, "msg": "Công nghệ không tồn tại."}
	var arr: Array = k_techs.get(kid, [])
	if tid in arr:
		return {"ok": false, "msg": "Đã nghiên cứu công nghệ này rồi."}
	var req := String(def["req"])
	if req != "" and not (req in arr):
		return {"ok": false, "msg": "Cần nghiên cứu công nghệ tiền đề trước."}
	var cost := float(def["cost"])
	if sim.k_legacy_pts[kid] < cost:
		return {"ok": false, "msg": "Cần %.0f Điểm Công nghệ/Di sản." % cost}
	sim.k_legacy_pts[kid] -= cost
	arr.append(tid)
	k_techs[kid] = arr
	sim.k_tech_level[kid] = maxi(sim.k_tech_level[kid], 1 + arr.size() / 2)
	sim._log("CÔNG NGHỆ: %s phát minh '%s' (%s)!" % [sim.kingdoms[kid]["name"], def["title"], def["desc"]])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã nghiên cứu '%s': %s!" % [def["title"], def["desc"]]}

func monthly_tick(sim: MegaSim) -> void:
	ensure_kingdom_capacity(sim.kingdom_count)
	var pk := sim.player_kingdom_idx
	# 1. Đếm ngược Tiêu thổ & Dịch bệnh
	for pid in scorched_provs.keys():
		var m := int(scorched_provs[pid]) - 1
		if m <= 0: scorched_provs.erase(pid)
		else: scorched_provs[pid] = m
	for pid in epidemic_provs.keys():
		var m := int(epidemic_provs[pid]) - 1
		sim.prov_pop[int(pid)] = maxi(300, int(float(sim.prov_pop[int(pid)]) * 0.985))
		if m <= 0: epidemic_provs.erase(pid)
		else: epidemic_provs[pid] = m

	# 2. Luyện quân thời bình (#22) -> tăng Sao Cựu Binh (0..5)
	for a in sim.armies:
		if bool(a.get("drilling", false)) and (a["path"] as PackedInt32Array).is_empty():
			a["veterancy"] = minf(5.0, float(a.get("veterancy", 0.0)) + 0.18)
			a["morale"] = minf(100.0, float(a["morale"]) + 4.0)

	# 3. Sinh Âm mưu Triều đình nếu có quan chức trung thành < 35% (#28)
	if active_plots.size() < 2 and sim.dyn_sys and sim.turn % 4 == 0:
		for cid in range(sim.dyn_sys.char_count):
			if sim.dyn_sys.c_alive[cid] == 1 and sim.dyn_sys.c_kid[cid] == pk and sim.dyn_sys.c_role[cid] >= 4 and sim.dyn_sys.c_loyalty[cid] < 38.0:
				active_plots.append({"id": _next_plot_id, "kid": pk, "cid": cid, "name": sim.dyn_sys.c_name[cid], "plot_type": "biển thủ ngân khố", "desc": "Trùm Tình Báo phát hiện %s đang ngấm ngầm biển thủ công quỹ!" % sim.dyn_sys.c_name[cid], "progress": 30})
				_next_plot_id += 1
				break

	# 4. Kiểm tra Nội chiến nếu bất ổn Thủ đô > 78% (#26)
	var cap := int(sim.kingdoms[pk]["capital_idx"])
	if sim.prov_unrest[cap] > 78.0 and active_rebellions.is_empty():
		trigger_rebellion_at(sim, pk, cap)

	# 5. Hoàn thành cam kết Đại Hội Diên Hồng (#32)
	if not active_diet.is_empty() and not bool(active_diet.get("done", false)) and sim.turn >= int(active_diet.get("target_turn", 999999)):
		active_diet["done"] = true
		if sim.k_gold[pk] >= 500:
			sim.k_legacy_pts[pk] += 20.0
			sim._log("ĐẠI HỘI DIÊN HỒNG: Hoàn thành cam kết (+20 Điểm Di sản)!")

func export_state() -> Dictionary:
	return {
		"fleets": fleets, "nfid": _next_fleet_id, "block": blockaded_provs,
		"scorch": scorched_provs, "caps": captured_generals, "ncid": _next_cap_id,
		"rebs": active_rebellions, "plots": active_plots, "chains": event_chain_stage,
		"diet_t": last_diet_turn, "diet": active_diet, "ptax": prov_tax_mode,
		"epi": epidemic_provs, "techs": k_techs, "aip": k_ai_personality,
	}

func import_state(d: Dictionary, sim: MegaSim) -> void:
	if d.is_empty():
		init_for_world(sim)
		return
	fleets = d.get("fleets", []); _next_fleet_id = int(d.get("nfid", 1))
	blockaded_provs = d.get("block", {}); scorched_provs = d.get("scorch", {})
	captured_generals = d.get("caps", []); _next_cap_id = int(d.get("ncid", 1))
	active_rebellions = d.get("rebs", []); active_plots = d.get("plots", [])
	event_chain_stage = d.get("chains", {}); last_diet_turn = int(d.get("diet_t", -100))
	active_diet = d.get("diet", {}); prov_tax_mode = d.get("ptax", prov_tax_mode)
	epidemic_provs = d.get("epi", {}); k_techs = d.get("techs", {})
	k_ai_personality = d.get("aip", k_ai_personality)
	ensure_kingdom_capacity(sim.kingdom_count)

extends RefCounted
class_name PoliticsCivilWarSys
## Module ĐỐI NỘI (Hồn cốt của Kingdoms: The Age of Crowns) — Phase 3
## - Triều đình 5 Đại thần (Tể tướng, Thống soái, Quan Tài chính, Đại Giáo chủ, Trùm Tình báo)
## - 4 Phe phái Quyền lực (Quý tộc, Tăng lữ, Thương hội, Quân đội) với Ảnh hưởng & Trung thành
## - 3 Trụ cột Trị quốc: Chính danh (Legitimacy), Tham nhũng (Corruption), Quyền tự trị (Autonomy)
## - 6 Sắc lệnh Hoàng gia có đánh đổi thực sự (Player & 300+ AI dùng chung)
## - Tối hậu thư Triều đình & Nội chiến Ly khai tách Quốc gia ĐỘNG (bỏ giới hạn cứng 300 nước!)

const FACTION_NAMES := ["Quý Tộc Lãnh Địa", "Tăng Lữ Giáo Hội", "Hội Thương Nhân", "Giới Quân Đội"]
const COUNCIL_ROLES := [
	{"id": "chancellor", "title": "Tể Tướng", "bonus": "Giảm Tham nhũng & Tự trị", "portrait": 3},
	{"id": "marshal",    "title": "Thống Soái", "bonus": "Tăng Sĩ khí & Giảm Quân phí", "portrait": 2},
	{"id": "steward",    "title": "Quan Tài Chính", "bonus": "Tăng Thuế & Thương mại", "portrait": 4},
	{"id": "chaplain",   "title": "Đại Giáo Chủ", "bonus": "Tăng Chính danh & Giảm Bất ổn", "portrait": 1},
	{"id": "spymaster",  "title": "Trùm Tình Báo", "bonus": "Phản gián & Ngừa Đảo chính", "portrait": 0},
]

const DECREES := [
	{"id": "anti_corruption", "title": "Thanh Trừng Tham Nhũng", "cost_gold": 80, "cost_food": 0,
	 "desc": "-12% Tham nhũng · +5 Chính danh | -14 Trung thành Quý tộc"},
	{"id": "centralize", "title": "Tập Quyền Hành Chính", "cost_gold": 60, "cost_food": 0,
	 "desc": "-10% Quyền tự trị · +5% hiệu quả Thuế | -12 Trung thành Quý tộc"},
	{"id": "merchant_charter", "title": "Bảo Hộ Thương Hội", "cost_gold": 50, "cost_food": 0,
	 "desc": "+16 Trung thành Thương hội · +12% Thương mại | +10 Ảnh hưởng Thương hội, -8 Quý tộc"},
	{"id": "royal_alms", "title": "Phát Chẩn & Đại Xá", "cost_gold": 110, "cost_food": 120,
	 "desc": "-10% Bất ổn toàn quốc · +12 Tăng lữ · +8 Chính danh"},
	{"id": "noble_privileges", "title": "Ban Đặc Quyền Quý Tộc", "cost_gold": 0, "cost_food": 0,
	 "desc": "+20 Trung thành Quý tộc · +250 Nhân lực | +8% Quyền tự trị, +10 Ảnh hưởng Quý tộc"},
	{"id": "martial_law", "title": "Thiết Quân Luật", "cost_gold": 40, "cost_food": 0,
	 "desc": "-14% Bất ổn · +15 Trung thành Quân đội | +12 Ảnh hưởng Quân đội, -8 Chính danh, -12 Thương hội"},
]

const MINISTER_NAMES := [
	"Thượng Thư Trần Quang Khải", "Thái Úy Lý Thường Kiệt", "Quốc Sư Nguyễn Minh Không", "Đô Đốc Phạm Ngũ Lão",
	"Ngự Sử Đinh Liệt", "Học Sĩ Lê Văn Hưu", "Quận Chúa Hoàng Ngọc Hân", "Tiết Độ Sứ Ngô Quyền",
	"Quốc Công Vũ Văn Dũng", "Thái Sư Bùi Đắc Tuyên", "Thương Trưởng Dương Đình Nghệ", "Thủy Sư Đặng Tất"
]

# SoA arrays indexed by kingdom_idx (tự mở rộng động khi có Quốc gia ly khai mới!)
var k_legitimacy: PackedFloat32Array = PackedFloat32Array()
var k_corruption: PackedFloat32Array = PackedFloat32Array()
var k_autonomy: PackedFloat32Array = PackedFloat32Array()
var k_faction_loy: Array = [] # [k] -> [nobles, clergy, merchants, army] (0..100)
var k_faction_inf: Array = [] # [k] -> [nobles, clergy, merchants, army] (0..100)
var k_decree_cd: PackedInt32Array = PackedInt32Array() # cooldown tháng
var k_merchant_bonus: PackedInt32Array = PackedInt32Array() # số tháng còn thưởng thương hội
var player_council: Array = [] # 5 Dictionary cho Triều đình người chơi
var ultimatum_cooldown := 0

func init_for_world(sim: MegaSim) -> void:
	var kc := sim.kingdom_count
	k_legitimacy = PackedFloat32Array(); k_legitimacy.resize(kc)
	k_corruption = PackedFloat32Array(); k_corruption.resize(kc)
	k_autonomy = PackedFloat32Array(); k_autonomy.resize(kc)
	k_decree_cd = PackedInt32Array(); k_decree_cd.resize(kc)
	k_merchant_bonus = PackedInt32Array(); k_merchant_bonus.resize(kc)
	k_faction_loy.clear(); k_faction_loy.resize(kc)
	k_faction_inf.clear(); k_faction_inf.resize(kc)

	for k in range(kc):
		var pc := sim.k_prov_count[k]
		k_legitimacy[k] = 74.0 + float(k % 15)
		k_corruption[k] = 6.0 + float(pc) * 0.14
		k_autonomy[k] = 10.0 + float(pc) * 0.28
		k_faction_loy[k] = [62.0, 65.0, 60.0, 68.0]
		k_faction_inf[k] = [34.0, 22.0, 22.0, 22.0]

	init_player_council(sim.rng)
	ultimatum_cooldown = 0

func init_player_council(rng: RandomNumberGenerator) -> void:
	player_council.clear()
	for i in range(COUNCIL_ROLES.size()):
		var r: Dictionary = COUNCIL_ROLES[i]
		player_council.append({
			"role_id": r["id"],
			"title": r["title"],
			"bonus": r["bonus"],
			"name": MINISTER_NAMES[(i * 2 + rng.randi() % 3) % MINISTER_NAMES.size()],
			"skill": 2 + (rng.randi() % 3), # 2..4
			"loyalty": 65.0 + float(rng.randi() % 20),
			"portrait": int(r["portrait"]),
		})

func ensure_kingdom_capacity(new_kc: int) -> void:
	while k_legitimacy.size() < new_kc:
		k_legitimacy.append(62.0)
		k_corruption.append(8.0)
		k_autonomy.append(12.0)
		k_decree_cd.append(0)
		k_merchant_bonus.append(0)
		k_faction_loy.append([70.0, 65.0, 62.0, 78.0])
		k_faction_inf.append([32.0, 20.0, 20.0, 28.0])

func get_council_skill(role_idx: int) -> int:
	if role_idx >= 0 and role_idx < player_council.size():
		return int(player_council[role_idx]["skill"])
	return 2

func replace_minister(sim: MegaSim, role_idx: int) -> Dictionary:
	var pk := sim.player_kingdom_idx
	if role_idx < 0 or role_idx >= player_council.size():
		return {"ok": false, "msg": "Ghế đại thần không hợp lệ."}
	if sim.k_gold[pk] < 60:
		return {"ok": false, "msg": "Cần 60 Vàng để tuyển chọn đại thần mới."}
	sim.k_gold[pk] -= 60
	var m: Dictionary = player_council[role_idx]
	m["name"] = MINISTER_NAMES[sim.rng.randi() % MINISTER_NAMES.size()]
	m["skill"] = clampi(2 + (sim.rng.randi() % 4), 2, 5)
	m["loyalty"] = 72.0 + float(sim.rng.randi() % 20)
	player_council[role_idx] = m
	sim._log("TRIỀU ĐÌNH: Bổ nhiệm %s giữ chức %s (Năng lực %d/5)." % [m["name"], m["title"], int(m["skill"])])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã bổ nhiệm %s làm %s (Năng lực %d/5)!" % [m["name"], m["title"], int(m["skill"])]}

func enact_decree(sim: MegaSim, kid: int, decree_id: String) -> Dictionary:
	if kid < 0 or kid >= k_legitimacy.size():
		return {"ok": false, "msg": "Quốc gia không hợp lệ."}
	if k_decree_cd[kid] > 0:
		return {"ok": false, "msg": "Triều đình cần chờ %d tháng nữa để ban sắc lệnh tiếp theo." % k_decree_cd[kid]}
	var dec := {}
	for d in DECREES:
		if d["id"] == decree_id:
			dec = d; break
	if dec.is_empty():
		return {"ok": false, "msg": "Sắc lệnh không tồn tại."}
	var cg := int(dec["cost_gold"])
	var cf := int(dec["cost_food"])
	if sim.k_gold[kid] < cg or sim.k_food[kid] < cf:
		return {"ok": false, "msg": "Thiếu tài nguyên (Cần %d Vàng, %d Lương)." % [cg, cf]}

	sim.k_gold[kid] -= cg
	sim.k_food[kid] -= cf
	k_decree_cd[kid] = 3
	var loy: Array = k_faction_loy[kid]
	var inf: Array = k_faction_inf[kid]

	match decree_id:
		"anti_corruption":
			k_corruption[kid] = maxf(0.0, k_corruption[kid] - 12.0)
			k_legitimacy[kid] = minf(100.0, k_legitimacy[kid] + 5.0)
			loy[0] = maxf(0.0, float(loy[0]) - 14.0)
		"centralize":
			k_autonomy[kid] = maxf(0.0, k_autonomy[kid] - 10.0)
			loy[0] = maxf(0.0, float(loy[0]) - 12.0)
			inf[3] = minf(100.0, float(inf[3]) + 6.0)
		"merchant_charter":
			loy[2] = minf(100.0, float(loy[2]) + 16.0)
			inf[2] = minf(100.0, float(inf[2]) + 10.0)
			loy[0] = maxf(0.0, float(loy[0]) - 8.0)
			k_merchant_bonus[kid] = 12
		"royal_alms":
			loy[1] = minf(100.0, float(loy[1]) + 12.0)
			k_legitimacy[kid] = minf(100.0, k_legitimacy[kid] + 8.0)
			for pid in range(1, sim.province_count + 1):
				if sim.prov_owner[pid] == kid:
					sim.prov_unrest[pid] = maxf(0.0, sim.prov_unrest[pid] - 10.0)
		"noble_privileges":
			loy[0] = minf(100.0, float(loy[0]) + 20.0)
			inf[0] = minf(100.0, float(inf[0]) + 10.0)
			k_autonomy[kid] = minf(80.0, k_autonomy[kid] + 8.0)
			sim.k_manpower[kid] += 250
		"martial_law":
			loy[3] = minf(100.0, float(loy[3]) + 15.0)
			inf[3] = minf(100.0, float(inf[3]) + 12.0)
			loy[2] = maxf(0.0, float(loy[2]) - 12.0)
			k_legitimacy[kid] = maxf(0.0, k_legitimacy[kid] - 8.0)
			for pid in range(1, sim.province_count + 1):
				if sim.prov_owner[pid] == kid:
					sim.prov_unrest[pid] = maxf(0.0, sim.prov_unrest[pid] - 14.0)

	k_faction_loy[kid] = loy
	k_faction_inf[kid] = inf
	if kid == sim.player_kingdom_idx:
		sim._log("SẮC LỆNH ĐỐI NỘI: Ban hành '%s'!" % dec["title"])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã ban hành sắc lệnh '%s'!" % dec["title"]}

func get_tax_efficiency_mult(kid: int) -> float:
	if kid < 0 or kid >= k_corruption.size():
		return 1.0
	var corr_loss := k_corruption[kid] * 0.0055
	var auto_loss := k_autonomy[kid] * 0.0045
	return clampf(1.0 - corr_loss - auto_loss, 0.35, 1.25)

func get_civil_war_risk(kid: int) -> float:
	if kid < 0 or kid >= k_faction_loy.size():
		return 0.0
	var loy: Array = k_faction_loy[kid]
	var inf: Array = k_faction_inf[kid]
	var max_risk := 0.0
	for i in range(4):
		var l := float(loy[i])
		var f := float(inf[i])
		if l < 45.0:
			max_risk = maxf(max_risk, ((45.0 - l) / 45.0) * (0.5 + f / 100.0) * 100.0)
	if k_legitimacy[kid] < 35.0:
		max_risk += (35.0 - k_legitimacy[kid]) * 0.8
	return clampf(max_risk, 0.0, 100.0)

func step_month(sim: MegaSim) -> void:
	ultimatum_cooldown = maxi(0, ultimatum_cooldown - 1)
	var pk := sim.player_kingdom_idx
	var kc := sim.kingdom_count
	ensure_kingdom_capacity(kc)

	for k in range(kc):
		if sim.k_prov_count[k] <= 0:
			continue
		if k_decree_cd[k] > 0:
			k_decree_cd[k] -= 1
		if k_merchant_bonus[k] > 0:
			k_merchant_bonus[k] -= 1

		var tax_i := sim.k_tax_level[k]
		var at_war := not sim.get_war_enemies(k).is_empty()
		var loy: Array = k_faction_loy[k]
		var inf: Array = k_faction_inf[k]

		# Cập nhật Tham nhũng, Tự trị & Chính danh dựa trên quy mô & Đại thần
		var chanc_skill := get_council_skill(0) if k == pk else 2
		var chap_skill := get_council_skill(3) if k == pk else 2
		var size_press := float(sim.k_prov_count[k]) * 0.012
		k_corruption[k] = clampf(k_corruption[k] + size_press - float(chanc_skill) * 0.14, 0.0, 75.0)
		k_autonomy[k] = clampf(k_autonomy[k] + size_press * 1.1 - float(chanc_skill) * 0.12, 0.0, 80.0)
		var leg_d := (float(chap_skill) * 0.18) - (0.6 if sim.k_food[k] <= 0 else 0.0) - (0.35 if tax_i == 3 else 0.0)
		k_legitimacy[k] = clampf(k_legitimacy[k] + leg_d, 0.0, 100.0)

		# Phản ứng 4 Phe phái với Đối nội & Đối ngoại!
		var tax_pen := -1.8 if tax_i == 3 else (-0.6 if tax_i == 2 else (0.5 if tax_i == 0 else 0.1))
		loy[0] = clampf(float(loy[0]) + tax_pen + (0.2 if k_autonomy[k] > 25.0 else -0.1), 0.0, 100.0) # Quý tộc
		loy[1] = clampf(float(loy[1]) + (0.3 if k_legitimacy[k] > 60.0 else -0.5), 0.0, 100.0) # Tăng lữ
		loy[2] = clampf(float(loy[2]) + tax_pen * 1.3 + (-1.2 if at_war else 0.4), 0.0, 100.0) # Thương hội
		loy[3] = clampf(float(loy[3]) + (0.7 if at_war else -0.2) + (-1.8 if sim.k_gold[k] <= 0 else 0.1), 0.0, 100.0) # Quân đội
		if at_war:
			inf[3] = minf(85.0, float(inf[3]) + 0.6)
		k_faction_loy[k] = loy
		k_faction_inf[k] = inf

		# Kiểm tra Khủng hoảng Đối nội -> Tối hậu thư hoặc Nội chiến Ly khai động!
		if k == pk and ultimatum_cooldown <= 0:
			for fi in range(4):
				if float(loy[fi]) <= 24.0 and float(inf[fi]) >= 50.0:
					ultimatum_cooldown = 8
					_emit_faction_ultimatum(sim, fi)
					break
		elif k != pk and sim.k_prov_count[k] >= 18 and kc < 340 and sim.rng.randf() < 0.004:
			# AI cũng gặp Nội chiến ly khai khi bất mãn cao!
			if get_civil_war_risk(k) >= 62.0:
				spawn_civil_war_rebel(sim, k, 0)

func _emit_faction_ultimatum(sim: MegaSim, faction_idx: int) -> void:
	var fname: String = FACTION_NAMES[faction_idx]
	sim.royal_event_triggered.emit({
		"id": "evt_faction_ultimatum_%d" % faction_idx,
		"title": "TỐI HẬU THƯ TỪ %s!" % fname.to_upper(),
		"image": "res://assets/ui/royal_court_bg.jpg",
		"desc": "Phe %s phẫn nộ trước chính sách hiện tại và đe dọa phát động Nội chiến Ly khai nếu Hoàng gia không nhượng bộ!" % fname,
		"options": [
			{"label": "Nhượng bộ trước yêu sách, trích ngân khố xoa dịu và hạ thuế để giữ yên đất nước.", "gold": -150, "ultimatum_appease": faction_idx, "outcome_text": "Phe %s tạm rút quân trước sự nhượng bộ của Hoàng gia, nhưng uy nghiêm triều đình bị lung lay." % fname},
			{"label": "Cự tuyệt tối hậu thư! Kiên quyết bảo vệ quyền uy tối cao của Hoàng gia!", "ultimatum_rebel": faction_idx, "outcome_text": "Phe %s chính thức phất cờ khởi nghĩa, tách lãnh thổ biên giới phát động NỘI CHIẾN LY KHAI!" % fname},
		]
	})

## BỎ GIỚI HẠN CỨNG 300 QUỐC GIA: Tách một cụm tỉnh thành Quốc gia Nổi dậy ĐỘNG!
func spawn_civil_war_rebel(sim: MegaSim, target_kid: int, faction_idx: int) -> int:
	if target_kid < 0 or target_kid >= sim.kingdom_count or sim.k_prov_count[target_kid] < 6:
		return -1
	var parent_k: Dictionary = sim.kingdoms[target_kid]
	var parent_cap := int(parent_k["capital_idx"])

	# Chọn 25..30% tỉnh biên giới (khác thủ đô) để tách thành Quốc gia Nổi dậy
	var candidates: Array[int] = []
	for pid in sim.k_border_provs[target_kid]:
		if pid != parent_cap and sim.prov_owner[pid] == target_kid:
			candidates.append(pid)
	if candidates.size() < 3:
		for pid in range(1, sim.province_count + 1):
			if pid != parent_cap and sim.prov_owner[pid] == target_kid:
				candidates.append(pid)
				if candidates.size() >= 6:
					break
	var take_n := clampi(sim.k_prov_count[target_kid] / 4, 3, mini(12, candidates.size()))
	if take_n < 2:
		return -1

	var new_kid := sim.kingdom_count
	var rebel_cap := candidates[0]
	var base_c := Color(parent_k["color"])
	var reb_col := Color.from_hsv(fmod(base_c.h + 0.42, 1.0), 0.72, 0.78)
	var reb_name := "Nghĩa Quân %s" % String(parent_k["name"])

	sim.kingdoms.append({
		"idx": new_kid,
		"id": "k_rebel_%d" % new_kid,
		"name": reb_name,
		"title": "Phiến Quân %s" % String(parent_k["name"]),
		"color": "#" + reb_col.to_html(false),
		"continent": int(parent_k["continent"]),
		"capital_idx": rebel_cap,
		"label_pos": [sim.prov_cx[rebel_cap], sim.prov_cy[rebel_cap]],
		"personality": "AGGRESSIVE",
	})
	sim.kingdom_count += 1
	sim.k_gold.append(220)
	sim.k_food.append(350)
	sim.k_iron.append(120)
	sim.k_manpower.append(450)
	sim.k_soldiers.append(0)
	sim.k_prov_count.append(0)
	sim.k_tax_level.append(1)
	sim.k_budget_goods.append(0.10)
	sim.k_budget_research.append(0.08)
	sim.k_legacy_pts.append(10.0)
	sim.k_tech_level.append(sim.k_tech_level[target_kid])
	sim.k_diplo_pts.append(10.0)
	sim.k_vassal_of.append(-1)
	sim.k_culture.append(sim.k_culture[target_kid])
	sim.k_religion.append(sim.k_religion[target_kid])
	sim.k_faction_loyalty.append([70.0, 65.0, 65.0, 80.0])
	ensure_kingdom_capacity(sim.kingdom_count)
	if sim.econ_sys:
		sim.econ_sys.ensure_kingdom_capacity(sim.kingdom_count)

	for i in range(take_n):
		var pid := candidates[i]
		sim.prov_owner[pid] = new_kid
		sim.prov_occupied_by[pid] = -1
		sim.prov_unrest[pid] = 10.0
		sim.prov_flags[pid] = 0
		sim.k_prov_count[target_kid] -= 1
		sim.k_prov_count[new_kid] += 1

	sim._spawn_army(new_kid, rebel_cap, 260 + take_n * 25, 90, 110, 40, "Thủ Lĩnh %s" % FACTION_NAMES[faction_idx], 3, 3)
	sim._sync_kingdom_soldiers()
	sim.rebuild_border_cache()
	sim.declare_war(new_kid, target_kid)

	# Xoa dịu bớt phe phái cũ tại mẫu quốc sau khi phần tử cực đoan đã tách ra
	var loy: Array = k_faction_loy[target_kid]
	loy[faction_idx] = 52.0
	k_faction_loy[target_kid] = loy

	sim._log("NỘI CHIẾN LY KHAI: %s tách %d tỉnh khỏi %s thành quốc gia mới (#%d)!" % [
		reb_name, take_n, parent_k["title"], new_kid + 1
	])
	sim.lut_dirty.emit()
	sim.state_updated.emit()
	return new_kid

func export_state() -> Dictionary:
	return {
		"k_legitimacy": k_legitimacy, "k_corruption": k_corruption, "k_autonomy": k_autonomy,
		"k_faction_loy": k_faction_loy, "k_faction_inf": k_faction_inf,
		"k_decree_cd": k_decree_cd, "k_merchant_bonus": k_merchant_bonus,
		"player_council": player_council,
	}

func import_state(d: Dictionary, kc: int) -> void:
	if d.is_empty():
		ensure_kingdom_capacity(kc)
		return
	k_legitimacy = d.get("k_legitimacy", k_legitimacy)
	k_corruption = d.get("k_corruption", k_corruption)
	k_autonomy = d.get("k_autonomy", k_autonomy)
	k_faction_loy = d.get("k_faction_loy", k_faction_loy)
	k_faction_inf = d.get("k_faction_inf", k_faction_inf)
	k_decree_cd = d.get("k_decree_cd", k_decree_cd)
	k_merchant_bonus = d.get("k_merchant_bonus", k_merchant_bonus)
	player_council = d.get("player_council", player_council)
	ensure_kingdom_capacity(kc)

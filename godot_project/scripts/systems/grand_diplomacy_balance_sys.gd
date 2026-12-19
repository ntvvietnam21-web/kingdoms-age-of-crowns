extends RefCounted
class_name GrandDiplomacyBalanceSys
## v4.2–v4.3 MODULE: ĐẠI TU NGOẠI GIAO CHỐNG SPAM (#01–#10) & CÂN BẰNG CHỐNG QUÁ DỄ/QUÁ KHÓ (#11–#17)
## - #01: Chi phí & Hồi chiêu 6 tháng cho Cải Thiện / Phỉ Báng
## - #02: Bảng điểm Đánh Giá Liên Minh công khai (EU4/CK3 Acceptance Score)
## - #03: Giới hạn tối đa 3 Liên minh (mở rộng qua Công nghệ/Di sản)
## - #04: Kẻ Thù Truyền Kiếp (Rivals — tối đa 3 nước)
## - #05: Độ Tin Cậy (Trust 0..100) & Uy Tín Quốc Tế (Reputation 0..100)
## - #06: Chiến Phí Trả Góp Theo Tháng (War Reparations — 10% thu nhập trong 60 tháng)
## - #07: Đe Dọa Chiến Tranh (Threaten War — ép nhượng tỉnh biên giới khi quân lực >= 3x)
## - #08: Mạng Lưới Gián Điệp Tích Lũy (Spy Network 0..100%) + 4 Đòn Hiểm
## - #09: Đình Chiến Trắng (White Peace khi chiến tranh bế tắc > 24 tháng)
## - #10: Ân Tình Đồng Minh (Favors 0..100) cho Gọi Đồng Minh Tấn Công
## - #11: Quá Tải Hành Chính (Overextension) khi vượt ngưỡng quản trị
## - #12: Kiệt Quệ Chiến Tranh (War Exhaustion 0..100%)
## - #13: Liên Minh Ngăn Chặn (Aggressive Expansion & Coalition)
## - #14: Thưởng Phòng Thủ Quê Hương cho Tiểu Quốc (< 20 tỉnh: +15% Thủ, -20% Quân phí)
## - #15: Thuê Lính Đánh Thuê Cứu Quốc (3 Đoàn Lính Đánh Thuê độc lập)
## - #16: Giới hạn AI Đánh Hội Đồng theo 5 Mức Độ Khó
## - #17: Tuyên Bố Phá Sản (Bankruptcy — xóa sạch nợ, -35% sĩ khí trong 24 tháng)

const MERC_COMPANIES := [
	{"id": "merc_iron",  "name": "Thiết Hổ Đánh Thuê Đoàn",   "cost": 180, "inf": 450, "cav": 120, "arc": 150, "siege": 0,  "desc": "720 quân tinh nhuệ xuất trận ngay tại Thủ đô (không tốn Nhân lực)"},
	{"id": "merc_steppe","name": "Thảo Nguyên Phi Kỵ Đoàn",   "cost": 240, "inf": 200, "cav": 420, "arc": 180, "siege": 0,  "desc": "800 kỵ cung cơ động cực nhanh, chuyên cắt đường lương địch"},
	{"id": "merc_siege", "name": "Hắc Pháo Công Thành Đoàn",  "cost": 290, "inf": 400, "cav": 100, "arc": 150, "siege": 220,"desc": "870 quân kèm pháo công thành chuyên phá pháo đài cấp cao"},
]

# Thiết lập Độ Khó & Kịch Bản (#40)
var difficulty_idx: int = 2 # 0=Rất Dễ, 1=Dễ, 2=Bình Thường, 3=Khó, 4=Rất Khó
var scenario_id: String = "origin_1000"

# Nhóm A: Dữ liệu Ngoại giao sâu
var diplo_cooldowns: Dictionary = {}   # "a__b__act" -> turn_ready
var k_rivals: Dictionary = {}          # kid -> Array[int] (max 3)
var k_trust: Dictionary = {}           # "a__b" -> float (0..100, default 50)
var k_favors: Dictionary = {}          # "a__b" -> float (0..100, default 10)
var k_reputation: PackedFloat32Array = PackedFloat32Array() # 0..100
var k_ae: PackedFloat32Array = PackedFloat32Array()         # Aggressive Expansion 0..100
var spy_networks: Dictionary = {}      # "spy_k__target_k" -> float (0..100)
var war_reparations: Array = []        # [{payer, receiver, months_left}]
var war_start_turn: Dictionary = {}    # "low__high" -> turn

# Nhóm B: Dữ liệu Cân bằng
var k_war_exhaustion: PackedFloat32Array = PackedFloat32Array() # 0..100
var k_bankrupt_months: PackedInt32Array = PackedInt32Array()    # >0 = đang phá sản
var k_claims: Dictionary = {}          # "kid__pid" -> true (Fabricate Claim -20% warscore cost)

func init_for_world(sim: MegaSim) -> void:
	var kc := sim.kingdom_count
	k_reputation = PackedFloat32Array(); k_reputation.resize(kc); k_reputation.fill(65.0)
	k_ae = PackedFloat32Array(); k_ae.resize(kc); k_ae.fill(0.0)
	k_war_exhaustion = PackedFloat32Array(); k_war_exhaustion.resize(kc); k_war_exhaustion.fill(0.0)
	k_bankrupt_months = PackedInt32Array(); k_bankrupt_months.resize(kc); k_bankrupt_months.fill(0)
	diplo_cooldowns.clear()
	k_rivals.clear()
	k_trust.clear()
	k_favors.clear()
	spy_networks.clear()
	war_reparations.clear()
	war_start_turn.clear()
	k_claims.clear()

func ensure_kingdom_capacity(new_kc: int) -> void:
	while k_reputation.size() < new_kc:
		k_reputation.append(60.0)
		k_ae.append(0.0)
		k_war_exhaustion.append(0.0)
		k_bankrupt_months.append(0)

# ==============================================================================
# #40: ÁP DỤNG 5 ĐỘ KHÓ & 4 KỊCH BẢN KHỞI ĐẦU THẬT
# ==============================================================================
func apply_campaign_config(sim: MegaSim, diff_idx: int, scen_id: String) -> void:
	difficulty_idx = clampi(diff_idx, 0, 4)
	scenario_id = scen_id
	var pk := sim.player_kingdom_idx
	var g_mults := [1.6, 1.3, 1.0, 0.8, 0.65]
	var f_mults := [1.5, 1.25, 1.0, 0.85, 0.7]
	sim.k_gold[pk] = int(float(sim.k_gold[pk]) * float(g_mults[difficulty_idx]))
	sim.k_food[pk] = int(float(sim.k_food[pk]) * float(f_mults[difficulty_idx]))
	match scen_id:
		"great_war":
			sim.year = 1050
			for k in range(1, mini(14, sim.kingdom_count - 1), 2):
				if k != pk and k + 1 != pk:
					sim.declare_war(k, k + 1, false)
		"imperial_age":
			sim.year = 1120
			for k in range(sim.kingdom_count):
				sim.k_tech_level[k] = maxi(sim.k_tech_level[k], 3)
				sim.k_gold[k] += 400
		"peace_sandbox":
			sim.year = 1000
			sim.k_gold[pk] += 350
			sim.k_food[pk] += 400
		_:
			sim.year = 1000

# ==============================================================================
# #01–#05: ĐẠI TU NGOẠI GIAO CHỐNG SPAM & BẢNG ĐÁNH GIÁ LIÊN MINH (ACCEPTANCE SCORE)
# ==============================================================================
func _pair_key(a: int, b: int) -> String:
	return ("%d__%d" % [a, b]) if a < b else ("%d__%d" % [b, a])

func get_trust(a: int, b: int) -> float:
	return float(k_trust.get(_pair_key(a, b), 50.0))

func add_trust(a: int, b: int, delta: float) -> void:
	var pk := _pair_key(a, b)
	k_trust[pk] = clampf(get_trust(a, b) + delta, 0.0, 100.0)

func get_favors(a: int, b: int) -> float:
	return float(k_favors.get("%d__%d" % [a, b], 10.0))

func add_favors(a: int, b: int, delta: float) -> void:
	var fk := "%d__%d" % [a, b]
	k_favors[fk] = clampf(get_favors(a, b) + delta, 0.0, 100.0)

func is_on_cooldown(sim: MegaSim, a: int, b: int, act: String) -> int:
	var ck := "%d__%d__%s" % [a, b, act]
	var ready_t := int(diplo_cooldowns.get(ck, 0))
	return maxi(0, ready_t - sim.turn)

func set_cooldown(sim: MegaSim, a: int, b: int, act: String, months: int) -> void:
	diplo_cooldowns["%d__%d__%s" % [a, b, act]] = sim.turn + months

func get_alliance_count(sim: MegaSim, kid: int) -> int:
	var cnt := 0
	for key in sim.sparse_diplomacy.keys():
		if sim._key_has(key, kid) and String(sim.sparse_diplomacy[key].get("status", "")) == "ALLIANCE":
			cnt += 1
	return cnt

func get_max_alliances(sim: MegaSim, kid: int) -> int:
	var base := 3
	if sim.has_legacy(kid, "dip_1"): base += 1
	if sim.has_legacy(kid, "dip_4"): base += 1
	return base

func evaluate_alliance_acceptance(sim: MegaSim, a: int, b: int) -> Dictionary:
	var score := 0
	var reasons: Array[String] = []
	var d := sim.get_diplo(a, b)
	var rel := int(d.get("rel", 0))
	var rel_pts := int(float(rel - 30) * 0.7)
	score += rel_pts
	reasons.append("Quan hệ hiện tại (%+d): %+d" % [rel, rel_pts])

	var trust := get_trust(a, b)
	var tr_pts := int((trust - 50.0) * 0.5)
	if tr_pts != 0:
		score += tr_pts
		reasons.append("Độ tin cậy (%.0f/100): %+d" % [trust, tr_pts])

	# Kẻ thù chung (+25)
	var a_rivs: Array = k_rivals.get(a, [])
	var b_rivs: Array = k_rivals.get(b, [])
	var shared_riv := false
	for r in a_rivs:
		if r in b_rivs:
			shared_riv = true
			break
	if shared_riv:
		score += 25
		reasons.append("Có Kẻ thù truyền kiếp chung: +25")

	# Khác tôn giáo (-15) / Cùng văn hóa (+10)
	if a < sim.k_religion.size() and b < sim.k_religion.size() and sim.k_religion[a] != sim.k_religion[b]:
		score -= 15
		reasons.append("Khác Tôn giáo: -15")
	if a < sim.k_culture.size() and b < sim.k_culture.size() and sim.k_culture[a] == sim.k_culture[b]:
		score += 10
		reasons.append("Cùng Văn hóa: +10")

	# Khoảng cách địa lý (không giáp biên -> -18)
	var adj_arr: PackedInt32Array = sim.k_adj_kingdoms[a]
	var is_adj: bool = (b in adj_arr)
	if not is_adj:
		score -= 18
		reasons.append("Cách xa biên giới: -18")
	else:
		score += 8
		reasons.append("Láng giềng trực tiếp: +8")

	# Số liên minh hiện tại của bên B (-20 mỗi liên minh đang có)
	var b_allies := get_alliance_count(sim, b)
	if b_allies > 0:
		var pen := -b_allies * 18
		score += pen
		reasons.append("%s đã có %d Liên minh: %d" % [sim.kingdoms[b]["name"], b_allies, pen])

	# Uy tín & Bành trướng quá mức (AE) của bên A
	if a < k_ae.size() and k_ae[a] > 20.0:
		var ae_pen := -int(k_ae[a] * 0.6)
		score += ae_pen
		reasons.append("Bành trướng hung hăng (AE %.0f): %d" % [k_ae[a], ae_pen])

	# Chênh lệch quân lực
	var mil_ratio := float(maxi(100, sim.k_soldiers[a])) / float(maxi(100, sim.k_soldiers[b]))
	if mil_ratio >= 0.8 and mil_ratio <= 2.2:
		score += 10
		reasons.append("Tương xứng sức mạnh quân sự: +10")
	elif mil_ratio < 0.35:
		score -= 22
		reasons.append("Quân lực quá yếu so với %s: -22" % sim.kingdoms[b]["name"])

	var my_cnt := get_alliance_count(sim, a)
	var my_max := get_max_alliances(sim, a)
	if my_cnt >= my_max:
		score -= 100
		reasons.append("Đã đạt giới hạn Liên minh (%d/%d): -100" % [my_cnt, my_max])

	return {"accept": score >= 10, "score": score, "reasons": reasons}

func set_rival(sim: MegaSim, kid: int, target_k: int) -> Dictionary:
	if kid == target_k or target_k < 0 or target_k >= sim.kingdom_count:
		return {"ok": false, "msg": "Quốc gia không hợp lệ."}
	var rivs: Array = k_rivals.get(kid, [])
	if target_k in rivs:
		rivs.erase(target_k)
		k_rivals[kid] = rivs
		sim.state_updated.emit()
		return {"ok": true, "msg": "Đã hủy trạng thái Kẻ thù truyền kiếp với %s." % sim.kingdoms[target_k]["name"]}
	if rivs.size() >= 3:
		return {"ok": false, "msg": "Chỉ có thể chọn tối đa 3 Kẻ thù truyền kiếp cùng lúc!"}
	rivs.append(target_k)
	k_rivals[kid] = rivs
	var d := sim.get_diplo(kid, target_k).duplicate()
	d["rel"] = maxi(-100, int(d["rel"]) - 35)
	sim._save_diplo(kid, target_k, d)
	sim.k_diplo_pts[kid] = minf(100.0, sim.k_diplo_pts[kid] + 10.0)
	sim._log("KẺ THÙ TRUYỀN KIẾP: %s tuyên bố %s là đại địch (+10 Điểm Ngoại giao)!" % [sim.kingdoms[kid]["name"], sim.kingdoms[target_k]["name"]])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã tuyên bố %s là Kẻ thù truyền kiếp (+10 Ngoại giao)!" % sim.kingdoms[target_k]["title"]}

# ==============================================================================
# #07 & #08: ĐE DỌA CHIẾN TRANH & MẠNG LƯỚI GIÁN ĐIỆP TÍCH LŨY (0..100%)
# ==============================================================================
func threaten_war_for_province(sim: MegaSim, a: int, b: int) -> Dictionary:
	if a == b or sim.is_at_war(a, b) or sim.has_truce(a, b):
		return {"ok": false, "msg": "Không thể đe dọa khi đang chiến tranh hoặc đình chiến."}
	var cd := is_on_cooldown(sim, a, b, "threaten")
	if cd > 0:
		return {"ok": false, "msg": "Cần chờ %d tháng nữa mới có thể tiếp tục đe dọa." % cd}
	var ratio := float(maxi(100, sim.k_soldiers[a])) / float(maxi(100, sim.k_soldiers[b]))
	if ratio < 2.2:
		return {"ok": false, "msg": "Quân lực cần áp đảo ít nhất 2.2 lần %s (hiện tại %.1fx)!" % [sim.kingdoms[b]["name"], ratio]}
	# Tìm 1 tỉnh biên giới của B giáp A
	var target_pid := -1
	for pid in sim.k_border_provs[b]:
		if sim.prov_loc[pid] == 0:
			continue
		for nb in sim.prov_neighbors[pid]:
			if sim.prov_owner[nb] == a:
				target_pid = pid
				break
		if target_pid > 0:
			break
	if target_pid <= 0:
		return {"ok": false, "msg": "%s không có tỉnh biên giới phù hợp (không thể đòi Thủ đô)." % sim.kingdoms[b]["name"]}
	set_cooldown(sim, a, b, "threaten", 24)
	if ratio >= 3.0 or sim.k_prov_count[b] <= 12:
		sim.prov_owner[target_pid] = a
		sim.k_prov_count[b] = maxi(0, sim.k_prov_count[b] - 1)
		sim.k_prov_count[a] += 1
		k_ae[a] = minf(100.0, k_ae[a] + 12.0)
		add_trust(a, b, -20.0)
		sim.rebuild_border_cache()
		sim.lut_dirty.emit()
		sim.state_updated.emit()
		sim._log("ĐE DỌA THÀNH CÔNG: %s buộc phải cắt nhượng %s cho %s!" % [sim.kingdoms[b]["name"], sim.get_province_name(target_pid), sim.kingdoms[a]["name"]])
		return {"ok": true, "ceded": true, "pid": target_pid, "msg": "%s khiếp sợ sức mạnh của ngài và cắt nhượng %s (+12 AE)!" % [sim.kingdoms[b]["title"], sim.get_province_name(target_pid)]}
	else:
		sim.declare_war(a, b)
		return {"ok": true, "ceded": false, "msg": "%s cự tuyệt lời đe dọa — CHIẾN TRANH BÙNG NỔ!" % sim.kingdoms[b]["title"]}

func build_spy_network(sim: MegaSim, spy_k: int, target_k: int) -> Dictionary:
	if spy_k == target_k:
		return {"ok": false, "msg": "Không thể do thám chính mình."}
	var cd := is_on_cooldown(sim, spy_k, target_k, "spy_build")
	if cd > 0:
		return {"ok": false, "msg": "Mạng lưới đang hoạt động (chờ %d tháng để mở rộng thêm)." % cd}
	if sim.k_gold[spy_k] < 40 or sim.k_diplo_pts[spy_k] < 6.0:
		return {"ok": false, "msg": "Cần 40 Vàng & 6 Điểm Ngoại giao để xây Mạng lưới Gián điệp."}
	sim.k_gold[spy_k] -= 40
	sim.k_diplo_pts[spy_k] -= 6.0
	set_cooldown(sim, spy_k, target_k, "spy_build", 3)
	var sk := "%d__%d" % [spy_k, target_k]
	var cur := float(spy_networks.get(sk, 0.0))
	var gain := 25.0 + (8.0 if (sim.court_pol_sys and spy_k == sim.player_kingdom_idx) else 0.0)
	spy_networks[sk] = minf(100.0, cur + gain)
	sim.state_updated.emit()
	return {"ok": true, "net": spy_networks[sk], "msg": "Mạng lưới Gián điệp tại %s đạt %.0f%%/100%%!" % [sim.kingdoms[target_k]["name"], spy_networks[sk]]}

func get_spy_network(spy_k: int, target_k: int) -> float:
	return float(spy_networks.get("%d__%d" % [spy_k, target_k], 0.0))

func execute_covert_action(sim: MegaSim, spy_k: int, target_k: int, act: String) -> Dictionary:
	var sk := "%d__%d" % [spy_k, target_k]
	var net := get_spy_network(spy_k, target_k)
	match act:
		"fabricate_claim":
			if net < 25.0:
				return {"ok": false, "msg": "Cần 25% Mạng lưới Gián điệp để Tạo Cớ Chiến Tranh."}
			spy_networks[sk] = net - 25.0
			var cap := int(sim.kingdoms[target_k]["capital_idx"])
			k_claims["%d__%d" % [spy_k, cap]] = true
			sim.state_updated.emit()
			return {"ok": true, "msg": "Đã Tạo Cớ Chiến Tranh lên %s (-20%% điểm sáp nhập trong Hòa ước)!" % sim.kingdoms[target_k]["name"]}
		"fund_rebels":
			if net < 40.0 or sim.k_gold[spy_k] < 90:
				return {"ok": false, "msg": "Cần 40% Mạng lưới Gián điệp & 90 Vàng để bơm tiền cho phiến quân địch."}
			spy_networks[sk] = net - 40.0
			sim.k_gold[spy_k] -= 90
			var cap := int(sim.kingdoms[target_k]["capital_idx"])
			sim.prov_unrest[cap] = minf(100.0, sim.prov_unrest[cap] + 28.0)
			sim.state_updated.emit()
			return {"ok": true, "msg": "Đã tài trợ phiến quân tại %s (+28%% Bất ổn Thủ đô địch)!" % sim.kingdoms[target_k]["name"]}
		"steal_tech":
			if net < 50.0:
				return {"ok": false, "msg": "Cần 50% Mạng lưới Gián điệp để Đánh cắp Bản đồ Công nghệ."}
			spy_networks[sk] = net - 50.0
			sim.k_legacy_pts[spy_k] += 28.0
			sim.state_updated.emit()
			return {"ok": true, "msg": "Điệp viên đánh cắp thành công bản vẽ từ %s (+28 Điểm Công nghệ/Di sản)!" % sim.kingdoms[target_k]["name"]}
		"assassinate_gen":
			if net < 65.0:
				return {"ok": false, "msg": "Cần 65% Mạng lưới Gián điệp để Ám sát Tướng lĩnh địch."}
			spy_networks[sk] = net - 65.0
			var enemy_armies := sim.get_armies_of_kingdom(target_k)
			if not enemy_armies.is_empty():
				var ea: Dictionary = enemy_armies[0]
				ea["general_atk"] = maxi(1, int(ea["general_atk"]) - 2)
				ea["morale"] = maxf(10.0, float(ea["morale"]) - 22.0)
			sim.state_updated.emit()
			return {"ok": true, "msg": "Ám sát thành công tướng chỉ huy của %s (-22 Sĩ khí, giảm chỉ huy)!" % sim.kingdoms[target_k]["name"]}
	return {"ok": false, "msg": "Điệp vụ không hợp lệ."}

# ==============================================================================
# #11–#17: CÂN BẰNG CHỐNG QUÁ DỄ & CHỐNG QUÁ KHÓ
# ==============================================================================
func get_admin_capacity(sim: MegaSim, kid: int) -> int:
	var cap := 75 + sim.k_tech_level[kid] * 10
	if sim.has_legacy(kid, "adm_2"): cap += 12
	if sim.has_legacy(kid, "adm_4"): cap += 20
	if sim.naval_tech_sys:
		if sim.naval_tech_sys.has_tech(kid, "ta_1"): cap += 8
		if sim.naval_tech_sys.has_tech(kid, "ta_4"): cap += 15
		if sim.naval_tech_sys.has_tech(kid, "ta_6"): cap += 25
	return cap

func get_overextension_pct(sim: MegaSim, kid: int) -> float:
	var cap := get_admin_capacity(sim, kid)
	var excess := maxi(0, sim.k_prov_count[kid] - cap)
	return clampf(float(excess) * 2.5, 0.0, 100.0)

func is_underdog(sim: MegaSim, kid: int) -> bool:
	return sim.k_prov_count[kid] > 0 and sim.k_prov_count[kid] < 20

func hire_mercenary(sim: MegaSim, kid: int, merc_id: String) -> Dictionary:
	var mdef: Dictionary = {}
	for m in MERC_COMPANIES:
		if String(m["id"]) == merc_id:
			mdef = m; break
	if mdef.is_empty():
		return {"ok": false, "msg": "Đoàn lính đánh thuê không tồn tại."}
	var cost := int(mdef["cost"])
	if sim.k_gold[kid] < cost:
		return {"ok": false, "msg": "Cần %d Vàng để thuê %s." % [cost, mdef["name"]]}
	sim.k_gold[kid] -= cost
	var cap := int(sim.kingdoms[kid]["capital_idx"])
	var a := sim._spawn_army(kid, cap, int(mdef["inf"]), int(mdef["cav"]), int(mdef["arc"]), int(mdef["siege"]), String(mdef["name"]), 4, 3, -1)
	a["is_merc"] = true
	a["morale"] = 95.0
	sim._sync_kingdom_soldiers()
	sim._log("LÍNH ĐÁNH THUÊ: %s chiêu mộ %s tại %s!" % [sim.kingdoms[kid]["name"], mdef["name"], sim.get_province_name(cap)])
	sim.state_updated.emit()
	return {"ok": true, "army_id": int(a["id"]), "msg": "Đã thuê %s xuất trận ngay tại %s!" % [mdef["name"], sim.get_province_name(cap)]}

func declare_bankruptcy(sim: MegaSim, kid: int) -> Dictionary:
	if not sim.econ_sys or sim.econ_sys.k_debt[kid] <= 0:
		return {"ok": false, "msg": "Quốc gia hiện không có nợ công để tuyên bố Phá sản."}
	var wiped := sim.econ_sys.k_debt[kid]
	sim.econ_sys.k_debt[kid] = 0
	k_bankrupt_months[kid] = 24
	k_reputation[kid] = maxf(0.0, k_reputation[kid] - 25.0)
	for a in sim.get_armies_of_kingdom(kid):
		a["morale"] = maxf(15.0, float(a["morale"]) - 35.0)
	sim._log("PHÁ SẢN QUỐC GIA: %s xóa %d Vàng nợ công (suy yếu sĩ khí trong 24 tháng)!" % [sim.kingdoms[kid]["title"], wiped])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã tuyên bố Phá sản: xóa sạch %d Vàng nợ (-35 Sĩ khí trong 24 tháng)." % wiped}

func add_war_reparations(payer: int, receiver: int, months: int = 60) -> void:
	war_reparations.append({"payer": payer, "receiver": receiver, "months_left": months})

func can_offer_white_peace(sim: MegaSim, a: int, b: int) -> bool:
	if not sim.is_at_war(a, b):
		return false
	var st := int(war_start_turn.get(_pair_key(a, b), sim.turn))
	return (sim.turn - st) >= 24

func monthly_tick(sim: MegaSim) -> void:
	ensure_kingdom_capacity(sim.kingdom_count)
	var pk := sim.player_kingdom_idx
	# 1. Chiến phí trả góp theo tháng (#06)
	for i in range(war_reparations.size() - 1, -1, -1):
		var wr: Dictionary = war_reparations[i]
		var pay_k := int(wr["payer"])
		var rec_k := int(wr["receiver"])
		var amt := maxi(10, int(sim.k_prov_count[pay_k] * 1.4))
		if sim.k_gold[pay_k] >= amt:
			sim.k_gold[pay_k] -= amt
			sim.k_gold[rec_k] += amt
		wr["months_left"] = int(wr["months_left"]) - 1
		if int(wr["months_left"]) <= 0:
			war_reparations.remove_at(i)

	# 2. Kiệt quệ Chiến tranh (#12), Quá tải Hành chính (#11), AE suy giảm (#13), Phá sản (#17)
	for k in range(sim.kingdom_count):
		if sim.k_prov_count[k] <= 0:
			continue
		var in_war := not sim.get_war_enemies(k).is_empty()
		if in_war:
			k_war_exhaustion[k] = minf(100.0, k_war_exhaustion[k] + 1.4)
		else:
			k_war_exhaustion[k] = maxf(0.0, k_war_exhaustion[k] - 2.2)
		if k_ae[k] > 0.0:
			k_ae[k] = maxf(0.0, k_ae[k] - 0.8)
		if k_bankrupt_months[k] > 0:
			k_bankrupt_months[k] -= 1
		# Quá tải Hành chính tăng nhẹ tham nhũng nếu vượt ngưỡng
		var oe := get_overextension_pct(sim, k)
		if oe > 0.0 and sim.pol_sys and k < sim.pol_sys.k_corruption.size():
			sim.pol_sys.k_corruption[k] = minf(80.0, sim.pol_sys.k_corruption[k] + oe * 0.015)

	# 3. Tích lũy Ân Tình (Favors) với Đồng minh của người chơi (#10)
	for key in sim.sparse_diplomacy.keys():
		if sim._key_has(key, pk) and String(sim.sparse_diplomacy[key].get("status", "")) == "ALLIANCE":
			var parts := String(key).split("__")
			if parts.size() == 2:
				var ally := int(parts[0]) if int(parts[1]) == pk else int(parts[1])
				add_favors(pk, ally, 1.5)
				add_trust(pk, ally, 0.4)

	# 4. Liên minh Ngăn chặn (Coalition) khi người chơi bành trướng hung hăng (AE >= 45) (#13)
	if k_ae[pk] >= 45.0:
		for nb in sim.k_adj_kingdoms[pk]:
			var nk := int(nb)
			if not sim.is_at_war(pk, nk):
				var nd := sim.get_diplo(pk, nk).duplicate()
				nd["rel"] = maxi(-100, int(nd["rel"]) - 4)
				sim._save_diplo(pk, nk, nd)

func export_state() -> Dictionary:
	return {
		"diff": difficulty_idx, "scen": scenario_id, "cds": diplo_cooldowns,
		"rivals": k_rivals, "trust": k_trust, "favors": k_favors,
		"rep": k_reputation, "ae": k_ae, "spy": spy_networks,
		"repar": war_reparations, "wstart": war_start_turn,
		"we": k_war_exhaustion, "bank": k_bankrupt_months, "claims": k_claims,
	}

func import_state(d: Dictionary, sim: MegaSim) -> void:
	if d.is_empty():
		init_for_world(sim)
		return
	difficulty_idx = int(d.get("diff", 2))
	scenario_id = String(d.get("scen", "origin_1000"))
	diplo_cooldowns = d.get("cds", {})
	k_rivals = d.get("rivals", {})
	k_trust = d.get("trust", {})
	k_favors = d.get("favors", {})
	k_reputation = d.get("rep", k_reputation)
	k_ae = d.get("ae", k_ae)
	spy_networks = d.get("spy", {})
	war_reparations = d.get("repar", [])
	war_start_turn = d.get("wstart", {})
	k_war_exhaustion = d.get("we", k_war_exhaustion)
	k_bankrupt_months = d.get("bank", k_bankrupt_months)
	k_claims = d.get("claims", {})
	ensure_kingdom_capacity(sim.kingdom_count)

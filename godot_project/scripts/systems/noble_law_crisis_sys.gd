extends RefCounted
class_name NobleLawCrisisSys
## PHASE 2 MODULE:
## - SYS 06: Expanded Royal Council (8 Offices + Data-Driven Advisor Proposals + Council Voting)
## - SYS 07: Noble Houses (Name, Heraldry, Estates, Wealth, Influence, Head Character, Negotiation)
## - SYS 08: 5 Law Groups & Timed Political Reform Pipeline (Cost, Council Vote, Faction Support)
## - SYS 09: 7 Social Classes Satisfaction & Cultural Minority Preservation/Integration
## - SYS 10: 11-Type Early Warning Crisis System + Notification Center (Filter & Mark Read)

const LAWS_PATH := "res://data/core/laws_reforms.json"

const HOUSE_PREFIX := ["Gia Tộc họ ", "Hầu Phủ họ ", "Công Phủ họ ", "Bá Phủ họ "]
const HOUSE_ROOTS := ["Trần", "Lê", "Lý", "Nguyễn", "Phạm", "Hoàng", "Ngô", "Đinh", "Vũ", "Đặng", "Bùi", "Đỗ", "Hồ", "Dương", "Trịnh", "Mạc"]

var law_groups: Array = []
var social_classes: Array = []

# SYS 07: Gia tộc quý tộc theo quốc gia (sparse cho quốc gia quan trọng + người chơi)
var k_houses: Dictionary = {} # kid -> Array[{id, name, color, head_cid, wealth, influence, loyalty, estates}]

# SYS 08: Luật hiện hành (5 nhóm) & Dự án cải cách đang chạy
var k_laws: Dictionary = {} # kid -> Array[int] (size 5)
var active_reforms: Array = [] # [{kid, group_idx, opt_idx, label, months_left, total_months}]

# SYS 10: Cảnh báo sớm Khủng hoảng & Trung tâm Thông báo (Notification Center)
var active_warnings: Array = [] # [{id, type, severity, title, cause, advice}]
var notifications: Array = []   # [{id, date, cat, text, read}]
var _next_notif_id := 1

func load_defs() -> void:
	var f := FileAccess.open(LAWS_PATH, FileAccess.READ)
	if f:
		var parsed = JSON.parse_string(f.get_as_text())
		if parsed is Dictionary:
			law_groups = parsed.get("law_groups", [])
			social_classes = parsed.get("social_classes", [])

func init_for_world(sim: MegaSim) -> void:
	load_defs()
	k_houses.clear()
	k_laws.clear()
	active_reforms.clear()
	active_warnings.clear()
	notifications.clear()
	_next_notif_id = 1
	_ensure_kingdom_houses(sim, sim.player_kingdom_idx)
	for k in range(mini(25, sim.kingdom_count)):
		_ensure_kingdom_houses(sim, k)
	push_notification(sim, "SYSTEM", "Triều đại %s bước vào Kỷ Nguyên Mới (Năm %d)!" % [sim.kingdoms[sim.player_kingdom_idx]["title"], sim.year])

func _ensure_kingdom_houses(sim: MegaSim, kid: int) -> void:
	if k_houses.has(kid):
		return
	var arr: Array = []
	var nobles: Array[int] = []
	if sim.dyn_sys:
		for cid in range(sim.dyn_sys.char_count):
			if sim.dyn_sys.c_alive[cid] == 1 and sim.dyn_sys.c_kid[cid] == kid and sim.dyn_sys.c_role[cid] in [9, 11]:
				nobles.append(cid)
				if nobles.size() >= 4:
					break
	for i in range(4):
		var h_cid := nobles[i] if i < nobles.size() else -1
		var h_surn: String = String(HOUSE_ROOTS[(kid * 3 + i * 2) % HOUSE_ROOTS.size()])
		if h_cid >= 0 and sim.dyn_sys and h_cid < sim.dyn_sys.c_surname.size() and sim.dyn_sys.c_surname[h_cid] != "":
			h_surn = sim.dyn_sys.c_surname[h_cid]
		var hname: String = HOUSE_PREFIX[i % HOUSE_PREFIX.size()] + h_surn
		arr.append({
			"id": kid * 10 + i,
			"name": hname,
			"color": ["#8c3b3b", "#3b6e8c", "#8c743b", "#4e7a48"][i],
			"head_cid": nobles[i] if i < nobles.size() else -1,
			"wealth": 420 + ((kid + i) * 73) % 500,
			"influence": 20.0 + float((i * 7) % 15),
			"loyalty": 58.0 + float((kid + i * 5) % 24),
			"estates": 2 + (i % 3),
		})
	k_houses[kid] = arr
	var law_arr: Array = []
	for _li in range(maxi(12, law_groups.size())):
		law_arr.append(0)
	k_laws[kid] = law_arr

func get_houses(sim: MegaSim, kid: int) -> Array:
	_ensure_kingdom_houses(sim, kid)
	return k_houses[kid]

func negotiate_house(sim: MegaSim, kid: int, house_idx: int) -> Dictionary:
	var hs := get_houses(sim, kid)
	if house_idx < 0 or house_idx >= hs.size():
		return {"ok": false, "msg": "Gia tộc không tồn tại."}
	if sim.k_gold[kid] < 80:
		return {"ok": false, "msg": "Cần 80 Vàng để ban đặc ân & thương lượng với gia tộc."}
	sim.k_gold[kid] -= 80
	var h: Dictionary = hs[house_idx]
	h["loyalty"] = minf(100.0, float(h["loyalty"]) + 16.0)
	h["influence"] = minf(60.0, float(h["influence"]) + 4.0)
	if sim.pol_sys:
		var fl: Array = sim.pol_sys.k_faction_loy[kid]
		fl[0] = minf(100.0, float(fl[0]) + 8.0)
	push_notification(sim, "POLITICS", "Đã thương lượng thành công với %s (+16 Trung thành)." % h["name"])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã thỏa hiệp với %s (+16 Trung thành, +4 Ảnh hưởng)!" % h["name"]}

# ==============================================================================
# SYS 06: CỐ VẤN ĐỀ XUẤT DỰA TRÊN DỮ LIỆU THỰC TẾ (KHÔNG LỜI THOẠI NGẪU NHIÊN!)
# ==============================================================================
func get_data_driven_advisor_proposals(sim: MegaSim, kid: int) -> Array:
	var out: Array = []
	var bd: Dictionary = sim.forecast_monthly_budget(kid)
	if int(bd["net_gold"]) < 0 or sim.k_gold[kid] < 150:
		out.append({"advisor": "Quan Tài Chính", "issue": "Ngân khố thâm hụt (%+d Vàng/th)" % int(bd["net_gold"]), "advice": "Đề xuất tăng thuế nhẹ hoặc nâng cấp Thương điểm & cắt giảm chi phí."})
	if sim.k_food[kid] < 350:
		out.append({"advisor": "Đại Thần Nội Chính", "issue": "Dự trữ Lương thực thấp (%d)" % sim.k_food[kid], "advice": "Đề xuất mở kho dự trữ, nhập khẩu khẩn cấp hoặc đầu tư Thủy lợi."})
	var unstable_p := -1
	if sim.prov_sys:
		for pid in range(1, sim.province_count + 1):
			if sim.prov_owner[pid] == kid and sim.prov_unrest[pid] > 42.0:
				unstable_p = pid
				break
	if unstable_p > 0:
		out.append({"advisor": "Tể Tướng", "issue": "Tỉnh %s đang bất ổn (%.0f)" % [sim.get_province_name(unstable_p), sim.prov_unrest[unstable_p]], "advice": "Đề xuất giảm thuế riêng tỉnh, tổ chức lễ hội hoặc bổ nhiệm Thống đốc giỏi."})
	if sim.pol_sys and sim.pol_sys.k_corruption[kid] > 28.0:
		out.append({"advisor": "Trùm Tình Báo", "issue": "Tham nhũng ở mức %.1f%%" % sim.pol_sys.k_corruption[kid], "advice": "Đề xuất ban hành Sắc lệnh Thanh trừng Tham nhũng hoặc xây Tòa án."})
	if out.is_empty():
		out.append({"advisor": "Hội Đồng Hoàng Gia", "issue": "Quốc gia đang vận hành ổn định", "advice": "Thời điểm thuận lợi để đầu tư Học viện, Hạ tầng hoặc mở rộng Thương mại."})
	return out

# ==============================================================================
# SYS 08: QUY TRÌNH CẢI CÁCH LUẬT 7 BƯỚC (BỎ PHIẾU HỘI ĐỒNG + CHI PHÍ + THỜI GIAN)
# ==============================================================================
func propose_law_reform(sim: MegaSim, kid: int, group_idx: int, opt_idx: int) -> Dictionary:
	_ensure_kingdom_houses(sim, kid)
	if group_idx < 0 or group_idx >= law_groups.size():
		return {"ok": false, "msg": "Nhóm luật không hợp lệ."}
	var grp: Dictionary = law_groups[group_idx]
	var opts: Array = grp["options"]
	if opt_idx < 0 or opt_idx >= opts.size():
		return {"ok": false, "msg": "Đạo luật không hợp lệ."}
	var cur_laws: Array = k_laws[kid]
	while cur_laws.size() < law_groups.size():
		cur_laws.append(0)
	if int(cur_laws[group_idx]) == opt_idx:
		return {"ok": false, "msg": "Đạo luật này đang được thi hành."}
	for ar in active_reforms:
		if int(ar["kid"]) == kid and int(ar["group_idx"]) == group_idx:
			return {"ok": false, "msg": "Nhóm luật này đang trong quá trình cải cách."}
	var opt: Dictionary = opts[opt_idx]
	var cost := int(opt["cost"])
	if sim.k_gold[kid] < cost:
		return {"ok": false, "msg": "Cần %d Vàng để triển khai cải cách." % cost}

	# Bỏ phiếu Hội đồng & Phe phái thực tế!
	var yes_votes := 1 # Phiếu của Nhà Vua
	var no_votes := 0
	var fav_f := int(opt["fav"])
	var opp_f := int(opt["opp"])
	var fl: Array = sim.pol_sys.k_faction_loy[kid] if sim.pol_sys else [60.0, 60.0, 60.0, 60.0]
	for fi in range(4):
		var loy := float(fl[fi])
		if fi == fav_f or loy >= 62.0:
			yes_votes += 1
		elif fi == opp_f or loy < 42.0:
			no_votes += 1
		else:
			yes_votes += 1
	if yes_votes < no_votes:
		return {"ok": false, "msg": "Hội đồng BÁC BỎ đạo luật (%d thuận / %d chống)! Hãy thương lượng tăng trung thành phe phái trước." % [yes_votes, no_votes]}

	sim.k_gold[kid] -= cost
	# Phản ứng phe phái
	if sim.pol_sys:
		fl[fav_f] = minf(100.0, float(fl[fav_f]) + 8.0)
		fl[opp_f] = maxf(0.0, float(fl[opp_f]) - 10.0)
	var probs := compute_law_stage_probs(sim, kid, fav_f, opp_f)
	var ref := {
		"kid": kid, "group_idx": group_idx, "opt_idx": opt_idx,
		"label": String(opt["label"]), "months_left": int(opt["months"]), "total_months": int(opt["months"]),
		"stage": 1, "max_stage": 3, "stalls": 0, "fav": fav_f, "opp": opp_f,
		"pass_pct": int(probs["pass"]), "debate_pct": int(probs["debate"]), "stall_pct": int(probs["stall"]),
		"pending_debate": {},
	}
	active_reforms.append(ref)
	push_notification(sim, "LAW", "Hội đồng mở Dự thảo (%d/%d): %s — Giai đoạn 1/3 (Thông qua %d%%)." % [yes_votes, yes_votes + no_votes, opt["label"], int(probs["pass"])])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Hội đồng thông qua (%d thuận / %d chống)! Mở Dự thảo 3 giai đoạn: %s (Tỷ lệ thông qua %d%%)." % [yes_votes, no_votes, opt["label"], int(probs["pass"])]}

func compute_law_stage_probs(sim: MegaSim, kid: int, fav_f: int, opp_f: int) -> Dictionary:
	var fl: Array = sim.pol_sys.k_faction_loy[kid] if sim.pol_sys else [60.0, 60.0, 60.0, 60.0]
	var fav_loy := float(fl[clampi(fav_f, 0, 3)])
	var opp_loy := float(fl[clampi(opp_f, 0, 3)])
	var chanc_bonus := 0.0
	if sim.court_pol_sys and kid == sim.player_kingdom_idx and sim.dyn_sys:
		var cid: int = sim.court_pol_sys.council_cids[0]
		if cid >= 0 and cid < sim.dyn_sys.char_count and sim.dyn_sys.c_alive[cid] == 1:
			chanc_bonus = float(sim.dyn_sys.c_stats[cid] & 0xF) * 1.4
	var pass_p := clampi(int(36.0 + (fav_loy - 50.0) * 0.55 + chanc_bonus), 18, 78)
	var stall_p := clampi(int(26.0 + (55.0 - opp_loy) * 0.45 - chanc_bonus * 0.4), 8, 45)
	var debate_p := maxi(10, 100 - pass_p - stall_p)
	var sum_p := pass_p + debate_p + stall_p
	if sum_p != 100:
		pass_p = maxi(10, 100 - debate_p - stall_p)
	return {"pass": pass_p, "debate": debate_p, "stall": stall_p}

func resolve_law_debate(sim: MegaSim, kid: int, group_idx: int, choice: String) -> Dictionary:
	for i in range(active_reforms.size()):
		var ar: Dictionary = active_reforms[i]
		if int(ar["kid"]) == kid and int(ar["group_idx"]) == group_idx:
			var msg := ""
			match choice:
				"concede":
					if sim.k_gold[kid] < 60:
						return {"ok": false, "msg": "Cần 60 Vàng để nhượng bộ thuyết phục phe đối lập."}
					sim.k_gold[kid] -= 60
					ar["pass_pct"] = mini(90, int(ar.get("pass_pct", 50)) + 18)
					ar["stall_pct"] = maxi(5, int(ar.get("stall_pct", 20)) - 12)
					ar["stage"] = mini(3, int(ar.get("stage", 1)) + 1)
					msg = "Đã nhượng bộ 60 Vàng — Đạo luật '%s' tiến lên Giai đoạn %d/3!" % [ar["label"], int(ar["stage"])]
				"decree":
					if sim.pol_sys:
						sim.pol_sys.k_legitimacy[kid] = maxf(0.0, sim.pol_sys.k_legitimacy[kid] - 6.0)
					ar["stage"] = mini(3, int(ar.get("stage", 1)) + 1)
					msg = "Nhà Vua dùng Uy quyền (-6 Chính danh) thúc đẩy '%s' lên Giai đoạn %d/3!" % [ar["label"], int(ar["stage"])]
				_:
					ar["pass_pct"] = mini(85, int(ar.get("pass_pct", 50)) + 10)
					msg = "Tiếp tục thương thuyết tại Triều đình (+10%% tỷ lệ thông qua cho '%s')." % ar["label"]
			ar["pending_debate"] = {}
			push_notification(sim, "LAW", msg)
			sim.state_updated.emit()
			return {"ok": true, "msg": msg}
	return {"ok": false, "msg": "Không tìm thấy dự thảo luật đang tranh luận."}

# ==============================================================================
# SYS 09: 13 TẦNG LỚP XÃ HỘI, ĐÔ THỊ HÓA, BẤT BÌNH ĐẲNG & DI CƯ NỘI ĐỊA
# ==============================================================================
func get_social_classes_status(sim: MegaSim, kid: int) -> Array:
	var out: Array = []
	var fl: Array = sim.pol_sys.k_faction_loy[kid] if sim.pol_sys else [60.0, 60.0, 60.0, 60.0]
	var food_ok := 10.0 if sim.k_food[kid] > 200 else -18.0
	var tax_pen := -float(sim.k_tax_level[kid]) * 4.5
	var corr := sim.pol_sys.k_corruption[kid] if sim.pol_sys else 10.0
	var edu_b := float(sim.k_tech_level[kid]) * 4.5
	var vals := [
		clampf(62.0 + food_ok + tax_pen, 10.0, 98.0),            # 0 Nông dân
		clampf(58.0 + tax_pen * 0.9 + 3.0, 10.0, 98.0),          # 1 Công nhân
		clampf(61.0 + tax_pen * 0.8 + 4.0, 10.0, 98.0),          # 2 Thợ thủ công
		clampf(float(fl[2]) + tax_pen * 0.5, 10.0, 98.0),        # 3 Thương nhân
		clampf(float(fl[0]), 10.0, 98.0),                        # 4 Quý tộc
		clampf(float(fl[1]), 10.0, 98.0),                        # 5 Giáo sĩ
		clampf(55.0 + edu_b, 10.0, 98.0),                        # 6 Học giả
		clampf(float(fl[3]), 10.0, 98.0),                        # 7 Binh sĩ
		clampf(68.0 - corr * 0.3, 10.0, 98.0),                   # 8 Quan chức
		clampf(74.0 + tax_pen * 0.3, 10.0, 98.0),                # 9 Tầng lớp giàu có
		clampf(48.0 + food_ok * 1.2 + tax_pen, 8.0, 95.0),       # 10 Người nghèo
		clampf(63.0 + tax_pen * 0.6 + edu_b * 0.3, 12.0, 98.0),  # 11 Dân cư thành thị
		clampf(60.0 + food_ok * 0.9 + tax_pen * 0.7, 12.0, 98.0),# 12 Dân cư nông thôn
	]
	for i in range(mini(social_classes.size(), vals.size())):
		var sc = social_classes[i]
		if sc is Dictionary:
			out.append({
				"id": String(sc.get("id", "cls_%d" % i)),
				"name": String(sc.get("name", "Tầng lớp")),
				"share": float(sc.get("share", 5.0)),
				"income": float(sc.get("income", 1.0)),
				"sat": vals[i],
			})
		else:
			out.append({"id": "cls_%d" % i, "name": String(sc), "share": 10.0, "income": 1.0, "sat": vals[i]})
	return out

func get_macro_social_metrics(sim: MegaSim, kid: int) -> Dictionary:
	var urban := clampf(24.0 + float(sim.k_tech_level[kid]) * 3.5, 10.0, 82.0)
	var unemp := clampf(7.5 + float(sim.k_tax_level[kid]) * 1.8 - (2.0 if sim.k_gold[kid] > 300 else 0.0), 1.5, 38.0)
	var corr := sim.pol_sys.k_corruption[kid] if sim.pol_sys else 10.0
	var gini := clampf(34.0 + corr * 0.35 + float(sim.k_tax_level[kid]) * 2.0, 20.0, 75.0)
	var housing := clampf(78.0 - urban * 0.25 + (6.0 if sim.gov_sys and int(sim.gov_sys.budget_alloc.get("public", 8)) >= 10 else 0.0), 25.0, 98.0)
	var migration_lbl := "Ổn định"
	if sim.k_food[kid] < 200 or unemp > 16.0:
		migration_lbl = "Di cư ra biên giới (thiếu việc làm/lương thực)"
	elif urban > 35.0:
		migration_lbl = "Đô thị hóa mạnh về các đại thành thị"
	return {
		"urban_pct": urban, "unemployment_pct": unemp, "gini": gini,
		"housing_pct": housing, "migration": migration_lbl,
	}

func get_cascading_crisis_chains(sim: MegaSim, kid: int) -> Array:
	var chains: Array = []
	var high_tax := (sim.k_tax_level[kid] >= 2)
	var low_food := (sim.k_food[kid] < 250)
	var low_gold := (sim.k_gold[kid] < 120)
	var cap := int(sim.kingdoms[kid]["capital_idx"])
	var high_unrest := (sim.prov_unrest[cap] > 32.0)
	if high_tax or high_unrest:
		var stage := 3 if (high_tax and high_unrest and low_gold) else (2 if (high_tax and high_unrest) else 1)
		chains.append({
			"name": "Chuỗi Khủng Hoảng Thuế → Bất Ổn → Hậu Cần",
			"stage": stage, "max_stage": 3,
			"chain": "Thuế cao → Giảm hài lòng → Giảm sản lượng → Hụt ngân sách → Suy giảm hậu cần quân đội",
		})
	if low_food:
		var fstage := 3 if (sim.k_food[kid] < 80 and high_unrest) else (2 if sim.k_food[kid] < 150 else 1)
		chains.append({
			"name": "Chuỗi Khủng Hoảng Lương Thực → Di Cư → Nổi Loạn",
			"stage": fstage, "max_stage": 3,
			"chain": "Thiếu lương thực → Đói kém & di cư → Tăng bất ổn tỉnh → Nguy cơ nổi loạn",
		})
	return chains

# ==============================================================================
# SYS 10: CẢNH BÁO SỚM 11 LOẠI KHỦNG HOẢNG & NOTIFICATION CENTER
# ==============================================================================
func push_notification(sim: MegaSim, cat: String, text: String) -> void:
	notifications.push_front({
		"id": _next_notif_id, "date": sim.get_date_string(), "cat": cat, "text": text, "read": false
	})
	_next_notif_id += 1
	if notifications.size() > 60:
		notifications.resize(60)

func mark_all_notifications_read() -> void:
	for n in notifications:
		n["read"] = true

func get_unread_count() -> int:
	var c := 0
	for n in notifications:
		if not bool(n["read"]):
			c += 1
	return c

func monthly_tick(sim: MegaSim) -> void:
	# 1. Tiến độ cải cách luật 3 Giai đoạn (Victoria 3 Style: Dự thảo -> Tranh luận -> Ngự phê)
	for i in range(active_reforms.size() - 1, -1, -1):
		var ar: Dictionary = active_reforms[i]
		var kid := int(ar["kid"])
		var probs := compute_law_stage_probs(sim, kid, int(ar.get("fav", 0)), int(ar.get("opp", 1)))
		ar["pass_pct"] = int(probs["pass"])
		ar["debate_pct"] = int(probs["debate"])
		ar["stall_pct"] = int(probs["stall"])
		ar["months_left"] = maxi(0, int(ar["months_left"]) - 1)
		var stage := int(ar.get("stage", 1))
		var roll := int((sim.turn * 37 + kid * 13 + int(ar["group_idx"]) * 7 + stage * 19) % 100)
		var pass_p := int(ar["pass_pct"])
		var deb_p := int(ar["debate_pct"])
		if roll < pass_p or int(ar["months_left"]) <= 0:
			stage += 1
			ar["stage"] = stage
			ar["pending_debate"] = {}
			if kid == sim.player_kingdom_idx and stage <= 3:
				push_notification(sim, "LAW", "Dự thảo '%s' tiến vào Giai đoạn %d/3!" % [ar["label"], stage])
		elif roll < pass_p + deb_p:
			if kid == sim.player_kingdom_idx and (ar.get("pending_debate", {}) as Dictionary).is_empty():
				ar["pending_debate"] = {
					"title": "Tranh Luận Triều Đình: %s" % ar["label"],
					"desc": "Các phe phái đang tranh cãi gay gắt ở Giai đoạn %d/3. Chọn phương án xử lý để đẩy nhanh tiến độ!" % stage,
				}
				push_notification(sim, "LAW", "Tranh luận tại Triều đình về đạo luật '%s' — cần Nhà Vua quyết định!" % ar["label"])
		else:
			var st := int(ar.get("stalls", 0)) + 1
			ar["stalls"] = st
			if kid == sim.player_kingdom_idx:
				push_notification(sim, "LAW", "Phe đối lập cản trở '%s' (%d/3 lần cản trở)!" % [ar["label"], st])
			if st >= 3:
				if sim.pol_sys:
					var fl: Array = sim.pol_sys.k_faction_loy[kid]
					var fav_idx := clampi(int(ar.get("fav", 0)), 0, 3)
					fl[fav_idx] = maxf(0.0, float(fl[fav_idx]) - 8.0)
				if kid == sim.player_kingdom_idx:
					push_notification(sim, "LAW", "Đạo luật '%s' THẤT BẠI sau 3 lần bị cản trở!" % ar["label"])
					sim._log("CẢI CÁCH THẤT BẠI: %s bị Triều đình bác bỏ." % ar["label"])
				active_reforms.remove_at(i)
				continue

		if stage > 3 or int(ar["months_left"]) <= 0:
			_ensure_kingdom_houses(sim, kid)
			var cl: Array = k_laws[kid]
			while cl.size() < law_groups.size():
				cl.append(0)
			cl[int(ar["group_idx"])] = int(ar["opt_idx"])
			if kid == sim.player_kingdom_idx:
				push_notification(sim, "LAW", "Đạo luật %s đã vượt qua 3 giai đoạn và chính thức có hiệu lực!" % ar["label"])
				sim._log("CẢI CÁCH: Đạo luật %s chính thức có hiệu lực!" % ar["label"])
			active_reforms.remove_at(i)

	# 2. Quét cảnh báo sớm khủng hoảng cho quốc gia người chơi
	active_warnings.clear()
	var pk := sim.player_kingdom_idx
	if sim.k_gold[pk] < 100:
		active_warnings.append({"type": "TREASURY", "sev": "CAO", "title": "Cảnh báo Khủng hoảng Ngân khố", "cause": "Dự trữ vàng xuống dưới 100.", "advice": "Điều chỉnh thuế, cắt giảm quân phí hoặc mở rộng thương mại."})
	if sim.k_food[pk] < 250:
		active_warnings.append({"type": "FOOD", "sev": "NGHIÊM TRỌNG", "title": "Cảnh báo Khủng hoảng Lương thực", "cause": "Kho lương thực quốc gia còn %d." % sim.k_food[pk], "advice": "Mở kho dự trữ tỉnh hoặc Nhập khẩu khẩn cấp ngay."})
	if sim.pol_sys and sim.pol_sys.k_legitimacy[pk] < 45.0:
		active_warnings.append({"type": "POLITICAL", "sev": "CAO", "title": "Cảnh báo Khủng hoảng Chính danh", "cause": "Chính danh triều đình giảm xuống %.0f/100." % sim.pol_sys.k_legitimacy[pk], "advice": "Thương lượng với các Gia tộc Quý tộc hoặc ban hành cải cách."})
	if sim.dyn_sys and sim.dyn_sys.find_heir(pk) < 0:
		active_warnings.append({"type": "SUCCESSION", "sev": "CAO", "title": "Cảnh báo Tranh chấp Kế vị", "cause": "Chưa có người kế vị hợp lệ.", "advice": "Cử hành Quốc hôn hoặc điều chỉnh Luật Kế vị."})

func export_state() -> Dictionary:
	return {
		"houses": k_houses, "laws": k_laws, "reforms": active_reforms,
		"notifs": notifications, "nid": _next_notif_id,
	}

func import_state(d: Dictionary, sim: MegaSim) -> void:
	if d.is_empty():
		init_for_world(sim)
		return
	load_defs()
	k_houses = d.get("houses", {})
	k_laws = d.get("laws", {})
	active_reforms = d.get("reforms", [])
	notifications = d.get("notifs", [])
	_next_notif_id = int(d.get("nid", 1))

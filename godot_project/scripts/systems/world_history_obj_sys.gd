extends RefCounted
class_name WorldHistoryObjSys
## PHASE 4 MODULE:
## - SYS 15: 5 Expedition Types (Survey, Research, Trade, Naval, Resource), Fog/Explored Continents & Discoveries
## - SYS 16: Structured World History Engine (ID, Year, Category, Kingdom, Character, Cause, Result) + Multi-Filter Chronicle
## - SYS 17: National Objectives, Dynasty Legacy Goals & 4 Victory Conditions + Endless Sandbox Mode

const DATA_PATH := "res://data/core/objectives_environment.json"

var expedition_defs: Array = []
var victory_paths: Array = []

# SYS 15: Bản đồ khám phá theo lục địa/tỉnh + Đoàn thám hiểm đang chạy + Phát hiện
var explored_conts: PackedByteArray = PackedByteArray() # 1=Đã khám phá, 0=Chưa khám phá
var active_expeditions: Array = [] # [{id, kid, type_id, label, days_left, total_days}]
var discoveries: Array = []        # [{year, kid, title, reward}]
var _next_exp_id := 1

# SYS 16: Kho Lịch sử Thế giới có cấu trúc (lọc theo Năm/Quốc gia/Loại sự kiện)
var history_events: Array = []     # [{id, year, month, cat, kid, cid, title, result}]
var yearly_snapshots: Array = []   # v3.5: Biểu đồ lịch sử Cường quốc theo năm
var _next_hist_id := 1

# SYS 17: Mục tiêu dài hạn người chơi chọn & Trạng thái Chiến thắng (Sandbox vô thời hạn)
var chosen_goal_id: String = "economic"
var victory_achieved: Array = []

func load_defs() -> void:
	var f := FileAccess.open(DATA_PATH, FileAccess.READ)
	if f:
		var parsed = JSON.parse_string(f.get_as_text())
		if parsed is Dictionary:
			expedition_defs = parsed.get("expedition_types", [])
			victory_paths = parsed.get("victory_paths", [])

func init_for_world(sim: MegaSim) -> void:
	load_defs()
	var cc := maxi(7, sim.continents.size())
	explored_conts = PackedByteArray(); explored_conts.resize(cc)
	var home_c := int(sim.kingdoms[sim.player_kingdom_idx].get("continent", 0))
	for i in range(cc):
		# Lục địa quê hương & 3 lục địa lân cận đã biết; các lục địa xa cần thám hiểm!
		explored_conts[i] = 1 if (absi(i - home_c) <= 2) else 0
	active_expeditions.clear()
	discoveries.clear()
	history_events.clear()
	yearly_snapshots.clear()
	victory_achieved.clear()
	_next_exp_id = 1
	_next_hist_id = 1
	record_history(sim, "ERA", sim.player_kingdom_idx, -1, "Khởi nguyên Đại Thế Giới", "%s bước vào Kỷ nguyên Vương Quyền." % sim.kingdoms[sim.player_kingdom_idx]["title"])
	record_yearly_snapshot(sim)

func record_yearly_snapshot(sim: MegaSim) -> void:
	var pk := sim.player_kingdom_idx
	var top_k := pk
	var top_p := sim.k_prov_count[pk]
	for k in range(sim.kingdom_count):
		if sim.k_prov_count[k] > top_p:
			top_p = sim.k_prov_count[k]
			top_k = k
	yearly_snapshots.append({
		"year": sim.year,
		"p_provs": sim.k_prov_count[pk],
		"p_gold": sim.k_gold[pk],
		"p_soldiers": sim.k_soldiers[pk],
		"top_provs": top_p,
		"top_soldiers": sim.k_soldiers[top_k],
		"top_name": String(sim.kingdoms[top_k]["name"]),
	})
	if yearly_snapshots.size() > 80:
		yearly_snapshots.remove_at(0)

func record_history(sim: MegaSim, cat: String, kid: int, cid: int, title: String, result: String) -> void:
	history_events.push_front({
		"id": _next_hist_id, "year": sim.year, "month": sim.month,
		"cat": cat, "kid": kid, "cid": cid, "title": title, "result": result,
	})
	_next_hist_id += 1
	if history_events.size() > 300:
		history_events.resize(300)

func filter_history(cat_filter: String = "ALL", kid_filter: int = -1) -> Array:
	var out: Array = []
	for e in history_events:
		if cat_filter != "ALL" and String(e["cat"]) != cat_filter:
			continue
		if kid_filter >= 0 and int(e["kid"]) != kid_filter:
			continue
		out.append(e)
	return out

func launch_expedition(sim: MegaSim, kid: int, type_id: String) -> Dictionary:
	var def: Dictionary = {}
	for d in expedition_defs:
		if String(d["id"]) == type_id:
			def = d
			break
	if def.is_empty():
		return {"ok": false, "msg": "Loại đoàn thám hiểm không tồn tại."}
	var cost := int(def["cost"])
	if sim.k_gold[kid] < cost:
		return {"ok": false, "msg": "Cần %d Vàng để tài trợ đoàn thám hiểm." % cost}
	sim.k_gold[kid] -= cost
	var ex := {
		"id": _next_exp_id, "kid": kid, "type_id": type_id,
		"label": String(def["label"]), "days_left": int(def["days"]), "total_days": int(def["days"]),
	}
	_next_exp_id += 1
	active_expeditions.append(ex)
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã cử %s lên đường (%d ngày)!" % [def["label"], int(def["days"])]}

func daily_tick(sim: MegaSim) -> void:
	for i in range(active_expeditions.size() - 1, -1, -1):
		var ex: Dictionary = active_expeditions[i]
		ex["days_left"] = int(ex["days_left"]) - 1
		if int(ex["days_left"]) <= 0:
			_finish_expedition(sim, ex)
			active_expeditions.remove_at(i)

func _finish_expedition(sim: MegaSim, ex: Dictionary) -> void:
	var kid := int(ex["kid"])
	var tid := String(ex["type_id"])
	var reward_txt := ""
	# Mở khóa 1 lục địa chưa khám phá nếu còn!
	for ci in range(explored_conts.size()):
		if explored_conts[ci] == 0:
			explored_conts[ci] = 1
			var cname := String(sim.continents[ci]["name"]) if ci < sim.continents.size() else ("Lục địa %d" % ci)
			reward_txt = "Khám phá trọn vẹn đại lục %s! " % cname
			break
	match tid:
		"research":
			sim.k_legacy_pts[kid] += 45.0
			reward_txt += "Phát hiện Cổ Thư (+45 Điểm Di sản)."
		"trade":
			sim.k_gold[kid] += 260
			reward_txt += "Mở tuyến buôn mới (+260 Vàng)."
		"resource":
			sim.k_iron[kid] += 120
			sim.k_gold[kid] += 140
			reward_txt += "Phát hiện mỏ khoáng sản (+120 Sắt, +140 Vàng)."
		_:
			sim.k_gold[kid] += 160
			reward_txt += "Hoàn tất bản đồ hành trình (+160 Vàng)."
	discoveries.push_front({"year": sim.year, "kid": kid, "title": String(ex["label"]), "reward": reward_txt})
	record_history(sim, "EXPLORE", kid, -1, String(ex["label"]), reward_txt)
	if kid == sim.player_kingdom_idx:
		sim._log("THÁM HIỂM: %s trở về — %s" % [ex["label"], reward_txt])
		if sim.law_sys:
			sim.law_sys.push_notification(sim, "EXPLORE", "%s: %s" % [ex["label"], reward_txt])

func evaluate_victory_progress(sim: MegaSim, kid: int) -> Array:
	var out: Array = []
	for vp in victory_paths:
		var vid := String(vp["id"])
		var tgt := int(vp["target"])
		var cur := 0
		match vid:
			"hegemony": cur = sim.k_prov_count[kid]
			"economic": cur = sim.k_gold[kid]
			"civiliz":  cur = sim.k_tech_level[kid]
			"dynasty":  cur = maxi(0, sim.year - 1000)
		var done := cur >= tgt
		if done and not (vid in victory_achieved):
			victory_achieved.append(vid)
			record_history(sim, "VICTORY", kid, -1, "Đạt Mục Tiêu: %s" % vp["label"], "Vương quốc vẫn tiếp tục chế độ Sandbox vô thời hạn!")
		out.append({"id": vid, "label": vp["label"], "desc": vp["desc"], "cur": cur, "target": tgt, "done": done})
	return out

func export_state() -> Dictionary:
	return {
		"econt": explored_conts, "exps": active_expeditions, "disc": discoveries,
		"neid": _next_exp_id, "hist": history_events, "nhid": _next_hist_id,
		"snaps": yearly_snapshots,
		"goal": chosen_goal_id, "vic": victory_achieved,
	}

func import_state(d: Dictionary, sim: MegaSim) -> void:
	if d.is_empty():
		init_for_world(sim)
		return
	load_defs()
	explored_conts = d.get("econt", explored_conts); active_expeditions = d.get("exps", [])
	discoveries = d.get("disc", []); _next_exp_id = int(d.get("neid", 1))
	history_events = d.get("hist", []); _next_hist_id = int(d.get("nhid", 1))
	yearly_snapshots = d.get("snaps", [])
	if yearly_snapshots.is_empty():
		record_yearly_snapshot(sim)
	chosen_goal_id = String(d.get("goal", "economic")); victory_achieved = d.get("vic", [])

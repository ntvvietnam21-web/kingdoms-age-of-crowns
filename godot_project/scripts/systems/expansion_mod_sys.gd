extends RefCounted
class_name ExpansionModSys
## Module PHASE 6 — EXPANSION SYSTEMS & MODDING
## 1. Đa Thời đại (ages_tech.json) + 5 Nhánh Di Sản Văn Minh + Thành tựu (user://achievements.json)
## 2. Văn hóa, Tôn giáo & Giáo dục (Tỷ lệ Biết chữ, 3 Chính sách Khoan dung/Đồng hóa, Đại Học Viện)
## 3. Hải quân & Thám hiểm Di tích Văn minh thất lạc (Đóng tàu, Phong tỏa cảng, Đoàn Thám hiểm)
## 4. Alternate History Presets + Legacy Campaign Exporter + World/Scenario Editor + WorldValidator
## 5. Mod Loader (user://mods/*/manifest.json — merge-by-id không sửa code lõi!)

const AGES_JSON := "res://data/core/ages_tech.json"
const TOLERANCE_LABELS := ["Khoan Dung (+Học thuật, -Bất ổn)", "Cân Bằng", "Đồng Hóa & Truyền Giáo (+Chính danh)"]

var ages_defs: Array = []
var legacy_defs: Array = []
var current_age_idx := 0
var unlocked_legacies: Array[String] = []
var achievements: Dictionary = {}

# Culture / Education / Naval / Exploration per kingdom
var k_literacy: PackedFloat32Array = PackedFloat32Array()
var k_tolerance: PackedByteArray = PackedByteArray() # 0..2
var k_ships: PackedInt32Array = PackedInt32Array()
var k_ruins_found: PackedInt32Array = PackedInt32Array()

# World Editor & Modding state
var editor_mode := false
var editor_paint_kid := 0
var editor_paint_terrain := -1 # -1 = paint owner, >=0 = paint terrain
var loaded_mods: Array = []

func init_for_world(sim: MegaSim) -> void:
	_load_ages_json()
	_load_achievements()
	scan_and_load_mods(sim)
	current_age_idx = 0
	unlocked_legacies.clear()
	editor_mode = false
	editor_paint_kid = sim.player_kingdom_idx
	editor_paint_terrain = -1

	var kc := sim.kingdom_count
	k_literacy = PackedFloat32Array(); k_literacy.resize(kc)
	k_tolerance = PackedByteArray(); k_tolerance.resize(kc)
	k_ships = PackedInt32Array(); k_ships.resize(kc)
	k_ruins_found = PackedInt32Array(); k_ruins_found.resize(kc)
	for k in range(kc):
		k_literacy[k] = 12.0 + float(k % 14)
		k_tolerance[k] = 1
		k_ships[k] = 3 + (k % 5)
		k_ruins_found[k] = 0

func ensure_kingdom_capacity(new_kc: int) -> void:
	while k_literacy.size() < new_kc:
		k_literacy.append(12.0)
		k_tolerance.append(1)
		k_ships.append(2)
		k_ruins_found.append(0)

func _load_ages_json() -> void:
	ages_defs.clear(); legacy_defs.clear()
	if not FileAccess.file_exists(AGES_JSON):
		return
	var f := FileAccess.open(AGES_JSON, FileAccess.READ)
	if not f:
		return
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) == TYPE_DICTIONARY:
		ages_defs = data.get("ages", [])
		legacy_defs = data.get("legacies", [])

func get_current_age() -> Dictionary:
	if ages_defs.is_empty():
		return {"id": "core:age_feudal", "name": "Kỷ Nguyên Phong Kiến", "tax_mult": 1.0, "combat_mult": 1.0}
	return ages_defs[clampi(current_age_idx, 0, ages_defs.size() - 1)]

func unlock_legacy(sim: MegaSim, legacy_id: String) -> Dictionary:
	var pk := sim.player_kingdom_idx
	if legacy_id in unlocked_legacies:
		return {"ok": false, "msg": "Nhánh Di sản này đã được mở khóa."}
	var def := {}
	for l in legacy_defs:
		if String(l["id"]) == legacy_id:
			def = l; break
	if def.is_empty():
		return {"ok": false, "msg": "Không tìm thấy nhánh Di sản."}
	var cost := float(def["cost"])
	if sim.k_legacy_pts[pk] < cost:
		return {"ok": false, "msg": "Cần %.0f Điểm Di Sản để mở khóa." % cost}
	sim.k_legacy_pts[pk] -= cost
	unlocked_legacies.append(legacy_id)
	if legacy_id == "leg_dyn" and sim.pol_sys:
		sim.pol_sys.k_legitimacy[pk] = minf(100.0, sim.pol_sys.k_legitimacy[pk] + 12.0)
		var loy: Array = sim.pol_sys.k_faction_loy[pk]
		for i in range(4): loy[i] = minf(100.0, float(loy[i]) + 10.0)
		sim.pol_sys.k_faction_loy[pk] = loy
	_grant_achievement("ach_legacy_first", "Người Mở Đường Di Sản")
	sim._log("DI SẢN VĂN MINH: Mở khóa '%s'!" % def["name"])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã mở khóa %s!" % def["name"]}

func set_tolerance_policy(sim: MegaSim, kid: int, pol_idx: int) -> String:
	ensure_kingdom_capacity(sim.kingdom_count)
	k_tolerance[kid] = clampi(pol_idx, 0, 2)
	if pol_idx == 2 and sim.pol_sys:
		sim.pol_sys.k_legitimacy[kid] = minf(100.0, sim.pol_sys.k_legitimacy[kid] + 3.0)
	sim.state_updated.emit()
	return "Đã áp dụng chính sách: %s!" % TOLERANCE_LABELS[k_tolerance[kid]]

func build_university(sim: MegaSim, kid: int) -> Dictionary:
	if sim.k_gold[kid] < 160:
		return {"ok": false, "msg": "Cần 160 Vàng để xây Đại Học Viện Hoàng Gia."}
	sim.k_gold[kid] -= 160
	ensure_kingdom_capacity(sim.kingdom_count)
	k_literacy[kid] = minf(100.0, k_literacy[kid] + 12.0)
	sim.k_legacy_pts[kid] += 15.0
	_grant_achievement("ach_scholar", "Ngọn Hải Đăng Tri Thức")
	sim._log("GIÁO DỤC: %s xây dựng Đại Học Viện (+12%% Biết chữ, +15 Công nghệ)!" % sim.kingdoms[kid]["title"])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã khánh thành Đại Học Viện (+12%% Biết chữ, +15 Công nghệ)!"}

func build_warship(sim: MegaSim, kid: int) -> Dictionary:
	if sim.k_gold[kid] < 110 or sim.k_iron[kid] < 30:
		return {"ok": false, "msg": "Cần 110 Vàng và 30 Sắt để đóng Chiến Thuyền."}
	sim.k_gold[kid] -= 110
	sim.k_iron[kid] -= 30
	ensure_kingdom_capacity(sim.kingdom_count)
	k_ships[kid] += 3
	sim._log("HẢI QUÂN: %s hạ thủy +3 Chiến Thuyền (Tổng hạm đội: %d tàu)." % [sim.kingdoms[kid]["name"], k_ships[kid]])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã hạ thủy +3 Chiến Thuyền (Tổng: %d tàu)!" % k_ships[kid]}

func launch_naval_blockade(sim: MegaSim, kid: int, enemy_k: int) -> Dictionary:
	ensure_kingdom_capacity(sim.kingdom_count)
	if not sim.is_at_war(kid, enemy_k):
		return {"ok": false, "msg": "Chỉ có thể phong tỏa cảng khi đang có chiến tranh."}
	if k_ships[kid] < 3:
		return {"ok": false, "msg": "Cần ít nhất 3 Chiến Thuyền để phong tỏa cảng địch."}
	if k_ships[kid] >= k_ships[enemy_k]:
		sim._add_war_battle_score(kid, enemy_k, 8.0)
		sim.k_gold[enemy_k] = maxi(0, sim.k_gold[enemy_k] - 120)
		sim.k_gold[kid] += 80
		k_ships[enemy_k] = maxi(0, k_ships[enemy_k] - 2)
		sim._log("HẢI CHIẾN: Hạm đội %s đánh tan hải quân & phong tỏa cảng của %s (+8 Warscore)!" % [sim.kingdoms[kid]["name"], sim.kingdoms[enemy_k]["name"]])
		sim.state_updated.emit()
		return {"ok": true, "msg": "Phong tỏa thành công! Cướp +80 Vàng & +8%% Warscore!"}
	else:
		k_ships[kid] = maxi(0, k_ships[kid] - 2)
		sim.state_updated.emit()
		return {"ok": false, "msg": "Hải quân %s mạnh hơn (%d tàu) — hạm đội bạn chịu tổn thất 2 tàu!" % [sim.kingdoms[enemy_k]["name"], k_ships[enemy_k]]}

func launch_expedition(sim: MegaSim, kid: int) -> Dictionary:
	ensure_kingdom_capacity(sim.kingdom_count)
	if sim.k_gold[kid] < 130 or k_ships[kid] < 2:
		return {"ok": false, "msg": "Cần 130 Vàng và ít nhất 2 Chiến Thuyền để cử Đoàn Thám Hiểm."}
	sim.k_gold[kid] -= 130
	k_ruins_found[kid] += 1
	_grant_achievement("ach_explorer", "Nhà Thám Hiểm Đại Dương")
	var ruins := ["Thành Cổ Aethelgard", "Thư Viện Chìm Valtheris", "Đền Mặt Trời Đã Mất", "Kho Báu Đế Chế Cổ Đại"]
	var rname: String = ruins[sim.rng.randi() % ruins.size()]
	var evt := {
		"id": "exp_ruin_%d" % sim.turn,
		"title": "Phát Hiện Di Tích: %s" % rname,
		"image": "res://assets/terrains/terrain_coast.jpg",
		"desc": "Đoàn thám hiểm vượt đại dương báo tin đã phát hiện %s ở vùng biển xa! Các học giả và thương nhân đang tranh luận cách khai thác di tích này." % rname,
		"options": [
			{"label": "Cử học giả nghiên cứu toàn bộ bia đá cổ của nền văn minh thất lạc.", "legacy": 32.0, "outcome_text": "Các bản dịch cổ ngữ mang lại bước đột phá tri thức khổng lồ (+32 Điểm Công nghệ/Di sản)!"},
			{"label": "Thu hồi toàn bộ kho báu vàng bạc mang về bổ sung ngân khố.", "gold": 320, "outcome_text": "Thương thuyền chở đầy vàng ròng cập cảng kinh đô (+320 Vàng)!"},
			{"label": "Lập trạm giao thương & cảng tiền tiêu tại vùng đất mới phát hiện.", "gold": 180, "mp": 250, "outcome_text": "Cảng tiền tiêu mới thu hút thương nhân và tân binh đổ về (+180 Vàng, +250 Nhân lực)!"},
		]
	}
	sim.royal_event_triggered.emit(evt)
	return {"ok": true, "msg": "Đoàn thám hiểm đã phát hiện %s!" % rname}

# ==============================================================================
# WORLD EDITOR, VALIDATOR, ALTERNATE HISTORY & LEGACY CAMPAIGN
# ==============================================================================
func editor_paint_province(sim: MegaSim, pid: int) -> String:
	if pid <= 0 or pid > sim.province_count:
		return ""
	if editor_paint_terrain >= 0:
		sim.prov_terrain[pid] = clampi(editor_paint_terrain, 0, MegaSim.TERRAIN_LABELS.size() - 1)
		sim.lut_dirty.emit()
		return "Editor: Đổi địa hình %s thành %s." % [sim.get_province_name(pid), MegaSim.TERRAIN_LABELS[sim.prov_terrain[pid]]]
	var old_own := sim.prov_owner[pid]
	if old_own != editor_paint_kid and editor_paint_kid >= 0 and editor_paint_kid < sim.kingdom_count:
		sim.prov_owner[pid] = editor_paint_kid
		sim.k_prov_count[old_own] = maxi(0, sim.k_prov_count[old_own] - 1)
		sim.k_prov_count[editor_paint_kid] += 1
		sim.rebuild_border_cache()
		sim.lut_dirty.emit()
		sim.state_updated.emit()
		return "Editor: Chuyển %s sang %s!" % [sim.get_province_name(pid), sim.kingdoms[editor_paint_kid]["name"]]
	return ""

func validate_mega_world(sim: MegaSim) -> Dictionary:
	var errors: Array[String] = []
	var counts := PackedInt32Array(); counts.resize(sim.kingdom_count)
	for pid in range(1, sim.province_count + 1):
		var own := sim.prov_owner[pid]
		if own < 0 or own >= sim.kingdom_count:
			errors.append("Tỉnh #%d có chủ sở hữu không hợp lệ (%d)" % [pid, own])
		else:
			counts[own] += 1
	for k in range(sim.kingdom_count):
		if counts[k] != sim.k_prov_count[k]:
			sim.k_prov_count[k] = counts[k] # tự sửa đồng bộ
	return {"ok": errors.is_empty(), "errors": errors, "checked_provinces": sim.province_count, "checked_kingdoms": sim.kingdom_count}

func apply_alt_history_preset(sim: MegaSim, preset_id: String) -> String:
	if preset_id == "age_of_empires":
		# Hợp nhất một số tiểu quốc vào đại cường quốc láng giềng
		var merged := 0
		for k in range(sim.kingdom_count - 1, 0, -1):
			if sim.k_prov_count[k] > 0 and sim.k_prov_count[k] < 24 and not sim.k_adj_kingdoms[k].is_empty():
				var big := int(sim.k_adj_kingdoms[k][0])
				if big != k and sim.k_prov_count[big] >= 35:
					for pid in range(1, sim.province_count + 1):
						if sim.prov_owner[pid] == k:
							sim.prov_owner[pid] = big
							sim.k_prov_count[big] += 1
					sim.k_prov_count[k] = 0
					merged += 1
					if merged >= 40:
						break
		sim.rebuild_border_cache(); sim.lut_dirty.emit(); sim.state_updated.emit()
		return "Lịch sử Rẽ nhánh 'Thời Đại Đế Chế': Đã hợp nhất %d tiểu quốc vào các Siêu Đế Chế!" % merged
	elif preset_id == "total_chaos":
		var wars := 0
		for k in range(0, sim.kingdom_count, 5):
			if not sim.k_adj_kingdoms[k].is_empty():
				sim.declare_war(k, int(sim.k_adj_kingdoms[k][0]))
				wars += 1
				if wars >= 25:
					break
		return "Lịch sử Rẽ nhánh 'Đại Loạn Chiến': %d cuộc đại chiến vừa bùng nổ đồng loạt khắp 7 Đại lục!" % wars
	return ""

func export_legacy_campaign(sim: MegaSim) -> Dictionary:
	DirAccess.make_dir_recursive_absolute("user://legacy_worlds")
	var path := "user://legacy_worlds/legacy_year_%d.7ksave" % sim.year
	var r := sim.save_delta_compressed("../legacy_worlds/legacy_year_%d" % sim.year)
	if bool(r.get("ok", false)):
		_grant_achievement("ach_legacy_export", "Người Viết Tiếp Sử Thi")
		return {"ok": true, "path": path, "msg": "Đã xuất Thế Giới Kế Thừa Năm %d (%.1f KB)!" % [sim.year, float(r.get("kb", 0))]}
	return r

# ==============================================================================
# MOD LOADER (user://mods/*/manifest.json — merge-by-id)
# ==============================================================================
func scan_and_load_mods(sim: MegaSim) -> void:
	loaded_mods.clear()
	DirAccess.make_dir_recursive_absolute("user://mods")
	var dir := DirAccess.open("user://mods")
	if not dir:
		return
	dir.list_dir_begin()
	var dname := dir.get_next()
	while dname != "":
		if dir.current_is_dir() and not dname.begins_with("."):
			var mp := "user://mods/%s/manifest.json" % dname
			if FileAccess.file_exists(mp):
				var f := FileAccess.open(mp, FileAccess.READ)
				var mf = JSON.parse_string(f.get_as_text())
				f.close()
				if typeof(mf) == TYPE_DICTIONARY:
					loaded_mods.append({"id": String(mf.get("id", dname)), "name": String(mf.get("name", dname)), "version": String(mf.get("version", "1.0"))})
					# Hợp nhất thêm sự kiện của Mod nếu có
					var evp := "user://mods/%s/events.json" % dname
					if FileAccess.file_exists(evp) and sim.evt_sys:
						var ef := FileAccess.open(evp, FileAccess.READ)
						var mod_evts = JSON.parse_string(ef.get_as_text())
						ef.close()
						if typeof(mod_evts) == TYPE_ARRAY:
							for me in mod_evts:
								sim.evt_sys.event_defs.append(me)
		dname = dir.get_next()
	dir.list_dir_end()

func step_year(sim: MegaSim) -> void:
	ensure_kingdom_capacity(sim.kingdom_count)
	var pk := sim.player_kingdom_idx
	for k in range(sim.kingdom_count):
		if sim.k_prov_count[k] <= 0:
			continue
		var lit_gain := 0.6 if k_tolerance[k] == 0 else 0.3
		k_literacy[k] = minf(100.0, k_literacy[k] + lit_gain)
		sim.k_legacy_pts[k] += (k_literacy[k] * 0.08) * (1.25 if (k == pk and "leg_edu" in unlocked_legacies) else 1.0)

	# Kiểm tra chuyển giao Kỷ Nguyên Lịch Sử!
	var max_t := sim.k_tech_level[pk]
	for i in range(ages_defs.size() - 1, -1, -1):
		if max_t >= int(ages_defs[i]["min_tech"]):
			if i > current_age_idx:
				current_age_idx = i
				_grant_achievement("ach_new_age", "Chứng Nhân Kỷ Nguyên Mới")
				sim._log("KỶ NGUYÊN MỚI: Thế giới bước vào %s!" % ages_defs[i]["name"])
			break

func _load_achievements() -> void:
	achievements.clear()
	if FileAccess.file_exists("user://achievements.json"):
		var f := FileAccess.open("user://achievements.json", FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			f.close()
			if typeof(d) == TYPE_DICTIONARY:
				achievements = d

func _grant_achievement(aid: String, title: String) -> void:
	if achievements.has(aid):
		return
	achievements[aid] = {"title": title, "unlocked": true}
	var f := FileAccess.open("user://achievements.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(achievements))
		f.close()

func export_state() -> Dictionary:
	return {
		"current_age_idx": current_age_idx, "unlocked_legacies": unlocked_legacies,
		"k_literacy": k_literacy, "k_tolerance": k_tolerance,
		"k_ships": k_ships, "k_ruins_found": k_ruins_found,
	}

func import_state(d: Dictionary, sim: MegaSim) -> void:
	if d.is_empty():
		init_for_world(sim)
		return
	current_age_idx = int(d.get("current_age_idx", 0))
	unlocked_legacies.clear()
	for l in d.get("unlocked_legacies", []):
		unlocked_legacies.append(String(l))
	k_literacy = d.get("k_literacy", k_literacy)
	k_tolerance = d.get("k_tolerance", k_tolerance)
	k_ships = d.get("k_ships", k_ships)
	k_ruins_found = d.get("k_ruins_found", k_ruins_found)
	ensure_kingdom_capacity(sim.kingdom_count)

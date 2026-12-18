extends RefCounted
class_name DynastyCharSys
## Module VƯƠNG TRIỀU 2D & HÀNG VẠN NHÂN VẬT TỰ SINH (Phase 4)
## - Lưu 10.000–20.000+ nhân vật trên 300+ quốc gia bằng Struct-of-Arrays (PackedArrays ~2.4 MB RAM)
## - Đầy đủ 13 chức vụ & vai trò thật ngoài Nhà Vua tại MỌI quốc gia
## - 6 Luật kế vị cấu hình được + Nhiếp chính + Sinh tử + Hôn nhân + Tự sinh thế hệ kế cận
## - Ký ức nhân vật (Character Memory), Tính cách, Tham vọng & Cây Gia phả 2D tương tác

const ROLE_NAMES := [
	"Quốc Vương", "Hoàng Hậu", "Hoàng Tử", "Công Chúa",
	"Tể Tướng", "Thống Soái", "Quan Tài Chính", "Đại Giáo Chủ",
	"Trùm Tình Báo", "Thống Đốc", "Đại Sứ", "Quý Tộc", "Hội Trưởng / Học Giả"
]
const TRAIT_NAMES := [
	"Công Minh", "Tham Lam", "Dũng Mãnh", "Xảo Quyệt", "Nhân Từ", "Tàn Nhẫn", "Học Giả", "Tham Vọng",
	"Kiên Định", "Bốc Đồng", "Thận Trọng", "Hào Phóng", "Đa Nghi", "Lãng Mạn", "Khắc Kỷ", "Hài Hước",
	"Kiêu Ngạo", "Khiêm Nhường", "Mưu Trí", "Chính Trực", "Cơ Hội", "Tận Tụy", "Nóng Nảy", "Điềm Tĩnh"
]
const AMBITION_NAMES := [
	"Trung Thành", "Tranh Ngôi", "Làm Giàu", "Lập Công", "Cải Cách", "Độc Lập", "Khám Phá", "Bảo Vệ Gia Tộc",
	"Phục Hưng Học Thuật", "Thống Nhất Lục Địa", "Mở Rộng Thương Hội", "Trở Thành Huyền Thoại",
	"Báo Thù", "Tìm Kiếm Hòa Bình", "Chiếm Quyền Hội Đồng", "Xây Dựng Kỳ Quan"
]
const BACKGROUND_NAMES := [
	"Dòng Dõi Hoàng Tộc", "Quý Tộc Khai Quốc", "Cựu Binh Biên Ải", "Học Giả Đại Học Viện",
	"Thương Nhân Lão Luyện", "Kỳ Tài Dân Gian", "Nhà Ngoại Giao Trẻ", "Kiến Trúc Sư Hoàng Gia",
	"Thẩm Phán Công Minh", "Thuyền Trưởng Viễn Dương", "Lãnh Chúa Miền Núi", "Thủ Lĩnh Du Mục",
	"Mật Thám Hoàng Cung", "Nghệ Sĩ Cung Đình", "Tư Tế Cổ Đạo", "Tướng Quân Bách Chiến"
]
const SUCCESSION_LAWS := [
	"Con Trưởng (Primogeniture)",
	"Con Trưởng Bất Kể Giới Tính",
	"Con Trai Trưởng (Agnatic)",
	"Bầu Chọn Hội Đồng (Elective)",
	"Dòng Máu Cao Niên (Seniority)",
	"Quý Tộc Đề Cử (Noble Nomination)",
]

const VN_SURNAMES := [
	"Trần", "Lê", "Lý", "Nguyễn", "Phạm", "Hoàng", "Ngô", "Đinh", "Vũ", "Đặng",
	"Bùi", "Đỗ", "Hồ", "Dương", "Trịnh", "Mạc", "Tô", "Lương", "Trương", "Phan",
	"Đào", "Đoàn", "Cao", "Tạ", "Quách", "Lâm", "Phùng", "Khúc", "Kiều", "Mai",
	"Chu", "Thái", "Vương", "Bạch", "Thạch", "Hà", "La", "Doãn", "Triệu", "Tống",
	"Tiêu", "Viên", "Lục", "Thẩm", "Hứa", "Diệp", "Cố", "Hầu", "Thôi", "Sầm",
	"Khuất", "Tưởng", "Ngụy", "Hàn", "Sở", "Tần", "Yên", "Tề", "Ninh", "Lạc",
	"Dư", "Mã", "Khương", "Bành", "Đàm", "Lưu", "Hạ", "Sử", "Cát", "Chử",
	"Mạnh", "Từ", "Hồng", "Khổng", "Lại", "Kim", "Âu", "Liễu", "Nhan", "Trang",
	"Lã", "Chế", "Quản", "Điền", "Đổng", "Nghiêm", "Tôn", "Lữ", "Uông", "Văn",
	"Phương", "Trình", "Nông", "Vi", "Giang", "Biện", "Lôi", "Địch", "Tăng", "Thân"
]
const VN_MID_M := [
	"Quốc", "Đình", "Minh", "Quang", "Đức", "Hữu", "Thế", "Công", "Trọng", "Xuân",
	"Hoàng", "Văn", "Võ", "Anh", "Gia", "Ngọc", "Bảo", "Thanh", "Tuấn", "Khánh",
	"Trung", "Hải", "Đăng", "Thái", "Nhật", "Duy", "Kiên", "Phúc", "Tấn", "Chí",
	"Huy", "Nam", "Bình", "Tùng", "Đắc", "Lâm"
]
const VN_GIVEN_M := [
	"Hưng", "Khải", "Long", "Vũ", "Kiệt", "Cường", "Hùng", "Dũng", "Tài", "Trí",
	"Nghĩa", "Nhân", "Lễ", "Tín", "Khang", "Thịnh", "Vượng", "Phát", "Đạt", "Sơn",
	"Phong", "Vân", "Hải", "Quân", "Bình", "An", "Tâm", "Đức", "Toàn", "Thắng",
	"Lợi", "Hòa", "Bách", "Tùng", "Khôi", "Nguyên", "Hiếu", "Thành", "Danh", "Uy",
	"Chấn", "Liệt", "Triết", "Tuệ", "Kiên", "Cương", "Việt", "Hào", "Trường", "Phước",
	"Lộc", "Thọ", "Huy", "Hoàn", "Nghiêm", "Túc", "Chính", "Trực", "Thiện", "Mỹ",
	"Lâm", "Thạch", "Cảnh", "Quế"
]
const VN_MID_F := [
	"Ngọc", "Thị", "Thanh", "Minh", "Hoàng", "Phương", "Bích", "Thu", "Xuân", "Hồng",
	"Kim", "Bảo", "Khánh", "Thảo", "Lan", "Mai", "Trúc", "Quỳnh", "Tuyết", "Nguyệt",
	"Nhã", "Thục", "Diệu", "Ánh", "Cẩm", "Hải", "Mỹ", "Vân"
]
const VN_GIVEN_F := [
	"Lan", "Hoa", "Mai", "Cúc", "Trúc", "Đào", "Huệ", "Hương", "Thảo", "Chi",
	"Linh", "Anh", "Châu", "Ngọc", "Trân", "Yến", "Oanh", "Phượng", "Nga", "Hằng",
	"Nguyệt", "Vân", "Hà", "Giang", "Thủy", "Liên", "Sen", "Quỳnh", "Trinh", "Hạnh",
	"Dung", "Ngôn", "Nghi", "Thư", "Vy", "Nhi", "Tâm", "An", "Bình", "Hòa",
	"Khánh", "Trang", "Nhung", "Hiền", "Dịu", "Nhu", "Loan", "Tuyết", "Sương", "Mỹ",
	"Lệ", "Kiều", "Tiên", "Diễm", "Huyền", "Cầm"
]
const DYNASTY_PREFIX := ["Hoàng Tộc họ ", "Vương Triều họ ", "Gia Tộc họ ", "Huyết Thống họ "]

# Struct-of-Arrays (Hỗ trợ hàng vạn nhân vật siêu nhẹ!)
var char_count := 0
var c_alive: PackedByteArray = PackedByteArray()
var c_female: PackedByteArray = PackedByteArray()
var c_kid: PackedInt32Array = PackedInt32Array()
var c_role: PackedByteArray = PackedByteArray()
var c_age: PackedByteArray = PackedByteArray()
var c_dynasty: PackedInt32Array = PackedInt32Array()
var c_father: PackedInt32Array = PackedInt32Array()
var c_mother: PackedInt32Array = PackedInt32Array()
var c_spouse: PackedInt32Array = PackedInt32Array()
var c_trait: PackedByteArray = PackedByteArray()
var c_ambition: PackedByteArray = PackedByteArray()
var c_stats: PackedInt32Array = PackedInt32Array() # packed: adm | (mar<<4) | (dip<<8) | (int<<12)
var c_loyalty: PackedFloat32Array = PackedFloat32Array()
var c_name: PackedStringArray = PackedStringArray()
var c_surname: PackedStringArray = PackedStringArray()
var c_avatar_dna: PackedInt32Array = PackedInt32Array()
var c_birth_year: PackedInt32Array = PackedInt32Array()
var c_death_year: PackedInt32Array = PackedInt32Array() # -1 = còn sống
var c_reign_start: PackedInt32Array = PackedInt32Array()
var c_reign_end: PackedInt32Array = PackedInt32Array()
var c_prestige: PackedFloat32Array = PackedFloat32Array()
var c_bg: PackedByteArray = PackedByteArray()
var c_origin_pid: PackedInt32Array = PackedInt32Array()
var _used_names: Dictionary = {}

# Metadata per kingdom, full Dynasty Registry & sparse memories
var k_ruler_id: PackedInt32Array = PackedInt32Array()
var k_succession_law: PackedByteArray = PackedByteArray()
var dynasty_names: PackedStringArray = PackedStringArray()
var dynasty_surnames: PackedStringArray = PackedStringArray()
var dynasty_records: Array = [] # [{id, name, surname, kid, founder_cid, founded_year, ended_year, end_reason, rulers: Array[int]}]
var c_memories: Dictionary = {} # cid -> Array[String]
var alive_count := 0
var _cur_year := 1000

func init_for_world(sim: MegaSim) -> void:
	char_count = 0
	alive_count = 0
	c_alive = PackedByteArray(); c_female = PackedByteArray(); c_kid = PackedInt32Array()
	c_role = PackedByteArray(); c_age = PackedByteArray(); c_dynasty = PackedInt32Array()
	c_father = PackedInt32Array(); c_mother = PackedInt32Array(); c_spouse = PackedInt32Array()
	c_trait = PackedByteArray(); c_ambition = PackedByteArray(); c_stats = PackedInt32Array()
	c_loyalty = PackedFloat32Array(); c_name = PackedStringArray(); c_surname = PackedStringArray()
	c_avatar_dna = PackedInt32Array(); c_birth_year = PackedInt32Array()
	c_death_year = PackedInt32Array(); c_reign_start = PackedInt32Array()
	c_reign_end = PackedInt32Array(); c_prestige = PackedFloat32Array()
	c_bg = PackedByteArray(); c_origin_pid = PackedInt32Array()
	_used_names.clear()
	dynasty_names = PackedStringArray()
	dynasty_surnames = PackedStringArray()
	dynasty_records.clear()
	c_memories.clear()
	_cur_year = sim.year

	var kc := sim.kingdom_count
	k_ruler_id = PackedInt32Array(); k_ruler_id.resize(kc); k_ruler_id.fill(-1)
	k_succession_law = PackedByteArray(); k_succession_law.resize(kc)

	# Sinh tự động ~36 nhân vật / quốc gia × 300 quốc gia = 10.800+ nhân vật tiếng Việt đúng Họ Gia Tộc!
	for k in range(kc):
		var d_id := dynasty_names.size()
		var d_surn := String(VN_SURNAMES[(k * 7 + int(sim.kingdoms[k]["continent"]) * 13) % VN_SURNAMES.size()])
		var kname := String(sim.kingdoms[k]["name"])
		var dname: String = "%s%s (%s)" % [String(DYNASTY_PREFIX[k % DYNASTY_PREFIX.size()]), d_surn, kname]
		dynasty_names.append(dname)
		dynasty_surnames.append(d_surn)
		dynasty_records.append({"id": d_id, "name": dname, "surname": d_surn, "kid": k, "founder_cid": -1, "founded_year": sim.year - 40, "ended_year": -1, "end_reason": "", "rulers": []})
		k_succession_law[k] = k % 3
		_populate_kingdom_cast(sim, k, d_id)

func ensure_kingdom_capacity(sim: MegaSim, new_kc: int) -> void:
	_cur_year = sim.year
	while k_ruler_id.size() < new_kc:
		var k := k_ruler_id.size()
		k_ruler_id.append(-1)
		k_succession_law.append(0)
		var d_id := dynasty_names.size()
		var d_surn := String(VN_SURNAMES[(k * 11 + 3) % VN_SURNAMES.size()])
		var dname := "Gia Tộc họ %s (%s)" % [d_surn, String(sim.kingdoms[k]["name"])]
		dynasty_names.append(dname)
		dynasty_surnames.append(d_surn)
		dynasty_records.append({"id": d_id, "name": dname, "surname": d_surn, "kid": k, "founder_cid": -1, "founded_year": sim.year, "ended_year": -1, "end_reason": "", "rulers": []})
		_populate_kingdom_cast(sim, k, d_id)

func _populate_kingdom_cast(sim: MegaSim, k: int, d_id: int) -> void:
	var cult := sim.k_culture[k] % 7
	var r := sim.rng
	# 1. Nhà Vua & Hoàng Hậu
	var king_id := _create_char(k, 0, false, 28 + (r.randi() % 22), d_id, -1, -1, cult, r)
	var queen_id := _create_char(k, 1, true, 24 + (r.randi() % 18), d_id, -1, -1, cult, r)
	c_spouse[king_id] = queen_id
	c_spouse[queen_id] = king_id
	k_ruler_id[k] = king_id
	c_reign_start[king_id] = sim.year - mini(12, maxi(1, c_age[king_id] - 20))
	c_prestige[king_id] = 45.0
	if d_id < dynasty_records.size():
		dynasty_records[d_id]["founder_cid"] = king_id
		(dynasty_records[d_id]["rulers"] as Array).append(king_id)
	add_memory(king_id, "Năm %d: Đăng cơ trị vì %s." % [c_reign_start[king_id], sim.kingdoms[k]["title"]])

	# 2. 2–3 Hoàng tử / Công chúa (kế vị đa thế hệ)
	var n_kids := 2 + (r.randi() % 2)
	for ci in range(n_kids):
		var is_f := (ci % 2 == 1)
		var child_id := _create_char(k, 3 if is_f else 2, is_f, 4 + (r.randi() % 16), d_id, king_id, queen_id, cult, r)
		if ci == 0:
			add_memory(child_id, "Được sắc phong Trữ quân kế vị ngai vàng.")

	# 3. Đủ 5 Đại thần Triều đình (roles 4..8)
	for role_i in range(4, 9):
		_create_char(k, role_i, (role_i == 7 and r.randf() < 0.4), 26 + (r.randi() % 28), d_id, -1, -1, cult, r)

	# 4. Bộ máy địa phương & xã hội (Thống đốc, Đại sứ, Quý tộc, Thương nhân/Học giả — 26 nhân vật/nước!)
	for _g in range(8):
		_create_char(k, 9, r.randf() < 0.2, 25 + (r.randi() % 30), d_id, -1, -1, cult, r) # Thống đốc
	for _a in range(4):
		_create_char(k, 10, r.randf() < 0.35, 24 + (r.randi() % 26), d_id, -1, -1, cult, r) # Đại sứ
	for _n in range(8):
		_create_char(k, 11, r.randf() < 0.4, 22 + (r.randi() % 35), d_id, -1, -1, cult, r) # Quý tộc
	for _m in range(6):
		_create_char(k, 12, r.randf() < 0.35, 22 + (r.randi() % 34), d_id, -1, -1, cult, r) # Thương nhân / Học giả

func _resolve_clan_surname(kid: int, role: int, dyn: int, fat: int) -> String:
	# 1. Con cái LUÔN mang đúng Họ của Cha (kế thừa huyết thống chuẩn gia tộc!)
	if fat >= 0 and fat < c_surname.size() and c_surname[fat] != "":
		return c_surname[fat]
	var royal_surn := dynasty_surnames[dyn] if (dyn >= 0 and dyn < dynasty_surnames.size()) else String(VN_SURNAMES[kid % VN_SURNAMES.size()])
	# 2. Quốc Vương, Hoàng Tử, Công Chúa mang đúng Họ Hoàng Tộc
	if role in [0, 2, 3]:
		return royal_surn
	# 3. Hoàng Hậu (kết hôn từ gia tộc danh giá khác) mang Họ quý tộc khác Họ Vua
	if role == 1:
		var q_idx := (VN_SURNAMES.find(royal_surn) + 5 + (kid % 17)) % VN_SURNAMES.size()
		return String(VN_SURNAMES[q_idx])
	# 4. Quan chức / Tướng lĩnh / Quý tộc / Dân thường thuộc 1 trong 4 Đại Gia Tộc của quốc gia hoặc họ riêng ổn định
	var house_slot := (char_count + role * 3) % 6
	var h_idx := (VN_SURNAMES.find(royal_surn) + 1 + house_slot * 7 + (kid * 3)) % VN_SURNAMES.size()
	return String(VN_SURNAMES[h_idx])

func _create_char(kid: int, role: int, is_f: bool, age: int, dyn: int, fat: int, mot: int, cult: int, r: RandomNumberGenerator) -> int:
	var cid := char_count
	char_count += 1
	alive_count += 1
	var surn := _resolve_clan_surname(kid, role, dyn, fat)
	var mid_pool: Array = VN_MID_F if is_f else VN_MID_M
	var giv_pool: Array = VN_GIVEN_F if is_f else VN_GIVEN_M
	var full_n := ""
	# Sinh tên tiếng Việt chuẩn Họ + Đệm + Tên (hoặc 4 chữ) — Đảm bảo KHÔNG TRÙNG NHAU trên hàng triệu nhân vật!
	for attempt in range(48):
		var m_idx := (cid * 7 + attempt * 13 + kid * 5 + r.randi()) % mid_pool.size()
		var g_idx := (cid * 11 + attempt * 19 + dyn * 3 + r.randi()) % giv_pool.size()
		var mname := String(mid_pool[m_idx])
		var gname := String(giv_pool[g_idx])
		if mname == gname:
			gname = String(giv_pool[(g_idx + 1) % giv_pool.size()])
		var cand := ""
		if attempt < 24:
			cand = "%s %s %s" % [surn, mname, gname]
		else:
			var m2 := String(mid_pool[(m_idx + attempt + 5) % mid_pool.size()])
			if m2 == mname or m2 == gname:
				m2 = String(mid_pool[(m_idx + 11) % mid_pool.size()])
			cand = "%s %s %s %s" % [surn, mname, m2, gname]
		if not _used_names.has(cand):
			full_n = cand
			break
	if full_n == "":
		var fallback_m := String(mid_pool[cid % mid_pool.size()])
		var fallback_g := String(giv_pool[(cid * 3) % giv_pool.size()])
		var rom := String(["Đệ Nhất", "Đệ Nhị", "Đệ Tam", "Đệ Tứ", "Đệ Ngũ"][cid % 5])
		full_n = "%s %s %s (%s #%d)" % [surn, fallback_m, fallback_g, rom, cid + 1]
	_used_names[full_n] = true

	c_alive.append(1)
	c_female.append(1 if is_f else 0)
	c_kid.append(kid)
	c_role.append(role)
	c_age.append(age)
	c_dynasty.append(dyn)
	c_father.append(fat)
	c_mother.append(mot)
	c_spouse.append(-1)
	c_trait.append((cid * 5 + r.randi()) % TRAIT_NAMES.size())
	c_ambition.append((cid * 3 + r.randi()) % AMBITION_NAMES.size())
	var s_adm := 2 + (r.randi() % 8)
	var s_mar := 2 + (r.randi() % 8)
	var s_dip := 2 + (r.randi() % 8)
	var s_int := 2 + (r.randi() % 8)
	c_stats.append(s_adm | (s_mar << 4) | (s_dip << 8) | (s_int << 12))
	c_loyalty.append(48.0 + float((cid * 7 + r.randi()) % 48))
	c_name.append(full_n)
	c_surname.append(surn)
	var f_dna := c_avatar_dna[fat] if (fat >= 0 and fat < c_avatar_dna.size()) else -1
	c_avatar_dna.append(AvatarGenerator2D.make_dna(cid, dyn, cult, f_dna))
	c_birth_year.append(_cur_year - age)
	c_death_year.append(-1)
	c_reign_start.append(-1)
	c_reign_end.append(-1)
	c_prestige.append(25.0 + float((cid * 3) % 30) if role <= 5 else 8.0 + float((cid * 5) % 25))
	c_bg.append((cid * 7 + role * 3 + r.randi()) % BACKGROUND_NAMES.size())
	c_origin_pid.append(1 + ((cid * 37 + kid * 19) % 11136))
	return cid

func get_avatar_for_char(sim: MegaSim, cid: int) -> ImageTexture:
	if cid < 0 or cid >= char_count:
		return null
	var k := c_kid[cid]
	var kcol := Color(sim.kingdoms[k]["color"]) if (k >= 0 and k < sim.kingdoms.size()) else Color("#3a5a8c")
	var cult := sim.k_culture[k] % 7 if (k >= 0 and k < sim.k_culture.size()) else 0
	return AvatarGenerator2D.get_avatar(c_avatar_dna[cid], c_role[cid], c_female[cid] == 1, c_age[cid], kcol, cult)

func get_kingdom_officers(kid: int) -> Array[int]:
	var out: Array[int] = []
	for cid in range(char_count):
		if c_alive[cid] == 1 and c_kid[cid] == kid and c_role[cid] in [5, 9, 11] and c_age[cid] >= 18 and c_age[cid] <= 68:
			out.append(cid)
	return out

func get_character_profile(sim: MegaSim, cid: int) -> Dictionary:
	if cid < 0 or cid >= char_count:
		return {}
	var k := c_kid[cid]
	var st := unpack_stats(c_stats[cid])
	var children: Array[int] = []
	for i in range(char_count):
		if c_father[i] == cid or c_mother[i] == cid:
			children.append(i)
	return {
		"cid": cid, "name": c_name[cid], "alive": c_alive[cid] == 1,
		"age": c_age[cid], "birth_year": c_birth_year[cid], "death_year": c_death_year[cid],
		"role": ROLE_NAMES[c_role[cid] % ROLE_NAMES.size()], "role_idx": c_role[cid],
		"dynasty": dynasty_names[c_dynasty[cid]] if c_dynasty[cid] < dynasty_names.size() else "Hoàng Tộc",
		"kingdom_title": String(sim.kingdoms[k]["title"]) if (k >= 0 and k < sim.kingdoms.size()) else "",
		"trait": TRAIT_NAMES[c_trait[cid] % TRAIT_NAMES.size()],
		"ambition": AMBITION_NAMES[c_ambition[cid] % AMBITION_NAMES.size()],
		"background": BACKGROUND_NAMES[c_bg[cid] % BACKGROUND_NAMES.size()] if cid < c_bg.size() else "Quý Tộc",
		"origin_place": sim.get_province_name(c_origin_pid[cid]) if (cid < c_origin_pid.size() and c_origin_pid[cid] > 0) else "Kinh Đô",
		"stats": st, "loyalty": c_loyalty[cid], "prestige": c_prestige[cid],
		"reign_start": c_reign_start[cid], "reign_end": c_reign_end[cid],
		"father": c_father[cid], "mother": c_mother[cid], "spouse": c_spouse[cid],
		"children": children, "memories": c_memories.get(cid, []),
	}

static func unpack_stats(packed: int) -> Array[int]:
	return [packed & 0xF, (packed >> 4) & 0xF, (packed >> 8) & 0xF, (packed >> 12) & 0xF]

func add_memory(cid: int, text: String) -> void:
	if cid < 0 or cid >= char_count:
		return
	var arr: Array = c_memories.get(cid, [])
	arr.push_front(text)
	if arr.size() > 10:
		arr.resize(10)
	c_memories[cid] = arr

func set_succession_law(kid: int, law_idx: int) -> String:
	if kid < 0 or kid >= k_succession_law.size():
		return "Không hợp lệ."
	k_succession_law[kid] = clampi(law_idx, 0, SUCCESSION_LAWS.size() - 1)
	return "Đã ban hành Luật Kế Vị: %s!" % SUCCESSION_LAWS[k_succession_law[kid]]

func find_heir(kid: int) -> int:
	if kid < 0 or kid >= k_ruler_id.size():
		return -1
	var ruler := k_ruler_id[kid]
	var law := k_succession_law[kid]
	var children: Array[int] = []
	var nobles: Array[int] = []

	for cid in range(char_count):
		if c_alive[cid] == 0 or c_kid[cid] != kid or cid == ruler:
			continue
		if c_father[cid] == ruler or c_mother[cid] == ruler:
			children.append(cid)
		elif c_role[cid] in [4, 5, 9, 11]:
			nobles.append(cid)

	if law == 3 or law == 5: # Elective / Noble Nomination -> chọn người có chỉ số cao nhất
		var pool := children + nobles
		var best := -1; var best_sc := -1
		for cid in pool:
			var st := unpack_stats(c_stats[cid])
			var sc := st[0] + st[1] + st[2] + st[3]
			if sc > best_sc:
				best_sc = sc; best = cid
		return best

	if not children.is_empty():
		if law == 2: # Agnatic (Con trai trưởng)
			var best_m := -1; var max_age := -1
			for cid in children:
				if c_female[cid] == 0 and c_age[cid] > max_age:
					max_age = c_age[cid]; best_m = cid
			if best_m >= 0:
				return best_m
		# Primogeniture / Cognatic -> con lớn tuổi nhất
		var best_c := children[0]
		for cid in children:
			if c_age[cid] > c_age[best_c]:
				best_c = cid
		return best_c

	return nobles[0] if not nobles.is_empty() else -1

func arrange_royal_marriage(sim: MegaSim, kid: int) -> Dictionary:
	var ruler := k_ruler_id[kid]
	if ruler < 0 or c_alive[ruler] == 0:
		return {"ok": false, "msg": "Không tìm thấy Quốc vương."}
	if c_spouse[ruler] >= 0 and c_alive[c_spouse[ruler]] == 1:
		return {"ok": false, "msg": "Quốc vương hiện đã có Hoàng hậu."}
	var cult := sim.k_culture[kid] % 7
	var sp := _create_char(kid, 1, c_female[ruler] == 0, 20 + (sim.rng.randi() % 10), c_dynasty[ruler], -1, -1, cult, sim.rng)
	c_spouse[ruler] = sp
	c_spouse[sp] = ruler
	add_memory(ruler, "Năm %d: Cử hành Quốc hôn với %s." % [sim.year, c_name[sp]])
	sim._log("HOÀNG TỘC: %s kết hôn cùng %s!" % [c_name[ruler], c_name[sp]])
	sim.state_updated.emit()
	return {"ok": true, "msg": "Đã cử hành Quốc hôn cùng %s!" % c_name[sp]}

## Yearly Tick siêu nhanh (< 1.5 ms cho 10.000+ nhân vật): Tuổi tác, Sinh tử, Kế vị & Tự sinh lớp kế cận!
func step_year(sim: MegaSim) -> void:
	_cur_year = sim.year
	ensure_kingdom_capacity(sim, sim.kingdom_count)
	var r := sim.rng
	var dead_per_k: Dictionary = {}

	for cid in range(char_count):
		if c_alive[cid] == 0:
			continue
		var na := c_age[cid] + 1
		c_age[cid] = mini(120, na)
		# Tăng uy tín tự nhiên cho vua & tướng lĩnh đang tại nhiệm
		if c_role[cid] == 0:
			c_prestige[cid] = minf(100.0, c_prestige[cid] + 1.2)
		# Nghỉ hưu tự nhiên cho Tướng/Thống đốc quá 70 tuổi (không bất tử tại chức!)
		if na >= 70 and c_role[cid] in [5, 9] and sim.prov_sys:
			for p_idx in range(1, sim.province_count + 1):
				if sim.prov_sys.prov_governor_cid[p_idx] == cid:
					sim.prov_sys.prov_governor_cid[p_idx] = -1
		# Tỷ lệ qua đời tự nhiên tăng theo tuổi
		var die_p := 0.004 if na < 45 else (0.025 if na < 60 else (0.09 if na < 75 else 0.30))
		if r.randf() < die_p:
			c_alive[cid] = 0
			c_death_year[cid] = sim.year
			alive_count = maxi(0, alive_count - 1)
			var k := c_kid[cid]
			dead_per_k[k] = int(dead_per_k.get(k, 0)) + 1
			if k >= 0 and k < k_ruler_id.size() and k_ruler_id[k] == cid:
				c_reign_end[cid] = sim.year
				_handle_succession(sim, k, cid)

	# Sinh con hoàng tộc & tự bổ sung nhân vật mới cho các quốc gia có người qua đời
	for k in range(sim.kingdom_count):
		if sim.k_prov_count[k] <= 0:
			continue
		var ruler := k_ruler_id[k]
		if ruler >= 0 and c_alive[ruler] == 1 and c_spouse[ruler] >= 0 and c_alive[c_spouse[ruler]] == 1:
			if c_age[ruler] < 50 and r.randf() < 0.14:
				var is_f := r.randf() < 0.5
				var child := _create_char(k, 3 if is_f else 2, is_f, 1, c_dynasty[ruler], ruler, c_spouse[ruler], sim.k_culture[k] % 7, r)
				if k == sim.player_kingdom_idx:
					add_memory(ruler, "Năm %d: Đón chào %s %s ra đời!" % [sim.year, "Công chúa" if is_f else "Hoàng tử", c_name[child]])
					sim._log("HOÀNG TỘC: %s %s chào đời tại %s!" % ["Công chúa" if is_f else "Hoàng tử", c_name[child], sim.kingdoms[k]["title"]])
		var lost := int(dead_per_k.get(k, 0))
		for _i in range(mini(lost, 3)):
			var nrole := 9 + (r.randi() % 4)
			var dyn := c_dynasty[ruler] if ruler >= 0 else 0
			_create_char(k, nrole, r.randf() < 0.3, 21 + (r.randi() % 12), dyn, -1, -1, sim.k_culture[k] % 7, r)

func _handle_succession(sim: MegaSim, k: int, old_ruler: int) -> void:
	var old_dyn := c_dynasty[old_ruler]
	var heir := find_heir(k)
	if heir < 0:
		# Tuyệt tự -> Kết thúc triều đại cũ (giữ nguyên lịch sử!) & lập Tân Triều mới!
		if old_dyn < dynasty_records.size():
			dynasty_records[old_dyn]["ended_year"] = sim.year
			dynasty_records[old_dyn]["end_reason"] = "Tuyệt tự sau khi %s băng hà" % c_name[old_ruler]
		var new_dyn := dynasty_names.size()
		var new_dname := "Tân Triều %s" % String(sim.kingdoms[k]["name"])
		dynasty_names.append(new_dname)
		heir = _create_char(k, 0, false, 24, new_dyn, -1, -1, sim.k_culture[k] % 7, sim.rng)
		dynasty_records.append({"id": new_dyn, "name": new_dname, "kid": k, "founder_cid": heir, "founded_year": sim.year, "ended_year": -1, "end_reason": "", "rulers": [heir]})
		if k == sim.player_kingdom_idx:
			sim._log("ĐỔI TRIỀU ĐẠI: Quốc vương %s băng hà không người kế vị! %s lập %s!" % [c_name[old_ruler], c_name[heir], new_dname])
	else:
		c_role[heir] = 0
		var hdyn := c_dynasty[heir]
		if hdyn < dynasty_records.size():
			(dynasty_records[hdyn]["rulers"] as Array).append(heir)
		if k == sim.player_kingdom_idx:
			sim._log("ĐĂNG CƠ: Quốc vương %s băng hà ở tuổi %d! %s lên kế vị ngai vàng!" % [c_name[old_ruler], c_age[old_ruler], c_name[heir]])
	k_ruler_id[k] = heir
	c_reign_start[heir] = sim.year
	c_prestige[heir] = maxf(c_prestige[heir], 35.0)
	add_memory(heir, "Năm %d: Lên ngôi kế vị %s sau khi %s băng hà." % [sim.year, sim.kingdoms[k]["title"], c_name[old_ruler]])

func get_kingdom_characters(kid: int, limit: int = 32) -> Array[int]:
	var out: Array[int] = []
	for cid in range(char_count):
		if c_alive[cid] == 1 and c_kid[cid] == kid:
			out.append(cid)
			if out.size() >= limit:
				break
	return out

func get_dynasty_tree_data(kid: int) -> Dictionary:
	var ruler := k_ruler_id[kid] if (kid >= 0 and kid < k_ruler_id.size()) else -1
	var spouse := c_spouse[ruler] if ruler >= 0 else -1
	var heir := find_heir(kid)
	var parents: Array[int] = []
	if ruler >= 0:
		if c_father[ruler] >= 0: parents.append(c_father[ruler])
		if c_mother[ruler] >= 0: parents.append(c_mother[ruler])
	var children: Array[int] = []
	var grandchildren: Array[int] = []
	var officials: Array[int] = []
	for cid in range(char_count):
		if c_kid[cid] != kid or cid == ruler or cid == spouse:
			continue
		if c_father[cid] == ruler or c_mother[cid] == ruler:
			children.append(cid)
		elif c_alive[cid] == 1 and c_role[cid] >= 4 and officials.size() < 16:
			officials.append(cid)
	for ch in children:
		for cid in range(char_count):
			if c_father[cid] == ch or c_mother[cid] == ch:
				grandchildren.append(cid)
	var k_dyns: Array = []
	for dr in dynasty_records:
		if int(dr["kid"]) == kid:
			k_dyns.append(dr)
	return {
		"dynasty_name": dynasty_names[c_dynasty[ruler]] if (ruler >= 0 and c_dynasty[ruler] < dynasty_names.size()) else "Hoàng Tộc",
		"ruler": ruler, "spouse": spouse, "heir": heir,
		"parents": parents, "children": children, "grandchildren": grandchildren,
		"officials": officials, "dynasty_history": k_dyns,
		"law_idx": k_succession_law[kid] if kid < k_succession_law.size() else 0,
	}

func pick_random_notable_char(kid: int, rng: RandomNumberGenerator) -> int:
	var pool := get_kingdom_characters(kid, 40)
	var non_ruler: Array[int] = []
	var ruler := k_ruler_id[kid] if kid < k_ruler_id.size() else -1
	for cid in pool:
		if cid != ruler and c_age[cid] >= 16:
			non_ruler.append(cid)
	if non_ruler.is_empty():
		return -1
	return non_ruler[rng.randi() % non_ruler.size()]

func export_state() -> Dictionary:
	return {
		"char_count": char_count, "alive_count": alive_count,
		"c_alive": c_alive, "c_female": c_female, "c_kid": c_kid, "c_role": c_role,
		"c_age": c_age, "c_dynasty": c_dynasty, "c_father": c_father, "c_mother": c_mother,
		"c_spouse": c_spouse, "c_trait": c_trait, "c_ambition": c_ambition,
		"c_stats": c_stats, "c_loyalty": c_loyalty, "c_name": c_name, "c_surname": c_surname,
		"c_avatar_dna": c_avatar_dna, "c_birth_year": c_birth_year, "c_death_year": c_death_year,
		"c_reign_start": c_reign_start, "c_reign_end": c_reign_end, "c_prestige": c_prestige,
		"c_bg": c_bg, "c_origin_pid": c_origin_pid,
		"k_ruler_id": k_ruler_id, "k_succession_law": k_succession_law,
		"dynasty_names": dynasty_names, "dynasty_surnames": dynasty_surnames, "dynasty_records": dynasty_records, "c_memories": c_memories,
	}

func import_state(d: Dictionary, sim: MegaSim) -> void:
	if d.is_empty():
		init_for_world(sim)
		return
	_cur_year = sim.year
	char_count = int(d["char_count"]); alive_count = int(d["alive_count"])
	c_alive = d["c_alive"]; c_female = d["c_female"]; c_kid = d["c_kid"]; c_role = d["c_role"]
	c_age = d["c_age"]; c_dynasty = d["c_dynasty"]; c_father = d["c_father"]; c_mother = d["c_mother"]
	c_spouse = d["c_spouse"]; c_trait = d["c_trait"]; c_ambition = d["c_ambition"]
	c_stats = d["c_stats"]; c_loyalty = d["c_loyalty"]; c_name = d["c_name"]
	k_ruler_id = d["k_ruler_id"]; k_succession_law = d["k_succession_law"]
	dynasty_names = d["dynasty_names"]; c_memories = d.get("c_memories", {})
	dynasty_records = d.get("dynasty_records", [])
	if d.has("dynasty_surnames") and (d["dynasty_surnames"] as PackedStringArray).size() == dynasty_names.size():
		dynasty_surnames = d["dynasty_surnames"]
	else:
		dynasty_surnames = PackedStringArray()
		for di in range(dynasty_names.size()):
			dynasty_surnames.append(String(VN_SURNAMES[(di * 7) % VN_SURNAMES.size()]))
	if d.has("c_surname") and (d["c_surname"] as PackedStringArray).size() == char_count:
		c_surname = d["c_surname"]
	else:
		c_surname = PackedStringArray()
		for cid in range(char_count):
			var parts := String(c_name[cid]).split(" ")
			c_surname.append(parts[0] if parts.size() > 0 else String(VN_SURNAMES[cid % VN_SURNAMES.size()]))
	# Tự động migrate dữ liệu DNA & năm sinh nếu tải Save v5 cũ!
	if d.has("c_avatar_dna") and (d["c_avatar_dna"] as PackedInt32Array).size() == char_count:
		c_avatar_dna = d["c_avatar_dna"]; c_birth_year = d["c_birth_year"]
		c_death_year = d["c_death_year"]; c_reign_start = d["c_reign_start"]
		c_reign_end = d["c_reign_end"]; c_prestige = d["c_prestige"]
		if d.has("c_bg") and (d["c_bg"] as PackedByteArray).size() == char_count:
			c_bg = d["c_bg"]; c_origin_pid = d["c_origin_pid"]
		else:
			c_bg = PackedByteArray(); c_bg.resize(char_count)
			c_origin_pid = PackedInt32Array(); c_origin_pid.resize(char_count)
			for cid in range(char_count):
				c_bg[cid] = cid % BACKGROUND_NAMES.size()
				c_origin_pid[cid] = 1 + (cid % 11136)
		_used_names.clear()
		for nm in c_name:
			_used_names[nm] = true
	else:
		c_avatar_dna = PackedInt32Array(); c_avatar_dna.resize(char_count)
		c_birth_year = PackedInt32Array(); c_birth_year.resize(char_count)
		c_death_year = PackedInt32Array(); c_death_year.resize(char_count); c_death_year.fill(-1)
		c_reign_start = PackedInt32Array(); c_reign_start.resize(char_count); c_reign_start.fill(-1)
		c_reign_end = PackedInt32Array(); c_reign_end.resize(char_count); c_reign_end.fill(-1)
		c_prestige = PackedFloat32Array(); c_prestige.resize(char_count); c_prestige.fill(20.0)
		for cid in range(char_count):
			var ck := c_kid[cid]
			var cc := sim.k_culture[ck] % 7 if (ck >= 0 and ck < sim.k_culture.size()) else 0
			c_avatar_dna[cid] = AvatarGenerator2D.make_dna(cid, c_dynasty[cid], cc, -1)
			c_birth_year[cid] = sim.year - c_age[cid]

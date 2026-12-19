extends RefCounted
class_name MegaSim
## Lõi mô phỏng Đại Thế Giới v2.0 (Real-Time with Pause · 300+ Vương quốc · 11.670 Tỉnh)
## - Chuẩn gameplay Age of History 3 + chiều sâu mở rộng:
##   1. Đồng hồ Thời gian thực có Tạm dừng (Pause / 1x–5x) + 4 tầng Tick (Daily / Monthly / Seasonal / Yearly)
##   2. Đạo quân thật (4 binh chủng: Bộ, Kỵ, Cung, Công thành) + Hành quân A* + Auto-Army
##   3. Chiến trận 2 tuyến (Tuyến trước / Tuyến sau) + Vây thành (%) + Chiếm đóng (Occupation Stripes)
##   4. Hội nghị Hòa bình (Warscore Shop: Sáp nhập tỉnh, Bắt Chư hầu, Chiến phí, Đình chiến 3 năm)
##   5. Kinh tế minh bạch (+Thu / -Chi tháng), Thanh trượt Ngân sách, Thịnh vượng, Nạn đói, Công nghệ & Di sản
##   6. Border Cache & AI Biên giới thực chiến (dùng chung 100% lệnh với người chơi)
##   7. Mục tiêu Chiến lược (Missions), Sự kiện Hoàng gia nhân quả & Save/Load ZSTD v2 (tự Migrate v1->v2)

signal state_updated
signal lut_dirty
signal day_passed
signal battle_finished(report: Dictionary)
signal royal_event_triggered(evt: Dictionary)
signal peace_offer_received(offer: Dictionary)
signal war_banner_triggered(title: String, subtitle: String, tone: String)

const STATIC_PATH := "res://data/mega_world/mega_world_static.json"
const SAVE_SCHEMA_VERSION := 14
const SEASON_ORDER := ["SPRING", "SUMMER", "AUTUMN", "WINTER"]
const SEASON_LABELS := {"SPRING": "Mùa Xuân", "SUMMER": "Mùa Hạ", "AUTUMN": "Mùa Thu", "WINTER": "Mùa Đông"}
const MONTH_NAMES := ["", "Tháng 1", "Tháng 2", "Tháng 3", "Tháng 4", "Tháng 5", "Tháng 6", "Tháng 7", "Tháng 8", "Tháng 9", "Tháng 10", "Tháng 11", "Tháng 12"]
const TERRAIN_LABELS := ["Đồng bằng", "Rừng già", "Núi cao", "Duyên hải", "Băng nguyên", "Cao nguyên", "Thảo nguyên", "Đầm lầy", "Hoang mạc"]
const LOCATION_LABELS := ["Thủ Đô", "Đại Thành Thị", "Thị Trấn", "Làng Mạc", "Lâu Đài", "Pháo Đài", "Hải Cảng", "Mỏ Quặng", "Nông Trang", "Trung Tâm Thương Mại"]
const RELIGION_LABELS := ["Ánh Dương Giáo", "Cổ Thụ Tín Ngưỡng", "Thần Băng Bắc Cực", "Sa Mạc Thánh Đạo", "Hải Thần Giáo", "Huyền Thuật Hội", "Thảo Nguyên Thần Linh"]
const CULTURE_LABELS := ["Tây Phương Hoàng Triều", "Bắc Cực Chiến Binh", "Đông Hải Huyền Bí", "Rừng Già Cổ Thụ", "Sa Mạc Hoàng Kim", "Thảo Nguyên Du Mục", "Hải Đảo Thương Bang"]
const SPEED_DAYS_PER_SEC := [0.0, 1.0, 2.5, 5.5, 11.0, 22.0]

const UNIT_COSTS := {
	"inf":   {"gold": 45, "iron": 8,  "mp": 100, "atk": 10.0, "def": 12.0, "label": "Bộ Binh"},
	"cav":   {"gold": 75, "iron": 16, "mp": 100, "atk": 16.0, "def": 10.0, "label": "Kỵ Binh"},
	"arc":   {"gold": 60, "iron": 10, "mp": 100, "atk": 14.0, "def": 6.0,  "label": "Cung Thủ"},
	"siege": {"gold": 95, "iron": 24, "mp": 80,  "atk": 18.0, "def": 5.0,  "label": "Công Thành"},
}

# v2.7: 4 CHIẾN THUẬT ĐỘI HÌNH KHẮC CHẾ KÉO-BÚA-BAO (IMPERATOR: ROME STYLE)
const TACTIC_DEFS := {
	"phalanx":        {"label": "Phương Trận Thuẫn Giáo", "short": "Thuẫn Giáo", "beats": "cavalry_charge", "loses": "envelopment",    "desc": "+20% khắc chế Đột Kích Kỵ Binh · -15% trước Bao Vây Cánh"},
	"cavalry_charge": {"label": "Đột Kích Kỵ Binh",       "short": "Đột Kích",   "beats": "ambush",         "loses": "phalanx",        "desc": "+20% khắc chế Mai Phục Hỏa Tiễn · -15% trước Thuẫn Giáo"},
	"envelopment":    {"label": "Bao Vây Hai Cánh",       "short": "Bao Vây",    "beats": "phalanx",        "loses": "ambush",         "desc": "+20% khắc chế Thuẫn Giáo · -15% trước Mai Phục Hỏa Tiễn"},
	"ambush":         {"label": "Mai Phục & Hỏa Tiễn",    "short": "Mai Phục",   "beats": "envelopment",    "loses": "cavalry_charge", "desc": "+20% khắc chế Bao Vây Cánh · -15% trước Đột Kích Kỵ Binh"},
}

# v2.7: 4 ĐẶC TÍNH QUÂN ĐOÀN CẬN VỆ HOÀNG GIA (EU4 FLAGSHIP STYLE — CHỌN 3/4)
const GUARD_TRAIT_DEFS := {
	"ironclad":     {"label": "Thiết Giáp Bất Bại",  "desc": "+18% Sức phòng thủ trong mọi chiến trận"},
	"forced_march": {"label": "Hành Quân Thần Tốc",  "desc": "+25% Tốc độ hành quân trên bản đồ"},
	"siege_master": {"label": "Phá Thành Siêu Tốc",  "desc": "+30% Tốc độ vây hãm thành trì địch"},
	"unbreakable":  {"label": "Hào Khí Bất Khuất",   "desc": "-35% Tụt sĩ khí khi giao chiến & thiếu lương"},
}

# v2.8: 9 LOẠI THẶNG DƯ TÀI NGUYÊN THỦ ĐÔ (IMPERATOR: ROME CAPITAL SURPLUS)
const SURPLUS_DEFS := [
	{"idx": 0, "name": "Lương Thực", "bonus": "+10% Sản lượng Lương thực toàn quốc"},
	{"idx": 1, "name": "Gỗ Quý",     "bonus": "-15% Chi phí xây dựng công trình"},
	{"idx": 2, "name": "Sắt Thép",   "bonus": "+10% Sức mạnh Bộ binh trong trận"},
	{"idx": 3, "name": "Đá Tảng",    "bonus": "+15% Phòng thủ Pháo đài & Thành trì"},
	{"idx": 4, "name": "Muối Biển",  "bonus": "+10% Tốc độ hồi phục Sĩ khí quân đội"},
	{"idx": 5, "name": "Vải Lụa",    "bonus": "+8% Doanh thu Thương mại toàn quốc"},
	{"idx": 6, "name": "Gia Súc",    "bonus": "+12% Sức mạnh Kỵ binh trong trận"},
	{"idx": 7, "name": "Vàng Bạc",   "bonus": "+10% Hiệu suất Thuế toàn quốc"},
	{"idx": 8, "name": "Xa Xỉ Phẩm", "bonus": "+6% Thuế & +5 Hài lòng dân chúng"},
]

# 4 NHÁNH DI SẢN VĂN MINH (Civilization Legacies — Chuẩn AoH3, có tác động mô phỏng thật!)
const LEGACY_DEFS := [
	# Nhánh 1: HÀNH CHÍNH
	{"id": "adm_1", "branch": "Hành Chính", "tier": 1, "req": "",      "cost": 20, "title": "Pháp Điển Hoàng Gia",   "effect": "+10% Hiệu suất Thuế toàn quốc"},
	{"id": "adm_2", "branch": "Hành Chính", "tier": 2, "req": "adm_1", "cost": 45, "title": "Liêm Chính Giám Sát",   "effect": "-15% Tham nhũng & +5 Ổn định"},
	{"id": "adm_3", "branch": "Hành Chính", "tier": 3, "req": "adm_2", "cost": 80, "title": "An Dân Lập Nghiệp",     "effect": "+12% Hài lòng toàn bộ tỉnh"},
	{"id": "adm_4", "branch": "Hành Chính", "tier": 4, "req": "adm_3", "cost": 120,"title": "Thịnh Thế Đế Chế",      "effect": "+20% Tăng trưởng Dân số & +15% Thuế"},
	# Nhánh 2: KINH TẾ
	{"id": "eco_1", "branch": "Kinh Tế",    "tier": 1, "req": "",      "cost": 20, "title": "Thương Hội Bảo Hộ",     "effect": "+15% Doanh thu Thương mại"},
	{"id": "eco_2", "branch": "Kinh Tế",    "tier": 2, "req": "eco_1", "cost": 45, "title": "Thủy Lợi Quốc Gia",     "effect": "+15% Sản lượng Lương thực"},
	{"id": "eco_3", "branch": "Kinh Tế",    "tier": 3, "req": "eco_2", "cost": 80, "title": "Công Xưởng Đế Đô",      "effect": "+20% Khai thác Sắt & Tài nguyên"},
	{"id": "eco_4", "branch": "Kinh Tế",    "tier": 4, "req": "eco_3", "cost": 120,"title": "Hoàng Kim Thương Đạo",  "effect": "+25% Thu nhập Thương mại & Kho bạc"},
	# Nhánh 3: QUÂN SỰ
	{"id": "mil_1", "branch": "Quân Sự",    "tier": 1, "req": "",      "cost": 20, "title": "Binh Pháp Tinh Nhuệ",   "effect": "+10% Sức tấn công Đạo quân"},
	{"id": "mil_2", "branch": "Quân Sự",    "tier": 2, "req": "mil_1", "cost": 45, "title": "Công Binh Phá Thành",   "effect": "+18% Tốc độ Vây thành"},
	{"id": "mil_3", "branch": "Quân Sự",    "tier": 3, "req": "mil_2", "cost": 80, "title": "Quân Nhu Chuẩn Hóa",    "effect": "-15% Chi phí duy trì Quân đội"},
	{"id": "mil_4", "branch": "Quân Sự",    "tier": 4, "req": "mil_3", "cost": 120,"title": "Bách Chiến Bách Thắng", "effect": "+15% Sức tấn công & +10% Sĩ khí"},
	# Nhánh 4: NGOẠI GIAO
	{"id": "dip_1", "branch": "Ngoại Giao", "tier": 1, "req": "",      "cost": 20, "title": "Sứ Bộ Thường Trực",     "effect": "+25% Tốc độ hồi Điểm Ngoại giao"},
	{"id": "dip_2", "branch": "Ngoại Giao", "tier": 2, "req": "dip_1", "cost": 45, "title": "Thiên Triều Triều Cống","effect": "+25% Thu Triều cống Chư hầu"},
	{"id": "dip_3", "branch": "Ngoại Giao", "tier": 3, "req": "dip_2", "cost": 80, "title": "Hiệp Ước Uy Tín",       "effect": "+15% Điểm Chiến tranh trong trận"},
	{"id": "dip_4", "branch": "Ngoại Giao", "tier": 4, "req": "dip_3", "cost": 120,"title": "Bá Chủ Lục Địa",        "effect": "+30% Điểm Ngoại giao & +15 Uy tín"},
]

var loaded := false
var map_width := 4096
var map_height := 2048
var province_count := 0
var kingdom_count := 0
var player_kingdom_idx := 0
var observer_mode := false # Giai đoạn 5: Kingdom Observer Mode — toàn thế giới AI tự vận hành!

# Real-Time Clock
var day := 1
var month := 3
var year := 1000
var turn := 1 # Total months elapsed
var season_idx := 0
var paused := true
var speed_idx := 2 # 1..5
var _day_accum := 0.0
var rng := RandomNumberGenerator.new()

# Static metadata
var continents: Array = []
var kingdoms: Array = []
var prov_cx: PackedFloat32Array
var prov_cy: PackedFloat32Array
var prov_terrain: PackedByteArray
var prov_cont: PackedByteArray
var prov_coastal: PackedByteArray
var prov_loc: PackedByteArray
var prov_names: PackedStringArray
var prov_neighbors: Array = []
var prov_sea: Array = []

# Dynamic Province SoA (11.670+ tỉnh)
var prov_owner: PackedInt32Array
var prov_occupied_by: PackedInt32Array # -1 = không bị chiếm đóng, >=0 = kingdom đang chiếm đóng
var prov_siege_pct: PackedFloat32Array # 0..100
var prov_pop: PackedInt32Array
var prov_prosperity: PackedFloat32Array
var prov_unrest: PackedFloat32Array
var prov_fort: PackedByteArray
var prov_farm: PackedByteArray
var prov_market: PackedByteArray
var prov_flags: PackedByteArray # 0=Normal, 1=Revolt, 2=Occupied, 3=Battle
var prov_garrison: PackedInt32Array # v2.7: Quân đồn trú thành (RTK14 Style)
var k_guard_army_id: Dictionary = {} # v2.7: kid -> army_id của Quân đoàn Cận Vệ Hoàng Gia
var k_surplus_counts: PackedInt32Array # v2.8: O(1) cache [kid * 9 + res_idx] số tỉnh sản xuất từng tài nguyên

# Dynamic Kingdom SoA (300+ quốc gia)
var k_gold: PackedInt32Array
var k_food: PackedInt32Array
var k_iron: PackedInt32Array
var k_manpower: PackedInt32Array
var k_soldiers: PackedInt32Array # Đồng bộ tổng quân của các đạo quân
var k_prov_count: PackedInt32Array
var k_tax_level: PackedByteArray # 0..3
var k_budget_goods: PackedFloat32Array # 0.0..0.30
var k_budget_research: PackedFloat32Array # 0.0..0.30
var k_legacy_pts: PackedFloat32Array
var k_tech_level: PackedInt32Array
var k_diplo_pts: PackedFloat32Array
var k_vassal_of: PackedInt32Array # -1 = độc lập
var k_culture: PackedByteArray
var k_religion: PackedByteArray

# Modular Phase 3–8 Subsystems (Đối Nội, Kinh tế, Vương triều 2D, Sự kiện/Timelapse, Mở rộng/Mod, Quản lý Tỉnh & Binh chủng)
var pol_sys: PoliticsCivilWarSys
var econ_sys: EconomyTradeSys
var dyn_sys: DynastyCharSys
var evt_sys: EventChronicleSys
var exp_sys: ExpansionModSys
var prov_sys: ProvinceDeepSys
var mil_sys: MilitaryIdentitySys
var infra_sys: InfraEnvSys
var law_sys: NobleLawCrisisSys
var bloc_sys: DiplomacyBlocSys
var hist_sys: WorldHistoryObjSys
var court_pol_sys: RoyalCourtPolicySys
var grand_dip_sys: GrandDiplomacyBalanceSys
var naval_tech_sys: NavalTechSocietySys
var mission_tree: Array = [] # 12-node branching mission tree
var k_legacies: Dictionary = {} # kid -> Array[String]
var war_feed: Array = [] # [{date, text, pid, tone}] live feed for bottom-right HUD
var rel_sys: CharacterRelationshipSys
var nar_sys: NarrativeDirectorSys
var gov_sys: GovernanceCabinetSys
var cmd_sys: MilitaryCommandSys
var merit_sys: MeritocracyRankSys

# Politics (4 Factions for Player & AI)
var k_faction_loyalty: Array = [] # Array of [nobles, clergy, merchants, army]

# Armies & Active 2-Line Battles
var armies: Array = [] # Array of Dictionary
var active_battles: Array = [] # Array of Dictionary
var _next_army_id := 1

# Border Cache (O(1) neighbor lookup for 300 AI!)
var k_border_provs: Array = [] # Array of PackedInt32Array
var k_adj_kingdoms: Array = [] # Array of PackedInt32Array

# Sparse Diplomacy, Wars, Truces & Chronicle
var sparse_diplomacy: Dictionary = {} # "a__b" -> {rel, status, trade, non_agg, def_pact, access, truce_until, war_score_a}
var chronicle: Array = []
var active_missions: Array = []
var completed_missions: Array = []
var last_turn_ms := 0.0
var last_daily_ms := 0.0
var _event_cooldown := 0

func load_mega_world(seed_override: int = -1) -> bool:
	var f := FileAccess.open(STATIC_PATH, FileAccess.READ)
	if not f:
		push_error("Cannot open " + STATIC_PATH)
		return false
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) != TYPE_DICTIONARY:
		return false

	map_width = int(data["map_width"])
	map_height = int(data["map_height"])
	province_count = int(data["province_count"])
	kingdom_count = int(data["kingdom_count"])
	continents = data["continents"]
	kingdoms = data["kingdoms"]

	var sd: int = int(data["seed"]) if seed_override < 0 else seed_override
	rng.seed = sd

	day = 1
	month = 3
	year = 1000
	turn = 1
	season_idx = 0
	paused = true
	speed_idx = 2
	_day_accum = 0.0

	var n := province_count + 1
	prov_owner = PackedInt32Array(); prov_owner.resize(n)
	prov_occupied_by = PackedInt32Array(); prov_occupied_by.resize(n); prov_occupied_by.fill(-1)
	prov_siege_pct = PackedFloat32Array(); prov_siege_pct.resize(n)
	prov_cx = PackedFloat32Array(); prov_cx.resize(n)
	prov_cy = PackedFloat32Array(); prov_cy.resize(n)
	prov_terrain = PackedByteArray(); prov_terrain.resize(n)
	prov_cont = PackedByteArray(); prov_cont.resize(n)
	prov_coastal = PackedByteArray(); prov_coastal.resize(n)
	prov_loc = PackedByteArray(); prov_loc.resize(n)
	prov_pop = PackedInt32Array(); prov_pop.resize(n)
	prov_prosperity = PackedFloat32Array(); prov_prosperity.resize(n)
	prov_unrest = PackedFloat32Array(); prov_unrest.resize(n)
	prov_fort = PackedByteArray(); prov_fort.resize(n)
	prov_farm = PackedByteArray(); prov_farm.resize(n)
	prov_market = PackedByteArray(); prov_market.resize(n)
	prov_flags = PackedByteArray(); prov_flags.resize(n)
	prov_garrison = PackedInt32Array(); prov_garrison.resize(n)
	k_guard_army_id.clear()

	var raw_own: Array = data["prov_owner"]
	var raw_cx: Array = data["prov_cx"]
	var raw_cy: Array = data["prov_cy"]
	var raw_ter: Array = data["prov_terrain"]
	var raw_con: Array = data["prov_cont"]
	var raw_pop: Array = data["prov_pop"]
	var raw_cst: Array = data["prov_coastal"]
	var raw_loc: Array = data.get("prov_loc", [])
	var raw_names: Array = data.get("prov_names", [])
	prov_names = PackedStringArray(); prov_names.resize(n)
	for i in range(1, n):
		if i < raw_names.size() and String(raw_names[i]) != "":
			prov_names[i] = String(raw_names[i])
		else:
			prov_names[i] = "%s %d" % [LOCATION_LABELS[int(raw_loc[i]) if i < raw_loc.size() else 3], i]
	var raw_nbs: Array = data["prov_neighbors"]
	var raw_sea: Array = data["prov_sea"]

	prov_neighbors.clear(); prov_neighbors.resize(n)
	prov_sea.clear(); prov_sea.resize(n)
	prov_neighbors[0] = PackedInt32Array()
	prov_sea[0] = PackedInt32Array()

	k_prov_count = PackedInt32Array(); k_prov_count.resize(kingdom_count)
	for i in range(1, n):
		var own := int(raw_own[i])
		prov_owner[i] = own
		prov_cx[i] = float(raw_cx[i])
		prov_cy[i] = float(raw_cy[i])
		prov_terrain[i] = int(raw_ter[i])
		prov_cont[i] = int(raw_con[i])
		prov_pop[i] = int(raw_pop[i])
		prov_coastal[i] = int(raw_cst[i])
		prov_loc[i] = int(raw_loc[i]) if i < raw_loc.size() else 3
		prov_prosperity[i] = 52.0 + float(i % 18)
		prov_unrest[i] = 4.0 + float(i % 8)
		prov_fort[i] = 2 if prov_loc[i] == 0 else (1 if prov_loc[i] in [4, 5] else 0)
		prov_farm[i] = 1 if prov_loc[i] == 8 else 0
		prov_market[i] = 1 if prov_loc[i] in [0, 1, 9] else 0
		prov_garrison[i] = get_max_garrison(i)
		if own >= 0 and own < kingdom_count:
			k_prov_count[own] += 1

		var nb_arr := PackedInt32Array()
		for nb in raw_nbs[i]:
			nb_arr.append(int(nb))
		prov_neighbors[i] = nb_arr

		var s_arr := PackedInt32Array()
		for sb in raw_sea[i]:
			s_arr.append(int(sb))
		prov_sea[i] = s_arr

	k_gold = PackedInt32Array(); k_gold.resize(kingdom_count)
	k_food = PackedInt32Array(); k_food.resize(kingdom_count)
	k_iron = PackedInt32Array(); k_iron.resize(kingdom_count)
	k_manpower = PackedInt32Array(); k_manpower.resize(kingdom_count)
	k_soldiers = PackedInt32Array(); k_soldiers.resize(kingdom_count)
	k_tax_level = PackedByteArray(); k_tax_level.resize(kingdom_count)
	k_budget_goods = PackedFloat32Array(); k_budget_goods.resize(kingdom_count)
	k_budget_research = PackedFloat32Array(); k_budget_research.resize(kingdom_count)
	k_legacy_pts = PackedFloat32Array(); k_legacy_pts.resize(kingdom_count)
	k_tech_level = PackedInt32Array(); k_tech_level.resize(kingdom_count)
	k_diplo_pts = PackedFloat32Array(); k_diplo_pts.resize(kingdom_count)
	k_vassal_of = PackedInt32Array(); k_vassal_of.resize(kingdom_count); k_vassal_of.fill(-1)
	k_culture = PackedByteArray(); k_culture.resize(kingdom_count)
	k_religion = PackedByteArray(); k_religion.resize(kingdom_count)
	k_faction_loyalty.clear(); k_faction_loyalty.resize(kingdom_count)

	armies.clear()
	active_battles.clear()
	_next_army_id = 1

	for k in range(kingdom_count):
		var pc := k_prov_count[k]
		var c_idx := int(kingdoms[k]["continent"])
		k_gold[k] = 320 + pc * 18
		k_food[k] = 420 + pc * 24
		k_iron[k] = 110 + pc * 6
		k_manpower[k] = 500 + pc * 40
		k_tax_level[k] = 1
		k_budget_goods[k] = 0.12
		k_budget_research[k] = 0.10
		k_legacy_pts[k] = 15.0
		k_tech_level[k] = 1
		k_diplo_pts[k] = 10.0
		k_culture[k] = c_idx % 7
		k_religion[k] = (c_idx + (1 if (k % 5 == 0) else 0)) % 7
		k_faction_loyalty[k] = [65.0, 65.0, 65.0, 68.0]

		# Khởi tạo Đạo Quân thật đặt tại Thủ đô cho mọi quốc gia!
		var cap_pid := int(kingdoms[k]["capital_idx"])
		var base_inf := 250 + pc * 12
		var base_cav := 80 + pc * 4
		var base_arc := 100 + pc * 5
		var base_sg := 40 + pc * 2
		_spawn_army(k, cap_pid, base_inf, base_cav, base_arc, base_sg, "Thống Soái", 2 + (k % 4), 2 + ((k + 2) % 4))

	_sync_kingdom_soldiers()
	rebuild_border_cache()
	_init_missions()

	pol_sys = PoliticsCivilWarSys.new()
	pol_sys.init_for_world(self)
	econ_sys = EconomyTradeSys.new()
	econ_sys.init_for_world(self)
	dyn_sys = DynastyCharSys.new()
	dyn_sys.init_for_world(self)
	_bind_vietnamese_generals_to_armies()
	evt_sys = EventChronicleSys.new()
	evt_sys.init_for_world(self)
	exp_sys = ExpansionModSys.new()
	exp_sys.init_for_world(self)
	prov_sys = ProvinceDeepSys.new()
	prov_sys.init_for_world(self)
	mil_sys = MilitaryIdentitySys.new()
	mil_sys.init_for_world(self)
	infra_sys = InfraEnvSys.new()
	infra_sys.init_for_world(self)
	law_sys = NobleLawCrisisSys.new()
	law_sys.init_for_world(self)
	bloc_sys = DiplomacyBlocSys.new()
	bloc_sys.init_for_world(self)
	hist_sys = WorldHistoryObjSys.new()
	hist_sys.init_for_world(self)
	rel_sys = CharacterRelationshipSys.new()
	rel_sys.init_for_world(self)
	nar_sys = NarrativeDirectorSys.new()
	nar_sys.init_for_world(self)
	gov_sys = GovernanceCabinetSys.new()
	gov_sys.init_for_world(self)
	cmd_sys = MilitaryCommandSys.new()
	cmd_sys.init_for_world(self)
	merit_sys = MeritocracyRankSys.new()
	merit_sys.init_for_world(self)
	court_pol_sys = RoyalCourtPolicySys.new()
	court_pol_sys.init_for_world(self)
	grand_dip_sys = GrandDiplomacyBalanceSys.new()
	grand_dip_sys.init_for_world(self)
	naval_tech_sys = NavalTechSocietySys.new()
	naval_tech_sys.init_for_world(self)

	sparse_diplomacy.clear()
	chronicle = [
		"Ngày 1 %s, Năm 1000: Khởi nguyên Đại Thế Giới (%d Vương quốc · %d Tỉnh · %d Đại lục)." % [
			MONTH_NAMES[month], kingdom_count, province_count, continents.size()
		]
	]
	loaded = true
	lut_dirty.emit()
	state_updated.emit()
	return true

func _init_missions() -> void:
	completed_missions.clear()
	k_legacies.clear()
	war_feed.clear()
	mission_tree = [
		# Nhánh 1: KINH TẾ & KIẾN THIẾT
		{"id": "m_econ",  "branch": "Kinh Tế",    "tier": 0, "req": "",       "title": "Củng Cố Quốc Khố",    "desc": "Nâng 2 công trình (Nông trang/Thương điếm/Pháo đài).", "reward_gold": 250, "reward_legacy": 15.0, "progress": 0, "goal": 2,    "claimed": false},
		{"id": "m_econ2", "branch": "Kinh Tế",    "tier": 1, "req": "m_econ", "title": "Kho Bạc Dồi Dào",     "desc": "Tích lũy Ngân khố đạt ≥ 2.500 Vàng.",                 "reward_gold": 380, "reward_legacy": 25.0, "progress": 0, "goal": 2500, "claimed": false},
		{"id": "m_econ3", "branch": "Kinh Tế",    "tier": 2, "req": "m_econ2","title": "Hưng Thịnh Nông Công","desc": "Nâng tổng cộng 6 công trình trên toàn lãnh thổ.",     "reward_gold": 600, "reward_legacy": 40.0, "progress": 0, "goal": 6,    "claimed": false},
		{"id": "m_econ4", "branch": "Kinh Tế",    "tier": 3, "req": "m_econ3","title": "Đế Chế Phú Cường",    "desc": "Đạt Công nghệ Cấp 3 trở lên.",                        "reward_gold": 900, "reward_legacy": 65.0, "progress": 1, "goal": 3,    "claimed": false},
		# Nhánh 2: QUÂN SỰ & CHINH PHẠT
		{"id": "m_army",  "branch": "Quân Sự",    "tier": 0, "req": "",       "title": "Chấn Chỉnh Quân Lực", "desc": "Đạt tổng quân lực thường trực ≥ 1.800 lính.",         "reward_gold": 300, "reward_legacy": 20.0, "progress": 0, "goal": 1800, "claimed": false},
		{"id": "m_conq",  "branch": "Quân Sự",    "tier": 1, "req": "m_army", "title": "Mở Mang Bờ Cõi",      "desc": "Chiếm đóng hoặc sáp nhập ít nhất 2 tỉnh địch.",       "reward_gold": 450, "reward_legacy": 30.0, "progress": 0, "goal": 2,    "claimed": false},
		{"id": "m_peace", "branch": "Quân Sự",    "tier": 2, "req": "m_conq", "title": "Hội Nghị Hòa Bình",   "desc": "Ký kết thành công 1 bản Hòa ước sau chiến tranh.",    "reward_gold": 550, "reward_legacy": 40.0, "progress": 0, "goal": 1,    "claimed": false},
		{"id": "m_heg",   "branch": "Quân Sự",    "tier": 3, "req": "m_peace","title": "Bá Chủ Chiến Trường", "desc": "Sở hữu tổng quân lực ≥ 5.000 binh sĩ.",               "reward_gold": 1000,"reward_legacy": 75.0, "progress": 0, "goal": 5000, "claimed": false},
		# Nhánh 3: TRIỀU CHÍNH & DI SẢN
		{"id": "m_leg1",  "branch": "Triều Chính","tier": 0, "req": "",       "title": "Khởi Tạo Di Sản",     "desc": "Mở khóa 1 Di Sản Văn Minh bất kỳ.",                   "reward_gold": 220, "reward_legacy": 20.0, "progress": 0, "goal": 1,    "claimed": false},
		{"id": "m_dip1",  "branch": "Triều Chính","tier": 1, "req": "m_leg1", "title": "Kết Giao Đồng Minh",  "desc": "Ký ít nhất 1 Hiệp ước Liên minh hoặc Thương mại.",    "reward_gold": 350, "reward_legacy": 30.0, "progress": 0, "goal": 1,    "claimed": false},
		{"id": "m_leg2",  "branch": "Triều Chính","tier": 2, "req": "m_dip1", "title": "Thịnh Trị Hoàng Triều","desc": "Mở khóa tổng cộng 4 Di Sản Văn Minh.",               "reward_gold": 650, "reward_legacy": 50.0, "progress": 0, "goal": 4,    "claimed": false},
		{"id": "m_emp",   "branch": "Triều Chính","tier": 3, "req": "m_leg2", "title": "Ngai Vàng Vĩnh Cửu",  "desc": "Sở hữu từ 45 tỉnh trở lên trên Đại Thế Giới.",       "reward_gold": 1200,"reward_legacy": 90.0, "progress": 0, "goal": 45,   "claimed": false},
	]
	_sync_active_missions()
	push_war_feed("Khởi nguyên %s · Năm %d" % [kingdoms[player_kingdom_idx]["title"], year], int(kingdoms[player_kingdom_idx]["capital_idx"]), "INFO")

func push_war_feed(text: String, pid: int = -1, tone: String = "INFO") -> void:
	war_feed.push_front({"date": "%d Th%d" % [day, month], "text": text, "pid": pid, "tone": tone})
	if war_feed.size() > 12:
		war_feed.resize(12)

func has_legacy(kid: int, lid: String) -> bool:
	var arr: Array = k_legacies.get(kid, [])
	return lid in arr

func unlock_legacy(kid: int, lid: String) -> Dictionary:
	var def: Dictionary = {}
	for l in LEGACY_DEFS:
		if String(l["id"]) == lid:
			def = l
			break
	if def.is_empty():
		return {"ok": false, "msg": "Di sản không tồn tại."}
	if has_legacy(kid, lid):
		return {"ok": false, "msg": "Đã mở khóa Di sản này rồi."}
	var req := String(def["req"])
	if req != "" and not has_legacy(kid, req):
		return {"ok": false, "msg": "Cần mở khóa cấp Di sản trước đó trong nhánh %s!" % def["branch"]}
	var cost := float(def["cost"])
	if k_legacy_pts[kid] < cost:
		return {"ok": false, "msg": "Cần %.0f Điểm Di Sản (Hiện có: %.0f)." % [cost, k_legacy_pts[kid]]}
	k_legacy_pts[kid] -= cost
	var arr: Array = k_legacies.get(kid, [])
	arr.append(lid)
	k_legacies[kid] = arr
	if kid == player_kingdom_idx:
		_log("DI SẢN VĂN MINH: Đã khai mở '%s' (%s)!" % [def["title"], def["effect"]])
		push_war_feed("Khai mở Di sản: %s" % def["title"], int(kingdoms[kid]["capital_idx"]), "WIN")
		_check_missions()
	state_updated.emit()
	return {"ok": true, "msg": "Đã khai mở Di Sản '%s': %s!" % [def["title"], def["effect"]]}

func _sync_active_missions() -> void:
	active_missions.clear()
	for m in mission_tree:
		if bool(m["claimed"]):
			continue
		var req := String(m["req"])
		if req == "" or req in completed_missions:
			active_missions.append(m)

func is_mission_unlocked(m: Dictionary) -> bool:
	var req := String(m["req"])
	return req == "" or req in completed_missions

func claim_mission_node(mid: String) -> Dictionary:
	var pk := player_kingdom_idx
	_update_mission_progress()
	for m in mission_tree:
		if String(m["id"]) == mid:
			if bool(m["claimed"]):
				return {"ok": false, "msg": "Đã nhận thưởng nhiệm vụ này rồi."}
			if not is_mission_unlocked(m):
				return {"ok": false, "msg": "Cần hoàn thành nhiệm vụ tiền đề trước!"}
			if int(m["progress"]) < int(m["goal"]):
				return {"ok": false, "msg": "Chưa đạt mục tiêu (%d / %d)." % [int(m["progress"]), int(m["goal"])]}
			m["claimed"] = true
			k_gold[pk] += int(m["reward_gold"])
			k_legacy_pts[pk] += float(m["reward_legacy"])
			completed_missions.append(mid)
			_log("HOÀN THÀNH NHIỆM VỤ '%s': +%d Vàng, +%.0f Di Sản!" % [m["title"], int(m["reward_gold"]), float(m["reward_legacy"])])
			push_war_feed("Hoàn thành: %s (+%d Vàng)" % [m["title"], int(m["reward_gold"])], int(kingdoms[pk]["capital_idx"]), "WIN")
			_sync_active_missions()
			state_updated.emit()
			return {"ok": true, "msg": "Hoàn thành '%s': +%d Vàng & +%.0f Di Sản!" % [m["title"], int(m["reward_gold"]), float(m["reward_legacy"])]}
	return {"ok": false, "msg": "Không tìm thấy nhiệm vụ."}

func _update_mission_progress() -> void:
	var pk := player_kingdom_idx
	var leg_cnt := (k_legacies.get(pk, []) as Array).size()
	var dip_pacts := 0
	for key in sparse_diplomacy.keys():
		if _key_has(key, pk):
			var d: Dictionary = sparse_diplomacy[key]
			if String(d.get("status", "")) == "ALLIANCE" or bool(d.get("trade", false)):
				dip_pacts += 1
	for m in mission_tree:
		match String(m["id"]):
			"m_army", "m_heg":
				m["progress"] = k_soldiers[pk]
			"m_econ2":
				m["progress"] = k_gold[pk]
			"m_econ4":
				m["progress"] = k_tech_level[pk]
			"m_leg1", "m_leg2":
				m["progress"] = leg_cnt
			"m_dip1":
				m["progress"] = dip_pacts
			"m_emp":
				m["progress"] = k_prov_count[pk]

func _check_missions() -> void:
	_update_mission_progress()
	_sync_active_missions()

func _advance_mission(mid: String, delta_val: int = 1) -> void:
	for m in mission_tree:
		var id_s := String(m["id"])
		if id_s == mid or (mid == "m_econ" and id_s == "m_econ3"):
			m["progress"] = int(m["progress"]) + delta_val
	_check_missions()

func _bind_vietnamese_generals_to_armies() -> void:
	if not dyn_sys:
		return
	# Tìm Thống Soái (role == 5) thật của từng quốc gia để gán vào Đạo quân khởi đầu (100% tên Việt & Avatar 2D riêng!)
	var marshal_by_k: Dictionary = {}
	for cid in range(dyn_sys.char_count):
		if dyn_sys.c_alive[cid] == 1 and dyn_sys.c_role[cid] == 5:
			var ck := dyn_sys.c_kid[cid]
			if not marshal_by_k.has(ck):
				marshal_by_k[ck] = cid
	for a in armies:
		var own := int(a["owner"])
		var gcid := int(marshal_by_k.get(own, -1))
		if gcid >= 0 and gcid < dyn_sys.char_count:
			var st := DynastyCharSys.unpack_stats(dyn_sys.c_stats[gcid])
			a["general_cid"] = gcid
			a["general_name"] = dyn_sys.c_name[gcid]
			a["general_atk"] = maxi(2, st[1])
			a["general_def"] = maxi(2, (st[0] + st[1]) / 2)

func _pick_free_general_for_kingdom(kid: int) -> Dictionary:
	if not dyn_sys:
		return {"cid": -1, "name": "Tướng Quân", "atk": 3, "def": 3}
	var used_cids: Dictionary = {}
	for a in armies:
		if int(a["owner"]) == kid and int(a.get("general_cid", -1)) >= 0:
			used_cids[int(a["general_cid"])] = true
	var officers := dyn_sys.get_kingdom_officers(kid)
	for cid in officers:
		if not used_cids.has(cid):
			var st := DynastyCharSys.unpack_stats(dyn_sys.c_stats[cid])
			return {"cid": cid, "name": dyn_sys.c_name[cid], "atk": maxi(2, st[1]), "def": maxi(2, (st[0] + st[1]) / 2)}
	if not officers.is_empty():
		var cid := officers[0]
		var st := DynastyCharSys.unpack_stats(dyn_sys.c_stats[cid])
		return {"cid": cid, "name": dyn_sys.c_name[cid], "atk": maxi(2, st[1]), "def": maxi(2, (st[0] + st[1]) / 2)}
	return {"cid": -1, "name": "Tướng Quân", "atk": 3, "def": 3}

func _spawn_army(kid: int, pid: int, inf: int, cav: int, arc: int, siege: int, gname: String = "Tướng Quân", gatk: int = 2, gdef: int = 2, gcid: int = -1) -> Dictionary:
	var a := {
		"id": _next_army_id,
		"owner": kid,
		"pid": pid,
		"target_pid": -1,
		"path": PackedInt32Array(),
		"move_prog": 0.0,
		"inf": inf,
		"cav": cav,
		"arc": arc,
		"siege": siege,
		"morale": 100.0,
		"auto_ai": false,
		"retreating": false,
		"general_cid": gcid,
		"general_name": gname,
		"general_atk": gatk,
		"general_def": gdef,
		"supply_days": 30,
		"supply_ok": true,
		"supply_source_pid": pid,
		"tactic": "phalanx",
		"is_guard": false,
		"guard_name": "",
		"guard_traits": [],
	}
	_next_army_id += 1
	armies.append(a)
	return a

func get_max_garrison(pid: int) -> int:
	if pid <= 0 or pid > province_count:
		return 0
	var base := 220 + int(prov_pop[pid] / 45)
	var fort_b := int(prov_fort[pid]) * 380
	var cap_b := 450 if prov_loc[pid] == 0 else (200 if prov_loc[pid] in [1, 4, 5] else 0)
	return clampi(base + fort_b + cap_b, 200, 4500)

func get_province_resource_idx(pid: int) -> int:
	if pid <= 0 or pid > province_count:
		return 0
	var ter := prov_terrain[pid]
	var loc := prov_loc[pid]
	if loc == 7:
		return 7 if (pid % 3 == 0) else 2 # Vàng / Sắt
	if loc == 8:
		return 0 # Lương thực
	if loc == 6:
		return 4 # Muối biển
	if loc == 9:
		return 8 if (pid % 2 == 0) else 5 # Xa xỉ / Vải lụa
	match ter:
		0: return 0 # Lương thực
		1: return 1 # Gỗ quý
		2: return 2 if (pid % 2 == 0) else 3 # Sắt / Đá
		3: return 4 # Muối
		5: return 3 # Đá
		6: return 6 # Gia súc
		8: return 8 if (pid % 2 == 0) else 7 # Xa xỉ / Vàng
		_: return (pid % 9)

func get_capital_surplus_counts(kid: int) -> PackedInt32Array:
	var counts := PackedInt32Array()
	counts.resize(9)
	counts.fill(0)
	if kid < 0 or kid >= kingdom_count:
		return counts
	var base := kid * 9
	if base + 8 < k_surplus_counts.size():
		for r in range(9):
			counts[r] = k_surplus_counts[base + r]
	return counts

func has_capital_surplus(kid: int, res_idx: int) -> bool:
	if kid < 0 or kid >= kingdom_count or res_idx < 0 or res_idx >= 9:
		return false
	var idx := kid * 9 + res_idx
	return idx < k_surplus_counts.size() and k_surplus_counts[idx] >= 2

# v2.7: ĐƯỜNG TIẾP TẾ LƯƠNG THẢO THẬT (RTK14 BFS SUPPLY LINES)
func check_army_supply(a: Dictionary, max_hops: int = 14) -> Dictionary:
	var own := int(a["owner"])
	var start_pid := int(a["pid"])
	if start_pid <= 0 or start_pid > province_count:
		return {"ok": false, "source_pid": -1, "path": PackedInt32Array()}
	# Đứng ngay tại tỉnh nhà tự do có kho lương / thủ đô / hải cảng -> đủ lương ngay lập tức
	if prov_owner[start_pid] == own and prov_occupied_by[start_pid] < 0 and (prov_loc[start_pid] == 0 or prov_farm[start_pid] >= 1 or prov_coastal[start_pid] == 1):
		return {"ok": true, "source_pid": start_pid, "path": PackedInt32Array([start_pid])}
	var visited: Dictionary = {start_pid: true}
	var parent: Dictionary = {}
	var queue: Array[int] = [start_pid]
	var depth: Dictionary = {start_pid: 0}
	var head := 0
	while head < queue.size():
		var cur: int = queue[head]
		head += 1
		var d: int = int(depth[cur])
		if d >= max_hops:
			continue
		var nbs: PackedInt32Array = prov_neighbors[cur]
		for nb in nbs:
			if visited.has(nb):
				continue
			# Chỉ đi qua tỉnh phe mình không bị chiếm HOẶC tỉnh địch mình đã chiếm đóng
			var passable := (prov_owner[nb] == own and prov_occupied_by[nb] < 0) or (prov_occupied_by[nb] == own)
			if not passable:
				continue
			visited[nb] = true
			parent[nb] = cur
			depth[nb] = d + 1
			if prov_owner[nb] == own and prov_occupied_by[nb] < 0 and (prov_loc[nb] == 0 or prov_farm[nb] >= 1 or prov_coastal[nb] == 1):
				var p_arr := PackedInt32Array()
				var node := nb
				while node != start_pid:
					p_arr.append(node)
					node = int(parent[node])
				p_arr.append(start_pid)
				return {"ok": true, "source_pid": nb, "path": p_arr}
			queue.append(nb)
	return {"ok": false, "source_pid": -1, "path": PackedInt32Array()}

func set_army_tactic(aid: int, tactic_id: String) -> Dictionary:
	if not TACTIC_DEFS.has(tactic_id):
		return {"ok": false, "msg": "Chiến thuật không hợp lệ."}
	var a := get_army_by_id(aid)
	if a.is_empty():
		return {"ok": false, "msg": "Không tìm thấy đạo quân."}
	a["tactic"] = tactic_id
	state_updated.emit()
	return {"ok": true, "msg": "Đã đổi thế trận thành '%s'!" % TACTIC_DEFS[tactic_id]["label"]}

static func get_tactic_multiplier(atk_tac: String, def_tac: String) -> float:
	if not TACTIC_DEFS.has(atk_tac):
		return 1.0
	var td: Dictionary = TACTIC_DEFS[atk_tac]
	if String(td["beats"]) == def_tac:
		return 1.20
	if String(td["loses"]) == def_tac:
		return 0.85
	return 1.0

func form_royal_guard(aid: int, guard_name: String, traits: Array) -> Dictionary:
	var a := get_army_by_id(aid)
	if a.is_empty():
		return {"ok": false, "msg": "Không tìm thấy đạo quân."}
	var own := int(a["owner"])
	if k_gold[own] < 220 or k_iron[own] < 60:
		return {"ok": false, "msg": "Cần 220 Vàng & 60 Sắt để thành lập Quân đoàn Cận Vệ Hoàng Gia."}
	# Gỡ danh hiệu Cận vệ cũ nếu có
	var old_gid := int(k_guard_army_id.get(own, -1))
	if old_gid > 0:
		var old_a := get_army_by_id(old_gid)
		if not old_a.is_empty():
			old_a["is_guard"] = false
			old_a["guard_traits"] = []
	k_gold[own] -= 220
	k_iron[own] -= 60
	var clean_traits: Array = []
	for t in traits:
		var ts := String(t)
		if GUARD_TRAIT_DEFS.has(ts) and not (ts in clean_traits) and clean_traits.size() < 3:
			clean_traits.append(ts)
	if clean_traits.is_empty():
		clean_traits = ["ironclad", "forced_march", "unbreakable"]
	a["is_guard"] = true
	a["guard_name"] = guard_name.strip_edges() if guard_name.strip_edges() != "" else "Thiên Tử Cận Vệ Quân"
	a["guard_traits"] = clean_traits
	a["morale"] = 100.0
	k_guard_army_id[own] = aid
	_log("QUÂN ĐOÀN CẬN VỆ: Thành lập '%s' (%d đặc tính tinh nhuệ)!" % [a["guard_name"], clean_traits.size()])
	push_war_feed("Thành lập Cận Vệ: %s" % a["guard_name"], int(a["pid"]), "WIN")
	state_updated.emit()
	return {"ok": true, "msg": "Đã phong '%s' làm Quân đoàn Cận Vệ Hoàng Gia!" % a["guard_name"]}

static func get_army_total(a: Dictionary) -> int:
	return int(a["inf"]) + int(a["cav"]) + int(a["arc"]) + int(a["siege"])

func get_army_by_id(aid: int) -> Dictionary:
	for a in armies:
		if int(a["id"]) == aid:
			return a
	return {}

func get_armies_of_kingdom(kid: int) -> Array:
	var out := []
	for a in armies:
		if int(a["owner"]) == kid and get_army_total(a) > 0:
			out.append(a)
	return out

func _sync_kingdom_soldiers() -> void:
	k_soldiers.fill(0)
	for a in armies:
		var own := int(a["owner"])
		if own >= 0 and own < kingdom_count:
			k_soldiers[own] += get_army_total(a)

## Xây Border Cache O(N) (< 1 ms) giúp 300 AI nhìn thấy 100% biên giới & nước láng giềng thật!
func rebuild_border_cache() -> void:
	k_border_provs.clear(); k_border_provs.resize(kingdom_count)
	k_adj_kingdoms.clear(); k_adj_kingdoms.resize(kingdom_count)
	k_surplus_counts = PackedInt32Array(); k_surplus_counts.resize(kingdom_count * 9); k_surplus_counts.fill(0)
	var adj_sets: Array = []
	adj_sets.resize(kingdom_count)
	for k in range(kingdom_count):
		k_border_provs[k] = PackedInt32Array()
		adj_sets[k] = {}

	for pid in range(1, province_count + 1):
		var own := prov_owner[pid]
		if own < 0 or own >= kingdom_count:
			continue
		if prov_occupied_by[pid] < 0:
			k_surplus_counts[own * 9 + get_province_resource_idx(pid)] += 1
		var is_border := false
		for nb in prov_neighbors[pid]:
			var nb_own := prov_owner[nb]
			if nb_own != own and nb_own >= 0 and nb_own < kingdom_count:
				is_border = true
				adj_sets[own][nb_own] = true
		if is_border:
			var bp: PackedInt32Array = k_border_provs[own]
			bp.append(pid)
			k_border_provs[own] = bp

	for k in range(kingdom_count):
		var ak := PackedInt32Array()
		for other_k in adj_sets[k].keys():
			ak.append(int(other_k))
		k_adj_kingdoms[k] = ak

# ==============================================================================
# REAL-TIME WITH PAUSE CLOCK (1x..5x + Daily / Monthly / Seasonal / Yearly)
# ==============================================================================
func toggle_pause() -> void:
	paused = not paused
	state_updated.emit()

func set_speed(idx: int) -> void:
	speed_idx = clamp(idx, 1, 5)
	state_updated.emit()

func get_date_string() -> String:
	return "%d %s, %d" % [day, MONTH_NAMES[month], year]

func advance_realtime(delta: float) -> void:
	if not loaded or paused:
		return
	var dps: float = SPEED_DAYS_PER_SEC[clamp(speed_idx, 0, 5)]
	_day_accum += delta * dps
	var steps := 0
	while _day_accum >= 1.0 and steps < 4:
		_day_accum -= 1.0
		step_day()
		steps += 1

func get_province_name(pid: int) -> String:
	if pid > 0 and pid < prov_names.size() and prov_names[pid] != "":
		return prov_names[pid]
	return "Vùng Đất %d" % pid

func step_day() -> void:
	var t0 := Time.get_ticks_usec()
	day += 1
	var lut_changed := false
	if prov_sys:
		prov_sys.daily_tick(self)
	if hist_sys:
		hist_sys.daily_tick(self)
	if cmd_sys:
		cmd_sys.daily_tick(self)

	# 1. Di chuyển Đạo quân, Vây thành & Khởi phát Chiến trận 2 tuyến
	lut_changed = _process_armies_daily() or lut_changed
	# 2. Xử lý các trận đánh 2 tuyến đang diễn ra
	lut_changed = _process_battles_daily() or lut_changed

	if day > 30:
		day = 1
		month += 1
		if month > 12:
			month = 1
			year += 1
			_step_year()
			resolve_organic_ai_peace_treaties()
			if hist_sys:
				hist_sys.record_yearly_snapshot(self)
		season_idx = ((month - 3 + 12) % 12) / 3
		_step_month()
		if month in [3, 6, 9, 12]:
			_step_season()
		lut_changed = true

	last_daily_ms = float(Time.get_ticks_usec() - t0) / 1000.0
	if lut_changed:
		lut_dirty.emit()
	day_passed.emit()

# Cho phép nút Tua 1 Tháng hoặc bài test tự động gọi nhanh
func end_turn() -> void:
	var t0 := Time.get_ticks_usec()
	for _d in range(30):
		step_day()
	last_turn_ms = float(Time.get_ticks_usec() - t0) / 1000.0
	state_updated.emit()

# ==============================================================================
# MILITARY ENGINE: RECRUIT, A* MARCHING, AUTO-ARMY, 2-LINE COMBAT, SIEGE
# ==============================================================================
func recruit_regiment(kid: int, pid: int, unit_type: String, batches: int = 1) -> Dictionary:
	if not UNIT_COSTS.has(unit_type):
		return {"ok": false, "msg": "Binh chủng không hợp lệ."}
	if pid <= 0 or pid > province_count or prov_owner[pid] != kid or prov_occupied_by[pid] >= 0:
		return {"ok": false, "msg": "Chỉ tuyển quân tại tỉnh tự do thuộc lãnh thổ của bạn."}
	var u: Dictionary = UNIT_COSTS[unit_type]
	var cg := int(u["gold"]) * batches
	var ci := int(u["iron"]) * batches
	var cm := int(u["mp"]) * batches
	if k_gold[kid] < cg or k_iron[kid] < ci or k_manpower[kid] < cm:
		return {"ok": false, "msg": "Thiếu tài nguyên (Cần %d Vàng, %d Sắt, %d Nhân lực)." % [cg, ci, cm]}

	k_gold[kid] -= cg
	k_iron[kid] -= ci
	k_manpower[kid] -= cm

	# Gộp vào đạo quân đang đóng tại tỉnh đó nếu có
	var merged := false
	for a in armies:
		if int(a["owner"]) == kid and int(a["pid"]) == pid and PackedInt32Array(a["path"]).is_empty():
			a[unit_type] = int(a[unit_type]) + cm
			a["morale"] = minf(100.0, float(a["morale"]) + 6.0)
			merged = true
			break
	if not merged:
		var ginfo := _pick_free_general_for_kingdom(kid)
		var a := _spawn_army(kid, pid, cm if unit_type == "inf" else 0, cm if unit_type == "cav" else 0, cm if unit_type == "arc" else 0, cm if unit_type == "siege" else 0, String(ginfo["name"]), int(ginfo["atk"]), int(ginfo["def"]), int(ginfo["cid"]))
		if kid == player_kingdom_idx:
			a["auto_ai"] = false

	_sync_kingdom_soldiers()
	if kid == player_kingdom_idx:
		_check_missions()
	state_updated.emit()
	return {"ok": true, "msg": "Đã tuyển +%d %s tại %s!" % [cm, u["label"], get_province_name(pid)]}

func order_army_move(army_id: int, dest_pid: int) -> Dictionary:
	var a := get_army_by_id(army_id)
	if a.is_empty():
		return {"ok": false, "msg": "Không tìm thấy đạo quân."}
	if dest_pid <= 0 or dest_pid > province_count:
		return {"ok": false, "msg": "Tỉnh đích không hợp lệ."}
	var own := int(a["owner"])
	var dest_own := prov_owner[dest_pid]
	if dest_own != own:
		var d := get_diplo(own, dest_own)
		if String(d["status"]) != "WAR" and not bool(d.get("access", false)) and k_vassal_of[dest_own] != own:
			return {"ok": false, "need_war": true, "target_k": dest_own, "msg": "Chưa có chiến tranh hoặc quyền qua đường với %s!" % kingdoms[dest_own]["title"]}

	var p := find_path_array(int(a["pid"]), dest_pid, 1800)
	if p.size() <= 1:
		return {"ok": false, "msg": "Không tìm thấy đường hành quân tới %s." % get_province_name(dest_pid)}
	a["path"] = p.slice(1)
	a["target_pid"] = dest_pid
	a["move_prog"] = 0.0
	state_updated.emit()
	return {"ok": true, "msg": "Đạo quân đang hành quân tới %s (%d chặng)." % [get_province_name(dest_pid), a["path"].size()]}

func toggle_army_auto(army_id: int) -> bool:
	var a := get_army_by_id(army_id)
	if a.is_empty():
		return false
	a["auto_ai"] = not bool(a["auto_ai"])
	state_updated.emit()
	return bool(a["auto_ai"])

func _is_in_battle(aid: int) -> bool:
	for b in active_battles:
		if int(b["atk_id"]) == aid or int(b["def_id"]) == aid:
			return true
	return false

func _process_armies_daily() -> bool:
	var lut_changed := false
	for i in range(armies.size() - 1, -1, -1):
		var a: Dictionary = armies[i]
		if get_army_total(a) <= 0:
			armies.remove_at(i)
			continue
		var aid := int(a["id"])
		if _is_in_battle(aid):
			continue
		var own := int(a["owner"])
		var cur_pid := int(a["pid"])
		var is_ret := bool(a.get("retreating", false))
		var path: PackedInt32Array = a["path"]
		var g_traits: Array = a.get("guard_traits", [])

		# v2.7 + v4.7: KIỂM TRA ĐƯỜNG TIẾP TẾ LƯƠNG THẢO (TẦM TĂNG THEO CÔNG NGHỆ 14 -> 22 CHẶNG + TIÊU THỔ)
		if ((day + aid) % 2 == 0) or not a.has("supply_days"):
			var s_range := naval_tech_sys.get_supply_range(own) if naval_tech_sys else 14
			var sup := check_army_supply(a, s_range)
			var s_ok := bool(sup["ok"])
			var is_scorch := (naval_tech_sys != null and naval_tech_sys.scorched_provs.has(cur_pid) and prov_owner[cur_pid] != own)
			a["supply_ok"] = s_ok and not is_scorch
			a["supply_source_pid"] = int(sup["source_pid"])
			var s_days := int(a.get("supply_days", 30))
			if s_ok and not is_scorch:
				a["supply_days"] = mini(30, s_days + 4)
			else:
				a["supply_days"] = maxi(0, s_days - (5 if is_scorch else 2))
				if int(a["supply_days"]) == 0:
					var mor_drop := 3.9 if ("unbreakable" in g_traits) else 6.0
					a["morale"] = maxf(5.0, float(a["morale"]) - mor_drop)
					a["inf"] = maxi(0, int(float(a["inf"]) * 0.98))
					a["cav"] = maxi(0, int(float(a["cav"]) * 0.98))
					a["arc"] = maxi(0, int(float(a["arc"]) * 0.98))
					if own == player_kingdom_idx and day % 6 == 0:
						push_war_feed("THIẾU LƯƠNG: %s đang hao quân tại %s!" % [String(a["general_name"]), get_province_name(cur_pid)], cur_pid, "LOSS")

		# Auto-Army AI (chạy 5 ngày/lần — không can thiệp khi đang tháo chạy cờ trắng!)
		if not is_ret and path.is_empty() and (bool(a["auto_ai"]) or own != player_kingdom_idx) and ((day + aid) % 5 == 0):
			_assign_auto_army_target(a)
			path = a["path"]

		# Di chuyển theo đường A*
		if not path.is_empty():
			var next_pid := path[0]
			var ter := prov_terrain[next_pid]
			var speed := 0.24 # ~4 ngày/tỉnh ở đồng bằng
			if ter == 2 or ter == 5:
				speed = 0.14 # Núi chậm hơn
			elif int(a["cav"]) > int(a["inf"]):
				speed = 0.30
			if season_idx == 3:
				speed *= 0.72 # Mùa đông hành quân chậm
			if "forced_march" in g_traits:
				speed *= 1.25 # Cận Vệ Hành Quân Thần Tốc
			if is_ret:
				speed *= 1.55 # Tháo chạy cờ trắng tốc độ cao về hậu phương
			a["move_prog"] = float(a["move_prog"]) + speed
			if float(a["move_prog"]) >= 1.0:
				a["move_prog"] = 0.0
				a["pid"] = next_pid
				path = path.slice(1)
				a["path"] = path
				cur_pid = next_pid
				if is_ret and path.is_empty():
					a["retreating"] = false
					a["morale"] = maxf(float(a["morale"]), 35.0)
					is_ret = false

				# Kiểm tra chạm trán đạo quân địch tại tỉnh vừa bước vào (miễn chạm trán khi đang tháo chạy cờ trắng!)
				if not is_ret:
					for other in armies:
						var o_own := int(other["owner"])
						if o_own != own and int(other["pid"]) == cur_pid and get_army_total(other) > 0 and not _is_in_battle(int(other["id"])) and not bool(other.get("retreating", false)):
							if is_at_war(own, o_own):
								_start_battle(a, other, cur_pid)
								lut_changed = true
								break
		else:
			if is_ret:
				a["retreating"] = false
			# Đang đứng tại tỉnh -> Kiểm tra Vây thành tỉnh địch HOẶC Giải phóng tỉnh mình bị chiếm
			var p_own := prov_owner[cur_pid]
			var occ := prov_occupied_by[cur_pid]
			if p_own == own and occ >= 0 and is_at_war(own, occ):
				prov_siege_pct[cur_pid] = minf(100.0, prov_siege_pct[cur_pid] + 18.0)
				if prov_siege_pct[cur_pid] >= 100.0:
					prov_occupied_by[cur_pid] = -1
					prov_siege_pct[cur_pid] = 0.0
					prov_flags[cur_pid] = 0
					if own == player_kingdom_idx:
						war_banner_triggered.emit("GIẢI PHÓNG %s" % get_province_name(cur_pid).to_upper(), "Quân đoàn %s đã giành lại lãnh thổ!" % String(a["general_name"]), "WIN")
					lut_changed = true
			elif p_own != own and is_at_war(own, p_own) and occ != own:
				var garr_div := 1.0 + float(prov_garrison[cur_pid]) / 1800.0
				var fort_div := (1.0 + float(prov_fort[cur_pid]) * 0.95) * garr_div
				var siege_bonus := (1.0 + float(a["siege"]) / 160.0) * (1.18 if has_legacy(own, "mil_2") else 1.0)
				if "siege_master" in g_traits:
					siege_bonus *= 1.30
				if court_pol_sys and own == player_kingdom_idx and court_pol_sys.has_policy("pol_siege"):
					siege_bonus *= 1.20
				prov_garrison[cur_pid] = maxi(0, prov_garrison[cur_pid] - maxi(12, int(25.0 * siege_bonus)))
				prov_siege_pct[cur_pid] = minf(100.0, prov_siege_pct[cur_pid] + (16.0 * siege_bonus) / fort_div)
				if prov_siege_pct[cur_pid] >= 100.0:
					prov_occupied_by[cur_pid] = own
					prov_siege_pct[cur_pid] = 0.0
					prov_garrison[cur_pid] = maxi(80, int(get_max_garrison(cur_pid) * 0.25))
					prov_flags[cur_pid] = 2 # Occupied Stripes!
					_add_war_battle_score(own, p_own, 12.0 if prov_loc[cur_pid] == 0 else 4.0)
					if own == player_kingdom_idx:
						_advance_mission("m_conq", 1)
						_log("CHIẾM ĐÓNG: Quân đoàn %s đã hạ thành %s (%s)!" % [String(a["general_name"]), get_province_name(cur_pid), kingdoms[p_own]["name"]])
						push_war_feed("Hạ thành %s (%s)" % [get_province_name(cur_pid), kingdoms[p_own]["name"]], cur_pid, "WIN")
						war_banner_triggered.emit("HẠ THÀNH %s" % get_province_name(cur_pid).to_upper(), "Tướng %s đã chiếm đóng tỉnh của %s!" % [String(a["general_name"]), kingdoms[p_own]["name"]], "WIN")
					elif p_own == player_kingdom_idx:
						push_war_feed("Thất thủ %s (bị %s chiếm)" % [get_province_name(cur_pid), kingdoms[own]["name"]], cur_pid, "LOSS")
						war_banner_triggered.emit("THẤT THỦ %s" % get_province_name(cur_pid).to_upper(), "Quân %s đã chiếm đóng lãnh thổ của ngài!" % kingdoms[own]["name"], "LOSS")
					lut_changed = true
			else:
				# Nghỉ ngơi trên đất nhà -> hồi phục sĩ khí (Thặng dư Muối +10% hồi sĩ khí!)
				if p_own == own and occ < 0:
					var mor_rec := 1.65 if has_capital_surplus(own, 4) else 1.5
					a["morale"] = minf(100.0, float(a["morale"]) + mor_rec)
	return lut_changed

func _assign_auto_army_target(a: Dictionary) -> void:
	var own := int(a["owner"])
	var enemies := get_war_enemies(own)
	if enemies.is_empty():
		return
	var cur_pid := int(a["pid"])
	# Nếu đang đứng ở tỉnh địch chưa chiếm -> ở lại vây thành
	if prov_owner[cur_pid] != own and is_at_war(own, prov_owner[cur_pid]) and prov_occupied_by[cur_pid] != own:
		return

	# Tìm tỉnh địch gần nhất chưa bị chiếm đóng (hoặc giải phóng tỉnh nhà)
	var best_pid := -1
	var best_dist := 1e18
	var cpos := Vector2(prov_cx[cur_pid], prov_cy[cur_pid])
	for ek in enemies:
		var bps: PackedInt32Array = k_border_provs[ek]
		var lim := mini(bps.size(), 18)
		for idx in range(lim):
			var cand := bps[idx]
			if prov_occupied_by[cand] == own:
				continue
			var d := cpos.distance_squared_to(Vector2(prov_cx[cand], prov_cy[cand]))
			if d < best_dist:
				best_dist = d
				best_pid = cand
		# Nếu biên giới đã chiếm hết, tiến đánh thẳng Thủ đô địch!
		if best_pid < 0:
			var ecap := int(kingdoms[ek]["capital_idx"])
			if prov_occupied_by[ecap] != own:
				best_pid = ecap

	if best_pid > 0 and best_pid != cur_pid:
		var p := find_path_array(cur_pid, best_pid, 600)
		if p.size() > 1:
			a["path"] = p.slice(1)
			a["target_pid"] = best_pid

func _order_shattered_retreat(loser_army: Dictionary, lose_k: int, battle_pid: int) -> void:
	var cap_pid := int(kingdoms[lose_k]["capital_idx"])
	var dest_pid := cap_pid
	if dest_pid == battle_pid or prov_owner[dest_pid] != lose_k or prov_occupied_by[dest_pid] >= 0:
		# Tìm tỉnh an toàn thuộc phe mình gần nhất để rút lui cờ trắng
		for pid in range(1, province_count + 1):
			if pid != battle_pid and prov_owner[pid] == lose_k and prov_occupied_by[pid] < 0:
				dest_pid = pid
				break
	loser_army["retreating"] = true
	loser_army["morale"] = 22.0
	if dest_pid > 0 and dest_pid != battle_pid:
		var p := find_path_array(battle_pid, dest_pid, 900)
		if p.size() > 1:
			loser_army["path"] = p.slice(1)
			loser_army["target_pid"] = dest_pid
			loser_army["move_prog"] = 0.0
			return
	# Nếu không có đường bộ (đảo), rút trực tiếp về tỉnh an toàn
	loser_army["pid"] = dest_pid
	loser_army["path"] = PackedInt32Array()
	loser_army["retreating"] = false
	loser_army["morale"] = 32.0

func choose_ai_army_tactic(a: Dictionary, pid: int, is_defender: bool) -> String:
	var ter := prov_terrain[pid]
	if is_defender and (ter == 2 or ter == 5 or prov_fort[pid] >= 2):
		return "phalanx"
	if int(a["cav"]) >= int(a["inf"]) * 0.45:
		return "cavalry_charge"
	if int(a["arc"]) >= int(a["inf"]) * 0.40 or ter == 1:
		return "ambush"
	if get_army_total(a) >= 1800:
		return "envelopment"
	return "phalanx"

func _start_battle(atk: Dictionary, def: Dictionary, pid: int) -> void:
	if int(atk["owner"]) != player_kingdom_idx:
		atk["tactic"] = choose_ai_army_tactic(atk, pid, false)
	if int(def["owner"]) != player_kingdom_idx:
		def["tactic"] = choose_ai_army_tactic(def, pid, true)
	prov_flags[pid] = 3
	active_battles.append({
		"pid": pid,
		"atk_id": int(atk["id"]),
		"def_id": int(def["id"]),
		"atk_k": int(atk["owner"]),
		"def_k": int(def["owner"]),
		"atk_start": get_army_total(atk),
		"def_start": get_army_total(def),
		"days": 0,
	})

func _process_battles_daily() -> bool:
	var lut_changed := false
	for i in range(active_battles.size() - 1, -1, -1):
		var b: Dictionary = active_battles[i]
		var atk := get_army_by_id(int(b["atk_id"]))
		var def := get_army_by_id(int(b["def_id"]))
		var pid := int(b["pid"])
		if atk.is_empty() or def.is_empty() or get_army_total(atk) <= 0 or get_army_total(def) <= 0:
			prov_flags[pid] = 2 if prov_occupied_by[pid] >= 0 else 0
			active_battles.remove_at(i)
			lut_changed = true
			continue

		b["days"] = int(b["days"]) + 1
		var ter := prov_terrain[pid]
		var def_mult := 1.0 + (0.35 if ter == 2 else (0.20 if ter == 5 else (0.15 if ter == 1 else 0.0))) + float(prov_fort[pid]) * 0.20
		var atk_mult := 1.0 + float(atk["general_atk"]) * 0.04 + float(k_tech_level[int(atk["owner"])]) * 0.05
		if has_legacy(int(atk["owner"]), "mil_1"): atk_mult += 0.10
		if has_legacy(int(atk["owner"]), "mil_4"): atk_mult += 0.15
		if court_pol_sys and int(atk["owner"]) == player_kingdom_idx:
			if court_pol_sys.has_policy("pol_drill"): atk_mult += 0.12
			if court_pol_sys.has_policy("pol_cav"): atk_mult += 0.10
		def_mult += float(def["general_def"]) * 0.04 + float(k_tech_level[int(def["owner"])]) * 0.05
		if has_legacy(int(def["owner"]), "mil_1"): def_mult += 0.10
		if court_pol_sys and int(def["owner"]) == player_kingdom_idx and court_pol_sys.has_policy("pol_fort"):
			def_mult += 0.15
		if season_idx == 3:
			atk_mult *= 0.85

		# v2.7 + v4.3–v4.7: Khắc chế 4 Chiến Thuật + Cận Vệ + Thặng dư Thủ Đô + Sao Cựu Binh + Underdog + Phá sản + Tech
		var atk_tac := String(atk.get("tactic", "phalanx"))
		var def_tac := String(def.get("tactic", "phalanx"))
		atk_mult *= get_tactic_multiplier(atk_tac, def_tac)
		def_mult *= get_tactic_multiplier(def_tac, atk_tac)
		atk_mult *= (1.0 + float(atk.get("veterancy", 0.0)) * 0.05)
		def_mult *= (1.0 + float(def.get("veterancy", 0.0)) * 0.05)
		if grand_dip_sys:
			if grand_dip_sys.is_underdog(self, int(def["owner"])) and prov_owner[pid] == int(def["owner"]):
				def_mult *= 1.15 # #14: Thưởng Phòng thủ Quê hương cho Tiểu Quốc
			if int(atk["owner"]) < grand_dip_sys.k_bankrupt_months.size() and grand_dip_sys.k_bankrupt_months[int(atk["owner"])] > 0:
				atk_mult *= 0.65
			if int(def["owner"]) < grand_dip_sys.k_bankrupt_months.size() and grand_dip_sys.k_bankrupt_months[int(def["owner"])] > 0:
				def_mult *= 0.65
		if naval_tech_sys:
			if naval_tech_sys.has_tech(int(atk["owner"]), "tm_6"): atk_mult *= 1.15
			if naval_tech_sys.has_tech(int(def["owner"]), "tm_6"): def_mult *= 1.15
		var atk_gt: Array = atk.get("guard_traits", [])
		var def_gt: Array = def.get("guard_traits", [])
		if "ironclad" in def_gt:
			def_mult *= 1.18
		if has_capital_surplus(int(def["owner"]), 3) and prov_fort[pid] > 0:
			def_mult *= 1.15
		var atk_inf_m := 1.10 if has_capital_surplus(int(atk["owner"]), 2) else 1.0
		var atk_cav_m := 1.12 if has_capital_surplus(int(atk["owner"]), 6) else 1.0
		var def_inf_m := 1.10 if has_capital_surplus(int(def["owner"]), 2) else 1.0
		var def_cav_m := 1.12 if has_capital_surplus(int(def["owner"]), 6) else 1.0

		# 2-Line Frontline/Backline Combat Power
		var atk_dmg := (float(atk["inf"]) * 0.032 * atk_inf_m + float(atk["cav"]) * 0.048 * atk_cav_m + float(atk["arc"]) * 0.042 + float(atk["siege"]) * 0.035) * atk_mult * (0.5 + float(atk["morale"]) / 200.0)
		var def_dmg := (float(def["inf"]) * 0.034 * def_inf_m + float(def["cav"]) * 0.044 * def_cav_m + float(def["arc"]) * 0.045 + float(def["siege"]) * 0.030) * def_mult * (0.5 + float(def["morale"]) / 200.0)

		_apply_2line_casualties(def, int(maxf(8.0, atk_dmg)))
		_apply_2line_casualties(atk, int(maxf(8.0, def_dmg)))
		var def_mor_mul := 0.65 if ("unbreakable" in def_gt) else 1.0
		var atk_mor_mul := 0.65 if ("unbreakable" in atk_gt) else 1.0
		def["morale"] = maxf(0.0, float(def["morale"]) - clampf(atk_dmg / maxf(10.0, float(get_army_total(def)) * 0.04), 3.0, 22.0) * def_mor_mul)
		atk["morale"] = maxf(0.0, float(atk["morale"]) - clampf(def_dmg / maxf(10.0, float(get_army_total(atk)) * 0.04), 3.0, 22.0) * atk_mor_mul)

		var atk_tot := get_army_total(atk)
		var def_tot := get_army_total(def)
		if atk_tot <= 0 or def_tot <= 0 or float(atk["morale"]) <= 5.0 or float(def["morale"]) <= 5.0 or int(b["days"]) >= 10:
			var atk_won := (atk_tot > 0 and float(atk["morale"]) > float(def["morale"])) or def_tot <= 0
			var win_k := int(b["atk_k"]) if atk_won else int(b["def_k"])
			var lose_k := int(b["def_k"]) if atk_won else int(b["atk_k"])
			var loser_army := def if atk_won else atk
			# Đạo quân thua bật Cờ Trắng tháo chạy về hậu phương (Shattered Retreat!)
			if get_army_total(loser_army) > 25:
				_order_shattered_retreat(loser_army, lose_k, pid)
			else:
				loser_army["inf"] = 0; loser_army["cav"] = 0; loser_army["arc"] = 0; loser_army["siege"] = 0
			_add_war_battle_score(win_k, lose_k, 10.0)
			k_gold[win_k] += 35
			var winner_army := atk if atk_won else def
			winner_army["veterancy"] = minf(5.0, float(winner_army.get("veterancy", 0.0)) + 0.5)
			if naval_tech_sys and (int(b["days"]) >= 3) and rng.randf() < 0.28:
				naval_tech_sys.record_captured_general(self, win_k, lose_k, String(loser_army["general_name"]))

			if win_k == player_kingdom_idx or lose_k == player_kingdom_idx:
				var rep := {
					"pid": pid, "prov_name": get_province_name(pid), "terrain": TERRAIN_LABELS[ter],
					"winner": kingdoms[win_k]["title"], "loser": kingdoms[lose_k]["title"],
					"player_won": (win_k == player_kingdom_idx),
					"atk_name": kingdoms[int(b["atk_k"])]["name"], "def_name": kingdoms[int(b["def_k"])]["name"],
					"atk_loss": int(b["atk_start"]) - atk_tot, "def_loss": int(b["def_start"]) - def_tot,
					"atk_left": atk_tot, "def_left": def_tot,
				}
				battle_finished.emit(rep)
				var btitle := ("ĐẠI THẮNG TẠI %s" % get_province_name(pid).to_upper()) if (win_k == player_kingdom_idx) else ("THẤT TRẬN TẠI %s" % get_province_name(pid).to_upper())
				var bsub := "%s đánh bại %s (Quân thua tháo chạy cờ trắng)" % [kingdoms[win_k]["name"], kingdoms[lose_k]["name"]]
				war_banner_triggered.emit(btitle, bsub, "WIN" if (win_k == player_kingdom_idx) else "LOSS")
				_log("CHIẾN TRẬN %s: %s đánh bại %s!" % [get_province_name(pid), kingdoms[win_k]["name"], kingdoms[lose_k]["name"]])

			prov_flags[pid] = 2 if prov_occupied_by[pid] >= 0 else 0
			active_battles.remove_at(i)
			_sync_kingdom_soldiers()
			lut_changed = true
	return lut_changed

func _apply_2line_casualties(a: Dictionary, dmg: int) -> void:
	# Tuyến trước (Bộ binh + Kỵ binh) chịu 80% sát thương trước khi chạm Tuyến sau (Cung thủ + Công thành)
	var front := int(a["inf"]) + int(a["cav"])
	if front > 0:
		var f_hit := mini(front, int(dmg * 0.85))
		var inf_share := int(round(float(f_hit) * float(a["inf"]) / float(front)))
		var cav_share := f_hit - inf_share
		a["inf"] = maxi(0, int(a["inf"]) - inf_share)
		a["cav"] = maxi(0, int(a["cav"]) - cav_share)
		dmg -= f_hit
	if dmg > 0:
		var back := int(a["arc"]) + int(a["siege"])
		if back > 0:
			var arc_share := int(round(float(dmg) * float(a["arc"]) / float(back)))
			a["arc"] = maxi(0, int(a["arc"]) - arc_share)
			a["siege"] = maxi(0, int(a["siege"]) - (dmg - arc_share))

# ==============================================================================
# TRANSPARENT MONTHLY ECONOMY, BUDGET SLIDERS & TECH/LEGACY
# ==============================================================================
func forecast_monthly_budget(kid: int) -> Dictionary:
	var s_mod_food := 1.40 if season_idx == 2 else (0.60 if season_idx == 3 else 1.05)
	var tax_rates := [0.09, 0.15, 0.23, 0.31]
	var tax_r: float = tax_rates[k_tax_level[kid]]
	var tech_mul := 1.0 + float(k_tech_level[kid] - 1) * 0.08

	var tax_g := 0.0
	var trade_g := 0.0
	var food_net := 0.0
	var iron_net := 0.0
	var mp_net := 0.0

	for pid in range(1, province_count + 1):
		if prov_owner[pid] != kid or prov_occupied_by[pid] >= 0:
			continue
		var pop := float(prov_pop[pid])
		var prs_mul := 0.65 + (prov_prosperity[pid] / 100.0) * 0.70
		var ptax_mul := 1.0
		if naval_tech_sys and pid < naval_tech_sys.prov_tax_mode.size():
			var pm := naval_tech_sys.prov_tax_mode[pid]
			ptax_mul = 0.0 if pm == 0 else (1.30 if pm == 2 else 1.0)
		tax_g += (pop / 420.0) * tax_r * prs_mul * tech_mul * ptax_mul
		var p_tr := float(prov_market[pid]) * 9.5 * prs_mul + (4.0 if prov_loc[pid] in [0, 6, 9] else 0.0)
		if naval_tech_sys and naval_tech_sys.blockaded_provs.has(pid):
			p_tr *= 0.40 # #19: Phong tỏa hải cảng cắt -60% thương mại!
		trade_g += p_tr
		food_net += (13.0 + float(prov_farm[pid]) * 16.0) * s_mod_food - (pop / 820.0)
		iron_net += (4.0 if prov_terrain[pid] in [2, 5] else 1.0) + (3.0 if prov_loc[pid] == 7 else 0.0)
		mp_net += pop / 520.0

	# Thu/chi Triều cống Chư hầu
	var vassal_g := 0.0
	for other in range(kingdom_count):
		if k_vassal_of[other] == kid and k_prov_count[other] > 0:
			vassal_g += float(k_prov_count[other]) * 2.2
	if k_vassal_of[kid] >= 0:
		vassal_g -= (tax_g + trade_g) * 0.20

	# Thưởng Hiệp ước Thương mại
	var trade_pacts := 0
	for key in sparse_diplomacy.keys():
		if _key_has(key, kid) and bool(sparse_diplomacy[key].get("trade", false)):
			trade_pacts += 1
	trade_g *= (1.0 + minf(0.60, float(trade_pacts) * 0.12))

	var tax_leg_mul := (1.10 if has_legacy(kid, "adm_1") else 1.0) * (1.15 if has_legacy(kid, "adm_4") else 1.0)
	var tr_leg_mul := (1.15 if has_legacy(kid, "eco_1") else 1.0) * (1.25 if has_legacy(kid, "eco_4") else 1.0)
	var upk_leg_mul := 0.85 if has_legacy(kid, "mil_3") else 1.0
	var pol_upk := 0.0
	if court_pol_sys and kid == player_kingdom_idx:
		pol_upk = float(court_pol_sys.get_total_policy_upkeep())
		if court_pol_sys.has_policy("pol_tax"): tax_leg_mul *= 1.12
		if court_pol_sys.has_policy("pol_guild"): tax_leg_mul *= 1.10
		if court_pol_sys.has_policy("pol_trade"): tr_leg_mul *= 1.20
		if court_pol_sys.has_policy("pol_agri"): food_net *= 1.18
		if court_pol_sys.has_policy("pol_granary"): food_net *= 1.12
		if court_pol_sys.has_policy("pol_mine"): iron_net *= 1.25
		if court_pol_sys.has_policy("pol_levy"): mp_net *= 1.25
		if court_pol_sys.has_policy("pol_supply"): upk_leg_mul *= 0.85
	trade_g *= tr_leg_mul
	if has_legacy(kid, "eco_2"): food_net *= 1.15
	if has_legacy(kid, "eco_3"): iron_net *= 1.20
	if has_legacy(kid, "dip_2") and vassal_g > 0.0: vassal_g *= 1.25
	# v2.8: Thưởng Thặng Dư Tài Nguyên Thủ Đô (Capital Surplus)
	var surp := get_capital_surplus_counts(kid)
	if surp[0] >= 2: food_net *= 1.10 # Lương thực
	if surp[5] >= 2: trade_g *= 1.08  # Vải lụa
	if surp[7] >= 2: tax_leg_mul *= 1.10 # Vàng bạc
	if surp[8] >= 2: tax_leg_mul *= 1.06 # Xa xỉ phẩm
	if grand_dip_sys:
		if kid < grand_dip_sys.k_war_exhaustion.size() and grand_dip_sys.k_war_exhaustion[kid] > 10.0:
			tax_leg_mul *= maxf(0.60, 1.0 - grand_dip_sys.k_war_exhaustion[kid] * 0.003) # #12: Kiệt quệ Chiến tranh giảm thuế
		if grand_dip_sys.is_underdog(self, kid):
			upk_leg_mul *= 0.80 # #14: Tiểu quốc giảm 20% quân phí
			tax_leg_mul *= 1.15 # v5.1 Playtest fix: +15% thuế nội địa giúp Tiểu quốc có nhịp phát triển năng động!
	if naval_tech_sys:
		if naval_tech_sys.has_tech(kid, "te_1"): food_net *= 1.12
		if naval_tech_sys.has_tech(kid, "te_5"): trade_g *= 1.22
		if naval_tech_sys.has_tech(kid, "te_6"): tax_leg_mul *= 1.18
	var gross_g := tax_g * tax_leg_mul * (pol_sys.get_tax_efficiency_mult(kid) if pol_sys else 1.0) + trade_g + (econ_sys.k_trade_value[kid] if (econ_sys and kid < econ_sys.k_trade_value.size()) else 0.0) + maxf(0.0, vassal_g)
	var marshal_disc := (1.0 - (float(pol_sys.get_council_skill(1)) * 0.03 if (pol_sys and kid == player_kingdom_idx) else 0.0)) * upk_leg_mul
	var army_upkeep := float(k_soldiers[kid]) * 0.045 * marshal_disc + pol_upk
	var debt_interest := float(econ_sys.get_monthly_interest(kid)) if econ_sys else 0.0
	var goods_cost := gross_g * k_budget_goods[kid]
	var research_cost := gross_g * k_budget_research[kid]
	var net_g := gross_g - army_upkeep - debt_interest - goods_cost - research_cost + minf(0.0, vassal_g)
	var net_f := food_net - float(k_soldiers[kid]) * 0.028

	return {
		"tax_gold": int(round(tax_g * tax_leg_mul * (pol_sys.get_tax_efficiency_mult(kid) if pol_sys else 1.0))),
		"trade_gold": int(round(trade_g + (econ_sys.k_trade_value[kid] if (econ_sys and kid < econ_sys.k_trade_value.size()) else 0.0))),
		"vassal_gold": int(round(vassal_g)),
		"army_upkeep": int(round(army_upkeep)),
		"policy_upkeep": int(round(pol_upk)),
		"debt_interest": int(round(debt_interest)),
		"goods_cost": int(round(goods_cost)),
		"research_cost": int(round(research_cost)),
		"net_gold": int(round(net_g)),
		"net_food": int(round(net_f)),
		"net_iron": int(round(iron_net)),
		"net_manpower": int(round(mp_net)),
		"net_legacy": snappedf(1.2 + research_cost * 0.05 + float(k_prov_count[kid]) * 0.04, 0.1),
		"net_diplo": 1.5,
		"is_famine": k_food[kid] <= 0 and net_f < 0.0,
	}

# v2.6: TOOLTIP GIẢI TRÌNH CHỈ SỐ CHI TIẾT KIỂU CRUSADER KINGS III
func get_budget_breakdown_tooltip(kid: int) -> String:
	var bd := forecast_monthly_budget(kid)
	var lines: PackedStringArray = [
		"GIẢI TRÌNH NGÂN SÁCH HÀNG THÁNG (%s)" % kingdoms[kid]["title"],
		"──────────────────────────",
		"+ Thuế các tỉnh: +%d Vàng" % int(bd["tax_gold"]),
		"+ Thương mại & Thương ước: +%d Vàng" % int(bd["trade_gold"]),
	]
	if int(bd["vassal_gold"]) != 0:
		lines.append("%s Triều cống Chư hầu: %+d Vàng" % ["+" if int(bd["vassal_gold"]) > 0 else "-", int(bd["vassal_gold"])])
	lines.append("- Duy trì Quân đội & Chính sách: -%d Vàng (Chính sách: %d)" % [int(bd["army_upkeep"]), int(bd.get("policy_upkeep", 0))])
	if int(bd["debt_interest"]) > 0:
		lines.append("- Lãi vay Ngân khố: -%d Vàng" % int(bd["debt_interest"]))
	if int(bd["goods_cost"]) > 0 or int(bd["research_cost"]) > 0:
		lines.append("- Hàng hóa & Nghiên cứu: -%d Vàng" % (int(bd["goods_cost"]) + int(bd["research_cost"])))
	if pol_sys:
		lines.append("• Tham nhũng hiện tại: %.1f%% (Hiệu suất thuế %.0f%%)" % [pol_sys.k_corruption[kid], pol_sys.get_tax_efficiency_mult(kid) * 100.0])
	lines.append("──────────────────────────")
	lines.append("CÂN ĐỐI RÒNG: %+d Vàng/th · %+d Lương/th · %+d Sắt/th" % [int(bd["net_gold"]), int(bd["net_food"]), int(bd["net_iron"])])
	return "\n".join(lines)

func get_province_tax_breakdown(pid: int) -> String:
	if pid <= 0 or pid > province_count:
		return ""
	var kid := prov_owner[pid]
	var pop := float(prov_pop[pid])
	var tax_rates := [0.09, 0.15, 0.23, 0.31]
	var tax_r: float = tax_rates[k_tax_level[kid]] if kid >= 0 else 0.15
	var prs_mul := 0.65 + (prov_prosperity[pid] / 100.0) * 0.70
	var tech_mul := 1.0 + float(k_tech_level[kid] - 1) * 0.08 if kid >= 0 else 1.0
	var base_tax := (pop / 420.0) * tax_r
	var final_tax := base_tax * prs_mul * tech_mul
	var trade_v := float(prov_market[pid]) * 9.5 * prs_mul + (4.0 if prov_loc[pid] in [0, 6, 9] else 0.0)
	var lines: PackedStringArray = [
		"GIẢI TRÌNH KINH TẾ TỈNH %s" % get_province_name(pid).to_upper(),
		"• Thuế gốc (Dân %d × Thuế %.0f%%): +%.1f Vàng" % [prov_pop[pid], tax_r * 100.0, base_tax],
		"• Hệ số Thịnh vượng (%.0f%%): ×%.2f" % [prov_prosperity[pid], prs_mul],
		"• Hệ số Công nghệ (Cấp %d): ×%.2f" % [k_tech_level[kid] if kid >= 0 else 1, tech_mul],
		"• Thương điếm (Cấp %d): +%.1f Vàng" % [prov_market[pid], trade_v],
		"• Tài nguyên đặc sản: %s" % SURPLUS_DEFS[get_province_resource_idx(pid)]["name"],
		"• Quân Đồn Trú: %d / %d lính" % [prov_garrison[pid], get_max_garrison(pid)],
		"→ Tổng đóng góp ước tính: +%.1f Vàng/tháng" % (final_tax + trade_v),
	]
	return "\n".join(lines)

func set_budget_sliders(kid: int, goods_ratio: float, research_ratio: float) -> void:
	k_budget_goods[kid] = clampf(goods_ratio, 0.0, 0.30)
	k_budget_research[kid] = clampf(research_ratio, 0.0, 0.30)
	state_updated.emit()

func upgrade_technology(kid: int) -> Dictionary:
	var cost := 35.0 + float(k_tech_level[kid]) * 25.0
	if k_legacy_pts[kid] < cost:
		return {"ok": false, "msg": "Cần %.0f điểm Di Sản/Công Nghệ." % cost}
	k_legacy_pts[kid] -= cost
	k_tech_level[kid] += 1
	_log("CÔNG NGHỆ: %s đạt Công nghệ Cấp %d (+8%% Kinh tế & +5%% Sức chiến đấu)!" % [kingdoms[kid]["title"], k_tech_level[kid]])
	state_updated.emit()
	return {"ok": true, "msg": "Đã thăng cấp Công nghệ lên Cấp %d!" % k_tech_level[kid]}

func build_in_province(pid: int, kind: String, kid: int = -1) -> String:
	var k := player_kingdom_idx if kid < 0 else kid
	if pid <= 0 or pid > province_count or prov_owner[pid] != k or prov_occupied_by[pid] >= 0:
		return "Chỉ xây tại tỉnh tự do thuộc lãnh thổ của bạn."
	var bcost := 76 if has_capital_surplus(k, 1) else 90
	if k_gold[k] < bcost:
		return "Thiếu Vàng (cần %d Vàng)." % bcost
	if kind == "farm" and prov_farm[pid] >= 5:
		return "Nông trang đã đạt cấp tối đa (Cấp 5)."
	if kind == "market" and prov_market[pid] >= 5:
		return "Thương điếm đã đạt cấp tối đa (Cấp 5)."
	if kind == "fort" and prov_fort[pid] >= 5:
		return "Pháo đài đã đạt cấp tối đa (Cấp 5)."
	k_gold[k] -= bcost
	if kind == "farm":
		prov_farm[pid] += 1
	elif kind == "market":
		prov_market[pid] += 1
	elif kind == "fort":
		prov_fort[pid] += 1
		prov_garrison[pid] = mini(get_max_garrison(pid), prov_garrison[pid] + 220)
	if k == player_kingdom_idx:
		_advance_mission("m_econ", 1)
		_log("%s nâng cấp %s tại %s (-%d Vàng)." % [kingdoms[k]["name"], kind.to_upper(), get_province_name(pid), bcost])
	state_updated.emit()
	return "Đã nâng %s tại %s (-%d Vàng)!" % [kind.to_upper(), get_province_name(pid), bcost]

# Gợi ý Top 5 tỉnh tốt nhất cho Macro Builder 1-Click
func get_best_build_provinces(kid: int, kind: String, limit: int = 5) -> Array:
	var out := []
	for pid in range(1, province_count + 1):
		if prov_owner[pid] != kid or prov_occupied_by[pid] >= 0:
			continue
		var lv := prov_farm[pid] if kind == "farm" else (prov_market[pid] if kind == "market" else prov_fort[pid])
		if lv >= 5:
			continue
		var score := float(prov_pop[pid]) * 0.01 + (40.0 if (kind == "fort" and pid in k_border_provs[kid]) else 0.0) - float(lv) * 25.0
		out.append({"pid": pid, "lv": lv, "score": score, "pop": prov_pop[pid], "loc": LOCATION_LABELS[prov_loc[pid]]})
	out.sort_custom(func(a, b): return float(a["score"]) > float(b["score"]))
	return out.slice(0, mini(limit, out.size()))

# ==============================================================================
# MONTHLY, SEASONAL & YEARLY TICKS + BORDER-AWARE AI
# ==============================================================================
func _step_month() -> void:
	var s_mod_food := 1.40 if season_idx == 2 else (0.60 if season_idx == 3 else 1.05)
	var tax_rates := [0.09, 0.15, 0.23, 0.31]
	var tax_unrest := [-2.0, -0.4, 2.2, 5.2]

	var k_g_d := PackedFloat32Array(); k_g_d.resize(kingdom_count)
	var k_f_d := PackedFloat32Array(); k_f_d.resize(kingdom_count)
	var k_i_d := PackedFloat32Array(); k_i_d.resize(kingdom_count)
	var k_mp_d := PackedFloat32Array(); k_mp_d.resize(kingdom_count)

	for pid in range(1, province_count + 1):
		var k := prov_owner[pid]
		if k < 0 or k >= kingdom_count:
			continue
		var occ := prov_occupied_by[pid]
		var pop := prov_pop[pid]
		var tax_i := k_tax_level[k]
		var prs := prov_prosperity[pid]
		var unr := prov_unrest[pid]

		if occ < 0:
			var prs_mul := 0.65 + (prs / 100.0) * 0.70
			var tech_mul := 1.0 + float(k_tech_level[k] - 1) * 0.08
			k_g_d[k] += (float(pop) / 420.0) * tax_rates[tax_i] * prs_mul * tech_mul + float(prov_market[pid]) * 9.5 * prs_mul
			k_f_d[k] += (13.0 + float(prov_farm[pid]) * 16.0) * s_mod_food - (float(pop) / 820.0)
			k_i_d[k] += (4.0 if prov_terrain[pid] in [2, 5] else 1.0)
			k_mp_d[k] += float(pop) / 520.0
			# Thịnh vượng biến động thật!
			var prs_delta := (k_budget_goods[k] * 14.0) - (float(tax_i) * 0.65)
			prov_prosperity[pid] = clampf(prs + prs_delta, 10.0, 100.0)
		else:
			prov_prosperity[pid] = maxf(10.0, prs - 2.5)

		var famine_pen := 4.5 if k_food[k] <= 0 else 0.0
		unr = clampf(unr + tax_unrest[tax_i] + famine_pen - float(prov_fort[pid]) * 0.6, 0.0, 100.0)
		prov_unrest[pid] = unr
		if occ < 0 and prov_flags[pid] != 3:
			prov_flags[pid] = 1 if unr >= 75.0 else 0
		var pop_rate := -0.012 if k_food[k] <= 0 else (0.004 + k_budget_goods[k] * 0.025)
		prov_pop[pid] = maxi(1200, pop + int(float(pop) * pop_rate))

	_sync_kingdom_soldiers()
	var player_cont := int(kingdoms[player_kingdom_idx]["continent"])

	for k in range(kingdom_count):
		if k_prov_count[k] <= 0:
			continue
		var eff := pol_sys.get_tax_efficiency_mult(k) if pol_sys else 1.0
		var tr_extra := econ_sys.k_trade_value[k] if (econ_sys and k < econ_sys.k_trade_value.size()) else 0.0
		var gross := k_g_d[k] * eff + tr_extra
		var upkeep := float(k_soldiers[k]) * 0.045
		var net_g := gross * (1.0 - k_budget_goods[k] - k_budget_research[k]) - upkeep
		k_gold[k] = maxi(0, k_gold[k] + int(round(net_g)))
		k_food[k] = maxi(0, k_food[k] + int(round(k_f_d[k] - float(k_soldiers[k]) * 0.028)))
		k_iron[k] = maxi(0, k_iron[k] + int(round(k_i_d[k])))
		k_manpower[k] = clampi(k_manpower[k] + int(round(k_mp_d[k])), 0, k_prov_count[k] * 700)
		k_legacy_pts[k] += 1.2 + (gross * k_budget_research[k]) * 0.05 + float(k_prov_count[k]) * 0.04
		k_diplo_pts[k] = minf(100.0, k_diplo_pts[k] + 1.5)

		# Hết lương / hết vàng làm sụt sĩ khí đạo quân thật!
		if k_food[k] <= 0 or k_gold[k] <= 0:
			for a in armies:
				if int(a["owner"]) == k:
					a["morale"] = maxf(15.0, float(a["morale"]) - 12.0)

		if k == player_kingdom_idx:
			_check_missions()
			if not (observer_mode or (evt_sys and evt_sys.observer_mode)):
				continue

		# Tiered AI 3 hạng dùng CHUNG hệ thống Đạo quân, Công trình & Ngoại giao!
		var is_t1: bool = (k_prov_count[k] >= 52) or is_at_war(player_kingdom_idx, k) or (k in k_adj_kingdoms[player_kingdom_idx])
		var is_t2 := (int(kingdoms[k]["continent"]) == player_cont) and ((k + turn) % 2 == 0)
		var is_t3 := ((k + turn) % 4 == 0)
		if not (is_t1 or is_t2 or is_t3):
			continue
		_run_ai_month(k, is_t1)

	if econ_sys:
		econ_sys.step_month(self)
	if court_pol_sys:
		court_pol_sys.monthly_tick(self)
		if month in [3, 6, 9, 12]:
			court_pol_sys.generate_seasonal_petitions(self)
	if grand_dip_sys:
		grand_dip_sys.monthly_tick(self)
	if naval_tech_sys:
		naval_tech_sys.monthly_tick(self)
	if infra_sys:
		infra_sys.monthly_tick(self)
	if pol_sys:
		pol_sys.step_month(self)
	if prov_sys:
		prov_sys.monthly_tick(self)
	if law_sys:
		law_sys.monthly_tick(self)
	if nar_sys:
		nar_sys.monthly_tick(self, true)
	if gov_sys:
		gov_sys.monthly_tick(self)
	if cmd_sys:
		cmd_sys.monthly_tick(self)

	turn += 1
	state_updated.emit()

func _run_ai_month(k: int, is_t1: bool) -> void:
	# 1. Điều chỉnh thuế & xây dựng công trình thật
	k_tax_level[k] = 2 if k_gold[k] < 140 else (0 if k_gold[k] > 1100 else 1)
	if k_gold[k] > 320 and rng.randf() < 0.35:
		var cap := int(kingdoms[k]["capital_idx"])
		build_in_province(cap, "market" if k_gold[k] < 600 else "farm", k)

	# 2. Tuyển quân thật qua recruit_regiment()
	if k_gold[k] > 260 and k_manpower[k] > 220 and k_soldiers[k] < k_prov_count[k] * 55:
		var cap := int(kingdoms[k]["capital_idx"])
		var ukeys := ["inf", "inf", "arc", "cav", "siege"]
		recruit_regiment(k, cap, ukeys[rng.randi() % ukeys.size()], 1)

	# 3. Nếu đang chiến tranh -> kiểm tra cầu hòa khi thua nặng
	var enemies := get_war_enemies(k)
	if not enemies.is_empty():
		for ek in enemies:
			var ws := get_war_score(ek, k) # Điểm của đối thủ trước AI
			if ws >= 42.0:
				var occ_list := get_occupied_provinces(ek, k)
				if ek == player_kingdom_idx:
					peace_offer_received.emit({"from_k": k, "war_score": ws, "occupied_pids": occ_list})
				else:
					sign_peace_treaty(ek, k, occ_list.slice(0, mini(4, occ_list.size())), false, mini(200, k_gold[k] / 2))
				break
		return

	# 4. Tìm láng giềng yếu hơn qua Border Cache thật để tuyên chiến!
	var adjs: PackedInt32Array = k_adj_kingdoms[k]
	if adjs.is_empty() or k_soldiers[k] < 650:
		return
	if rng.randf() < (0.06 if is_t1 else 0.02):
		var target_k := adjs[rng.randi() % adjs.size()]
		if target_k != k and k_prov_count[target_k] > 1 and not has_truce(k, target_k):
			var d := get_diplo(k, target_k)
			if String(d["status"]) == "NEUTRAL" and not bool(d.get("non_agg", false)):
				if k_soldiers[k] > int(float(k_soldiers[target_k]) * 1.15):
					declare_war(k, target_k)

func _step_season() -> void:
	_event_cooldown = maxi(0, _event_cooldown - 1)
	if _event_cooldown <= 0 and rng.randf() < 0.65:
		_event_cooldown = 1
		if evt_sys:
			evt_sys.step_season(self)
		else:
			_trigger_contextual_royal_event()

func _step_year() -> void:
	if dyn_sys:
		dyn_sys.step_year(self)
	if bloc_sys:
		bloc_sys.yearly_tick(self)
	if hist_sys:
		hist_sys.evaluate_victory_progress(self, player_kingdom_idx)
	if rel_sys:
		rel_sys.yearly_tick()
	if exp_sys:
		exp_sys.step_year(self)
	if evt_sys:
		evt_sys.record_yearly_snapshot(self)
	var top := get_top_great_powers(1)
	if not top.is_empty():
		_log("Năm %d bắt đầu! Top 1 Cường quốc: %s (%d nhân vật sống toàn cầu)." % [year, kingdoms[int(top[0]["idx"])]["title"], dyn_sys.alive_count if dyn_sys else 0])

# ==============================================================================
# DIPLOMACY ENGINE & PEACE CONFERENCE (WARSCORE SHOP)
# ==============================================================================
func _dkey(a: int, b: int) -> String:
	return ("%d__%d" % [a, b]) if a < b else ("%d__%d" % [b, a])

func _key_has(key: String, kid: int) -> bool:
	var parts := key.split("__")
	return parts.size() == 2 and (int(parts[0]) == kid or int(parts[1]) == kid)

func get_diplo(a: int, b: int) -> Dictionary:
	if a == b:
		return {"rel": 100, "status": "SELF", "trade": false, "non_agg": false, "def_pact": false, "access": false, "truce_until": 0, "ws_low": 0.0}
	return sparse_diplomacy.get(_dkey(a, b), {"rel": 0, "status": "NEUTRAL", "trade": false, "non_agg": false, "def_pact": false, "access": false, "truce_until": 0, "ws_low": 0.0})

func _save_diplo(a: int, b: int, d: Dictionary) -> void:
	if a == b:
		return
	sparse_diplomacy[_dkey(a, b)] = d

func is_at_war(a: int, b: int) -> bool:
	return a != b and String(get_diplo(a, b)["status"]) == "WAR"

func has_truce(a: int, b: int) -> bool:
	return turn < int(get_diplo(a, b).get("truce_until", 0))

func get_war_enemies(kid: int) -> Array[int]:
	var out: Array[int] = []
	for key in sparse_diplomacy.keys():
		var d: Dictionary = sparse_diplomacy[key]
		if String(d["status"]) != "WAR":
			continue
		var parts: PackedStringArray = String(key).split("__")
		var a := int(parts[0])
		var b := int(parts[1])
		if a == kid:
			out.append(b)
		elif b == kid:
			out.append(a)
	return out

func get_occupied_provinces(occupier_k: int, victim_k: int) -> Array[int]:
	var out: Array[int] = []
	for pid in range(1, province_count + 1):
		if prov_owner[pid] == victim_k and prov_occupied_by[pid] == occupier_k:
			out.append(pid)
	return out

func _add_war_battle_score(win_k: int, lose_k: int, pts: float) -> void:
	var d := get_diplo(win_k, lose_k).duplicate()
	var sign_dir := 1.0 if win_k < lose_k else -1.0
	d["ws_low"] = clampf(float(d.get("ws_low", 0.0)) + pts * sign_dir, -100.0, 100.0)
	_save_diplo(win_k, lose_k, d)

func get_war_score(k_perspective: int, enemy_k: int) -> float:
	var d := get_diplo(k_perspective, enemy_k)
	var base := float(d.get("ws_low", 0.0)) * (1.0 if k_perspective < enemy_k else -1.0)
	var my_occ := get_occupied_provinces(k_perspective, enemy_k).size()
	var en_occ := get_occupied_provinces(enemy_k, k_perspective).size()
	return clampf(base + float(my_occ) * 8.0 - float(en_occ) * 8.0, -100.0, 100.0)

func set_diplo(a: int, b: int, rel: int, status: String) -> void:
	var d := get_diplo(a, b).duplicate()
	d["rel"] = clampi(rel, -100, 100)
	d["status"] = status
	_save_diplo(a, b, d)

func declare_war(a: int, b: int, trigger_allies: bool = true) -> String:
	if a == b:
		return "Không thể tự tuyên chiến."
	if has_truce(a, b):
		return "Đang trong thời gian Đình chiến!"
	var d := get_diplo(a, b).duplicate()
	d["rel"] = -85
	d["status"] = "WAR"
	d["trade"] = false
	d["non_agg"] = false
	d["ws_low"] = 0.0
	_save_diplo(a, b, d)
	_log("CHIẾN TRANH: %s tuyên chiến với %s!" % [kingdoms[a]["title"], kingdoms[b]["title"]])
	if a == player_kingdom_idx or b == player_kingdom_idx:
		push_war_feed("Chiến tranh: %s – %s" % [kingdoms[a]["name"], kingdoms[b]["name"]], int(kingdoms[b if a == player_kingdom_idx else a]["capital_idx"]), "WAR")
		war_banner_triggered.emit("CHIẾN TRANH: %s – %s" % [String(kingdoms[a]["name"]).to_upper(), String(kingdoms[b]["name"]).to_upper()], "%s đã tuyên chiến với %s!" % [kingdoms[a]["title"], kingdoms[b]["title"]], "WAR")

	# v3.8: Đồng minh Phòng thủ & Khối Liên minh Tự động Tham chiến bảo vệ bên bị tấn công!
	var joined_allies: Array[String] = []
	if trigger_allies:
		var def_allies: Array[int] = []
		for key in sparse_diplomacy.keys():
			if not _key_has(key, b):
				continue
			var ad: Dictionary = sparse_diplomacy[key]
			if String(ad.get("status", "")) == "ALLIANCE" or bool(ad.get("def_pact", false)):
				var parts := String(key).split("__")
				if parts.size() == 2:
					var other := int(parts[0]) if int(parts[1]) == b else int(parts[1])
					if other != a and other != b and k_prov_count[other] > 0 and not is_at_war(other, a) and not (other in def_allies):
						def_allies.append(other)
		if bloc_sys:
			for bl in bloc_sys.power_blocs:
				if String(bl.get("type", "")) == "DEFENSE" and (b in (bl["members"] as Array)):
					for m_k in bl["members"]:
						var mk := int(m_k)
						if mk != a and mk != b and k_prov_count[mk] > 0 and not is_at_war(mk, a) and not (mk in def_allies):
							def_allies.append(mk)
		for ak in def_allies:
			declare_war(ak, a, false)
			joined_allies.append(String(kingdoms[ak]["name"]))
		if not joined_allies.is_empty():
			var j_str := ", ".join(joined_allies)
			_log("LIÊN MINH PHÒNG THỦ: %s tham chiến bảo vệ %s!" % [j_str, kingdoms[b]["name"]])
			if a == player_kingdom_idx or b == player_kingdom_idx:
				push_war_feed("Liên minh tham chiến: %s!" % j_str, int(kingdoms[b]["capital_idx"]), "WAR")

	if grand_dip_sys:
		grand_dip_sys.war_start_turn[_dkey(a, b)] = turn
		if trigger_allies and a < grand_dip_sys.k_ae.size():
			grand_dip_sys.k_ae[a] = minf(100.0, grand_dip_sys.k_ae[a] + 8.0)

	lut_dirty.emit()
	state_updated.emit()
	if not joined_allies.is_empty():
		return "Đã tuyên chiến với %s! (Đồng minh tham chiến: %s)" % [kingdoms[b]["title"], ", ".join(joined_allies)]
	return "Đã tuyên chiến với %s!" % kingdoms[b]["title"]

func call_ally_to_war(caller_k: int, ally_k: int, enemy_k: int) -> Dictionary:
	if caller_k == ally_k or ally_k == enemy_k or caller_k == enemy_k:
		return {"ok": false, "msg": "Mục tiêu gọi đồng minh không hợp lệ."}
	if not is_at_war(caller_k, enemy_k):
		return {"ok": false, "msg": "Bạn hiện không có chiến tranh với %s." % kingdoms[enemy_k]["name"]}
	var d := get_diplo(caller_k, ally_k)
	if String(d.get("status", "")) != "ALLIANCE":
		return {"ok": false, "msg": "%s chưa ký Liên minh với bạn." % kingdoms[ally_k]["title"]}
	if is_at_war(ally_k, enemy_k):
		return {"ok": false, "msg": "%s đã tham chiến chống %s rồi!" % [kingdoms[ally_k]["name"], kingdoms[enemy_k]["name"]]}
	if int(d.get("rel", 0)) < 15:
		return {"ok": false, "msg": "%s từ chối tham chiến vì quan hệ quá thấp (%d < 15)." % [kingdoms[ally_k]["name"], int(d.get("rel", 0))]}
	declare_war(ally_k, enemy_k, false)
	_log("GỌI ĐỒNG MINH: %s hưởng ứng lời kêu gọi của %s, tuyên chiến %s!" % [kingdoms[ally_k]["name"], kingdoms[caller_k]["name"], kingdoms[enemy_k]["name"]])
	if caller_k == player_kingdom_idx:
		push_war_feed("Đồng minh %s tham chiến chống %s!" % [kingdoms[ally_k]["name"], kingdoms[enemy_k]["name"]], int(kingdoms[ally_k]["capital_idx"]), "WIN")
	return {"ok": true, "msg": "%s đã chấp nhận lời kêu gọi và tuyên chiến với %s!" % [kingdoms[ally_k]["title"], kingdoms[enemy_k]["title"]]}

func diplo_action(a: int, b: int, action_id: String) -> String:
	if a == b:
		return "Không hợp lệ."
	var d := get_diplo(a, b).duplicate()
	var rel := int(d["rel"])
	match action_id:
		"improve":
			if grand_dip_sys:
				var cd := grand_dip_sys.is_on_cooldown(self, a, b, "improve")
				if cd > 0:
					return "Sứ giả vừa đi thăm %s — chờ %d tháng nữa!" % [kingdoms[b]["name"], cd]
				if k_diplo_pts[a] < 8.0 or k_gold[a] < 25:
					return "Cần 8 Điểm Ngoại giao & 25 Vàng để cử sứ bộ Cải thiện quan hệ."
				k_diplo_pts[a] -= 8.0; k_gold[a] -= 25
				grand_dip_sys.set_cooldown(self, a, b, "improve", 6)
				grand_dip_sys.add_trust(a, b, 5.0)
			d["rel"] = mini(100, rel + 12)
			_save_diplo(a, b, d)
			state_updated.emit()
			return "Cử sứ bộ cải thiện quan hệ với %s (+12 Quan hệ, +5 Tin cậy · Hồi chiêu 6 th)." % kingdoms[b]["name"]
		"insult":
			if grand_dip_sys:
				var cd := grand_dip_sys.is_on_cooldown(self, a, b, "insult")
				if cd > 0:
					return "Cần chờ %d tháng nữa mới có thể gửi công hàm Phỉ báng tiếp." % cd
				if k_diplo_pts[a] < 5.0:
					return "Cần 5 Điểm Ngoại giao để gửi công hàm Phỉ báng."
				k_diplo_pts[a] -= 5.0
				grand_dip_sys.set_cooldown(self, a, b, "insult", 6)
				var rivs: Array = grand_dip_sys.k_rivals.get(a, [])
				if b in rivs:
					k_legacy_pts[a] += 8.0
			d["rel"] = maxi(-100, rel - 25)
			_save_diplo(a, b, d)
			state_updated.emit()
			return "Đã gửi lời phỉ báng tới %s (-25 quan hệ · Hồi chiêu 6 th)." % kingdoms[b]["name"]
		"gift":
			if k_gold[a] < 100:
				return "Cần 100 Vàng để tặng quà ngoại giao."
			k_gold[a] -= 100
			k_gold[b] += 100
			d["rel"] = mini(100, rel + 25)
			_save_diplo(a, b, d)
			state_updated.emit()
			return "Đã tặng 100 Vàng cho %s (+25 quan hệ)." % kingdoms[b]["name"]
		"trade":
			if String(d["status"]) == "WAR" or rel < -10:
				return "%s từ chối Hiệp ước Thương mại (cần quan hệ ≥ -10)." % kingdoms[b]["name"]
			d["trade"] = true
			d["rel"] = mini(100, rel + 10)
			_save_diplo(a, b, d)
			state_updated.emit()
			return "Đã ký Hiệp ước Thương mại (+12%% thu thương mại)!"
		"non_agg":
			if String(d["status"]) == "WAR" or rel < 0:
				return "%s từ chối Hiệp ước Không xâm phạm (cần quan hệ ≥ 0)." % kingdoms[b]["name"]
			d["non_agg"] = true
			_save_diplo(a, b, d)
			state_updated.emit()
			return "Đã ký Hiệp ước Không xâm phạm với %s!" % kingdoms[b]["name"]
		"def_pact":
			if String(d["status"]) == "WAR" or rel < 15:
				return "%s từ chối Hiệp ước Phòng thủ (cần quan hệ ≥ 15)." % kingdoms[b]["name"]
			d["def_pact"] = true
			_save_diplo(a, b, d)
			state_updated.emit()
			return "Đã ký Hiệp ước Phòng thủ với %s!" % kingdoms[b]["name"]
		"access":
			if String(d["status"]) == "WAR":
				return "Không thể xin qua đường khi đang chiến tranh."
			d["access"] = true
			_save_diplo(a, b, d)
			state_updated.emit()
			return "%s đã cấp Quyền Hành Quân Qua Lãnh Thổ!" % kingdoms[b]["name"]
		"alliance":
			if String(d["status"]) == "WAR":
				return "Không thể lập Liên minh khi đang chiến tranh."
			if grand_dip_sys:
				var ev := grand_dip_sys.evaluate_alliance_acceptance(self, a, b)
				if not bool(ev["accept"]):
					var r_txt := ", ".join((ev["reasons"] as Array).slice(0, 3))
					return "%s TỪ CHỐI Liên minh (Điểm %+d < +10): %s" % [kingdoms[b]["name"], int(ev["score"]), r_txt]
			elif rel < 25:
				return "%s yêu cầu quan hệ ≥ +25 để lập Liên minh (hiện: %+d)." % [kingdoms[b]["name"], rel]
			d["status"] = "ALLIANCE"
			d["rel"] = mini(100, rel + 15)
			_save_diplo(a, b, d)
			if grand_dip_sys:
				grand_dip_sys.add_trust(a, b, 10.0)
			_log("LIÊN MINH: %s kết đồng minh với %s." % [kingdoms[a]["title"], kingdoms[b]["title"]])
			lut_dirty.emit()
			state_updated.emit()
			return "Đã lập Liên Minh chính thức với %s (+10 Độ Tin Cậy)!" % kingdoms[b]["title"]
		"spy":
			if grand_dip_sys:
				return String(grand_dip_sys.build_spy_network(self, a, b)["msg"])
			if k_gold[a] < 80:
				return "Cần 80 Vàng để cài gián điệp kích động bất ổn."
			k_gold[a] -= 80
			var cap := int(kingdoms[b]["capital_idx"])
			prov_unrest[cap] = minf(100.0, prov_unrest[cap] + 22.0)
			d["rel"] = maxi(-100, rel - 20)
			_save_diplo(a, b, d)
			state_updated.emit()
			return "Gián điệp đã kích động +22%% bất ổn tại Thủ đô %s!" % kingdoms[b]["name"]
	return ""

func propose_alliance(a: int, b: int) -> void:
	set_diplo(a, b, 65, "ALLIANCE")
	lut_dirty.emit()
	state_updated.emit()

func sign_peace_treaty(winner_k: int, loser_k: int, demanded_pids: Array, vassalize: bool, demand_gold: int) -> Dictionary:
	if not is_at_war(winner_k, loser_k):
		return {"ok": false, "msg": "Hai nước không ở trạng thái chiến tranh."}
	var ws := get_war_score(winner_k, loser_k)
	var cost := float(demanded_pids.size()) * 7.0 + (45.0 if vassalize else 0.0) + float(demand_gold) * 0.05
	if cost > maxf(15.0, ws + 12.0) and demanded_pids.size() > 0:
		return {"ok": false, "msg": "%s từ chối! Chi phí yêu cầu (%.0f) vượt quá Warscore (%.0f)." % [kingdoms[loser_k]["name"], cost, ws]}

	var annexed := 0
	for p_raw in demanded_pids:
		var pid := int(p_raw)
		if pid > 0 and pid <= province_count and prov_owner[pid] == loser_k and k_prov_count[loser_k] > 1:
			prov_owner[pid] = winner_k
			prov_occupied_by[pid] = -1
			prov_flags[pid] = 0
			k_prov_count[winner_k] += 1
			k_prov_count[loser_k] -= 1
			annexed += 1

	# Xóa toàn bộ trạng thái chiếm đóng còn lại giữa 2 nước
	for pid in range(1, province_count + 1):
		if (prov_owner[pid] == loser_k and prov_occupied_by[pid] == winner_k) or (prov_owner[pid] == winner_k and prov_occupied_by[pid] == loser_k):
			prov_occupied_by[pid] = -1
			prov_siege_pct[pid] = 0.0
			prov_flags[pid] = 0

	if vassalize and k_prov_count[loser_k] > 0:
		k_vassal_of[loser_k] = winner_k
	var paid := mini(demand_gold, k_gold[loser_k])
	k_gold[loser_k] -= paid
	k_gold[winner_k] += paid

	var d := get_diplo(winner_k, loser_k).duplicate()
	d["status"] = "NEUTRAL"
	d["rel"] = maxi(-60, int(d["rel"]) + 20)
	d["truce_until"] = turn + 36 # Đình chiến 3 năm
	d["ws_low"] = 0.0
	_save_diplo(winner_k, loser_k, d)

	rebuild_border_cache()
	if winner_k == player_kingdom_idx or loser_k == player_kingdom_idx:
		_advance_mission("m_peace", 1)
	_log("HÒA ƯỚC: %s & %s đình chiến 3 năm (Sáp nhập %d tỉnh%s, +%d Vàng)." % [
		kingdoms[winner_k]["name"], kingdoms[loser_k]["name"], annexed,
		", Chư hầu hóa" if vassalize else "", paid
	])
	lut_dirty.emit()
	state_updated.emit()
	return {"ok": true, "msg": "Ký Hòa ước thành công! Sáp nhập %d tỉnh, nhận +%d Vàng." % [annexed, paid]}

# v3.6: HÒA ƯỚC AI TỰ ĐỘNG — THẾ GIỚI TIẾN HÓA HỮU CƠ QUA HÀNG CHỤC NĂM KHÔNG BỊ TREO CHIẾN TRANH
func resolve_organic_ai_peace_treaties() -> int:
	var settled := 0
	var keys := sparse_diplomacy.keys()
	for key in keys:
		var d: Dictionary = sparse_diplomacy[key]
		if String(d.get("status", "NEUTRAL")) != "WAR":
			continue
		var parts := String(key).split("__")
		if parts.size() != 2:
			continue
		var ka := int(parts[0])
		var kb := int(parts[1])
		if ka == player_kingdom_idx or kb == player_kingdom_idx:
			continue
		var ws_a := get_war_score(ka, kb)
		if absf(ws_a) < 35.0:
			continue
		var win_k := ka if ws_a >= 0.0 else kb
		var lose_k := kb if ws_a >= 0.0 else ka
		var occ := get_occupied_provinces(win_k, lose_k)
		var take: Array = []
		for i in range(mini(3, occ.size())):
			take.append(occ[i])
		var res := sign_peace_treaty(win_k, lose_k, take, false, 60)
		if bool(res.get("ok", false)):
			settled += 1
			if hist_sys:
				hist_sys.record_history(self, "WAR", win_k, -1, "Hòa ước %s – %s" % [kingdoms[win_k]["name"], kingdoms[lose_k]["name"]], "Sáp nhập %d tỉnh sau chiến tranh." % take.size())
			if settled >= 6:
				break
	return settled

# ==============================================================================
# CONTEXTUAL ROYAL EVENTS (NHÂN QUẢ THẬT)
# ==============================================================================
func _trigger_contextual_royal_event() -> void:
	var pk := player_kingdom_idx
	var enemies := get_war_enemies(pk)
	var pool := []
	if k_food[pk] < 250 or season_idx == 3:
		pool.append({
			"id": "evt_winter_famine", "title": "Mùa Đông Khắc Nghiệt & Thiếu Lương",
			"image": "res://assets/events/event_winter_famine.jpg",
			"desc": "Sương giá kéo dài làm cạn kiệt kho thóc vùng biên. Dân chúng cầu xin triều đình mở kho cứu tế.",
			"options": [
				{"label": "Chi 120 Vàng mua lương cứu tế (+320 Lương, -8% Bất ổn)", "gold": -120, "food": 320, "unrest": -8.0},
				{"label": "Giữ nguyên ngân khố (+6% Bất ổn toàn quốc)", "gold": 0, "food": 0, "unrest": 6.0},
			]
		})
	if not enemies.is_empty():
		pool.append({
			"id": "evt_war_council", "title": "Hội Đồng Chiến Tranh Hoàng Gia",
			"image": "res://assets/events/event_royal_council.jpg",
			"desc": "Các tướng lĩnh đề xuất huy động quý tộc đóng góp chiến phí và tân binh cho mặt trận phía trước.",
			"options": [
				{"label": "Động viên Quý tộc (+350 Nhân lực, +150 Sắt, tốn 90 Vàng)", "gold": -90, "iron": 150, "mp": 350},
				{"label": "Thu thuế chiến tranh (+240 Vàng, +5% Bất ổn)", "gold": 240, "unrest": 5.0},
			]
		})
	pool.append({
		"id": "evt_merchant_guild", "title": "Hiến Chương Hội Thương Nhân",
		"image": "res://assets/events/event_royal_council.jpg",
		"desc": "Thương đoàn lớn xin đặc quyền giao thương tại kinh đô và hứa chia lợi nhuận cùng hoàng gia.",
		"options": [
			{"label": "Cấp Hiến chương (+220 Vàng, +12 Di Sản)", "gold": 220, "legacy": 12.0},
			{"label": "Đầu tư vào Kho Vũ Khí (+120 Sắt, +250 Nhân lực)", "iron": 120, "mp": 250},
		]
	})
	if pool.is_empty():
		return
	_event_cooldown = 2
	royal_event_triggered.emit(pool[rng.randi() % pool.size()])

func resolve_royal_event(opt: Dictionary) -> String:
	var pk := player_kingdom_idx
	k_gold[pk] = maxi(0, k_gold[pk] + int(opt.get("gold", 0)))
	k_food[pk] = maxi(0, k_food[pk] + int(opt.get("food", 0)))
	k_iron[pk] = maxi(0, k_iron[pk] + int(opt.get("iron", 0)))
	k_manpower[pk] = maxi(0, k_manpower[pk] + int(opt.get("mp", 0)))
	k_legacy_pts[pk] = maxf(0.0, k_legacy_pts[pk] + float(opt.get("legacy", 0.0)))
	var du := float(opt.get("unrest", 0.0))
	if absf(du) > 0.01:
		for pid in range(1, province_count + 1):
			if prov_owner[pid] == pk:
				prov_unrest[pid] = clampf(prov_unrest[pid] + du, 0.0, 100.0)
	if opt.has("ultimatum_appease") and pol_sys:
		var fi := int(opt["ultimatum_appease"])
		var loy: Array = pol_sys.k_faction_loy[pk]
		loy[fi] = minf(100.0, float(loy[fi]) + 22.0)
		pol_sys.k_faction_loy[pk] = loy
		pol_sys.k_legitimacy[pk] = maxf(0.0, pol_sys.k_legitimacy[pk] - 10.0)
		k_tax_level[pk] = maxi(0, k_tax_level[pk] - 1)
	if opt.has("ultimatum_rebel") and pol_sys:
		var fi := int(opt["ultimatum_rebel"])
		pol_sys.spawn_civil_war_rebel(self, pk, fi)
	state_updated.emit()
	return "Đã ban hành quyết định hoàng gia!"

# ==============================================================================
# A* PATHFINDING (TRẢ MẢNG ĐƯỜNG ĐI THẬT CHO ĐẠO QUÂN)
# ==============================================================================
func find_path_array(start_pid: int, goal_pid: int, max_expansions: int = 2000) -> PackedInt32Array:
	if start_pid <= 0 or goal_pid <= 0 or start_pid > province_count or goal_pid > province_count:
		return PackedInt32Array()
	if start_pid == goal_pid:
		return PackedInt32Array([start_pid])

	var gx := prov_cx[goal_pid]
	var gy := prov_cy[goal_pid]
	var open_ids: Array[int] = [start_pid]
	var g_cost: Dictionary = {start_pid: 0.0}
	var f_cost: Dictionary = {start_pid: Vector2(prov_cx[start_pid], prov_cy[start_pid]).distance_to(Vector2(gx, gy)) * 0.05}
	var came_from: Dictionary = {}
	var closed: Dictionary = {}
	var expanded := 0

	while not open_ids.is_empty() and expanded < max_expansions:
		expanded += 1
		var best_i := 0
		var best_f: float = float(f_cost.get(open_ids[0], 1e18))
		for i in range(1, open_ids.size()):
			var cf: float = float(f_cost.get(open_ids[i], 1e18))
			if cf < best_f:
				best_f = cf
				best_i = i
		var cur := open_ids[best_i]
		open_ids.remove_at(best_i)
		if cur == goal_pid:
			var rev: Array[int] = [cur]
			var p := cur
			while came_from.has(p):
				p = int(came_from[p])
				rev.append(p)
			rev.reverse()
			var out := PackedInt32Array()
			for id_v in rev:
				out.append(id_v)
			return out

		closed[cur] = true
		var cur_g: float = float(g_cost[cur])
		for nb in prov_neighbors[cur]:
			if closed.has(nb):
				continue
			var ng := cur_g + (1.6 if prov_terrain[nb] == 2 else 1.0)
			if ng < float(g_cost.get(nb, 1e18)):
				came_from[nb] = cur
				g_cost[nb] = ng
				f_cost[nb] = ng + Vector2(prov_cx[nb], prov_cy[nb]).distance_to(Vector2(gx, gy)) * 0.05
				if not (nb in open_ids):
					open_ids.append(nb)
		for sb in prov_sea[cur]:
			if closed.has(sb):
				continue
			var ng := cur_g + 2.5
			if ng < float(g_cost.get(sb, 1e18)):
				came_from[sb] = cur
				g_cost[sb] = ng
				f_cost[sb] = ng + Vector2(prov_cx[sb], prov_cy[sb]).distance_to(Vector2(gx, gy)) * 0.05
				if not (sb in open_ids):
					open_ids.append(sb)
	return PackedInt32Array()

func find_path_fast(start_pid: int, goal_pid: int, max_expansions: int = 2500) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var arr := find_path_array(start_pid, goal_pid, max_expansions)
	return {"ok": arr.size() > 0, "hops": arr.size(), "ms": float(Time.get_ticks_usec() - t0) / 1000.0}

func set_player_tax(lvl: int) -> void:
	k_tax_level[player_kingdom_idx] = clampi(lvl, 0, 3)
	state_updated.emit()

func get_top_great_powers(limit: int = 20) -> Array:
	var list := []
	for k in range(kingdom_count):
		if k_prov_count[k] <= 0:
			continue
		var score := k_prov_count[k] * 100 + int(k_soldiers[k] * 0.30) + int(k_gold[k] * 0.12) + k_tech_level[k] * 150
		list.append({"idx": k, "score": score, "provs": k_prov_count[k], "soldiers": k_soldiers[k], "gold": k_gold[k]})
	list.sort_custom(func(a, b): return int(a["score"]) > int(b["score"]))
	return list.slice(0, mini(limit, list.size()))

func search_world(query: String, limit: int = 18) -> Array:
	var q := query.strip_edges().to_lower()
	if q == "":
		return []
	var out := []
	for k in kingdoms:
		if String(k["name"]).to_lower().contains(q) or String(k["title"]).to_lower().contains(q):
			var cap := int(k["capital_idx"])
			out.append({"label": "%s (%d tỉnh)" % [k["title"], k_prov_count[int(k["idx"])]], "pid": cap})
			if out.size() >= limit:
				return out
	if q.is_valid_int():
		var pid := int(q)
		if pid >= 1 and pid <= province_count:
			out.append({"label": "%s (%s)" % [get_province_name(pid), kingdoms[prov_owner[pid]]["name"]], "pid": pid})
	elif q.length() >= 2:
		for pid in range(1, province_count + 1):
			if get_province_name(pid).to_lower().contains(q):
				out.append({"label": "%s (%s)" % [get_province_name(pid), kingdoms[prov_owner[pid]]["name"]], "pid": pid})
				if out.size() >= limit:
					return out
	return out

# ==============================================================================
# SAVE/LOAD ZSTD v2 + AUTO MIGRATION (v1 -> v2)
# ==============================================================================
func save_delta_compressed(slot_name: String = "mega_autosave") -> Dictionary:
	var t0 := Time.get_ticks_usec()
	DirAccess.make_dir_recursive_absolute("user://saves")
	var path := "user://saves/%s.7ksave" % slot_name
	var f := FileAccess.open_compressed(path, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if not f:
		return {"ok": false, "error": "Không thể mở file lưu nén."}
	var payload := {
		"v": SAVE_SCHEMA_VERSION, "day": day, "month": month, "year": year, "turn": turn, "season_idx": season_idx,
		"player_kingdom_idx": player_kingdom_idx, "observer_mode": observer_mode,
		"prov_owner": prov_owner, "prov_occupied_by": prov_occupied_by, "prov_siege_pct": prov_siege_pct,
		"prov_pop": prov_pop, "prov_prosperity": prov_prosperity, "prov_unrest": prov_unrest,
		"prov_fort": prov_fort, "prov_farm": prov_farm, "prov_market": prov_market, "prov_flags": prov_flags,
		"k_gold": k_gold, "k_food": k_food, "k_iron": k_iron, "k_manpower": k_manpower,
		"k_soldiers": k_soldiers, "k_prov_count": k_prov_count, "k_tax_level": k_tax_level,
		"k_budget_goods": k_budget_goods, "k_budget_research": k_budget_research,
		"k_legacy_pts": k_legacy_pts, "k_tech_level": k_tech_level, "k_vassal_of": k_vassal_of,
		"armies": armies, "active_battles": active_battles, "next_army_id": _next_army_id,
		"sparse_diplomacy": sparse_diplomacy, "chronicle": chronicle,
		"active_missions": active_missions, "completed_missions": completed_missions,
		"kingdom_count": kingdom_count, "kingdoms": kingdoms,
		"pol_state": pol_sys.export_state() if pol_sys else {},
		"econ_state": econ_sys.export_state() if econ_sys else {},
		"dyn_state": dyn_sys.export_state() if dyn_sys else {},
		"evt_state": evt_sys.export_state() if evt_sys else {},
		"exp_state": exp_sys.export_state() if exp_sys else {},
		"prov_state": prov_sys.export_state() if prov_sys else {},
		"mil_state": mil_sys.export_state() if mil_sys else {},
		"infra_state": infra_sys.export_state() if infra_sys else {},
		"law_state": law_sys.export_state() if law_sys else {},
		"bloc_state": bloc_sys.export_state() if bloc_sys else {},
		"hist_state": hist_sys.export_state() if hist_sys else {},
		"rel_state": rel_sys.export_state() if rel_sys else {},
		"nar_state": nar_sys.export_state() if nar_sys else {},
		"gov_state": gov_sys.export_state() if gov_sys else {},
		"cmd_state": cmd_sys.export_state() if cmd_sys else {},
		"merit_state": merit_sys.export_state() if merit_sys else {},
		"court_pol_state": court_pol_sys.export_state() if court_pol_sys else {},
		"grand_dip_state": grand_dip_sys.export_state() if grand_dip_sys else {},
		"naval_tech_state": naval_tech_sys.export_state() if naval_tech_sys else {},
		"k_legacies": k_legacies,
		"mission_tree": mission_tree,
		"prov_names": prov_names,
		"prov_garrison": prov_garrison,
		"k_guard_army_id": k_guard_army_id,
		"meta_kingdom": String(kingdoms[player_kingdom_idx]["title"]),
		"meta_date": get_date_string(),
		"meta_provs": k_prov_count[player_kingdom_idx],
		"meta_gold": k_gold[player_kingdom_idx],
	}
	f.store_var(payload)
	f.close()
	var size_kb := float(FileAccess.get_file_as_bytes(path).size()) / 1024.0
	return {"ok": true, "kb": snappedf(size_kb, 0.1), "ms": snappedf(float(Time.get_ticks_usec() - t0) / 1000.0, 0.1)}

func get_save_slot_meta(slot_name: String) -> Dictionary:
	var path := "user://saves/%s.7ksave" % slot_name
	if not FileAccess.file_exists(path):
		return {"slot": slot_name, "exists": false}
	var f := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if not f:
		return {"slot": slot_name, "exists": false}
	var payload = f.get_var()
	f.close()
	if typeof(payload) != TYPE_DICTIONARY:
		return {"slot": slot_name, "exists": false}
	var pki := int(payload.get("player_kingdom_idx", 0))
	var size_kb := snappedf(float(FileAccess.get_file_as_bytes(path).size()) / 1024.0, 0.1)
	return {
		"slot": slot_name, "exists": true, "kb": size_kb,
		"kingdom": String(payload.get("meta_kingdom", "Vương Quốc #%d" % pki)),
		"date": String(payload.get("meta_date", "Năm %d" % int(payload.get("year", 1000)))),
		"provs": int(payload.get("meta_provs", 0)),
		"gold": int(payload.get("meta_gold", 0)),
	}

func list_save_slots() -> Array:
	var out: Array = []
	for s in ["mega_autosave", "slot_1", "slot_2", "slot_3"]:
		out.append(get_save_slot_meta(s))
	return out

func load_delta_compressed(slot_name: String = "mega_autosave") -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var path := "user://saves/%s.7ksave" % slot_name
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "Chưa có bản lưu %s." % slot_name}
	var f := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if not f:
		return {"ok": false, "error": "Lỗi giải nén bản lưu."}
	var payload = f.get_var()
	f.close()
	if typeof(payload) != TYPE_DICTIONARY:
		return {"ok": false, "error": "Định dạng bản lưu không hợp lệ."}
	var ver := int(payload.get("v", 0))
	if ver < 1 or ver > SAVE_SCHEMA_VERSION:
		return {"ok": false, "error": "Phiên bản save v%d không được hỗ trợ." % ver}

	turn = int(payload["turn"])
	year = int(payload["year"])
	season_idx = int(payload["season_idx"])
	day = int(payload.get("day", 1))
	month = int(payload.get("month", 3))
	player_kingdom_idx = int(payload["player_kingdom_idx"])
	observer_mode = bool(payload.get("observer_mode", false))
	prov_owner = payload["prov_owner"]
	prov_pop = payload["prov_pop"]
	prov_prosperity = payload["prov_prosperity"]
	prov_unrest = payload["prov_unrest"]
	prov_fort = payload["prov_fort"]
	prov_farm = payload["prov_farm"]
	prov_market = payload["prov_market"]
	prov_flags = payload["prov_flags"]
	k_gold = payload["k_gold"]
	k_food = payload["k_food"]
	k_iron = payload["k_iron"]
	k_manpower = payload["k_manpower"]
	k_soldiers = payload["k_soldiers"]
	k_prov_count = payload["k_prov_count"]
	k_tax_level = payload["k_tax_level"]
	sparse_diplomacy = payload["sparse_diplomacy"]
	chronicle = payload["chronicle"]

	if ver >= 2:
		prov_occupied_by = payload["prov_occupied_by"]
		prov_siege_pct = payload["prov_siege_pct"]
		k_budget_goods = payload["k_budget_goods"]
		k_budget_research = payload["k_budget_research"]
		k_legacy_pts = payload["k_legacy_pts"]
		k_tech_level = payload["k_tech_level"]
		k_vassal_of = payload["k_vassal_of"]
		armies = payload["armies"]
		active_battles = payload["active_battles"]
		_next_army_id = int(payload.get("next_army_id", 1000))
		active_missions = payload.get("active_missions", active_missions)
		completed_missions = payload.get("completed_missions", [])
	else:
		# Tự động Migrate v1 -> v2 an toàn!
		prov_occupied_by.fill(-1)
		prov_siege_pct.fill(0.0)
		k_vassal_of.fill(-1)

	if ver >= 3:
		kingdom_count = int(payload.get("kingdom_count", kingdom_count))
		kingdoms = payload.get("kingdoms", kingdoms)
		if pol_sys:
			pol_sys.import_state(payload.get("pol_state", {}), kingdom_count)
		if econ_sys:
			econ_sys.import_state(payload.get("econ_state", {}), kingdom_count)
	if ver >= 4:
		if dyn_sys:
			dyn_sys.import_state(payload.get("dyn_state", {}), self)
		if evt_sys:
			evt_sys.import_state(payload.get("evt_state", {}), self)
	if ver >= 5 and exp_sys:
		exp_sys.import_state(payload.get("exp_state", {}), self)
	if ver >= 6:
		if payload.has("prov_names"):
			prov_names = payload["prov_names"]
		if prov_sys:
			prov_sys.import_state(payload.get("prov_state", {}), self)
		if mil_sys:
			mil_sys.import_state(payload.get("mil_state", {}), self)
	else:
		if prov_sys:
			prov_sys.init_for_world(self)
		if mil_sys:
			mil_sys.init_for_world(self)

	if ver >= 7:
		if infra_sys: infra_sys.import_state(payload.get("infra_state", {}), self)
		if law_sys: law_sys.import_state(payload.get("law_state", {}), self)
		if bloc_sys: bloc_sys.import_state(payload.get("bloc_state", {}), self)
		if hist_sys: hist_sys.import_state(payload.get("hist_state", {}), self)
	else:
		if infra_sys: infra_sys.init_for_world(self)
		if law_sys: law_sys.init_for_world(self)
		if bloc_sys: bloc_sys.init_for_world(self)
		if hist_sys: hist_sys.init_for_world(self)
	if ver >= 8:
		if rel_sys: rel_sys.import_state(payload.get("rel_state", {}), self)
		if nar_sys: nar_sys.import_state(payload.get("nar_state", {}), self)
	else:
		if rel_sys: rel_sys.init_for_world(self)
		if nar_sys: nar_sys.init_for_world(self)
	if ver >= 9:
		if gov_sys: gov_sys.import_state(payload.get("gov_state", {}), self)
		if cmd_sys: cmd_sys.import_state(payload.get("cmd_state", {}), self)
	else:
		if gov_sys: gov_sys.init_for_world(self)
		if cmd_sys: cmd_sys.init_for_world(self)
	if ver >= 12 and merit_sys:
		merit_sys.import_state(payload.get("merit_state", {}), self)
	elif merit_sys:
		merit_sys.init_for_world(self)
	if court_pol_sys:
		court_pol_sys.import_state(payload.get("court_pol_state", {}), self)
	if grand_dip_sys:
		grand_dip_sys.import_state(payload.get("grand_dip_state", {}), self)
	if naval_tech_sys:
		naval_tech_sys.import_state(payload.get("naval_tech_state", {}), self)
	if payload.has("k_legacies"):
		k_legacies = payload["k_legacies"]
	if payload.has("mission_tree") and not (payload["mission_tree"] as Array).is_empty():
		mission_tree = payload["mission_tree"]
		_sync_active_missions()
	if ver >= 13 and payload.has("prov_garrison"):
		prov_garrison = payload["prov_garrison"]
		k_guard_army_id = payload.get("k_guard_army_id", {})
	else:
		prov_garrison.resize(province_count + 1)
		for i in range(1, province_count + 1):
			prov_garrison[i] = get_max_garrison(i)
		k_guard_army_id = {}

	rebuild_border_cache()
	lut_dirty.emit()
	state_updated.emit()
	return {"ok": true, "ms": snappedf(float(Time.get_ticks_usec() - t0) / 1000.0, 0.1)}

func _log(msg: String) -> void:
	chronicle.push_front("%d %s, %d: %s" % [day, MONTH_NAMES[month], year, msg])
	if chronicle.size() > 120:
		chronicle.resize(120)

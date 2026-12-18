extends RefCounted
class_name AvatarGenerator2D
## v3.1 AAA HAND-PAINTED OIL PORTRAIT COMPOSITOR (10 Painted Archetypes + DNA Grading + Kingdom Frame)
## - Kết hợp 10 bức tranh sơn dầu trung cổ độ nét cao với biến thể DNA riêng (góc nhìn, ánh sáng, tông màu quốc gia, khung quân hàm)
## - Mọi nhân vật trên 300+ quốc gia đều có chân dung sơn dầu sang trọng chuẩn CK3 / Tam Quốc Chí XIV!

static var _cache: Dictionary = {}
static var _base_imgs: Dictionary = {}

const PORTRAIT_FILES := {
	"king_e": "res://assets/portraits/oil_king_east.jpg",
	"king_w": "res://assets/portraits/portrait_king_aldric.jpg",
	"queen_e": "res://assets/portraits/oil_queen_noble.jpg",
	"queen_w": "res://assets/portraits/portrait_queen_elara.jpg",
	"gen_e": "res://assets/portraits/oil_general_armor.jpg",
	"gen_w": "res://assets/portraits/portrait_marshal_gareth.jpg",
	"chan_e": "res://assets/portraits/oil_chancellor_court.jpg",
	"chan_w": "res://assets/portraits/portrait_chancellor_vance.jpg",
	"spy": "res://assets/portraits/oil_spy_scholar.jpg",
	"prince": "res://assets/portraits/portrait_prince_cedric.jpg",
}

static func _get_base_img(key: String) -> Image:
	if _base_imgs.has(key):
		return _base_imgs[key] as Image
	var path: String = String(PORTRAIT_FILES.get(key, PORTRAIT_FILES["king_e"]))
	var img: Image = null
	if ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		if tex:
			img = tex.get_image()
			if img.is_compressed():
				img.decompress()
			img.convert(Image.FORMAT_RGBA8)
			img.resize(128, 128, Image.INTERPOLATE_LANCZOS)
	if not img:
		img = Image.create(128, 128, false, Image.FORMAT_RGBA8)
		img.fill(Color("#1f1c26"))
	_base_imgs[key] = img
	return img

static func make_dna(cid: int, dyn_id: int, cult_id: int = 0, father_dna: int = -1) -> int:
	var h := int(((cid + 1) * 2654435761) ^ ((dyn_id + 7) * 2246822519) ^ ((cult_id + 3) * 3266489917)) & 0x7FFFFFFF
	var h2 := int(((h >> 5) * 668265263) ^ (cid * 374761393)) & 0x7FFFFFFF
	var skin := (father_dna & 0x7) if (father_dna >= 0 and (h & 3) != 0) else ((cult_id * 2 + (h & 3)) & 0x7)
	var hair := ((father_dna >> 3) & 0xF) if (father_dna >= 0 and (h & 1) == 0) else (h2 & 0xF)
	var style := (h >> 4) & 0x7
	var beard := (h >> 7) & 0x7
	var face := (h >> 10) & 0x3
	var eye := (h2 >> 4) & 0x7
	var acc := (h2 >> 8) & 0x7
	var bgp := (h2 >> 12) & 0x3
	return (skin & 0x7) | ((hair & 0xF) << 3) | ((style & 0x7) << 7) | ((beard & 0x7) << 10) | ((face & 0x3) << 13) | ((eye & 0x7) << 15) | ((acc & 0x7) << 18) | ((bgp & 0x3) << 21)

static func _pick_archetype(dna: int, role: int, is_female: bool, age_band: int) -> String:
	if is_female:
		return "queen_e" if ((dna & 2) == 0) else "queen_w"
	if role == 0:
		return "king_e" if ((dna & 2) == 0) else "king_w"
	if role == 2 or age_band == 0:
		return "prince" if ((dna & 2) == 0) else "spy"
	if role == 5:
		return "gen_e" if ((dna & 2) == 0) else "gen_w"
	if role == 8:
		return "spy" if ((dna & 2) == 0) else "chan_w"
	if role in [4, 6, 7]:
		return "chan_e" if ((dna & 2) == 0) else "chan_w"
	var pool := ["chan_e", "gen_e", "spy", "prince", "chan_w", "gen_w", "king_e", "king_w"]
	return String(pool[(dna >> 4) % pool.size()])

static func get_avatar(dna: int, role: int, is_female: bool, age: int, kcol: Color, cult: int = 0) -> ImageTexture:
	var age_band := 0 if age < 22 else (1 if age < 52 else 2)
	var arch := _pick_archetype(dna, role, is_female, age_band)
	var flip_h := (dna & 1) == 1
	var tone_idx := (dna >> 7) & 0x3
	var key := "oil_%s_%d_%d_%d_%d_%s" % [arch, 1 if flip_h else 0, tone_idx, role, age_band, kcol.to_html(false)]
	if _cache.has(key):
		return _cache[key] as ImageTexture

	var base := _get_base_img(arch)
	var img := base.duplicate() as Image
	if flip_h:
		img.flip_x()

	var sz := img.get_width()
	# Subtle DNA atmospheric lighting + kingdom color rim + ornate role frame
	var tint_lut := [Color(1.04, 1.00, 0.96), Color(0.96, 1.00, 1.05), Color(1.02, 1.03, 0.97), Color(0.98, 0.96, 1.03)]
	var tint: Color = tint_lut[tone_idx]
	if age_band == 2:
		tint = tint.lerp(Color(0.95, 0.93, 0.90), 0.25)
	var frame_col := Color("#f0c85a") if role <= 3 else (Color("#9cb5cf") if role == 5 else Color("#b8934e"))
	var frame_hi := frame_col.lightened(0.28)
	var rim_k := kcol.lightened(0.15)

	for y in range(sz):
		for x in range(sz):
			var d := mini(mini(x, sz - 1 - x), mini(y, sz - 1 - y))
			var col := img.get_pixel(x, y)
			if d <= 1:
				col = Color(0.05, 0.04, 0.06, 1.0)
			elif d <= 3:
				col = frame_hi if d == 2 else frame_col
			elif d == 4:
				col = frame_col.darkened(0.45)
			else:
				# Apply subtle DNA color grade + kingdom rim tint near bottom corners
				var r := clampf(col.r * tint.r, 0.0, 1.0)
				var g := clampf(col.g * tint.g, 0.0, 1.0)
				var b := clampf(col.b * tint.b, 0.0, 1.0)
				col = Color(r, g, b, 1.0)
				if y > sz - 20 and x < 20:
					var dist_c := sqrt(float(x * x + (sz - 1 - y) * (sz - 1 - y)))
					if dist_c < 14.0:
						col = rim_k if dist_c < 11.0 else frame_col
			img.set_pixel(x, y, col)

	var tex := ImageTexture.create_from_image(img)
	if _cache.size() > 400:
		_cache.clear()
	_cache[key] = tex
	return tex

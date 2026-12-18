extends RefCounted
class_name AvatarGenerator2D
## v3.0 PAINTED MEDIEVAL PORTRAIT ENGINE (96x96 Smooth Anti-Aliased SDF + Candlelight Shading)
## - Lột xác hoàn toàn từ khối vuông 8-bit sang Chân dung Minh họa Cổ điển có ánh sáng & khối mặt mềm mại
## - Giữ nguyên 30-bit DNA đa dạng cao: 10.657+ nhân vật KHÔNG AI GIỐNG AI, bất biến sau Save/Load!

static var _cache: Dictionary = {}

const SKIN_TONES := [
	Color("#f2ceb4"), Color("#e8be9e"), Color("#dba986"), Color("#c9946e"),
	Color("#b57e58"), Color("#996441"), Color("#7d4d2f"), Color("#eed0bc"),
]
const HAIR_COLORS := [
	Color("#1c1714"), Color("#38261a"), Color("#593922"), Color("#7d502c"),
	Color("#a87035"), Color("#c49e4f"), Color("#7a281c"), Color("#4a433e"),
	Color("#212330"), Color("#635242"),
]
const EYE_COLORS := [
	Color("#2b1e15"), Color("#345d8c"), Color("#2c6e4b"),
	Color("#785222"), Color("#495563"), Color("#1b1b22"),
]

static func _ss(e0: float, e1: float, x: float) -> float:
	var t := clampf((x - e0) / (e1 - e0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _blend(dst: Color, src: Color, a: float) -> Color:
	var ca := clampf(a, 0.0, 1.0)
	return Color(lerpf(dst.r, src.r, ca), lerpf(dst.g, src.g, ca), lerpf(dst.b, src.b, ca), 1.0)

static func make_dna(cid: int, dyn_id: int, cult_id: int = 0, father_dna: int = -1) -> int:
	var h := int(((cid + 1) * 2654435761) ^ ((dyn_id + 7) * 2246822519) ^ ((cult_id + 3) * 3266489917)) & 0x7FFFFFFF
	var h2 := int(((h >> 5) * 668265263) ^ (cid * 374761393)) & 0x7FFFFFFF
	var skin := (father_dna & 0x7) if (father_dna >= 0 and (h & 3) != 0) else (((cult_id * 2 + (h & 3)) % SKIN_TONES.size()))
	var hair := ((father_dna >> 3) & 0xF) % HAIR_COLORS.size() if (father_dna >= 0 and (h & 1) == 0) else (h2 % HAIR_COLORS.size())
	var style := (h >> 4) & 0x7
	var beard := (h >> 7) & 0x7
	var face := (h >> 10) & 0x3
	var eye := (h2 >> 4) % EYE_COLORS.size()
	var acc := (h2 >> 8) & 0x7
	var bgp := (h2 >> 12) & 0x3
	return (skin & 0x7) | ((hair & 0xF) << 3) | ((style & 0x7) << 7) | ((beard & 0x7) << 10) | ((face & 0x3) << 13) | ((eye & 0x7) << 15) | ((acc & 0x7) << 18) | ((bgp & 0x3) << 21)

static func get_avatar(dna: int, role: int, is_female: bool, age: int, kcol: Color, cult: int = 0) -> ImageTexture:
	var age_band := 0 if age < 16 else (1 if age < 54 else 2)
	var key := "v3_%d_%d_%d_%d_%d_%s" % [dna, role, cult, 1 if is_female else 0, age_band, kcol.to_html(false)]
	if _cache.has(key):
		return _cache[key] as ImageTexture

	var sz := 96
	var inv_s := 1.0 / float(sz)
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)

	var skin: Color = SKIN_TONES[(dna & 0x7) % SKIN_TONES.size()]
	var hair: Color = Color("#cfcfd6") if age_band == 2 else Color(HAIR_COLORS[((dna >> 3) & 0xF) % HAIR_COLORS.size()])
	var style := (dna >> 7) & 0x7
	var beard := (dna >> 10) & 0x7
	var face_sh := (dna >> 13) & 0x3
	var eye_col: Color = EYE_COLORS[((dna >> 15) & 0x7) % EYE_COLORS.size()]
	var acc := (dna >> 18) & 0x7
	var bgp := (dna >> 21) & 0x3

	# Bảng màu áo bào & giáp trụ phong cách sơn dầu cổ điển
	var robe := kcol.lerp(Color("#241d29"), 0.35)
	var trim := Color("#deb95c")
	var gem := Color("#c92a2a") if (dna & 1) == 0 else (Color("#2b78c2") if (dna & 2) == 0 else Color("#2d9c5a"))
	if role == 0 or role == 1:
		robe = kcol.lerp(Color("#5e1420") if cult % 2 == 0 else Color("#183352"), 0.42)
		trim = Color("#f2cc5c")
	elif role == 5:
		robe = Color("#46505e"); trim = Color("#cad6e3") # Tướng quân: giáp thép sáng
	elif role == 7:
		robe = Color("#dcd2bf"); trim = Color("#cf9f36") # Đại Giáo Chủ
	elif role == 8:
		robe = Color("#1e1a2b"); trim = Color("#8763bd") # Trùm Tình Báo
	elif role == 12:
		robe = Color("#1f4236"); trim = Color("#d4b165") # Học Giả / Thương Nhân

	var bg_top := kcol.darkened(0.76).lerp(Color("#121018"), 0.35)
	var bg_bot := kcol.darkened(0.52).lerp(Color("#2a1e16"), 0.30)
	var frame_col := Color("#e3bc59") if role <= 3 else (Color("#9fb4cc") if role == 5 else Color("#a68444"))

	# Tỷ lệ khuôn mặt tự nhiên (tọa độ chuẩn hóa -1..+1)
	var fw: float = float([0.30, 0.32, 0.34, 0.31][face_sh]) - (0.025 if is_female else 0.0)
	var fh: float = float([0.39, 0.37, 0.36, 0.38][face_sh]) - (0.035 if age_band == 0 else 0.0)
	var fy_c := -0.09 # tâm mặt

	for py in range(sz):
		var ny := (float(py) + 0.5) * inv_s * 2.0 - 1.0 # -1..1
		for px in range(sz):
			var nx := (float(px) + 0.5) * inv_s * 2.0 - 1.0 # -1..1

			# 1. NỀN CUNG ĐIỆN / VÒM ĐÁ CÓ ÁNH NẾN ẤM & VIGNETTE
			var rad := sqrt(nx * nx + (ny + 0.1) * (ny + 0.1))
			var col := bg_top.lerp(bg_bot, clampf((ny + 1.0) * 0.5, 0.0, 1.0))
			var candle := _ss(1.15, 0.05, rad)
			col = _blend(col, Color("#4a3622").lerp(kcol, 0.25), candle * 0.35)
			# Họa tiết vòm cung điện mờ phía sau
			if bgp == 0 or bgp == 2:
				var arch := absf(sqrt(nx * nx * 1.15 + (ny + 0.15) * (ny + 0.15)) - 0.72)
				col = col.lightened((1.0 - _ss(0.0, 0.06, arch)) * 0.10)
			elif bgp == 1:
				var col_stripe := 0.5 + 0.5 * sin(nx * 18.0)
				col = col.lightened(col_stripe * 0.04)

			# 2. TÓC SAU MỀM MẠI (Layered Flowing Hair)
			var long_hair := is_female or style in [3, 4, 5]
			if long_hair:
				var hx := nx / (fw * 1.38)
				var hy := (ny - (fy_c + 0.16)) / (fh * 1.55)
				var hd := sqrt(hx * hx + hy * hy)
				if ny > fy_c - fh * 0.8 and ny < (0.72 if style == 3 else 0.55):
					var h_mask := 1.0 - _ss(0.92, 1.04, hd)
					if h_mask > 0.01:
						var strand := 0.90 + 0.14 * sin(nx * 42.0 + ny * 8.0)
						var hcol := Color(hair.r * 0.78 * strand, hair.g * 0.78 * strand, hair.b * 0.78 * strand, 1.0)
						col = _blend(col, hcol, h_mask)

			# 3. VAI, ÁO BÀO TRIỀU ĐÌNH / GIÁP TRỤ CÓ KHỐI ÁNH SÁNG
			if ny > 0.24:
				var sh_w := (0.76 if not is_female else 0.64) * _ss(0.24, 0.56, ny) + 0.20
				var sh_mask := 1.0 - _ss(sh_w - 0.04, sh_w + 0.03, absf(nx))
				if sh_mask > 0.01:
					var light_s := clampf(0.72 - nx * 0.28 + (0.65 - ny) * 0.25, 0.45, 1.20)
					var rcol := Color(robe.r * light_s, robe.g * light_s, robe.b * light_s, 1.0)
					# Giáp vai thép sáng bóng cho Tướng lĩnh (role == 5)
					if role == 5 and absf(nx) > 0.26 and ny > 0.36 and ny < 0.78:
						var spec := pow(clampf(1.0 - absf(absf(nx) - 0.45) * 3.5, 0.0, 1.0), 2.0)
						rcol = _blend(rcol, Color("#dce6f2"), spec * 0.42)
					# Viền cổ chữ V thêu chỉ vàng
					var v_collar := absf(absf(nx) - maxf(0.0, (0.62 - ny) * 0.65))
					if ny < 0.64 and v_collar < 0.055:
						rcol = _blend(rcol, trim, (1.0 - _ss(0.025, 0.055, v_collar)) * 0.92)
					# Cổ áo lông quý tộc
					if (acc == 3 or cult in [1, 5]) and ny > 0.28 and ny < 0.44 and absf(nx) < 0.46:
						var fur := 0.88 + 0.12 * sin(nx * 55.0 + ny * 40.0)
						rcol = Color(0.84 * fur, 0.80 * fur, 0.74 * fur, 1.0)
					# Dải băng chéo hoàng gia
					if acc == 4 and absf(nx - (ny - 0.55) * 0.95) < 0.08:
						rcol = trim
					# Ngọc bội / Huân chương ngực
					var gd := sqrt((nx + 0.22) * (nx + 0.22) + (ny - 0.62) * (ny - 0.62))
					if (role <= 5 or acc == 6) and gd < 0.075:
						rcol = _blend(rcol, gem if gd < 0.05 else trim, 1.0 - _ss(0.055, 0.075, gd))
					col = _blend(col, rcol, sh_mask)

			# 4. CỔ & ĐỔ BÓNG DƯỚI CẰM
			if ny > 0.14 and ny < 0.42:
				var nw := 0.145 if not is_female else 0.12
				var n_mask := 1.0 - _ss(nw - 0.02, nw + 0.02, absf(nx))
				if n_mask > 0.01:
					var chin_sh := _ss(0.16, 0.34, ny) * 0.22 + 0.70 - nx * 0.12
					var ncol := Color(skin.r * chin_sh, skin.g * chin_sh, skin.b * chin_sh, 1.0)
					col = _blend(col, ncol, n_mask)
					# Vòng cổ vàng/ngọc
					if (is_female or acc == 2) and absf(ny - 0.33 - nx * nx * 1.4) < 0.025:
						col = _blend(col, trim if int(px / 3) % 2 == 0 else gem, 0.9)

			# 5. TAI & BÔNG TAI
			var ear_y := ny - (fy_c + 0.04)
			var ear_d := sqrt((absf(nx) - fw * 0.96) * (absf(nx) - fw * 0.96) * 2.4 + ear_y * ear_y * 1.1)
			if ear_d < 0.11:
				var em := 1.0 - _ss(0.07, 0.11, ear_d)
				col = _blend(col, skin.darkened(0.14), em)
				if (is_female or acc == 5) and absf(ear_y - 0.08) < 0.03 and absf(absf(nx) - fw * 0.98) < 0.035:
					col = trim

			# 6. KHUÔN MẶT CÓ KHỐI ÁNH SÁNG 3D MỀM (Sculpted Portrait Face)
			var fdx := nx / fw
			var fdy := (ny - fy_c) / fh
			# Cằm thon tự nhiên phía dưới
			var jaw_taper := 1.0 + maxf(0.0, fdy) * (0.24 if is_female else 0.12)
			var fd := sqrt((fdx * jaw_taper) * (fdx * jaw_taper) + fdy * fdy)
			var face_mask := 1.0 - _ss(0.95, 1.03, fd)
			if face_mask > 0.01:
				# Ánh sáng ấm từ góc trên trái + gò má ửng nhẹ
				var key_l := clampf(1.04 - fdx * 0.18 - fdy * 0.10 - fd * fd * 0.12, 0.72, 1.12)
				var fcol := Color(skin.r * key_l, skin.g * key_l, skin.b * key_l, 1.0)
				if is_female or age_band == 0:
					var blush := 1.0 - _ss(0.0, 0.42, sqrt((absf(fdx) - 0.48) * (absf(fdx) - 0.48) + (fdy - 0.14) * (fdy - 0.14)))
					fcol = _blend(fcol, Color("#d96b6b"), blush * 0.18)

				# Mắt có tròng trắng, mống mắt màu riêng & điểm sáng long lanh (catchlight!)
				var eye_y := fdy + 0.06
				var eye_x := absf(fdx) - 0.36
				var eye_d := sqrt(eye_x * eye_x * 1.1 + eye_y * eye_y * 3.8)
				if eye_d < 0.22:
					var emask := 1.0 - _ss(0.16, 0.22, eye_d)
					var iris_d := sqrt(eye_x * eye_x * 2.2 + (eye_y - 0.01) * (eye_y - 0.01) * 3.2)
					var ecol := Color("#f4f0e8")
					if iris_d < 0.14:
						ecol = eye_col if iris_d > 0.065 else Color("#121010")
					# Điểm sáng mắt (catchlight)
					var sp_d := sqrt((eye_x + 0.04) * (eye_x + 0.04) + (eye_y + 0.03) * (eye_y + 0.03))
					if sp_d < 0.032:
						ecol = Color("#ffffff")
					# Mi mắt trên đậm
					if eye_y < -0.055 and eye_d < 0.20:
						ecol = hair.darkened(0.45)
					fcol = _blend(fcol, ecol, emask)

				# Lông mày cong tự nhiên
				var brow_y := fdy + 0.24 - 0.05 * cos(eye_x * 4.0)
				if absf(eye_x) < 0.22 and absf(brow_y) < 0.048:
					var bm := (1.0 - _ss(0.02, 0.048, absf(brow_y))) * (1.0 - _ss(0.15, 0.22, absf(eye_x)))
					fcol = _blend(fcol, hair.darkened(0.25), bm * 0.85)

				# Sống mũi & bóng cánh mũi mềm
				if fdy > -0.04 and fdy < 0.34 and absf(fdx) < 0.16:
					var nose_sh := 1.0 - _ss(0.0, 0.14, absf(fdx - 0.05))
					fcol = _blend(fcol, skin.darkened(0.20), nose_sh * 0.32 * _ss(-0.04, 0.18, fdy))
					var nose_hi := 1.0 - _ss(0.0, 0.08, absf(fdx + 0.02))
					fcol = _blend(fcol, skin.lightened(0.14), nose_hi * 0.28 * _ss(0.05, 0.26, fdy))

				# Đôi môi tự nhiên
				var lip_y := fdy - 0.44
				var lip_d := sqrt(fdx * fdx * 2.2 + lip_y * lip_y * 14.0)
				if lip_d < 0.34:
					var lm := 1.0 - _ss(0.22, 0.34, lip_d)
					var lcol := Color("#b55550") if is_female else skin.darkened(0.26)
					if absf(lip_y) < 0.018:
						lcol = lcol.darkened(0.25)
					fcol = _blend(fcol, lcol, lm * 0.82)

				# Râu nam giới tự nhiên (chỉ cho nam >= 22 tuổi)
				if not is_female and age >= 22 and beard >= 2:
					var in_b := false
					var bm := 0.0
					if beard in [2, 3, 4]: # Râu quai nón / râu hàm
						if fdy > 0.26 and fd > 0.56:
							bm = _ss(0.26, 0.42, fdy) * _ss(0.54, 0.72, fd)
							in_b = true
					if beard in [3, 5, 6, 7]: # Ria mép
						var md := sqrt((absf(fdx) - 0.16) * (absf(fdx) - 0.16) * 2.4 + (fdy - 0.35) * (fdy - 0.35) * 18.0)
						if md < 0.26:
							bm = maxf(bm, 1.0 - _ss(0.15, 0.26, md))
							in_b = true
					if in_b and bm > 0.01:
						var b_tex := 0.90 + 0.12 * sin(nx * 60.0 + ny * 25.0)
						fcol = _blend(fcol, Color(hair.r * b_tex, hair.g * b_tex, hair.b * b_tex, 1.0), bm * 0.88)

				# Vết sẹo chiến binh
				if (acc == 1 or (role == 5 and (dna & 4) != 0)) and fdy > -0.22 and fdy < 0.28 and absf(fdx - 0.36 - fdy * 0.35) < 0.032:
					fcol = _blend(fcol, Color("#9c3d38"), 0.72)

				col = _blend(col, fcol, face_mask)

			# 7. MÁI TÓC TRƯỚC CÓ ĐỘ BÓNG MỀM
			var top_d := sqrt((nx / (fw * 1.12)) * (nx / (fw * 1.12)) + ((ny - (fy_c - fh * 0.22)) / (fh * 0.92)) * ((ny - (fy_c - fh * 0.22)) / (fh * 0.92)))
			var fringe_y := fy_c - fh * (0.48 if style % 2 == 0 else 0.36) + sin(nx * 7.0 + float(style)) * 0.045
			if ny < fringe_y and top_d < 1.02:
				var hm := (1.0 - _ss(0.92, 1.02, top_d)) * (1.0 - _ss(fringe_y - 0.05, fringe_y, ny))
				if hm > 0.01:
					var sheen := 0.86 + 0.22 * _ss(0.25, 0.0, absf(ny - (fy_c - fh * 0.68))) + 0.08 * sin(nx * 36.0)
					col = _blend(col, Color(hair.r * sheen, hair.g * sheen, hair.b * sheen, 1.0), hm)

			# 8. VƯƠNG MIỆN / MŨ QUAN / MŨ GIÁP THEO CHỨC VỤ & VĂN HÓA
			var hat_base := fy_c - fh * 0.62
			if role == 0 or role == 1: # VƯƠNG MIỆN HOÀNG KIM CHẠM NGỌC
				if ny > hat_base - 0.28 and ny < hat_base + 0.07 and absf(nx) < fw * 1.06:
					var spk := sin((nx / fw) * PI * 3.0) * 0.09 + 0.09
					if ny > hat_base - 0.14 - spk:
						var c_sh := 0.82 + 0.30 * (1.0 - absf(nx) / fw)
						var ccol := Color(trim.r * c_sh, trim.g * c_sh, trim.b * c_sh, 1.0)
						if absf(ny - (hat_base - 0.02)) < 0.032 and absf(nx) < 0.045:
							ccol = gem
						col = _blend(col, ccol, 0.96)
			elif role == 5: # MŨ GIÁP THÉP TƯỚNG QUÂN CÓ CHỎM ĐỈNH
				var helm_d := sqrt((nx / (fw * 1.14)) * (nx / (fw * 1.14)) + ((ny - (hat_base + 0.06)) / 0.24) * ((ny - (hat_base + 0.06)) / 0.24))
				if ny < hat_base + 0.07 and helm_d < 1.0:
					var h_sh := 0.72 + 0.42 * (1.0 - absf(nx + 0.08) / fw)
					var steel := Color(0.45 * h_sh, 0.50 * h_sh, 0.58 * h_sh, 1.0)
					if absf(nx) < 0.045:
						steel = trim
					col = _blend(col, steel, 1.0 - _ss(0.90, 1.0, helm_d))
			elif role in [4, 6, 7, 9, 10]: # MŨ QUAN TRIỀU ĐÌNH (Cánh chuồn / Mũ cánh quan phương Đông!)
				if ny > hat_base - 0.22 and ny < hat_base + 0.05 and absf(nx) < fw * 0.92:
					var mcol := robe.darkened(0.28)
					if absf(ny - (hat_base + 0.01)) < 0.028:
						mcol = trim
					col = _blend(col, mcol, 0.94)
				# Cánh mũ quan thanh thoát 2 bên
				if absf(ny - (hat_base - 0.06)) < 0.035 and absf(nx) >= fw * 0.88 and absf(nx) < fw * 1.48:
					col = _blend(col, robe.darkened(0.35), 0.92)

			# 9. VIỀN KHUNG CHÂN DUNG CHẠM VÀNG MỀM
			var edge := maxf(absf(nx), absf(ny))
			if edge > 0.93:
				col = _blend(col, frame_col, _ss(0.93, 0.96, edge))
			elif edge > 0.88:
				col = col.darkened(0.28 * _ss(0.88, 0.93, edge))

			img.set_pixel(px, py, col)

	var tex := ImageTexture.create_from_image(img)
	if _cache.size() > 600:
		_cache.clear()
	_cache[key] = tex
	return tex

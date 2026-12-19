# AUTONOMOUS DEVELOPMENT PROGRESS — KINGDOMS: THE AGE OF CROWNS

**Phiên làm việc tự động:** 2026-12-19  
**Nền tảng cơ sở:** `b871a80` (v3.1.1) → **Hoàn thành bản nâng cấp tổng thể v3.2 (hoàn thiện trọn bộ lộ trình v2.6 → v2.9)**

---

## 1. CÔNG VIỆC ĐÃ HOÀN THÀNH (4 CHU KỲ TỰ ĐỘNG)

### Chu kỳ 0 — Kiểm toán toàn bộ mã nguồn & Thiết lập QA cố định
- Chạy `--check-only` toàn bộ 37 file `.gd`: `0` lỗi cú pháp.
- Đưa bộ kiểm thử chính thức vào repo tại `godot_project/scripts/tests/qa_master_suite.gd` và mở rộng từ **28 → 35 Bộ QA tự động**.

### Chu kỳ 1 — v2.6: Lập pháp 3 Giai đoạn, Sổ Tay Biến Cố & Giải trình Chỉ số
- **Tiến trình Lập pháp 3 Giai đoạn (Victoria 3 Style)** trong `noble_law_crisis_sys.gd` & `mega_expansion_ui.gd`:
  - Đạo luật đi qua 3 giai đoạn (*Dự Thảo → Tranh Luận → Ngự Phê*) với tỷ lệ `% Thông qua / % Tranh luận / % Cản trở` tính thật từ 4 Phe phái + chỉ số Quản trị (`c_stats & 0xF`) của Tể Tướng.
  - Khi rơi vào Tranh luận, xuất hiện cảnh báo 1-Click trên dải Alert và 3 phương án tương tác thật (*Nhượng bộ 60 Vàng*, *Dùng Uy quyền -6 Chính danh*, *Thương thuyết +10%*). Bị cản trở 3 lần → đạo luật thất bại và làm tụt trung thành phe ủng hộ.
- **Sổ Tay Biến Cố Quốc Gia (Journal Entries)** trong `royal_court_policy_sys.gd` & Outliner:
  - Theo dõi trực tiếp 4 mục tiêu/biến cố lớn (*Ổn Định Xã Tắc*, *Kho Lương Trù Phú*, *Triều Đình Liêm Chính*, *Khởi Công Kỳ Quan Hoàng Gia 250 Vàng*) với tiến độ cập nhật thật hàng tháng và thưởng khi hoàn thành.
- **Tooltip Giải trình Chỉ số chi tiết (CK3 Style)** trong `mega_sim.gd` & `mega_world_screen.gd`:
  - Di chuột vào Ngân khố Vàng hoặc bảng thông số Tỉnh hiển thị phân rã từng dòng thật (Thuế gốc, Thịnh vượng, Công nghệ, Thương điếm, Chính sách, Tham nhũng, Quân phí, Đồn trú).

### Chu kỳ 2 — v2.7: Đường Tiếp Tế BFS, Quân Đồn Trú, 4 Chiến Thuật & Cận Vệ Hoàng Gia
- **Đường Tiếp Tế Lương Thảo Thật (RTK14 BFS Supply Lines)** trong `mega_sim.gd` & `mega_map_view.gd`:
  - Mỗi đạo quân mang `supply_days` (`0..30` ngày), kiểm tra bằng BFS qua tỉnh phe mình / tỉnh đã chiếm về Kho Lương / Thủ Đô / Hải Cảng.
  - Bị cắt đường lương → cảnh báo đỏ `THIẾU LƯƠNG` trên bản đồ & Alert chip; tụt `0` ngày → tụt `-6` Sĩ khí/ngày & hao `2%` quân số/ngày. Chọn đạo quân sẽ vẽ tuyến tiếp tế chấm vàng nối về hậu phương.
- **Quân Đồn Trú Thành (`prov_garrison`)** cho toàn bộ 11.136 tỉnh: tăng theo Pháo đài + Dân số, cản tốc độ vây thành và bị bào mòn thật trong quá trình vây hãm.
- **4 Chiến Thuật Đội Hình Khắc Chế (Imperator: Rome):** `Thuẫn Giáo → Đột Kích → Mai Phục → Bao Vây → Thuẫn Giáo` (`+20%` khi khắc chế, `-15%` khi bị khắc chế), đổi trực tiếp trong bảng Quân sự.
- **Quân Đoàn Cận Vệ Hoàng Gia (EU4 Flagship Style):** Phong 1 quân đoàn tinh nhuệ (220 Vàng, 60 Sắt) với 3 đặc tính thật (*Thiết Giáp Bất Bại +18% Thủ*, *Hành Quân Thần Tốc +25% Tốc độ*, *Hào Khí Bất Khuất -35% tụt sĩ khí*).

### Chu kỳ 3 — v2.8: Thặng Dư Thủ Đô, Luồng Thương Mại Động & Đường Giao Thông Cổ
- **Thặng Dư Tài Nguyên Thủ Đô (9 loại):** Gom sản lượng toàn quốc (`Lương Thực, Gỗ Quý, Sắt Thép, Đá Tảng, Muối Biển, Vải Lụa, Gia Súc, Vàng Bạc, Xa Xỉ Phẩm`); `≥ 2` tỉnh kích hoạt thưởng toàn quốc thật (ví dụ Gỗ giảm giá xây từ `90 → 76 Vàng`, Sắt `+10% Bộ binh`, Gia súc `+12% Kỵ binh`, Muối `+10% hồi sĩ khí`, Đá `+15% Thủ pháo đài`). Hiển thị dạng lưới 3×3 trực quan trong bảng Ngân sách.
- **Luồng Mũi Tên Thương Mại Động (`TRADE` Map Mode):** Vẽ tuyến giao thương phát sáng có hạt chuyển động nối giữa các Thủ đô láng giềng (chuyển sang đỏ đứt đoạn khi xảy ra chiến tranh).
- **Mạng Lưới Đường Giao Thông Cổ (EU5 Style):** Vẽ đường nối giữa Thủ đô & Đại thành thị trong cùng quốc gia ở mức zoom `PROVINCE / DETAILED / CLOSEUP`.

### Chu kỳ 4 — v2.9: Save Migration v13, Tối ưu O(1) & Sửa lỗi phát hiện qua QA
- Nâng cấp `SAVE_SCHEMA_VERSION := 13` lưu đầy đủ `prov_garrison`, `k_guard_army_id`, `journal_entries`, 3-stage laws; tự động migrate an toàn từ các save v1–v12 cũ.

---

## 2. NHỮNG LỖI THỰC TẾ ĐÃ PHÁT HIỆN & SỬA TRONG PHIÊN
1. **Tối ưu hiệu năng 45× (từ `325.8 ms` → `7.2 ms/lượt`):** QA Suite 18 phát hiện quét 11.136 tỉnh mỗi lần kiểm tra Thặng dư Thủ đô làm chậm lượt mô phỏng. Đã chuyển sang mảng cache SoA `k_surplus_counts` cập nhật 1 lần trong `rebuild_border_cache()`, đưa toàn bộ truy vấn Thặng dư về **O(1)**.
2. **Sửa lỗi hiển thị mã `Tỉnh #6089` còn sót:** Đã thay bằng tên tỉnh Việt hóa thật (`sim.get_province_name(pid)`) tại `_render_province_card()`, `_render_recruit_card()` và nhật ký `build_in_province()`.
3. **Sửa lỗi thuộc tính `c_admin` → `c_stats & 0xF`:** QA Suite 29 phát hiện và sửa chính xác cách đọc chỉ số Quản trị từ mảng nén `c_stats` của `DynastyCharSys`.
4. **Sửa lỗi tràn mép phải bảng `RECRUIT` & `LAWS`:** Kiểm tra ảnh chụp `1920×1080` và `1366×768` phát hiện nút dài đẩy mép phải khung ra ngoài màn hình; đã bật `clip_text = true` + `SIZE_EXPAND_FILL` đồng bộ trong `MegaExpansionUI._btn()` và các nút chiến thuật, chụp lại xác nhận 0 lỗi cắt chữ.

---

## 3. CÁC FILE ĐÃ THAY ĐỔI
- `godot_project/scripts/mega/mega_sim.gd`
- `godot_project/scripts/mega/mega_map_view.gd`
- `godot_project/scripts/mega/mega_world_screen.gd`
- `godot_project/scripts/mega/mega_expansion_ui.gd`
- `godot_project/scripts/systems/noble_law_crisis_sys.gd`
- `godot_project/scripts/systems/royal_court_policy_sys.gd`
- `godot_project/scripts/tests/qa_master_suite.gd`
- `build/web/` & `build/7King_Mega.exe`

---

## 4. KẾT QUẢ BUILD & KIỂM THỬ (ĐÃ XÁC MINH THỰC TẾ)
- **Automated Master QA:** `ALL_35_SUITES_MASTER_QA_PASSED` (`35/35 PASS`, `0 lỗi`, `avg_turn_ms = 7.2 ms`, `save_ms = 29.0 ms`, `load_ms = 36.0 ms`).
- **Visual QA (`1920×1080` & `1366×768`):** Đã chụp và kiểm tra thực tế 4 màn hình (`HUD + Journal`, `Budget + 9 Capital Surplus`, `Recruit + 4 Tactics + Royal Guard`, `3-Stage Laws + Debate`).
- **Exports:** Đã xuất bản thành công `build/web/index.html` và `build/7King_Mega.exe` (exit code `0`).

---

## 5. ĐỀ XUẤT CÔNG VIỆC TIẾP THEO (PHIÊN SAU)
- Bổ sung màn hình **Tùy chọn 3/4 đặc tính Cận Vệ & Đặt tên tùy chỉnh** ngay trong modal phong Cận Vệ (hiện đang dùng tổ hợp 3 đặc tính mặc định tối ưu khi bấm 1 chạm).
- Thêm **Âm thanh hiệu ứng chiến trận & Thiết triều** (tiếng trống khai chiến, tiếng kèn hạ thành, tiếng giấy cuộn khi mở Thiết triều) trong `sound_fx_sys.gd`.
- Bổ sung **Bảng So Sánh Cường Quốc có Biểu đồ Đường lịch sử** (GDP, Dân số, Quân lực theo năm từ `hist_sys`).

---

## PHIÊN TỰ ĐỘNG #2 (`/goal`) — NÂNG CẤP v3.3 → v3.5

### Chu kỳ A — Kiểm toán sâu & Loại bỏ 100% mã `Tỉnh #xxxx` còn sót
- Quét toàn bộ 37 file `.gd`, phát hiện và thay toàn bộ **10 vị trí hiển thị mã tỉnh thô `Tỉnh #%d`** sang tên tỉnh Việt hóa thật (`sim.get_province_name(pid)`) trong tuyển quân, lệnh hành quân, Macro Builder, Hội nghị Hòa bình, Báo cáo Chiến trận và World Editor.
- Nâng cấp `search_world()` hỗ trợ tìm kiếm trực tiếp theo **tên tỉnh tiếng Việt** trên toàn bộ 11.136 tỉnh.

### Chu kỳ B (v3.3) — Modal Cận Vệ Hoàng Gia, Chiến thuật trong Trận & AI Thông minh
- **Modal Tùy Chỉnh Cận Vệ Hoàng Gia (`_show_royal_guard_modal`)**: Cho phép đặt tên danh hiệu riêng và tự chọn bất kỳ **3/4 đặc tính tinh nhuệ** (*Thiết Giáp Bất Bại*, *Hành Quân Thần Tốc*, *Phá Thành Siêu Tốc*, *Hào Khí Bất Khuất*).
- **Chiến Thuật Khắc Chế ngay trong Trận Đánh Trực Tiếp (`_render_live_battle_card`)**: Hiển thị thế trận cả 2 phe, báo hiệu `+20% KHẮC CHẾ` / `-15% bị khắc` và cho phép người chơi đổi thế trận ngay giữa trận!
- **AI Chọn Chiến Thuật Thông Minh (`choose_ai_army_tactic`)**: Các vương quốc AI tự chọn đội hình phù hợp theo cơ cấu binh chủng (Kỵ binh → `cavalry_charge`, Cung thủ/Rừng → `ambush`, Thủ pháo đài/Núi → `phalanx`, Quân đông → `envelopment`).

### Chu kỳ C (v3.4) — Hệ Thống Âm Thanh Trung Cổ Procedural (`sound_fx_sys.gd`)
- Tổng hợp mới **5 hiệu ứng âm thanh trung cổ 100% Procedural (0 KB file nặng, chạy mượt trên PC / Web / iPhone Safari)**:
  - `play_war_horn()` (Tù và khai chiến / cảnh báo chiến sự)
  - `play_siege_drum()` (Trống trận & kèn chiến thắng khi hạ thành / thắng trận)
  - `play_coin_clink()` (Tiếng tiền vàng khi mở Ngân sách / Thị trường / Xây dựng)
  - `play_parchment()` (Tiếng cuộn giấy da khi mở Thiết Triều / Luật Pháp / Biên Niên Sử)
  - `play_sword_clash()` (Tiếng gươm giáo khi mở Tuyển quân / Giao tranh)

### Chu kỳ D (v3.5) — Biểu Đồ Lịch Sử Cường Quốc & Gián Điệp Đốt Kho Lương
- **Biểu Đồ Lịch Sử Cường Quốc (`_PowerChartControl` + `hist_sys.yearly_snapshots`)**: Tự động ghi nhận số tỉnh, vàng, quân lực mỗi năm (lưu trong Save v13) và vẽ biểu đồ đường đa tuyến so sánh Vương quốc người chơi vs Cường quốc #1 ngay trong bảng Top 20 Cường Quốc.
- **Nhiệm Vụ Gián Điệp Cắt Đường Lương (`sabotage_supply`)**: Mở thêm lựa chọn *"Phá Hoại Quân Sự: Đốt Kho Lương Địch"* (`-45 Vàng · 2 Tháng`) cho Trùm Tình Báo, liên kết trực tiếp Hội đồng Hoàng gia với hệ thống Đường tiếp tế BFS (đưa toàn bộ quân địch đang giao chiến về `0` ngày lương và `-18` Sĩ khí!).

### Chu kỳ E — Kiểm thử 42-Suite Master QA & Ảnh Kiểm Chứng Thực Tế
- Mở rộng bộ kiểm thử tự động [qa_master_suite.gd](file:///c:/Users/ntvvi/Downloads/7King/godot_project/scripts/tests/qa_master_suite.gd) từ **35 → 42 Suites**:
  - Kết quả thực tế: **`ALL_42_SUITES_MASTER_QA_PASSED`** (`0 lỗi`, `avg_turn_ms = 7.3 ms`, `save_ms = 25.0 ms`, `load_ms = 36.0 ms`, 300 vương quốc / 11.136 tỉnh / 10.663 nhân vật 2D).
- Chụp và kiểm tra trực quan 3 màn hình mới (`v35_01_top20_chart.png`, `v35_02_guard_modal.png`, `v35_03_spymaster_sabotage.png`): **0 lỗi cắt chữ, 0 lỗi chồng khung**.
- Xuất bản thành công cả **Windows PC (`build/7King_Mega.exe`)** và **Web/Mobile (`build/web/` → `gh-pages`)**.

### Chu kỳ F–G (v3.6) — Trải nghiệm thực chiến, Hòa ước AI tự động & 45-Suite QA
- **Định vị 1 chạm ngay trong Đại Điện Thiết Triều:** Thêm nút `📍 Định vị tỉnh <Tên Tỉnh> trên Bản Đồ` kèm Đồn trú & Bất ổn ngay trên bản tấu để người chơi kiểm tra tỉnh thật trước khi ngự phê.
- **Hội nghị Hòa bình 1-Click:** Thêm nút `⚡ Chọn nhanh tối đa tỉnh chiếm đóng` tự động chọn tối đa số tỉnh vừa đủ Điểm Chiến tranh.
- **Bảng Hướng dẫn Phím tắt (`H`):** Modal tra cứu toàn bộ thao tác chuột, bàn phím và cảm ứng.
- **Hòa ước AI Tự động (`resolve_organic_ai_peace_treaties`):** Các cuộc chiến AI vs AI đạt chênh lệch chiến tranh `≥ 35%` sẽ tự ký hòa ước sáp nhập tối đa 3 tỉnh và ghi vào Biên Niên Sử Thế giới, giúp bản đồ 300 vương quốc tiến hóa tự nhiên qua hàng trăm năm không bị treo chiến tranh.
- **Kiểm thử cuối phiên:** **`ALL_45_SUITES_MASTER_QA_PASSED`** (`45/45 PASS`, `0 lỗi`, `avg_turn_ms = 7.3 ms`, `save_ms = 25.0 ms`, `load_ms = 36.0 ms`). Đã xuất bản thành công `build/7King_Mega.exe` và triển khai `build/web/` live lên GitHub Pages.

---

## PHIÊN TỰ ĐỘNG #3 (`/goal`) — NÂNG CẤP v3.7 → v4.0 (55-SUITE MASTER QA)

### Chu kỳ 2 (v3.7) — Quản lý Save/Load 4 Ô, Main Menu v4.0 & Việt hóa 100% Quan chức
- **Modal Quản lý Lưu / Tải 4 Ô (`_show_save_load_modal`, `list_save_slots`, `get_save_slot_meta`)**: Hỗ trợ 1 Ô Tự động lưu (`Autosave`) + 3 Ô Lưu thủ công (`Ô Lưu 1–3`) hiển thị sẵn tên Vương quốc, Ngày tháng, Số tỉnh và dung lượng nén ZSTD (`~620–740 KB`), bấm 1 chạm Lưu/Tải không lo mất tiến độ.
- **Việt hóa 100% danh sách Quan chức Triều đình** trong `politics_civilwar_sys.gd` (loại bỏ hoàn toàn tên tiếng Anh cũ như *Vance, Aldous, Elara*).
- Cập nhật `MainMenuScreen.GAME_VERSION` lên **`4.0.0`** (`2026.12.19`).

### Chu kỳ 3 (v3.8) — Đồng minh Phòng thủ Tự động & Gọi Đồng Minh Tham Chiến
- **Liên minh Phòng thủ Tự động Tham chiến (`declare_war`)**: Khi một quốc gia bị tấn công, toàn bộ Đồng minh (`ALLIANCE`), Hiệp ước Phòng thủ (`def_pact`) và thành viên Khối Liên minh Phòng thủ (`DEFENSE Power Bloc`) tự động tham chiến bảo vệ bên bị đánh và ghi nhận vào Biên Niên Sử.
- **Gọi Đồng Minh Tham Chiến (`call_ally_to_war`)**: Thêm nút `📯 Gọi <Đồng minh> Tham Chiến Chống <Địch>!` ngay trong bảng Quốc gia; đồng minh đánh giá quan hệ (`≥ 15`) trước khi hưởng ứng xuất quân.

### Chu kỳ 4 (v3.9) — Không khí Mùa Đông & Tia Lửa Chiến Trường 2D
- **Tuyết rơi toàn cảnh Mùa Đông** (`mega_map_view.gd`, khi `season_idx == 3`): 55 hạt tuyết nhẹ vẽ thuần 2D (0 node thừa, giữ vững 60 FPS).
- **Tia lửa giao tranh sống động** xoay quanh tâm các chiến trường đang diễn ra trên bản đồ.
- Sửa tràn nhẹ mép phải bảng `AUDIENCE` (mở rộng `-640` và thu gọn phụ đề).

### Chu kỳ 5 (v4.0) — 55-Suite Master QA + Stress-Test Thế giới Đa năm
- Mở rộng [qa_master_suite.gd](file:///c:/Users/ntvvi/Downloads/7King/godot_project/scripts/tests/qa_master_suite.gd) từ **45 → 55 Suites**, bao gồm **Stress-Test 24+ tháng liên tiếp** trên 300 vương quốc / 11.136 tỉnh / 10.971 nhân vật:
  - Kết quả thực tế: **`ALL_55_SUITES_V4_MASTER_QA_PASSED`** (`0` lỗi, `0` NaN, `avg_turn_ms = 7.3 ms`, `save_ms = 27.0 ms`, `load_ms = 37.0 ms`).
- Xuất bản thành công cả **Windows PC (`build/7King_Mega.exe`)** và **Web / iPhone / Android (`build/web/` → `gh-pages`)**.

---

## PHIÊN TỰ ĐỘNG #4 (`/goal`) — ĐẠI NÂNG CẤP 45 TÍNH NĂNG (`v4.1 → v5.2`) + PLAYTEST & 100-SUITE QA

### Các Module mới & Nâng cấp cốt lõi
1. **`GrandDiplomacyBalanceSys` (`#01–#17`, `#40`):**
   - Đại tu Ngoại giao chống spam: Cải thiện & Phỉ báng tốn Điểm Ngoại giao + Vàng + Hồi chiêu 6 tháng; Bảng điểm đánh giá Liên minh công khai (Quan hệ, Tin cậy, Kẻ thù chung, Khoảng cách, Tôn giáo, Văn hóa, Quân lực, AE, Max 3 Liên minh); Kẻ thù truyền kiếp (3 nước); Chiến phí trả góp 60 tháng; Đe dọa Chiến tranh; Mạng lưới Gián điệp `0–100%` + 4 đòn hiểm; Đình chiến trắng & Ân tình Đồng minh.
   - Cân bằng chống quá dễ/quá khó: Quá tải Hành chính, Kiệt quệ Chiến tranh, Liên minh Ngăn chặn (AE), Thưởng Thủ Quê Hương +15% & -20% quân phí & +15% thuế cho Tiểu quốc (`< 20` tỉnh), 3 Đoàn Lính Đánh Thuê Cứu Quốc, Phá sản xóa nợ & 5 Độ khó / 4 Kịch bản thật.
2. **`NavalTechSocietySys` (`#18–#39`):**
   - Hải quân (3 loại tàu), Phong tỏa Hải cảng (`-60%` thương mại), Hải chiến, Sao Cựu Binh (`0–5★`), Luyện quân thời bình, Tách đôi & Hợp nhất quân, Tiêu thổ kháng chiến, Bắt sống & Đòi tiền chuộc Tướng địch.
   - Nội chiến thực chiến & Quân khởi nghĩa 3 hướng xử lý, Quốc hôn liên quốc gia, Âm mưu Triều đình & Xét xử, Phong tước ban đất, Đại hội Diên Hồng 4 phe phái.
   - Thuế riêng từng tỉnh (`Miễn thuế / Chuẩn / Cao`), Dịch bệnh & Cách ly, Chợ Đen, Cây Công nghệ 3 nhánh 18 mục (4 Thời đại, tăng tầm tiếp tế BFS `14 → 18 → 22`), AI 4 tính cách & Chế độ Quan sát Observer 5x.
3. **Đại tu Đồ họa, Bản đồ & UI (`#41–#45`):**
   - Shader `world_map.gdshader`: Bóng mây trôi GPU (0 CPU) + Sóng biển phân tầng độ sâu.
   - `mega_map_view.gd`: Khói lửa công thành, hào quang vàng quanh Thủ đô người chơi, huy hiệu Hạm đội/Phong tỏa & biểu tượng Nổi loạn.
4. **Playtest Thực Chiến & Tự Nhận Xét (`PLAYTEST_REVIEW_REPORT.md`):**
   - Chơi thử 2 chiến dịch (Đại quốc Valoria & Tiểu quốc Myria `< 20` tỉnh) ở 3 độ phân giải (`1920×1080`, `1366×768`, iPhone `844×390`).
   - Phát hiện và sửa dứt điểm 3 vấn đề thực tế: lỗi nút `Xem Tỉnh Vùng Đất -1`, Quá tải Hành chính quá gắt ngay đầu game (`45 → 75 + Tech×10`), và nhịp kinh tế Tiểu quốc (`+15%` thuế nội địa).
5. **100-Suite Master QA & Stress-Test Đa Năm:**
   - Kết quả thực tế: **`ALL_100_SUITES_V5_MASTER_QA_PASSED`** (`100/100 PASS`, `0` lỗi, `301` vương quốc sau ly khai hữu cơ, `11.136` tỉnh, `11.700` nhân vật 2D Việt hóa, `avg_turn_ms = 7.6 ms`, `save_ms = 28.0 ms`, `load_ms = 34.0 ms`, Save v14 tương thích ngược 100%).
   - Đã xuất bản thành công `build/7King_Mega.exe` và triển khai `build/web/` live lên `gh-pages`.

# BÁO CÁO TỰ CHƠI THỬ & TỰ NHẬN XÉT THỰC CHIẾN (`PLAYTEST_REVIEW_REPORT.md`)
**Phiên bản chơi thử:** `v5.0` · **Độ phân giải kiểm tra:** `1920×1080`, `1366×768`, `iPhone 844×390`

---

## 1. TỔNG QUAN 2 CHIẾN DỊCH CHƠI THỬ

### Chiến dịch 1 — Đại Cường Quốc (*Vương quốc Valoria*, 85 tỉnh, Độ khó Bình Thường)
- **Ngoại giao mới (`#01–#10`):**
  - Bấm *Cải Thiện Quan Hệ* lần 1 với Valkvik thành công (`+12` quan hệ, `+5` tin cậy, tốn 8 Ngoại giao & 25 Vàng). Bấm lần 2 bị chặn ngay lập tức (`chờ 6 tháng nữa!`) → **triệt tiêu hoàn toàn lỗi spam quan hệ!**
  - *Lập Liên Minh* trả về điểm đánh giá công khai (`-7 điểm < +10 → TỪ CHỐI`) kèm tooltip phân rã từng lý do → không còn chuyện bấm 1 cái là liên minh khắp bản đồ!
  - *Gián điệp* chuyển sang tích lũy Mạng lưới Gián điệp (`0–100%`) và yêu cầu đủ 40 Vàng + 6 Điểm Ngoại giao.
- **Kinh tế, Công nghệ & Quân sự:**
  - Cây Công nghệ 3 nhánh 18 mục (`v50_02_tech_tree_18_1080p.png`) cực gọn, dễ nhìn, mở khóa ngay tăng tầm tiếp tế và thưởng thật.
  - 3 Đoàn Lính Đánh Thuê + Luyện Quân / Tách Đôi / Hợp Nhất (`v50_04_recruit_mercs_1080p.png`) thao tác 1 chạm mượt.

### Chiến dịch 2 — Tiểu Quốc (*Myria*, 17 tỉnh, Độ khó Khó)
- Kích hoạt đúng trạng thái `Underdog = true` (`+15%` Thủ quê hương, `-20%` Quân phí).
- Thuê thành công *Thiết Hổ Đánh Thuê Đoàn* (`720` quân xuất trận ngay tại Thủ đô không tốn nhân lực).
- Lãi ròng ban đầu đạt `+4 Vàng/tháng` (không bị âm nợ phá sản ngay từ đầu).

---

## 2. NHỮNG ĐIỂM CHƯA ỔN PHÁT HIỆN TRONG QUÁ TRÌNH CHƠI THỬ (CẦN SỬA NGAY Ở v5.1)

| # | Mức độ | Vấn đề phát hiện thực tế | Hướng khắc phục ngay ở `v5.1` |
|---|---|---|---|
| 1 | **Bug UI** | Trong ảnh `v50_01_diplomacy_overhaul_1080p.png`, khi mở hồ sơ một quốc gia trực tiếp mà chưa chọn tỉnh trước (`_selected_pid == -1`), nút hiển thị **`Xem Tỉnh Vùng Đất -1`**. | Khi `_selected_pid <= 0` hoặc không thuộc quốc gia đang xem, tự động dùng `capital_idx` của quốc gia đó (`Xem Thủ Đô <Tên>`). |
| 2 | **Cân bằng (Quá gắt đầu game)** | Valoria khởi đầu có 85 tỉnh nhưng `get_admin_capacity` mới là `45 + Tech×8 = 61`, khiến người chơi vừa vào game đã chịu **`60% Quá tải Hành chính`** (`v50_03_budget_balance_768p.png`). | Nâng sức chứa hành chính gốc lên **`75 + Tech×10`** + cộng thêm từ Công nghệ `ta_1` (`+8`), `ta_4` (`+15`), `ta_6` (`+25`) để đại quốc khởi đầu ổn định (`0–10%`) và chỉ bị Quá tải khi thật sự bành trướng mạnh! |
| 3 | **Cân bằng (Tiểu quốc hơi chậm)** | Tiểu quốc 17 tỉnh ở độ khó Khó chỉ lãi `+4 Vàng/tháng`, phải chờ gần 20 tháng mới đủ xây 1 công trình. | Bổ sung thưởng **`+15% Hiệu suất Thuế nội địa`** cho Tiểu quốc (`< 20` tỉnh) để nhịp chơi tiểu quốc linh hoạt và thú vị hơn. |

---

## 3. ĐÁNH GIÁ ĐỒ HỌA, BẢN ĐỒ & RESPONSIVE
- **Shader Bóng mây trôi + Sóng biển phân tầng + Hào quang Thủ đô:** Hoạt động mượt 60 FPS, không làm mờ chữ tỉnh.
- **Màn hình iPhone ngang (`844×390`, `v50_05_iphone_landscape_844x390.png`):** Toàn bộ Top Bar, 6 Chân dung Hội đồng, Outliner bên phải và bản đồ trung tâm hiển thị trọn vẹn, **0 lỗi cắt chữ hay chồng khung**.
- **Trạng thái sửa chữa:** Cả 3 mục trên đã được đưa vào **Giai đoạn 9 (`v5.1`)** để sửa dứt điểm ngay lập tức.

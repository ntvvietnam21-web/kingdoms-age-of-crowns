# HƯỚNG DẪN TRIỂN KHAI WEB PUBLIC (RENDER STATIC SITE) & XUẤT APK ANDROID
## KINGDOMS: THE AGE OF CROWNS (v1.5.0 · Build 2026.12.14)

## 1. Triển khai Web Public lên Render Static Site (Đã sẵn sàng `build/web/` + `render.yaml`)
Dự án đã được xuất sẵn thành **HTML5 / WebAssembly (Single-threaded, GL Compatibility WebGL 2.0) + PWA** tại `build/web/` (gồm `index.html`, `index.wasm` 38 MB, `index.pck` 50.5 MB, `index.manifest.json`, `index.service.worker.js`, `index.offline.html` và bộ icon PWA 144/180/512).

**Các bước để lấy URL công khai trên Render (2 phút):**
1. Tạo một repository GitHub mới (ví dụ `kingdoms-age-of-crowns`), sau đó push thư mục `build/web/` và `render.yaml` lên nhánh `main` (lưu ý: `index.pck` ~50.5 MB nằm dưới giới hạn 100 MB của GitHub, có thể push trực tiếp).
2. Vào **https://dashboard.render.com** → bấm **New +** → chọn **Blueprint** (hoặc **Static Site**).
3. Kết nối repository GitHub vừa tạo — Render sẽ tự đọc file [render.yaml](file:///c:/Users/ntvvi/Downloads/7King/render.yaml):
   - **Publish Directory:** `build/web`
   - **Headers:** tự động gán `Content-Type: application/wasm` cho `*.wasm` & cache tối ưu cho `*.wasm` / `*.pck`.
4. Bấm **Apply / Deploy** → Render tự cấp URL HTTPS công khai `https://kingdoms-the-age-of-crowns.onrender.com`.

## 2. Chạy thử bản Web ngay trên máy (Local HTTP Server)
```powershell
python -m http.server 8080 --directory "c:\Users\ntvvi\Downloads\7King\build\web"
```
Sau đó mở `http://localhost:8080` trên Chrome / Edge / trình duyệt điện thoại cùng mạng Wi-Fi.

## 3. Xuất file Android `.apk` (Preset `Android` đã cấu hình sẵn)
Máy hiện tại chưa cài Android SDK (`ANDROID_HOME`) và OpenJDK 17 nên Godot chưa đóng gói `.apk` trực tiếp được. Khi bạn cài Android Studio (SDK Platform 34 + Build-Tools) và OpenJDK 17 rồi khai báo đường dẫn trong Godot (`Editor → Editor Settings → Export → Android`), chỉ cần chạy 1 lệnh:
```powershell
godot4 --headless --path godot_project --export-release "Android" ../build/android/Kingdoms_TheAgeOfCrowns.apk
```

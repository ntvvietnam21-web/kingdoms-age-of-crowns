# KINGDOMS: THE AGE OF CROWNS — PROJECT RULES & STANDARDS

## 1. Tech Stack & Architecture Lock
- **Primary Engine:** Godot 4.5.1 (`GL Compatibility`, `canvas_items`, `expand`, base `1920x1080`) in `godot_project/`.
- **Release Targets:** Windows PC (`build/7King_Mega.exe`) + Public Web / iPhone / Android (`build/web/` deployed to `gh-pages`).
- **Simulation:** Struct-of-Arrays (`PackedArrays`) in `MegaSim` (`godot_project/scripts/mega/mega_sim.gd`) + modular subsystems in `godot_project/scripts/systems/`.
- **Map Rendering:** 1-Draw-Call GPU shader (`godot_project/shaders/world_map.gdshader`, 8192x4096 ID map + 256x64 LUT) + culled 2D `_draw()` overlays in `MegaMapView`.

## 2. Art Direction & Design Tokens
- **Style:** Illustrated Medieval Fantasy Grand Strategy (CK3 / EU4 / AoH3 / Knights of Honor II).
- **Palette:**
  - Panel Background: `Color(0.067, 0.067, 0.086, 0.90)`
  - Border Normal: `Color(0.769, 0.627, 0.353, 0.45)` | Strong: `0.85` | Hover/Active: `#E5C178`
  - Primary Text: `#F3EFE6` | Muted: `#A8A29E` | Gold Accent: `#E5C178`
  - Positive Rate: `#4ADE80` | Negative Rate: `#F87171` | Neutral: `#9CA3AF`
- **Frames:** Use 9-Slice ornate gold-corner frames (`_ornate_box`) for all primary HUD containers and modals.

## 3. Vietnamese Typography & Formatting
- **UI & Numbers:** `BeVietnamPro-Bold.ttf` (titles/numbers) + `BeVietnamPro-Regular.ttf` (body). Always verify full Vietnamese diacritics (`Ắ, Ằ, Ể, Ỗ, Ự`).
- **Cartography:** `CormorantGaramond-Bold.ttf` spaced uppercase dark atlas ink for province & sea labels.
- **Number Formatting:** Thousand-separator dots (`1.850`, `2.425`) and color-coded monthly rates (`/th`).
- **Naming Policy:** All characters and provinces are 100% Vietnamese and globally unique; character surnames strictly inherit from clan/father (`c_surname`).

## 4. Z-Index Layering
- `0`: World Map Shader & Terrain
- `10–15`: HUD Bars (Top Bar, Left Icon Rail, Outliner, Bottom Dock, 6-Portrait Council Bar, Paused Ribbon)
- `40–45`: Contextual Inspector (`left_card`), Map Mode Popup, Minimap
- `120`: Cursor-Following Floating Province Hover Tooltip (`MOUSE_FILTER_IGNORE`)
- `135–140`: Non-blocking War/Victory Banner & Toast Notifications
- `200`: Modal Overlays (Declare War, Royal Events, Outcome Reveal, Council Dispatch)

## 5. GDScript & Performance Discipline
- Always explicitly type variables extracted from untyped `Array` or `Dictionary` (avoid strict-typing parse errors in Godot 4.5).
- Always run `godot4.cmd --headless --path godot_project --import` after creating any new `class_name` script.
- Keep `avg_turn_ms < 8.0ms` across 300 kingdoms / 11,136 provinces and keep `build/web/index.pck < 35 MB`.
- Never break Save ZSTD backwards compatibility (`load_delta_compressed` must migrate older saves cleanly).

## 6. Mandatory Verification Before Release
- Run 28-Suite Headless QA (`qa_21_suites.gd`) — 0 errors, 100% pass.
- Capture and visually inspect screenshots at `1920x1080` and `1366x768` (zero text clipping, zero overlap, clickable map intact).
- Export BOTH `build/web/index.html` and `build/7King_Mega.exe`, commit, and push `main` + `gh-pages`.

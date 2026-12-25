# TASK-007 — Sửa Hitbox 3 Map, Đổi Ô Vàng Thành Dấu `!`, Chuyển Map Điện ảnh & 2 Tranh Cắt cảnh Pixel (Phương án B)

- **Mã phiếu:** `TASK-007`
- **Trạng thái:** `READY` *(Chủ dự án đã duyệt Phương án B ngày 25/12/2026)*
- **Vai trò Worker:** `Map, Hitbox & Cinematic Transitions Worker` (Godot 4.7.2 + Pixel Art Cutscenes)
- **Ngày giao:** 25/12/2026
- **Mục tiêu:** Giải quyết dứt điểm 3 yêu cầu trực tiếp từ chủ dự án & phần tồn đọng Map/Gameplay của [REPORT-003](../reports/REPORT-003-blind-player-playtest.md):
  1. Căn chuẩn **hitbox va chạm** (Map 1 hết xuyên ghế, Map 2 khớp cổng/tường rào) và **hitbox tương tác** (Map 3 biển sơ đồ cầu dao, điểm lưu Ngày 2/3, ẩn Chú Bảy Chiều Ngày 3, xóa nhãn meta, ẩn Sang trong tủ nấp).
  2. Thay khối chữ nhật vàng `PhoneIndicator` ở Map 1 thành **biểu tượng dấu chấm than `!` sắc nét**.
  3. Nâng cấp toàn bộ phân cảnh **chuyển Map / chuyển Ngày** thành hệ thống **Thẻ Chương Điện ảnh + Camera lướt nhẹ + Viền Letterbox**, kèm **2 tranh cắt cảnh pixel 2D phong cách 2005** (Sang lên xe khách về Bến Lức & Bão đêm cúp điện xưởng may).

---

## 1. Bối cảnh & Tóm tắt Mốc Hiện tại (`G7.2a`)

- **`TASK-005` (`DONE`):** Giao diện Front-End UI/UX & VFX 2D đã đạt **`222/222`** test Godot, `Be Vietnam Pro` OFL + `red_dress_theme.tres` khớp Figma. **Tuyệt đối không làm hỏng hoặc ghi đè thẩm mỹ của `TASK-005`.**
- **Nguyên nhân gốc đã xác minh:**
  - `Map1Ptit.tscn` & `Map2Gate.tscn` dán tranh nền (`map1_ptit_art.png`, `map2_gate_art.png`) ở `z_index = 20` đè lên TileMap cũ có ít ô va chạm → Sang đi xuyên thẳng qua hàng ghế xanh/nâu sân lễ PTIT và rìa cổng xưởng.
  - `Map1Ptit.tscn:184` dùng `PhoneIndicator` là `ColorRect` vàng trơn `8×12px` bám vai Sang.
  - `GameSession.gd:123` hiện chỉ fade đen `0.09s` (`180ms` tổng), còn `Map3Day.gd:206` gọi thẳng `get_tree().reload_current_scene()` khiến chuyển Ngày 1 → Ngày 2 → Ngày 3 bị giật khung không có hiệu ứng.
  - `REPORT-003` phát hiện `clue_breaker_diagram` ở Khu Máy may lệch sang trái 4 ô gạch so với biển tường (`pt_25` vs `pt_28`), điểm lưu Ngày 2 lệch với Chiều Ngày 3 (`pt_12`), Chú Bảy vẫn đứng Sảnh Chiều Ngày 3 sau khi xin nghỉ, và nhãn thoại còn ghi meta `(Bảo vệ — Ngày 1 khỏe mạnh)`.

---

## 2. Yêu cầu Triển khai Chi tiết (4 Nhóm Việc)

### Nhóm 1 — Sửa Hitbox Va chạm & Hitbox Tương tác Cả 3 Map
1. **Map 1 (`Map1Ptit.tscn` — Khớp 1-1 với `map1_ptit_art.png`):**
   - Inspect trực tiếp kích thước & tọa độ thật của `godot/assets/maps/map1_ptit_art.png` (dãy ghế xanh/nâu bên trái, bên phải, bục sân khấu phía trên, tán cây/hàng rào biên).
   - Dựng lớp va chạm (`StaticBody2D` + các `CollisionShape2D` gọn sạch theo đúng khối ghế, bục, cây) để Sang **đi mượt trên lối đi gạch đỏ chính giữa và các lối ngang hợp lệ, TUYỆT ĐỐI không xuyên qua ghế, bục hay cây**.
   - Kiểm tra `Points/spawn_sang` nằm giữa sàn trống không dính collider nào.
2. **Map 2 (`Map2Gate.tscn` — Khớp 1-1 với `map2_gate_art.png`):**
   - Inspect trực tiếp `godot/assets/maps/map2_gate_art.png`; đặt/chỉnh collider tường rào xưởng, cổng sắt, xe/lề đường hai bên khớp ảnh thật để Sang chỉ đi được trên đường vào cổng gặp Tiến & Chủ xưởng (không đi xuyên rào hay ra khỏi đường nhựa).
   - Kiểm tra hitbox tương tác với Chủ xưởng (`dist_owner`) vừa tầm đứng trước mặt Chủ xưởng, dễ bấm `[E] Chào chủ xưởng` không bị cấn tường.
3. **Map 3 (`Map3Day.tscn`, `Map3Night.tscn`, `Map3Day.gd`, `Map3Night.gd` + Đồng bộ 3 bản Tiled):**
   - **Sửa lệch hitbox biển sơ đồ cầu dao (`clue_breaker_diagram`):** Kiểm tra vị trí tile biển sơ đồ treo tường ở Khu Máy may trong `PropsLowLayer` và dời `clue_breaker_diagram` về **đúng ngay trước mặt biển** (bán kính tương tác hợp lý `~44–48px`) trên **cả 3 tệp bản đồ** (`public/assets/maps/map3_factory.tmx`, `public/assets/maps/map3_factory.tmj`, `godot/assets/maps/map3_factory.tmj`) và cả `Map3Day.tscn` + `Map3Night.tscn`.
   - **Thống nhất 1 điểm lưu duy nhất ở Phòng Quản lý** (`save_checklist_manager` tại bàn sổ Phòng Quản lý) cho xuyên suốt Ngày 1, Ngày 2, Chiều Ngày 3 và Đêm Ngày 3; đảm bảo đứng ngay cạnh bàn sổ đều hiện `[E]` rõ ràng và nhất quán.
   - **Kiểm tra lại vùng tương tác các điểm kiểm kê/manh mối chính** (`audit_sewing_hall`, `audit_fabric_storage`, `clue_note_power_code`, `panel_power_room`, `safe_owner_room`, tủ nấp, cửa thoát) để không bị cấn bàn/kệ không bấm được `[E]` khi đứng sát mặt trước vật thể.
   - **Sửa 3 chi tiết gameplay nhỏ từ `REPORT-003` & `REPORT-005`:**
     - Ẩn sprite `NPCs/ChuBay` ở Sảnh vào **sau khi** Chú Bảy nói lời bàn giao & xin nghỉ Chiều Ngày 3 (`Map3Day.gd`).
     - Bỏ chữ meta `(Bảo vệ — Ngày 1 khỏe mạnh)` → đổi tự nhiên thành `Chú Bảy (Bảo vệ)` (`Map3Day.gd`).
     - Khi Sang đang nấp trong tủ (`isHiding == true` ở `Map3Night.gd`), ẩn `Player/Sprite2D` (`visible = false`, hiện lại ngay khi bước ra) để qua khe nan tủ (`locker_slats`) không thấy Sang đứng lộ giữa sàn.

### Nhóm 2 — Đổi Ô Vuông Vàng Map 1 Thành Dấu Chấm Than (`!`) Sắc Nét
- Trong `Map1Ptit.tscn` & `Map1Ptit.gd`:
  - Xóa/thay thế `ColorRect` vàng trơn `PhoneIndicator` bằng một **biểu tượng dấu chấm than `!` sắc nét** (dùng `PanelContainer`/`Control` hoặc sprite pixel-art gọn có nền khung nhỏ tối hoặc viền đậm tương phản cao với ký tự `!` vàng sáng `#FDE047` dùng font `Be Vietnam Pro Bold` / pixel crisp).
  - Đặt neo gọn phía trên đầu/vai Sang (`Vector2(0, -40)` hoặc lệch nhẹ trên phải), có hiệu ứng **nảy + rung nhẹ theo nhịp chuông điện thoại** (`sin` mượt + pulse nhỏ).
  - Khi bấm `[E]` nghe máy → **ẩn ngay lập tức** (cùng lúc tắt chuông).

### Nhóm 3 — Chuyển Map & Chuyển Ngày Chuyên Nghiệp (Cinematic Chapter Card + Camera Glide + Letterbox)
- **Nâng cấp `GameSession.gd` (`SceneTransitionLayer` — bỏ qua an toàn ở `--headless`):**
  - Thêm hàm chuyển cảnh có tiêu đề chương (ví dụ `transition_to_scene(scene_key: String, transition_meta: Dictionary = {})` vẫn tương thích ngược 100% với `go_to_scene(scene_key)` cũ!).
  - **Nhịp chuyển cảnh chuyên nghiệp (3 bước mượt):**
    1. **Mờ đen vào (`0.35s`, `TRANS_CUBIC`):** Khóa input di chuyển để nhân vật không trôi.
    2. **Màn Thẻ Chương / Địa điểm (`1.2–1.5s`, cho bấm `E`/`Space` qua sớm sau `0.5s`):** Nền đen sâu `#06080D`, dòng phụ nhỏ màu đỏ sáng (`LONG AN · NĂM 2005`), đường kẻ đỏ mảnh mở rộng từ tâm (`0.3s`), tiêu đề chính sắc nét (font `Be Vietnam Pro Bold`) và dòng dẫn 1 câu ngắn.
       - *Biến thể đặc biệt khi chuyển sang Đêm Ngày 3 (`is_blackout = true`):* Có hiệu ứng **chớp tắt ánh đèn huỳnh quang 2 nhịp ngắn (`~0.35s`)** rồi tắt hẳn sang đen trước khi hiện thẻ `ĐÊM NGÀY 3 — CÚP ĐIỆN`.
    3. **Đổi scene & Mờ mở (`0.4s`):** Khi scene mới vừa hiện ra, Camera2D thực hiện **Camera Glide / Zoom-in nhẹ** (`zoom` từ `1.28 → 1.38` trong `0.55s` `TRANS_QUAD / EASE_OUT`) tạo cảm giác vào cảnh điện ảnh mượt mà!
  - **Thay toàn bộ `reload_current_scene()` giật cục ở `Map3Day.gd`:** Chuyển Ngày 1 → Ngày 2 và Ngày 2 → Chiều Ngày 3 đều đi qua `GameSession.transition_to_scene("map3_day", ...)` với Thẻ Chương tương ứng:
    - `Map 1 → Map 2`: `LONG AN · NĂM 2005` / `BẾN XE MIỀN TÂY → BẾN LỨC`
    - `Map 2 → Map 3 Ngày 1`: `XƯỞNG MAY BẾN LỨC · 2005` / `NGÀY 1 — NHẬN VIỆC & KIỂM KÊ`
    - `Ngày 1 → Ngày 2`: `XƯỞNG MAY BẾN LỨC · 2005` / `NGÀY 2 — ĐIỀM BÁO`
    - `Ngày 2 → Chiều Ngày 3`: `XƯỞNG MAY BẾN LỨC · 2005` / `CHIỀU NGÀY 3 — BÀN GIAO CA ĐÊM`
    - `Chiều Ngày 3 → Đêm Ngày 3`: `MẤT ĐIỆN TOÀN XƯỞNG` / `ĐÊM NGÀY 3 — SINH TỒN` *(biến thể chớp tắt điện)*

### Nhóm 4 — 2 Tranh Minh Họa Cắt Cảnh Pixel 2D Phong Cách 2005 (Phương án B) & Letterbox
- **Tạo 2 tranh minh họa 2D pixel art sắc nét (`16:9` đồng bộ phong cách `flashback_2002_1..3.png` và [DESIGN.md](../../../DESIGN.md), KHÔNG 3D/WebGL):**
  1. `godot/assets/sprites/cutscene_bus_2005.png`: Cảnh sáng sớm năm 2005 — Sang xách ba lô lên chuyến xe khách cũ miền Tây hướng về Bến Lức, Long An (tông nắng sớm ấm, màu sắc mộc mạc thập niên 2000).
  2. `godot/assets/sprites/cutscene_blackout_2005.png`: Cảnh chiều tối chuyển đêm — xưởng may Bến Lức chìm trong mưa lớn, tia chớp lóe qua hàng cửa sổ Hành lang Kính khi toàn xưởng cúp điện (tông xanh đen lạnh `#07090E`, tương phản mạnh với ban ngày).
- Ghi đầy đủ nguồn gốc/phương thức tạo (tự vẽ/sinh cục bộ cho dự án, sạch bản quyền) vào `godot/assets/sprites/PROVENANCE.md`.
- **Nâng cấp `GameHUD.show_cutscene(...)` (giữ nguyên 100% Theme `TASK-005`):**
  - Bổ sung hỗ trợ hiển thị **viền đen điện ảnh trên/dưới (Letterbox)** và khung ảnh `TextureRect` (`TEXTURE_FILTER_LINEAR` mượt không răng cưa) khi cắt cảnh có truyền `imagePath`:
    - Dùng `cutscene_bus_2005.png` cho cắt cảnh mở đầu `Map2Gate.gd` (bến xe Miền Tây → Bến Lức — **che kín nền cổng phía sau bằng nền tối điện ảnh** để không lộ cảnh cổng xưởng trước khi xuống xe!).
    - Dùng `cutscene_blackout_2005.png` cho cắt cảnh chuyển sang đêm/cúp điện trước khi vào `Map3Night`.

---

## 3. File Whitelist & Forbidden Scope

- **File Whitelist (ĐƯỢC PHÉP SỬA / TẠO):**
  - `godot/scenes/Map1Ptit.tscn`, `godot/scripts/maps/Map1Ptit.gd`
  - `godot/scenes/Map2Gate.tscn`, `godot/scripts/maps/Map2Gate.gd`
  - `godot/scenes/Map3Day.tscn`, `godot/scripts/maps/Map3Day.gd`
  - `godot/scenes/Map3Night.tscn`, `godot/scripts/maps/Map3Night.gd`
  - `godot/scripts/core/GameSession.gd`
  - `godot/scenes/ui/GameHUD.tscn`, `godot/scripts/ui/GameHUD.gd` *(chỉ thêm khung ảnh + Letterbox cho `show_cutscene`, giữ nguyên 100% Theme/Focus/Anti-Overflow của `TASK-005`)*
  - `godot/assets/sprites/cutscene_bus_2005.png` *(mới)*, `godot/assets/sprites/cutscene_blackout_2005.png` *(mới)*, `godot/assets/sprites/PROVENANCE.md` *(mới/cập nhật)*
  - `public/assets/maps/map3_factory.tmx`, `public/assets/maps/map3_factory.tmj`, `godot/assets/maps/map3_factory.tmj` *(BẮT BUỘC đồng bộ 100% cả 3 bản!)*
  - `godot/tests/TestDayScenes.gd`, `godot/tests/TestNightAndAI.gd` *(bổ sung test mới, cấm xóa/làm yếu test cũ)*
  - `.agents/pm/reports/REPORT-007-map-hitbox-transitions-art.md`
- **Forbidden Scope (CẤM ĐỤNG):**
  - Mảng Audio: `godot/scripts/audio/*`, `godot/assets/audio/*`, `godot/tests/TestAudioSystem.gd` *(dành riêng cho `TASK-006`)*
  - Mảng UI khác của `TASK-005`: `godot/scripts/ui/TitleMenu.gd`, `godot/scripts/ui/NightUI.gd`, `godot/scripts/ui/SettingsModal.gd`, `godot/assets/ui/*`, `godot/project.godot`
  - `src/*`, `tests/*`, `config/balance.json`, `public/assets/maps/ĐỀ TRIẾT.doc`
  - Toàn bộ sổ quản lý PM: `.agents/pm/BOARD.md`, `TASKS.md`, `TESTING.md`, `DECISIONS.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md`, `HUONG_DAN_CHO_TOI.md`
  - Dữ liệu người chơi thật `%APPDATA%\RED-DRESS-2005\save_slot.json`, `endings_history.json`, `settings.json`.
  - **CẤM khôi phục quy tắc cũ** tại `DECISIONS.md` mục 2 (`705`, `II→III→I`, 3 kết thúc cũ, minimap v1, phím ảo Windows v1, `RoomLabels` nổi đè map).

---

## 4. Tiêu chí Hoàn thành (Definition of Done) & Lệnh Kiểm chứng Bắt buộc

1. **SHA-256 `%APPDATA%\RED-DRESS-2005\save_slot.json` & `endings_history.json`** trước và sau — bất biến 100%.
2. **Chạy thật đủ 5/5 bộ test Godot (`Godot_v4.7.2-stable_win64_console.exe --headless`)** — phải **100% PASS** (`>= 222` assertions + các test mới kiểm: va chạm ghế Map 1, biểu tượng `!`, hitbox `clue_breaker_diagram`, ẩn Chú Bảy Chiều Ngày 3, ẩn Sang trong tủ nấp, `SceneTransitionLayer` & 2 ảnh cắt cảnh tồn tại).
3. **Chạy thật kiểm chuẩn đồng bộ bản đồ & giả lập không kẹt đường:**
   - `npm run typecheck` (exit `0`)
   - `npm test` (**21/21 pass**, đặc biệt `tests/asset-sync.test.ts` **3/3 pass** chứng minh 3 bản `map3_factory` đồng bộ byte-to-byte!)
   - `npm run sim` (**560/560 pass**, `0` kẹt đường, đủ 5 kết thúc)
4. **Kiểm chứng trực quan bằng tối thiểu 6 ảnh chụp OpenGL thật (`1280×720`)** lưu tại `user://screenshots/t07_*.png`:
   - `t07_01_map1_exclamation_and_chairs.png`: Map 1 thấy rõ dấu chấm than **`!`** thay ô vàng và Sang bị chặn đúng mép dãy ghế (không xuyên ghế).
   - `t07_02_transition_chapter_card.png`: Màn Thẻ Chương điện ảnh khi chuyển Map (`LONG AN · NĂM 2005` + vạch đỏ + tiêu đề sắc nét).
   - `t07_03_cutscene_bus_2005.png`: Cắt cảnh Letterbox kèm tranh pixel `cutscene_bus_2005.png` (nền tối sạch không lộ cổng phía sau).
   - `t07_04_map3_breaker_clue_hitbox.png`: Đứng ngay dưới biển sơ đồ cầu dao ở Khu Máy may hiện đúng `[E] Xem biển sơ đồ cầu dao`.
   - `t07_05_cutscene_blackout_2005.png`: Cắt cảnh cúp điện kèm tranh pixel `cutscene_blackout_2005.png` (hoặc thẻ chuyển Đêm Ngày 3).
   - `t07_06_night_locker_sang_hidden.png`: Trong tủ nấp Đêm Ngày 3, Sang đã ẩn sạch khỏi sàn (chỉ còn góc nhìn qua khe nan tủ).
5. **Ghi báo cáo đầy đủ kèm log chạy thật & `git diff --stat` vào:**
   `.agents/pm/reports/REPORT-007-map-hitbox-transitions-art.md` *(không tự sửa sổ quản lý của PM)*.

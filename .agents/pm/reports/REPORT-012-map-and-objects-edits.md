# REPORT-012 — Sửa lỗi M1–M6 & Vẽ lại toàn bộ Map 3 (`80×60`)

- **Phiếu giao việc:** `.agents/pm/tasks/TASK-012-interactive-map-objects-polish.md`
- **Ngày hoàn tất:** 2026-12-26
- **Worker:** Godot Map, Hitbox & Objects Worker (Godot **4.7.2**)

---

## 1. Trạng thái

**`READY_FOR_PM_REVIEW`**

> **Lưu ý quan trọng cho PM (Ngoài phạm vi Whitelist):** `npm test` đạt **19/21**, chỉ thất bại đúng **2 dòng khẳng định kích thước cứng `60×45`** nằm ngoài Whitelist (`tests/asset-sync.test.ts:123` và `tests/map-and-simulation.test.ts:30`) do Map 3 đã được chủ dự án duyệt mở rộng lên **`80×60`**. Toàn bộ **5/5 bộ kiểm thử Godot (`273 passed, 0 failed`)**, **`npm run typecheck`**, **`npm run sim` (`560/560`, 0 kẹt đường, đủ 5 kết thúc)** và kiểm tra đồng bộ `.tmj`/`.tmx` đều **ĐẠT 100%**.

---

## 2. Tóm tắt công việc đã làm

### A. Sửa đủ 6 lỗi `M1–M6` từ `REPORT-011`
- **M1 (`Map1Ptit.tscn`):** Tắt va chạm ẩn trên `WallsLayer`/`PropsLowLayer`; chỉnh `CollisionObstacles/LeftChairs` (`x=127`, mép phải `204`) và `RightChairs` (`x=511`, mép trái `434`). Kiểm chứng: `M1_STOP_X=208.50` (`t12_m1_chairs.png`).
- **M2 (`Map2Gate.tscn`):** Tắt va chạm ẩn trên `WallsLayer`/`PropsLowLayer`; cân xứng lề đường (`LeftUpper 124/248`, `RightUpper 516/248`, `LeftLower 108/216`, `RightLower 532/216`); thêm `StaticBody2D` (`CircleShape2D`, `radius=6.5`) cho `NPCs/Tien` và `NPCs/Owner`. Kiểm chứng: `M2_STOP_AT_OWNER_Y=225.00` (`t12_m2_gate_npcs.png`).
- **M3 (Map 3 Day):** Chuyển `npc_sen_lei` và `npc_su_an` ra hàng gạch trống giữa xưởng may (đã bảo toàn trong bản vẽ lại `80×60`: `(42,34)` và `(45,34)`).
- **M4 (`Map3Day.tscn`, `Map3Night.tscn`):** Đặt `clue_frag_3` ra sàn gỗ trống `(36,10)` (`576..608, 160..192`); thêm `SafeFrontStopper` (`StaticBody2D`, `RectangleShape2D(32,28)`) tự căn theo `Points/puzzle_safe` (`position=(720, 110)` trong bản `80×60`). Kiểm chứng: `M4_STOP_AT_SAFE_Y=130.503952026367` với `safe_pt=(720, 112)` (`t12_m3n_owner_safe_frag3.png`).
- **M5 (`Map3Day.gd`, `Map3Night.gd`):** Đồng nhất bán kính tương tác `save_checklist_manager` thành `48.0` ở cả Ngày và Đêm.
- **M6 (`Map3Night.gd`):** Mở rộng bán kính `[E]` cho toàn bộ 5 điểm nấp từ `40.0` lên `50.0`.

### B. Vẽ lại & nâng cấp toàn bộ Map 3 (`60×45` → `80×60` ô, `1280×960` px)
Theo bản thiết kế được chủ dự án duyệt:
- **Nâng cấp tileset `godot/assets/maps/red_dress_tileset.png` (`256×64`, giữ nguyên GID `1..30`):** Nét gạch gỗ ấm, bê tông kho công nghiệp, gạch men sảnh, gạch phòng vệ sinh, khung cửa kính, bàn máy may, kệ vải 3 màu, biển báo treo tường.
- **Đồng bộ 5 nơi cho Map 3:**
  1. `public/assets/maps/map3_factory.tmj` (`80×60`, 4 lớp gạch × `4800` ô, `47` đối tượng)
  2. `godot/assets/maps/map3_factory.tmj` (sao chép giống từng byte — cùng SHA-256)
  3. `public/assets/maps/map3_factory.tmx` (`80×60`, XML CSV khớp 100% 4 lớp gạch và 47 đối tượng)
  4. `godot/scenes/Map3Day.tscn` (`1280×960`, `SafeFrontStopper`, `NPCs/*`, `GameHUD`, không đụng `Map1Ptit.tscn`/`Map2Gate.tscn`)
  5. `godot/scenes/Map3Night.tscn` (`1280×960`, `SafeFrontStopper`, `PoweredLights`, `FragmentMarkers`, `Ghost`, `NightDarkness`, `NightUI`)
- **Cập nhật đúng 2 assert cũ trong test Godot:**
  - `godot/tests/TestDayScenes.gd:171` & `godot/tests/TestNightAndAI.gd:120`: cập nhật vị trí `clue_note_breaker_order` từ `Vector2(456, 296)` sang **`Vector2(560, 384)`** (ngay trước biển cầu dao tại `(34, 22)` của bản `80×60`).
- **Tọa độ phòng & điểm tương tác chính trên Map 3 (`80×60`):**
  - `electrical_room` (`x=5..20, y=5..16`): `puzzle_combo_lock (7,6)`, `puzzle_breaker (8,6)`
  - `owner_office` (`x=31..48, y=5..16`): `hide_office_cabinet (33,6)`, `puzzle_safe (44,6)` (`px=720,112`), `clue_frag_3 (36,10)`
  - `restroom_old_storage` (`x=58..73, y=5..16`): `door_side_gate (64,5)`, `hide_restroom_stall (60,6)`, `clue_destiny_notebook (71,7)`, `npc_co_ba (65,11)`
  - `glass_corridor` (`x=11..15, y=17..44`): `zone_tutorial_window_break (11,22)`, `hide_tutorial_locker (14,30)`
  - `sewing_hall` (`x=27..52, y=23..39`): biển báo `(34,22)`, `clue_note_breaker_order (34,23)` (`px=560,384`), `audit_sewing_hall (39,28)`, `clue_frag_1 (31,38)`, `hide_sewing_table (49,31)`, `npc_chi_tu (34,29)`, `npc_sen_lei (42,34)`, `npc_su_an (45,34)`
  - `fabric_storage` (`x=58..75, y=35..51`): 3 dãy kệ xoay vòng (`x=61..62, 66..67, 71..72, y=39..43`), `audit_fabric_storage (64,46)`, `clue_frag_2 (69,49)`, `hide_storage_cabinet (73,48)`
  - `lobby_guard` (`x=29..50, y=45..55`): `door_main (38,54)`, `clue_note_power_code (31,52)`, `npc_chu_bay (34,51)`, `spawn_sang_day1 (40,52)`, `zone_eavesdrop_day2 (52,46)`, `npc_worker_group (54,47)`
  - `manager_room` (`x=5..19, y=45..55`): `save_checklist_manager (8,48)`, `spawn_sang_manager (12,49)`

---

## 3. Danh sách tệp đã sửa trong `TASK-012`

- `godot/assets/maps/red_dress_tileset.png` (nâng cấp pixel art, re-import OK)
- `godot/assets/maps/red_dress_tileset.tres` (tái tạo qua script rebuild)
- `public/assets/maps/map3_factory.tmj`
- `godot/assets/maps/map3_factory.tmj`
- `public/assets/maps/map3_factory.tmx`
- `godot/scenes/Map1Ptit.tscn` (`M1`)
- `godot/scenes/Map2Gate.tscn` (`M2`)
- `godot/scenes/Map3Day.tscn` (`M3/M4` + `80×60`)
- `godot/scenes/Map3Night.tscn` (`M4` + `80×60`)
- `godot/scripts/maps/Map3Day.gd` (`M5`)
- `godot/scripts/maps/Map3Night.gd` (`M5/M6`)
- `godot/tests/TestDayScenes.gd` (cập nhật `clue_note_breaker_order`)
- `godot/tests/TestNightAndAI.gd` (cập nhật `clue_note_breaker_order`)
- Báo cáo này: `.agents/pm/reports/REPORT-012-map-and-objects-edits.md`

*(Ghi chú: Các tệp Audio/HUD/PM khác xuất hiện trong `git status --short` là thay đổi tồn đọng từ các phiếu `TASK-006/008/009/011` chưa commit, Worker `TASK-012` không động chạm vào.)*

---

## 4. Bằng chứng kiểm chứng thực tế

### 4.1. 5/5 bộ kiểm thử Godot 4.7.2 (`--headless`) — **273 passed, 0 failed**
```text
=== TestCoreRules.gd ===
GODOT_CORE_TESTS: 54 passed, 0 failed
EXIT=0
=== TestDayScenes.gd ===
GODOT_DAY_SCENES_TESTS: 97 passed, 0 failed
EXIT=0
=== TestNightAndAI.gd ===
GODOT_NIGHT_AND_AI_TESTS: 74 passed, 0 failed
EXIT=0
=== TestPlatformAndUpdater.gd ===
GODOT_PLATFORM_UPDATER_TESTS: 17 passed, 0 failed
EXIT=0
=== TestAudioSystem.gd ===
GODOT_AUDIO_TESTS: 31 passed, 0 failed
EXIT=0
```

### 4.2. Kiểm tra đồng bộ `.tmj` / `.tmx` (`80×60`, 4 lớp, 47 đối tượng)
```text
PUBLIC_TMJ_SHA256=AD7405BCFB244383B7A3F93D5540D23F5410DEE224E429B435C50023F9142EDD
GODOT_TMJ_SHA256=AD7405BCFB244383B7A3F93D5540D23F5410DEE224E429B435C50023F9142EDD
TMJ_BYTE_IDENTICAL=True
TMJ_DIM= 80 x 60 TMX_DIM= 80 x 60
TILE_LAYERS_COUNT= 4 vs 4
LAYER floor MATCH= True len= 4800
LAYER walls MATCH= True len= 4800
LAYER props_low MATCH= True len= 4800
LAYER props_high MATCH= True len= 4800
OBJECTS_COUNT= 47 vs 47 MATCH= True
```

### 4.3. `npm run typecheck`, `npm run sim`, `npm test`
```text
TYPECHECK_EXIT=0

Nguồn bản đồ      : C:\Red-dress\public\assets\maps\map3_factory.tmj (80x60 ô)
Tổng lượt giả lập : 560
Đạt (không kẹt)   : 560
Số lượt bị kẹt    : 0
Kiểm chuẩn Map 3  : HỢP LỆ
Bỏ qua thoại phụ  : CÓ (100% đường đi độc lập)
Phân bổ 5 kết thúc đạt được: {
  bad_ending: 160,
  thoat_than_trong_dem: 80,
  ho_so_dang_do: 80,
  chan_tuong_1: 160,
  chan_tuong_2: 80
}
SIM_EXIT=0

npm test: Test Files 2 failed | 4 passed (6), Tests 2 failed | 19 passed (21), TEST_EXIT=1
  - FAIL tests/asset-sync.test.ts:123 -> expected 80 to be 60 (hardcoded 60x45)
  - FAIL tests/map-and-simulation.test.ts:30 -> expected 80 to be 60 (hardcoded 60x45)
```

### 4.4. Ảnh chụp OpenGL thật (`1920×1080`, NVIDIA GeForce RTX 3050)
Đường dẫn: `%APPDATA%\RED-DRESS-2005\screenshots\`
- Đợt `M1–M4`: `t12_m1_chairs.png`, `t12_m2_gate_npcs.png`, `t12_m3d_sewing_hall.png`
- Đợt `80×60` mới:
  - `t12_m3_sewing_hall.png` (xưởng may 3 hàng máy, 3 NPC trên lối đi sạch)
  - `t12_m3_fabric_storage.png` (kho vải 3 dãy kệ xoay vòng)
  - `t12_m3_owner_office.png` (phòng chủ xưởng, sàn gỗ, 2 két, biển báo cửa)
  - `t12_m3_manager_room.png` (phòng quản lý, bàn lưu, sàn gỗ ấm)
  - `t12_m3_lobby_guard.png` (sảnh bảo vệ, Chú Bảy, cổng chính)
  - `t12_m3n_owner_safe_frag3.png` (đêm 3 có điện, Sang dừng trước két tại `y=130.50`, prompt `[E] Mở khóa Két điện tử Phòng Chủ xưởng`, `frag_3` nằm rõ trên sàn trống)

---

## 5. Xác nhận an toàn dữ liệu

- **SHA-256 dữ liệu người chơi thật `%APPDATA%\RED-DRESS-2005\` bất biến 100% so với mốc đầu phiên:**
  - `save_slot.json (1229 B)`: `37017673ADA445A5E2CA4D5916FD619825FE1467336478A8206EEEF94FC10342`
  - `endings_history.json (114 B)`: `F0EB37B0FD9B5AC82BE80B4DCB5A91C63BE799DC0BBE5784934CCE60DE8BAFE0`
  - `settings.json (117 B)`: `80F5A0D35A668F2346198652A0072044304F52E8A0F6D1DB9E15221CB58DF69C`
- Không sửa sổ quản lý PM (`BOARD.md`, `TASKS.md`, `TESTING.md`, `DECISIONS.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md`, `HUONG_DAN_CHO_TOI.md`).
- Không đụng HUD/UI (`GameHUD`, `NightUI`, `TitleMenu`, `SettingsModal`, `assets/ui`, `project.godot`), Audio, `src/`, `tests/`, `config/`, `ĐỀ TRIẾT.doc`.
- Không chạy `git commit`, `git push` hoặc xuất `.exe`.
- Không khôi phục bất kỳ quy tắc cũ nào tại `DECISIONS.md` mục 2.

---

## 6. Phát hiện ngoài phạm vi (để PM xử lý)

1. **`tests/asset-sync.test.ts:123-126` & `tests/map-and-simulation.test.ts:30-31`:** Đang viết cứng kích thước cũ `60×45`. PM cần mở phiếu nhỏ (hoặc tự cập nhật 2 cặp số này) sang `80×60` để `npm test` xanh lại `21/21`.
2. **`godot/scripts/maps/GenerateMapScenes.gd`:** Giá trị mặc định khi tạo scene vẫn ghi `60` và `45` (tuy nhiên khi đọc từ `.tmj` đã tự lấy `tmj.get("width")`). Nên cập nhật mặc định và thêm `SafeFrontStopper` vào hàm dùng chung nếu sau này còn tái sinh scene tự động.
3. **Điểm đánh dấu `Points/sewing_hall`:** Khi chụp ảnh dịch chuyển nhân vật thẳng vào tâm `Points/sewing_hall`, hình nhân đứng trùng lên 1 bàn máy may (không ảnh hưởng spawn thật của người chơi vì spawn thật là `spawn_sang_day1` và `spawn_sang_manager`, BFS ma vẫn chạy đạt 100%). Nếu muốn đẹp hơn khi dịch chuyển QA, PM có thể cho dời tâm `room_zone` hoặc dịch `sewing_hall` xuống giữa lối đi 1 ô.

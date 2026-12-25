# REPORT-007 — Báo cáo Nghiệm thu `TASK-007` (Sửa Hitbox 3 Map, Đổi Ô Vàng Thành Dấu `!`, Chuyển Map Điện ảnh & 2 Tranh Cắt Cảnh Pixel 2005 — Phương án B)

- **Mã phiếu:** `TASK-007` ([TASK-007-map-hitbox-transitions-art.md](../tasks/TASK-007-map-hitbox-transitions-art.md))
- **Vai trò thực thi:** `Map, Hitbox & Cinematic Transitions Worker` (Godot 4.7.2 + Pixel Art Cutscenes)
- **Ngày hoàn thành:** 25/12/2026
- **Trạng thái:** **`READY_FOR_PM_REVIEW` (`PASS`)**

---

## 1. Tóm tắt Công việc Đã làm (Đủ 4 Nhóm Phương án B)

| Nhóm việc | Hạng mục đã thực hiện | Kết quả |
| :--- | :--- | :---: |
| **Nhóm 1 — Hitbox 3 Map & Gameplay nhỏ** | • **Map 1 (`Map1Ptit.tscn`):** Dựng `CollisionObstacles` (`StaticBody2D` gồm 9 `RectangleShape2D`) khớp 1-1 tranh nền `map1_ptit_art.png` (`640×480`): bục sân khấu, 2 tán cây góc trên, 2 khối ghế xanh/nâu trái & phải (`x=58..212` và `428..582`, `y=236..420`), 2 hàng cây rìa, 2 bồn hoa đáy.<br>• **Map 2 (`Map2Gate.tscn`):** Dựng `CollisionObstacles` (`StaticBody2D` gồm 5 `RectangleShape2D`) khớp 1-1 `map2_gate_art.png` (`640×480`): tường rào/cổng phía trên (`y=0..134`) và 4 vùng rào/bụi cây/cột điện hai bên đường nhựa.<br>• **Map 3 (`Map3Day/Night.tscn/.gd` + 3 bản Tiled):** Dời `clue_note_breaker_order` từ `(384, 304)` sang `(440, 280)` (tâm `(456, 296)`) — ngay trước mặt biển sơ đồ cầu dao `GID 26` ở `(28, 17)` (`px=448..464, 272..288`), đồng bộ 100% cả 3 bản `public/assets/maps/map3_factory.{tmx,tmj}` và `godot/assets/maps/map3_factory.tmj`; thống nhất bán kính lưu `save_checklist_manager = 44.0` xuyên suốt Ngày 1–3 & Đêm 3; tăng bán kính tương tác tủ nấp (`40.0`), khóa số/cầu dao (`42.0`), biển cầu dao (`46.0`); ẩn `NPCs/ChuBay` sau khi bàn giao Chiều Ngày 3; bỏ chữ meta `(Bảo vệ — Ngày 1 khỏe mạnh)` → `Chú Bảy (Bảo vệ)`; ẩn cả `player.visible` lẫn `player_sprite.visible` khi nấp tủ ở `Map3Night.gd`. | **ĐẠT** |
| **Nhóm 2 — Biểu tượng `!` Map 1** | Thay `ColorRect` vàng trơn `PhoneIndicator` trong `Map1Ptit.tscn` bằng `PanelContainer` bo góc nền tối `#0F172A`, viền vàng `#FDE047` và ký tự **`!`** dùng font `BeVietnamPro-Bold.ttf` (`12px`), nảy & đập nhẹ trên đầu Sang theo chuông điện thoại và ẩn ngay khi bấm `[E]`. | **ĐẠT** |
| **Nhóm 3 — Chuyển Map Điện ảnh + Camera Glide** | Nâng cấp `GameSession.gd` với `SceneTransitionLayer` (`transition_to_scene(scene_key, transition_meta)` giữ tương thích ngược 100% với `go_to_scene()`): mờ đen `0.34s` → Thẻ Chương điện ảnh (`LONG AN · NĂM 2005`, vạch đỏ mở rộng `180px`, tiêu đề, mô tả, cho bấm `E`/`Space` qua sớm sau `0.32s` hoặc tự qua) → đổi scene → **Camera2D Glide** (`zoom 1.28 → 1.38` trong `0.55s`) + biến thể chớp tắt huỳnh quang `is_blackout` khi sang Đêm Ngày 3. Xóa bỏ hoàn toàn `reload_current_scene()` giật cục ở `Map3Day.gd`. | **ĐẠT** |
| **Nhóm 4 — 2 Tranh Pixel 2005 + Letterbox** | Tạo 2 tranh cắt cảnh 2D pixel art `16:9` (`320×180`) là `cutscene_bus_2005.png` (Sang lên xe khách Miền Tây về Bến Lức) và `cutscene_blackout_2005.png` (bão đêm cúp điện Hành lang Kính) kèm `godot/assets/sprites/PROVENANCE.md`; thêm `LetterboxTop` / `LetterboxBottom` + `imagePath` lọc mượt `LINEAR` + nền tối kín vào `GameHUD.tscn` / `GameHUD.gd` (không đụng Theme `TASK-005`). | **ĐẠT** |

---

## 2. Danh sách Tệp Đã Sửa / Tạo (Khớp 100% File Whitelist)

- **Đã sửa:**
  - `godot/scenes/Map1Ptit.tscn`, `godot/scripts/maps/Map1Ptit.gd`
  - `godot/scenes/Map2Gate.tscn`, `godot/scripts/maps/Map2Gate.gd`
  - `godot/scenes/Map3Day.tscn`, `godot/scripts/maps/Map3Day.gd`
  - `godot/scenes/Map3Night.tscn`, `godot/scripts/maps/Map3Night.gd`
  - `godot/scripts/core/GameSession.gd`
  - `godot/scenes/ui/GameHUD.tscn`, `godot/scripts/ui/GameHUD.gd`
  - `public/assets/maps/map3_factory.tmx`, `public/assets/maps/map3_factory.tmj`, `godot/assets/maps/map3_factory.tmj`
  - `godot/tests/TestDayScenes.gd`, `godot/tests/TestNightAndAI.gd`
- **Đã tạo mới:**
  - `godot/assets/sprites/cutscene_bus_2005.png` (`167,383` bytes, `320×180`, `.import`)
  - `godot/assets/sprites/cutscene_blackout_2005.png` (`151,224` bytes, `320×180`, `.import`)
  - `godot/assets/sprites/PROVENANCE.md`
  - `.agents/pm/reports/REPORT-007-map-hitbox-transitions-art.md`
- **Xác nhận KHÔNG đụng Forbidden Scope:**
  - Không sửa `TitleMenu.gd`, `NightUI.gd`, `SettingsModal.gd`, `godot/assets/ui/*`, `godot/project.godot`.
  - Không sửa `godot/scripts/audio/*`, `godot/assets/audio/*`, `godot/tests/TestAudioSystem.gd`.
  - Không sửa `src/*`, `tests/*`, `config/balance.json`, `ĐỀ TRIẾT.doc` hay bất kỳ sổ quản lý nào của PM.

---

## 3. Bằng chứng Kiểm chứng Tự động (5/5 Bộ Test Godot + 3 Lệnh `npm`)

### 3.1. 5/5 Bộ Test Godot (`Godot Engine v4.7.2.stable.official.ed1daf0bf`)
| Bộ test | Kết quả chạy thật | Mã thoát |
| :--- | :--- | :---: |
| `res://tests/TestCoreRules.gd` | `GODOT_CORE_TESTS: 54 passed, 0 failed` | `0` |
| `res://tests/TestDayScenes.gd` | `GODOT_DAY_SCENES_TESTS: 88 passed, 0 failed` | `0` |
| `res://tests/TestNightAndAI.gd` | `GODOT_NIGHT_AND_AI_TESTS: 66 passed, 0 failed` | `0` |
| `res://tests/TestPlatformAndUpdater.gd` | `GODOT_PLATFORM_UPDATER_TESTS: 17 passed, 0 failed` | `0` |
| `res://tests/TestAudioSystem.gd` | `GODOT_AUDIO_TESTS: 18 passed, 0 failed` | `0` |
| **Tổng cộng** | **243 passed, 0 failed** *(tăng +21 assertions mới so với mốc `222`)* | **`0`** |

### 3.2. Kiểm chuẩn Đồng bộ Bản đồ & Giả lập (`npm`)
```text
npm run typecheck -> EXIT_CODE=0
npm test (Vitest) -> 6 test files, 21 passed (21) — gồm tests/asset-sync.test.ts 3/3 pass (SHA-256 3 bản map3_factory khớp 100%)
npm run sim       -> 560/560 lượt đạt (0 kẹt đường), đủ 5 kết thúc { bad_ending: 160, thoat_than_trong_dem: 80, ho_so_dang_do: 80, chan_tuong_1: 160, chan_tuong_2: 80 }
```

---

## 4. Bằng chứng Kiểm chứng Trực quan OpenGL (6/6 Ảnh `1920×1080` tại `user://screenshots/`)

Đều đã chạy render OpenGL thật (`OpenGL API 3.3.0 NVIDIA 617.42`) và mở kiểm tra trực tiếp từng ảnh:
1. `C:\Users\phamp\AppData\Roaming\RED-DRESS-2005\screenshots\t07_01_map1_exclamation_and_chairs.png`: Sang bị chặn đứng ngay mép dãy ghế trái (`x=216.5`, không xuyên ghế), biểu tượng `!` vàng sắc nét trên đầu Sang.
2. `C:\Users\phamp\AppData\Roaming\RED-DRESS-2005\screenshots\t07_02_transition_chapter_card.png`: Thẻ Chương điện ảnh (`LONG AN · NĂM 2005`, vạch đỏ `180px`, `BẾN XE MIỀN TÂY → BẾN LỨC`, mô tả sắc nét).
3. `C:\Users\phamp\AppData\Roaming\RED-DRESS-2005\screenshots\t07_03_cutscene_bus_2005.png`: Cắt cảnh Letterbox kèm tranh `cutscene_bus_2005.png` trên nền đen kín (không lộ cổng xưởng phía sau).
4. `C:\Users\phamp\AppData\Roaming\RED-DRESS-2005\screenshots\t07_04_map3_breaker_clue_hitbox.png`: Đứng ngay dưới biển sơ đồ cầu dao Khu Máy may (`(456, 304)`) hiện chuẩn `[E] Xem biển sơ đồ cầu dao Khu Máy may`.
5. `C:\Users\phamp\AppData\Roaming\RED-DRESS-2005\screenshots\t07_05_cutscene_blackout_2005.png`: Cắt cảnh cúp điện Letterbox kèm tranh `cutscene_blackout_2005.png`.
6. `C:\Users\phamp\AppData\Roaming\RED-DRESS-2005\screenshots\t07_06_night_locker_sang_hidden.png`: Trong tủ nấp Đêm Ngày 3, Sang đã ẩn sạch khỏi sàn (kèm khe nan tủ 2D và nhắc `[E] Bước ra khỏi chỗ nấp`).

---

## 5. Xác nhận An toàn Dữ liệu Người chơi (`%APPDATA%\RED-DRESS-2005\`)

| Tệp dữ liệu thật | Kích thước | SHA-256 Trước | SHA-256 Sau | Trạng thái |
| :--- | :---: | :--- | :--- | :---: |
| `save_slot.json` | `1229` B | `37017673ADA445A5E2CA4D5916FD619825FE1467336478A8206EEEF94FC10342` | `37017673ADA445A5E2CA4D5916FD619825FE1467336478A8206EEEF94FC10342` | **Bất biến 100%** |
| `endings_history.json` | `114` B | `F0EB37B0FD9B5AC82BE80B4DCB5A91C63BE799DC0BBE5784934CCE60DE8BAFE0` | `F0EB37B0FD9B5AC82BE80B4DCB5A91C63BE799DC0BBE5784934CCE60DE8BAFE0` | **Bất biến 100%** |
| `settings.json` | `117` B | `80F5A0D35A668F2346198652A0072044304F52E8A0F6D1DB9E15221CB58DF69C` | `80F5A0D35A668F2346198652A0072044304F52E8A0F6D1DB9E15221CB58DF69C` | **Bất biến 100%** |

---

## 6. Ghi chú Bảo trì (`git diff --stat` & `GenerateMapScenes.gd`)

- `godot/scripts/maps/GenerateMapScenes.gd` không nằm trong `File Whitelist` nên giữ nguyên không sửa; lưu ý nếu PM dùng lại script sinh map về sau thì cần đồng bộ phần `CollisionObstacles` & `PhoneIndicator` vào `GenerateMapScenes.gd`.
- `git diff --stat` hiển thị đầy đủ các tệp đã sửa trong phiên cùng các tệp chưa commit từ `TASK-002`/`TASK-005` trước đó; không có bất kỳ tệp nào thuộc Forbidden Scope bị sửa trong phiên `TASK-007`.

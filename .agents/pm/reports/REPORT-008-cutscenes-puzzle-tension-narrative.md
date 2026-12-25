# REPORT-008 — Báo cáo Nghiệm thu `TASK-008` (3 Đòn Nâng Tầm Gameplay & Cốt Truyện + Kiểm chứng Tích hợp Cuối Phiên)

- **Mã phiếu:** `TASK-008` ([TASK-008-cutscenes-puzzle-tension-narrative.md](../tasks/TASK-008-cutscenes-puzzle-tension-narrative.md))
- **Vai trò thực thi:** `Senior Godot Full-Stack Worker` (`Cutscene, Puzzle Tension & Vietnamese Narrative Worker`)
- **Ngày hoàn thành:** 25/12/2026
- **Trạng thái:** **`READY_FOR_PM_REVIEW` (`PASS`)**

---

## 1. Tóm tắt Công việc Đã làm (`TASK-008`)

1. **Đòn 1 — `godot/scripts/core/CutsceneDirector.gd` (`118` dòng `< 180` dòng):**
   - **Cảnh 1 (`play_chubay_flashback`):** Bật Letterbox mỏng, lia & zoom chậm `Camera2D` (`1.38 → 1.72`, `0.95s`) sát vào `NPCs/ChuBay` trước khi cắt sang khung Jumpscare Ma áo đỏ + `jumpscare_sting`, rồi trả camera êm về Sang.
   - **Cảnh 2 (`play_day2_eavesdrop_pan`):** Bật Letterbox mỏng, lia `Camera2D` sang `NPCs/WorkerGroup` (`1.38 → 1.48`, `0.65s`), hiện bong bóng dẫn chuyện trước khi vào thoại nghe lỏm.
   - **Cảnh 3 (`play_night3_glass_break_live`):** Bỏ hộp thoại modal tĩnh `"CHOANG!! — CỬA KÍNH VỠ TAN"`; thay bằng chớp sấm trắng xanh + rung camera + `glass_shatter_scream` + `ghost_body` lao vào Hành lang Kính (`~1.8s`) và trả quyền chạy `[Shift]` ngay lập tức (giữ nguyên luật bảo vệ đoạn tập).
   - Tự bỏ qua an toàn mọi tween chờ khi chạy `--headless` để 5 bộ test chạy nhanh và không treo.
2. **Đòn 2 — Khung giải đố lộ hành lang 2 bên (`NightUI.tscn`, `NightUI.gd`):**
   - Thu gọn bề ngang thẻ câu đố thời gian thực (`combo_lock`, `breaker`, `safe`) xuống `304px` (`63.3%` viewport `480px`) với lớp nền ngoài bán trong suốt **`alpha = 0.42`** (lộ rõ 2 bên hành lang + viền đỏ `HeartbeatVignette`), trong khi giữ thẻ chữ đục rõ (`~0.93`) đạt chuẩn WCAG AA; riêng `Tab` / Ghép 3 mảnh giữ nền `0.86` và rộng `388px`.
3. **Đòn 3 — `godot/scripts/core/DayDialogues.gd` (Thoại miền Tây 2005 đổi theo 3 ngày):**
   - Đủ 3 tầng thoại khác biệt (`map3_day1`, `map3_day2`, `map3_day3_afternoon`) cho cả 4 NPC tùy chọn (`npc_chi_tu`, `npc_co_ba`, `npc_sen_lei`, `npc_su_an`), giữ đúng `ADR-005` (sợi chỉ đỏ Cô Ba tạo không khí) và `REQUIREMENTS.md` §2 (Sen Lei & Su Ân không bị đồng nhất với nhóm công nhân mới).
4. **2 Nối âm thanh sạch (`Map3Night.gd`, `NightUI.gd`):**
   - Gọi `SoundEngine.play_sfx("pickup_chime", 0.85)` khi nhặt 3 Mảnh ký ức, Cuốn sổ định mệnh và Chìa khóa Cổng phụ từ Két.
   - Gọi an toàn `SoundEngine.set_hiding_muffle(true/false)` khi chui vào / bước ra tủ nấp.

---

## 2. Danh sách Tệp Đã Sửa / Tạo (Tổng hợp `TASK-006` + `TASK-008`, 0 Đụng Forbidden Scope)

- **Tạo mới (`TASK-008`):** `godot/scripts/core/CutsceneDirector.gd` (`118` dòng), `godot/scripts/core/DayDialogues.gd`, `.agents/pm/reports/REPORT-008-cutscenes-puzzle-tension-narrative.md`
- **Đã sửa (`TASK-008`):** `godot/scripts/maps/Map3Day.gd`, `godot/scripts/maps/Map3Night.gd`, `godot/scenes/ui/NightUI.tscn`, `godot/scripts/ui/NightUI.gd`, `godot/tests/TestDayScenes.gd`, `godot/tests/TestNightAndAI.gd`
- **Cộng gộp `TASK-006` đã hoàn thành ở Giai đoạn 1:** `godot/default_bus_layout.tres`, `godot/scripts/audio/SoundEngine.gd`, `godot/assets/audio/*.wav`, `godot/assets/audio/*.wav.import`, `godot/assets/audio/PROVENANCE.md`, `godot/tests/TestAudioSystem.gd`, `.agents/pm/reports/REPORT-006-audio-system-upgrade.md`
- **Xác nhận:** 0 sửa `RedDressGhostAI.gd`, `.tmx/.tmj`, `TitleMenu/GameHUD/SettingsModal/GameSession`, `project.godot`, `src/`, `tests/`, sổ quản lý PM, hay `%APPDATA%\RED-DRESS-2005\`; không chạy `git commit`.

---

## 3. Bằng chứng Kiểm chứng Tích hợp Cuối Phiên (5/5 Godot + `npm` + 4 Ảnh OpenGL)

### 3.1. 5/5 Bộ Test Godot (`Godot Engine v4.7.2.stable.official.ed1daf0bf --headless`)
| Bộ test | Kết quả chạy thật | Mã thoát |
| :--- | :--- | :---: |
| `res://tests/TestCoreRules.gd` | `GODOT_CORE_TESTS: 54 passed, 0 failed` | `0` |
| `res://tests/TestDayScenes.gd` | `GODOT_DAY_SCENES_TESTS: 94 passed, 0 failed` | `0` |
| `res://tests/TestNightAndAI.gd` | `GODOT_NIGHT_AND_AI_TESTS: 69 passed, 0 failed` | `0` |
| `res://tests/TestPlatformAndUpdater.gd` | `GODOT_PLATFORM_UPDATER_TESTS: 17 passed, 0 failed` | `0` |
| `res://tests/TestAudioSystem.gd` | `GODOT_AUDIO_TESTS: 31 passed, 0 failed` | `0` |
| **Tổng cộng** | **265 passed, 0 failed** *(vượt mốc `>= 225`)* | **`0`** |

### 3.2. Bộ Kiểm chuẩn & Giả lập `npm`
```text
npm run typecheck -> EXIT=0 (0 errors)
npm test (Vitest) -> 6 test files, 21 passed (21) — gồm tests/asset-sync.test.ts 3/3 pass
npm run sim       -> 560/560 lượt đạt (0 kẹt đường), đủ 5 kết thúc
```

### 3.3. 4 Ảnh OpenGL Thật (`1920×1080` tại `user://screenshots/`)
1. `C:\Users\phamp\AppData\Roaming\RED-DRESS-2005\screenshots\t08_01_day2_chubay_zoom_cutscene.png`: Letterbox mỏng + Camera zoom sát vào Chú Bảy trước Jumpscare.
2. `C:\Users\phamp\AppData\Roaming\RED-DRESS-2005\screenshots\t08_02_day2_eavesdrop_letterbox.png`: Letterbox mỏng + lia Camera sang nhóm công nhân Ngày 2 kèm bong bóng dẫn chuyện.
3. `C:\Users\phamp\AppData\Roaming\RED-DRESS-2005\screenshots\t08_03_night3_glass_break_live.png`: Cảnh vỡ kính Đêm 3 không còn modal tĩnh che màn hình, hiện trực tiếp Ma áo đỏ lao vào hành lang.
4. `C:\Users\phamp\AppData\Roaming\RED-DRESS-2005\screenshots\t08_04_night3_keypad_open_corridor.png`: Khung Khóa số `112` gọn rõ nhưng rìa 2 bên mở bán trong suốt (`0.42`) thấy hành lang & viền đỏ nhịp tim.

---

## 4. Xác nhận An toàn Dữ liệu Người chơi (`%APPDATA%\RED-DRESS-2005\`)

| Tệp dữ liệu thật | SHA-256 Trước | SHA-256 Sau | Trạng thái |
| :--- | :--- | :--- | :---: |
| `save_slot.json` | `37017673ADA445A5E2CA4D5916FD619825FE1467336478A8206EEEF94FC10342` | `37017673ADA445A5E2CA4D5916FD619825FE1467336478A8206EEEF94FC10342` | **Bất biến 100%** |
| `endings_history.json` | `F0EB37B0FD9B5AC82BE80B4DCB5A91C63BE799DC0BBE5784934CCE60DE8BAFE0` | `F0EB37B0FD9B5AC82BE80B4DCB5A91C63BE799DC0BBE5784934CCE60DE8BAFE0` | **Bất biến 100%** |
| `settings.json` | `80F5A0D35A668F2346198652A0072044304F52E8A0F6D1DB9E15221CB58DF69C` | `80F5A0D35A668F2346198652A0072044304F52E8A0F6D1DB9E15221CB58DF69C` | **Bất biến 100%** |

- `git diff --stat`: `46 files changed, 341 insertions(+), 121 deletions(-)` (gộp sạch `TASK-006` + `TASK-008`, không có tệp ngoài Whitelist).

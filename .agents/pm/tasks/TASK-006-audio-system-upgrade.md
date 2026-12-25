# TASK-006 — Nâng cấp Hệ thống Âm thanh Kinh dị Tĩnh lặng (`AUD-01` → `AUD-08`)

- **Mã phiếu:** `TASK-006`
- **Trạng thái:** `READY` *(Chạy SONG SONG an toàn 100% với `TASK-008` — 0 trùng tệp, 0 tranh Godot Editor)*
- **Vai trò Worker:** `Audio Engineering Worker` (Godot 4.7.2 + DSP / CC0 Audio)
- **Ngày giao:** 25/12/2026
- **Mục tiêu:** Sửa dứt điểm 3 lỗi âm thanh P0 và nâng tầm chất lượng «Kinh dị Tĩnh lặng» (`Silent Horror Audio`) cho toàn bộ 16 tệp `.wav` & `SoundEngine.gd` theo [REPORT-004](../reports/REPORT-004-ui-ux-audio-audit.md) và [DESIGN.md](../../../DESIGN.md) mục 3.

---

## 1. LUẬT AN TOÀN CHẠY SONG SONG VỚI `TASK-008` (BẮT BUỘC)

1. **CẤM TUYỆT ĐỐI gọi bất kỳ tool nào của `godot-mcp-toolkit`** (`game_start`, `runtime_screenshot`, `editor_*`...) — mọi kiểm thử Godot chỉ chạy bằng CLI `--headless` (`Godot_v4.7.2-stable_win64_console.exe`) để không tranh cửa sổ Godot Editor với `TASK-008`.
2. **CẤM sửa `godot/project.godot`, `GameSession.gd`, `GameHUD.gd`, `TitleMenu.gd`, `NightUI.gd`, `Map*.gd`, `TestDayScenes.gd`, `TestNightAndAI.gd`** *(thuộc Whitelist của `TASK-008` hoặc đã khóa sạch ở `TASK-005`/`TASK-007`)*.
   - **Mẹo kiến trúc sạch (0 đụng file ngoài):**
     - `res://default_bus_layout.tres` được Godot nạp mặc định, đồng thời `SoundEngine._ready()` tự nạp `AudioServer.set_bus_layout(load("res://default_bus_layout.tres"))` nếu chưa có bus `Music`/`SFX`.
     - Mọi thanh trượt âm lượng trong `TitleMenu`/`SettingsModal`/`GameHUD` đều đang gọi `SoundEngine.refresh_bgm_volume()` — hãy nâng cấp ngay bên trong `refresh_bgm_volume()` để cập nhật tức thì cả 3 bus `Master / Music / SFX`!
     - Để chống rò mưa/chuông điện thoại khi thoát về Menu mà không sửa `GameSession.gd` hay `GameHUD.gd`: `SoundEngine._process()` theo dõi `get_tree().current_scene` (biến `_last_scene_path`) — mỗi khi phát hiện đổi scene (về `TitleMenu`, đổi map, nhảy QA), tự động gọi `stop_scene_loops(250)` (fade-out êm `250ms` tắt sạch `_rain_player` và `_phone_player`; và nếu rời `TitleMenu` sang scene chơi thì tự `fade_out_bgm()` nếu nhạc menu còn đang phát)!
     - Phần 3 dòng gọi `play_sfx("pickup_chime")` khi nhặt mảnh/sổ/chìa khóa đã được giao cho `TASK-008` (ở `Map3Night.gd` & `NightUI.gd`); `TASK-006` đảm bảo `pickup_chime` sạch đẹp và bổ sung sẵn hàm `set_hiding_muffle(is_hiding: bool)` để `TASK-008` gọi an toàn.

---

## 2. Yêu cầu Triển khai Chi tiết (`AUD-02` → `AUD-08`)

1. **`AUD-02` (Chống rò âm thanh khi chuyển cảnh / về Menu / QA Jump):**
   - Viết `stop_scene_loops(fade_ms: int = 250)` trong `SoundEngine.gd` có fade-out êm `250ms` (hủy tween cũ trước khi tạo tween mới để không bị race condition cắt ngang nhạc mới khi quay lại Menu nhanh).
   - Tự phát hiện đổi `get_tree().current_scene` trong `SoundEngine` để tự động dọn `_rain_player` & `_phone_player` mỗi khi rời cảnh (và tự `fade_out_bgm()` nếu rời `TitleMenu` sang màn chơi).
2. **`AUD-03` (3 Audio Bus chuẩn `Master / Music / SFX` + `AudioEffectLimiter -2 dB`):**
   - Tạo `godot/default_bus_layout.tres` gồm 3 bus:
     - `Master` (gắn `AudioEffectLimiter` trần `-2.0 dB` bảo vệ tai khi jumpscare/vỡ kính nổ cùng tiếng mưa & nhịp tim).
     - `Music` (đưa về `Master`, dành cho `_bgm_player` và `_stinger_player`).
     - `SFX` (đưa về `Master`, dành cho `_rain_player`, `_phone_player`, `_priority_sfx_player`, `_sfx_pool`).
   - Trong `SoundEngine.gd`: ánh xạ trực tiếp 3 thanh trượt `master / music / sfx` từ `GameSession.settings["volume"]` sang `AudioServer.set_bus_volume_db(...)` và `AudioServer.set_bus_mute(idx, v <= 0.001)` (kéo về `0%` câm tuyệt đối, đổi ngay lập tức tiếng mưa/nhạc/SFX đang phát!). Áp ngay trong `_ready()` và mỗi lần `refresh_bgm_volume()` / `apply_volume_settings()` được gọi.
3. **`AUD-04` (Tách kênh riêng cho Stinger & SFX ưu tiên + Pool 8 kênh thông minh):**
   - Thêm `_stinger_player` (bus `Music`, không bao giờ bị tiếng bước chân cắt cụt) và `_priority_sfx_player` (bus `SFX`, dành riêng cho `jumpscare_sting` & `glass_shatter_scream`).
   - Tăng `_sfx_pool` lên **8 kênh** và ưu tiên chọn kênh đang rảnh (`not p.playing`) trước khi ghi đè kênh cũ nhất.
4. **`AUD-05` (Biến thiên bước chân, giọng thoại & cân bằng độ to):**
   - `play_footstep(is_sprinting)`: thêm ngẫu nhiên nhẹ `pitch_scale` (`0.93..1.07`) + `gain` (`±10%`); cân lại gain chạy hợp lý hơn (`~0.55–0.62`) để không chói tai.
   - `play_sfx("dialogue_tick")`: cho phép biến thiên pitch nhẹ (`0.96..1.04`) đỡ nhàm.
   - Nâng âm lượng tự nhiên cho `heavy_breath.wav` (từ `-24.9 dBFS` lên quanh `-17..-19 dBFS`) và khử sạch DC offset `0.012` trên `heartbeat.wav`.
5. **`AUD-06` & `AUD-07` (Nâng chất lượng 16 tệp `.wav` lên `44100 Hz` mượt mà, sạch bản quyền):**
   - Nâng toàn bộ tệp chính (đặc biệt 9 tệp ưu tiên từ `REPORT-004`: `rain_ambience.wav`, `title_bgm.wav`, `glass_shatter_scream.wav`, `jumpscare_sting.wav`, `heavy_breath.wav`, `door_creak.wav`, `breaker_clunk.wav`, `footstep_walk.wav`, `footstep_sprint.wav` + `phone_ring.wav` âm điện thoại phím 2005) lên **`44100 Hz` 16-bit**, **0 mẫu clipping (`Peak <= -1.0 dBFS`)**:
     - `rain_ambience.wav`: dài **`>= 16 giây`** (mưa đêm đập mái tôn/cửa kính nhiều lớp tự nhiên, crossfade điểm nối đạt **`edgeJump < 0.002`** — hoàn toàn hết tiếng «tách» và không lộ vòng lặp `2s`).
     - `title_bgm.wav`: dài **`>= 20 giây`** (dark ambient kinh dị u ám đúng chất 2005, crossfade điểm nối đạt **`edgeJump < 0.002`** — xóa sạch lỗi `edgeJump = 0.0849`).
     - `footstep_walk.wav` & `footstep_sprint.wav`: fade-in đầu `2–3ms` xóa sạch lỗi nhảy mẫu đầu gắt (`s0 = 0.286`).
     - Đặt `compress/mode=0` (PCM không mất dữ liệu) cho các file loop & hiệu ứng ngắn, `edit/loop_mode=1` cho `rain_ambience.wav.import`, `title_bgm.wav.import`, `phone_ring.wav.import`.
   - Cập nhật đầy đủ nguồn gốc/phương thức tạo sạch bản quyền (`CC0 / Project-Owned`) cho đủ 16 tệp tại `godot/assets/audio/PROVENANCE.md` *(tuyệt đối không dùng tệp không rõ bản quyền)*.
6. **`AUD-08` (Hiệu ứng âm bít nhẹ khi nấp trong tủ):**
   - Thêm hàm `set_hiding_muffle(is_hiding: bool)` trong `SoundEngine.gd`: khi đang nấp trong tủ, giảm nhẹ tiếng mưa thêm `-4 dB` (và tùy chọn bật bộ lọc `AudioEffectLowPassFilter` nhẹ trên bus riêng hoặc làm dịu tiếng mưa) tạo cảm giác chật chội, hồi hộp; tự khôi phục ngay khi bước ra hoặc đổi scene.

---

## 3. File Whitelist & Forbidden Scope

- **File Whitelist (ĐỘC QUYỀN — 0 trùng `TASK-008`):**
  - `godot/default_bus_layout.tres` *(tạo mới)*
  - `godot/scripts/audio/SoundEngine.gd`
  - `godot/assets/audio/*.wav`, `godot/assets/audio/*.wav.import`, `godot/assets/audio/PROVENANCE.md`
  - `godot/tests/TestAudioSystem.gd` *(giữ nguyên 18 test cũ + thêm test cho 3 bus, Limiter `-2 dB`, `0%` mute, auto-stop loops khi đổi scene, `_stinger_player`, `_priority_sfx_player`, `set_hiding_muffle`, `pickup_chime`)*
  - `.agents/pm/reports/REPORT-006-audio-system-upgrade.md`
- **Forbidden Scope (CẤM ĐỤNG):**
  - `godot/project.godot`, `godot/scripts/core/*`, `godot/scripts/maps/*`, `godot/scripts/ui/*`, `godot/scenes/*`, `godot/assets/{maps,sprites,ui}/*`, `godot/tests/Test{CoreRules,DayScenes,NightAndAI,PlatformAndUpdater}.gd`
  - `src/*`, `tests/*`, `public/*`, `config/*`, toàn bộ sổ quản lý PM, và `%APPDATA%\RED-DRESS-2005\`.

---

## 4. Tiêu chí Hoàn thành & Lệnh Kiểm chứng Bắt buộc

1. **Đo lại thông số sóng thật đủ 16/16 tệp `.wav` bằng Python** (`wave`, `struct`, `math`) và dán nguyên bảng so sánh Trước vs Sau vào báo cáo:
   - `0` tệp clipping (`Peak <= -0.8 dBFS`).
   - `rain_ambience.wav` (`>= 16s`, `44100 Hz`, `edgeJump < 0.002`) và `title_bgm.wav` (`>= 20s`, `44100 Hz`, `edgeJump < 0.002`).
   - `heartbeat.wav` (`|DC offset| < 0.001`), `footstep_walk`/`sprint` (`|s0| < 0.02`).
2. **Chạy thật `TestAudioSystem.gd` bằng Godot CLI `--headless`:**
   `Godot_v4.7.2-stable_win64_console.exe --headless --path C:\Red-dress\godot -s res://tests/TestAudioSystem.gd` — **100% PASS (`>= 28` asserts), `EXIT=0`, 0 error**.
3. **SHA-256 `%APPDATA%\RED-DRESS-2005\save_slot.json` & `endings_history.json`** bất biến 100%.
4. **Ghi báo cáo đầy đủ kèm `git diff --stat -- godot/scripts/audio godot/assets/audio godot/tests/TestAudioSystem.gd godot/default_bus_layout.tres` vào:**
   `.agents/pm/reports/REPORT-006-audio-system-upgrade.md` *(không sửa sổ PM)*.

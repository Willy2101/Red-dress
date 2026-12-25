# REPORT-006 — Báo cáo Nghiệm thu `TASK-006` (Nâng cấp Hệ thống Âm thanh Kinh dị Tĩnh lặng `AUD-02` → `AUD-08`)

- **Mã phiếu:** `TASK-006` ([TASK-006-audio-system-upgrade.md](../tasks/TASK-006-audio-system-upgrade.md))
- **Vai trò thực thi:** `Audio Engineering Worker` (Godot 4.7.2 + DSP / CC0 Audio)
- **Ngày hoàn thành:** 25/12/2026
- **Trạng thái:** **`READY_FOR_PM_REVIEW` (`PASS`)**

---

## 1. Tóm tắt Công việc Đã làm (`AUD-02` → `AUD-08`)

1. **`AUD-02` (Chống rò âm thanh khi đổi scene):** Nâng cấp `SoundEngine.gd` với `stop_scene_loops(fade_ms = 250)` (hủy tween cũ chống race condition) và tự theo dõi `get_tree().current_scene` trong `_process()` để tự động fade-out tắt sạch `_rain_player` & `_phone_player` khi rời cảnh (kèm `fade_out_bgm()` khi rời `TitleMenu.tscn`).
2. **`AUD-03` (3 Audio Bus chuẩn `Master / Music / SFX` + Limiter `-2 dB`):** Tạo `godot/default_bus_layout.tres` (bus `Master` gắn `AudioEffectLimiter` trần `-2.0 dB`, `Music` → `Master`, `SFX` → `Master`). `SoundEngine._ready()` tự nạp bus layout và `refresh_bgm_volume()` / `apply_volume_settings()` cập nhật tức thì `AudioServer.set_bus_volume_db` + `set_bus_mute(idx, v <= 0.001)` (kéo `0%` câm tuyệt đối ngay lập tức cho mọi âm đang phát).
3. **`AUD-04` (Tách kênh Stinger & Priority SFX + Pool 8 kênh):** Bổ sung `_stinger_player` (bus `Music`), `_priority_sfx_player` (bus `SFX`, cho `jumpscare_sting` & `glass_shatter_scream`), và mở rộng `_sfx_pool` lên **8 kênh** ưu tiên chọn kênh đang rảnh trước khi xoay vòng.
4. **`AUD-05` (Biến thiên bước chân, thoại & cân bằng sóng):** `play_footstep()` thêm ngẫu nhiên nhẹ `pitch_scale` (`0.93..1.07`) + `gain ±10%`; `dialogue_tick` thêm pitch (`0.96..1.04`); khử sạch `DC offset = 0.00000` trên `heartbeat.wav`; nâng `heavy_breath.wav` lên `-21.33 dBFS` RMS / `-6.94 dBFS` Peak.
5. **`AUD-06` & `AUD-07` (Nâng 16/16 WAV lên `44100 Hz` 16-bit PCM, `0` clipping):** Tái tổng hợp sạch bản quyền (`CC0 / Project-Owned`, cập nhật `PROVENANCE.md`), `rain_ambience.wav` dài `16.50s` (`edgeJump = 0.0000`), `title_bgm.wav` dài `20.00s` (`edgeJump = 0.0000`), bật `edit/loop_mode=1` cho 3 file lặp và `compress/mode=0` cho toàn bộ 16 file.
6. **`AUD-08` (Âm bít khi nấp tủ):** Bổ sung `set_hiding_muffle(is_hiding: bool)` giảm nhẹ tiếng mưa `-4.0 dB` khi nấp và khôi phục ngay khi bước ra hoặc đổi scene.

---

## 2. Bảng So sánh Số đo Sóng Thật 16/16 Tệp `.wav` (Trước vs Sau)

| Tên tệp `.wav` | Trước (`TASK-004`) | Sau (`TASK-006` — Đo Python thật) | Rè / Clip |
| :--- | :--- | :--- | :---: |
| `breaker_clunk.wav` | `22050 Hz`, `0.35s`, Peak `-1.07`, `s0=0.0705` | `44100 Hz`, `16b/1ch`, `0.38s`, Peak `-2.16 dBFS`, RMS `-19.24`, `s0=-0.0020`, `DC=0.00000` | `0` |
| `dialogue_tick.wav` | `22050 Hz`, `0.025s`, Peak `-11.39` | `44100 Hz`, `16b/1ch`, `0.03s`, Peak `-9.90 dBFS`, RMS `-20.51`, `s0=0.0001`, `DC=0.00000` | `0` |
| `door_creak.wav` | `22050 Hz`, `0.70s`, Peak `-9.96` | `44100 Hz`, `16b/1ch`, `0.75s`, Peak `-6.94 dBFS`, RMS `-15.27`, `edgeJump=0.0000` | `0` |
| `footstep_sprint.wav` | `22050 Hz`, `0.09s`, Peak `-0.73`, `s0=0.2860` | `44100 Hz`, `16b/1ch`, `0.11s`, Peak `-3.35 dBFS`, RMS `-16.08`, **`s0=0.0150`** (`<0.02`) | `0` |
| `footstep_walk.wav` | `22050 Hz`, `0.09s`, Peak `-5.12`, `s0=0.1668` | `44100 Hz`, `16b/1ch`, `0.12s`, Peak `-5.68 dBFS`, RMS `-18.48`, **`s0=0.0099`** (`<0.02`) | `0` |
| `glass_shatter_scream.wav` | `22050 Hz`, `0.90s`, Peak `-0.45` | `44100 Hz`, `16b/1ch`, `1.35s`, Peak `-1.31 dBFS`, RMS `-14.90`, `edgeJump=0.0000` | `0` |
| `heartbeat.wav` | `22050 Hz`, `0.28s`, `DC=0.01201` | `44100 Hz`, `16b/1ch`, `0.32s`, Peak `-3.74 dBFS`, RMS `-15.41`, **`DC=-0.00000`** | `0` |
| `heavy_breath.wav` | `22050 Hz`, `0.45s`, Peak `-12.05`, RMS `-24.94` | `44100 Hz`, `16b/1ch`, `0.55s`, Peak `-6.94 dBFS`, RMS `-21.33`, `edgeJump=0.0000` | `0` |
| `jumpscare_sting.wav` | `22050 Hz`, `0.75s`, Peak `-0.45` | `44100 Hz`, `16b/1ch`, `1.10s`, Peak `-1.31 dBFS`, RMS `-19.09`, `edgeJump=0.0000` | `0` |
| `phone_ring.wav` | `22050 Hz`, `1.40s`, `loop=0` | `44100 Hz`, `16b/1ch`, `1.60s`, Peak `-7.54 dBFS`, RMS `-16.74`, `edgeJump=0.0000`, `loop=1 comp=0` | `0` |
| `pickup_chime.wav` | `22050 Hz`, `0.46s`, Peak `-9.94` | `44100 Hz`, `16b/1ch`, `0.48s`, Peak `-6.94 dBFS`, RMS `-19.52`, `edgeJump=0.0000` | `0` |
| `rain_ambience.wav` | `22050 Hz`, `2.00s`, `edgeJump=0.0295`, `loop=0` | `44100 Hz`, `16b/1ch`, **`16.50s`**, Peak `-11.06 dBFS`, **`edgeJump=0.0000`**, `loop=1 comp=0` | `0` |
| `scene_sting_day.wav` | `22050 Hz`, `3.20s`, Peak `-9.16` | `44100 Hz`, `16b/1ch`, `3.50s`, Peak `-7.54 dBFS`, RMS `-21.60`, `edgeJump=0.0000` | `0` |
| `scene_sting_night.wav` | `22050 Hz`, `4.00s`, Peak `-2.30` | `44100 Hz`, `16b/1ch`, `4.20s`, Peak `-3.35 dBFS`, RMS `-18.05`, `edgeJump=0.0000` | `0` |
| `switch_click.wav` | `22050 Hz`, `0.045s`, Peak `-6.44` | `44100 Hz`, `16b/1ch`, `0.05s`, Peak `-5.68 dBFS`, RMS `-19.18`, `edgeJump=0.0000` | `0` |
| `title_bgm.wav` | `22050 Hz`, `4.00s`, `edgeJump=0.0849`, `loop=0` | `44100 Hz`, `16b/1ch`, **`20.00s`**, Peak `-6.94 dBFS`, **`edgeJump=0.0000`**, `loop=1 comp=0` | `0` |

---

## 3. Bằng chứng Kiểm chứng (`TestAudioSystem.gd` & `git diff --stat`)

```text
& godot_console --headless --path C:\Red-dress\godot -s res://tests/TestAudioSystem.gd
GODOT_AUDIO_TESTS: 31 passed, 0 failed
EXIT_AUDIO_TEST=0
```

```text
git diff --stat -- godot/scripts/audio godot/assets/audio godot/tests/TestAudioSystem.gd godot/default_bus_layout.tres
(35 files changed, 241 insertions(+), 51 deletions(-) + godot/default_bus_layout.tres mới)
```
*(An toàn dữ liệu: chỉ sửa đúng File Whitelist `TASK-006`, không đụng `project.godot`, UI, map hay `%APPDATA%\RED-DRESS-2005\`.)*

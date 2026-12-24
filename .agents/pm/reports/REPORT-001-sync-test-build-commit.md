# REPORT-001 — Báo cáo Nghiệm thu `TASK-001` (Đồng bộ Map Tiled, Dọn `rr-project/`, Tái kiểm thử, Xuất `.exe` & Commit Mốc An Toàn)

- **Mã phiếu:** `TASK-001` ([TASK-001-sync-test-build-commit.md](../tasks/TASK-001-sync-test-build-commit.md))
- **Vai trò thực thi:** `Godot Gameplay & QA Worker`
- **Ngày hoàn thành:** 24/12/2026
- **Trạng thái:** **`READY_FOR_PM_REVIEW` (`PASS`)**

---

## 1. Tóm tắt công việc đã làm (Đối chiếu 5 đầu việc trong `TASK-001`)

| STT | Đầu việc theo `TASK-001` | Kết quả | Ghi chú thực tế |
| :--- | :--- | :--- | :--- |
| 1 | Chụp SHA-256 bảo vệ dữ liệu người chơi tại `%APPDATA%\RED-DRESS-2005\` trước và sau | **ĐẠT** | 3 tệp `endings_history.json`, `save_slot.json`, `settings.json` bất biến 100% trước và sau toàn bộ test + export + chạy `.exe`. |
| 2 | Đồng bộ `public/assets/maps/map3_factory.tmx` khớp 100% với `public/assets/maps/map3_factory.tmj` và xác minh khớp `godot/assets/maps/map3_factory.tmj` | **ĐẠT** | Khớp 100% 4 lớp tile (0 sai lệch) & 47/47 đối tượng; parse XML Tiled hợp lệ; 2 bản `.tmj` trùng SHA-256 100%. |
| 3 | Xóa sạch thư mục vỏ rỗng `C:\Red-dress\rr-project\` | **ĐẠT** | Đã xóa hoàn toàn (`Test-Path C:\Red-dress\rr-project` = `False`). |
| 4 | Chạy lại trọn bộ 5 test Godot + 3 lệnh `npm` và xuất lại `godot/build/RED-DRESS-2005.exe` bản release mới nhất | **ĐẠT** | 5/5 test Godot (**176/176** pass, 0 fail), 3/3 lệnh `npm` pass (`18/18` Vitest, `560/560` sim, 0 kẹt); xuất `.exe` mới (`2026-12-24 14:01:40`, `111,732,840` bytes), chạy `--headless --quit` mã thoát `0`. |
| 5 | Tạo 1 commit Git mốc an toàn (loại trừ `.agents/pm/` và các tệp `.gitignore`) | **ĐẠT** | Commit `60fc299` (63 tệp), không đưa `.agents/pm/`, `godot/build/`, `godot/.godot/` hay tệp ngoài game vào commit. |

---

## 2. Kết quả so khớp `map3_factory.tmx` ↔ `map3_factory.tmj`, Whitelist & xóa `rr-project/`

### 2.1. Khớp File Whitelist
- **Đã sửa:** `public/assets/maps/map3_factory.tmx` *(đồng bộ 1-1 từ `public/assets/maps/map3_factory.tmj`)*
- **Đã xóa:** `C:\Red-dress\rr-project\` *(6 tệp từng track trong Git + thư mục cache `.godot/`)*
- **Đã xuất:** `godot/build/RED-DRESS-2005.exe`
- **Đã tạo:** `.agents/pm/reports/REPORT-001-sync-test-build-commit.md`
- **Thao tác Git:** `git add -A -- . ':!.agents/pm'` + `git commit` tạo mốc `60fc299` *(không sửa bất kỳ tệp nào thuộc Forbidden Scope)*.

### 2.2. Đối chiếu SHA-256 hai bản `.tmj`
```text
public/assets/maps/map3_factory.tmj: 47AF61E17686FDBF929D75D8F19F1A06B335C1B95D043BA76306E2FEF19BCC18
godot/assets/maps/map3_factory.tmj:  47AF61E17686FDBF929D75D8F19F1A06B335C1B95D043BA76306E2FEF19BCC18
EQUAL: True
```

### 2.3. Kiểm chứng đồng bộ `public/assets/maps/map3_factory.tmx` ↔ `map3_factory.tmj`
- **Sai lệch trước khi đồng bộ:** `floor` lệch 75 ô, `walls` lệch 75 ô (`GID 9`), `props_low` lệch 4 ô (`GID 20` ở `(25,39),(26,39)` thay vì `(24,41),(25,41)`), `clue_note_power_code` ở `x=400, y=624` thay vì `x=384, y=656`.
- **Kết quả kiểm chứng sau khi đồng bộ:**
```text
Wrote map3_factory.tmx, bytes: 35959
XML_PARSE_OK: map=60x45 layers=4 objectgroups=5
VERIFY layer floor: diffs=0
VERIFY layer walls: diffs=0
VERIFY layer props_low: diffs=0
VERIFY layer props_high: diffs=0
VERIFY walls GID 9 count: 0
VERIFY props_low GID 20 coords: (24,41), (25,41)
VERIFY clue_note_power_code XML: <object id="27" name="clue_note_power_code" type="clue" x="384" y="656" width="32" height="32">
VERIFY clue_note_power_code TMJ: {"x":384,"y":656,"width":32,"height":32}
ALL_OBJECTS_VERIFIED: 47
```

### 2.4. Xác nhận xóa `rr-project/`
```text
TEST_PATH_RR_PROJECT=False
```

---

## 3. Bằng chứng kiểm chứng thực tế (5 bộ test Godot 4.7.2 + 3 lệnh `npm`)

### 3.1. 5 bộ kiểm thử Godot (`Godot Engine v4.7.2.stable.official.ed1daf0bf`)
| Bộ kiểm thử | Kết quả chạy thật | Mã thoát |
| :--- | :--- | :---: |
| `res://tests/TestCoreRules.gd` | `GODOT_CORE_TESTS: 54 passed, 0 failed` | `0` |
| `res://tests/TestDayScenes.gd` | `GODOT_DAY_SCENES_TESTS: 43 passed, 0 failed` | `0` |
| `res://tests/TestNightAndAI.gd` | `GODOT_NIGHT_AND_AI_TESTS: 48 passed, 0 failed` | `0` |
| `res://tests/TestPlatformAndUpdater.gd` | `GODOT_PLATFORM_UPDATER_TESTS: 13 passed, 0 failed` | `0` |
| `res://tests/TestAudioSystem.gd` | `GODOT_AUDIO_TESTS: 18 passed, 0 failed` | `0` |
| **Tổng cộng** | **176 passed, 0 failed** (0 lỗi script) | **`0`** |

### 3.2. 3 lệnh kiểm thử & giả lập đối chiếu (`Node.js` / `Vitest` / `tsx`)
```text
=== NPM TYPECHECK ===
> red-dress-2005@0.1.0 typecheck
> tsc --noEmit
EXIT_CODE[typecheck]=0

=== NPM TEST ===
> red-dress-2005@0.1.0 test
> vitest run

 RUN  v3.2.7 C:/Red-dress

 ✓ tests/survival-and-ai.test.ts (5 tests) 4ms
 ✓ tests/puzzles-and-endings.test.ts (5 tests) 5ms
 ✓ tests/qa-jump-and-night-flow.test.ts (3 tests) 5ms
 ✓ tests/storage-and-updater.test.ts (2 tests) 5ms
 ✓ tests/map-and-simulation.test.ts (3 tests) 29ms

 Test Files  5 passed (5)
      Tests  18 passed (18)
   Duration  458ms
EXIT_CODE[test]=0

=== NPM SIM ===
> red-dress-2005@0.1.0 sim
> npx tsx src/core/sim/run-sim.ts

=== RED-DRESS (2005) — GIẢ LẬP KHÔNG KẸT ĐƯỜNG TRÊN BẢN ĐỒ TILED THẬT (TẦNG 2) ===
Nguồn bản đồ      : C:\Red-dress\public\assets\maps\map3_factory.tmj (60x45 ô)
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
EXIT_CODE[sim]=0
```

---

## 4. Thông số tệp `godot/build/RED-DRESS-2005.exe` bản Release mới nhất

- **Lệnh xuất:** `godot_console --headless --path C:\Red-dress\godot --export-release "Windows Desktop" build/RED-DRESS-2005.exe` → `EXIT_EXPORT=0` (`[ DONE ] savepack`, đóng gói đủ 102 bước).
- **Thông số tệp so với `Map3Night.tscn`:**
```text
FullName                                    LastWriteTime             Length
--------                                    -------------             ------
C:\Red-dress\godot\build\RED-DRESS-2005.exe 12/24/2026 2:01:40 PM  111732840
C:\Red-dress\godot\scenes\Map3Night.tscn    12/15/2026 10:15:24 PM     66055
```
- **Kiểm chứng khởi động (`--headless --quit`):**
```text
& C:\Red-dress\godot\build\RED-DRESS-2005.exe --headless --quit
EXIT_EXE=0
```

---

## 5. Xác nhận an toàn dữ liệu & Bằng chứng SHA-256 `%APPDATA%\RED-DRESS-2005\`

### 5.1. Đối chiếu SHA-256 dữ liệu người chơi thật (Trước vs Sau)
| Tệp tại `%APPDATA%\RED-DRESS-2005\` | Kích thước | SHA-256 (Trước) | SHA-256 (Sau) | Khớp 100% |
| :--- | :---: | :--- | :--- | :---: |
| `endings_history.json` | 114 B | `F0EB37B0FD9B5AC82BE80B4DCB5A91C63BE799DC0BBE5784934CCE60DE8BAFE0` | `F0EB37B0FD9B5AC82BE80B4DCB5A91C63BE799DC0BBE5784934CCE60DE8BAFE0` | **CÓ** |
| `save_slot.json` | 1229 B | `37017673ADA445A5E2CA4D5916FD619825FE1467336478A8206EEEF94FC10342` | `37017673ADA445A5E2CA4D5916FD619825FE1467336478A8206EEEF94FC10342` | **CÓ** |
| `settings.json` | 117 B | `80F5A0D35A668F2346198652A0072044304F52E8A0F6D1DB9E15221CB58DF69C` | `80F5A0D35A668F2346198652A0072044304F52E8A0F6D1DB9E15221CB58DF69C` | **CÓ** |

### 5.2. Cam kết tuân thủ Single Writer & Luật Vàng
- **Không chỉnh sửa dù 1 ký tự** các tệp quản lý thuộc PM (`TASKS.md`, `TESTING.md`, `DECISIONS.md`, `HUONG_DAN_CHO_TOI.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md`, `.agents/pm/BOARD.md`, `.agents/pm/tasks/*`); chỉ stage nguyên trạng các tệp PM đã cập nhật sẵn để khóa mốc commit theo yêu cầu mục 2.5 của `TASK-001`.
- **Không sửa** mã nguồn game, scene, bài test hay cấu hình phát hành Beta (`TASK-002`).
- **Không đụng** tệp ngoài game (`ĐỀ TRIẾT.doc`) và **không khôi phục** bất kỳ quy tắc cũ nào tại `DECISIONS.md` mục 2.

---

## 6. Commit Git mới, danh sách tệp, `git status` cuối phiên & Phát hiện ngoài phạm vi

### 6.1. `git log -n 2 --oneline`
```text
60fc299 feat(godot): complete G5-G6 polish, 15/12 playtest tweaks, sync map3_factory.tmx, and remove rr-project
ee35446 feat: integrate SoundEngine and 11 horror audio clips (150/150 tests pass)
```

### 6.2. `git show --stat --oneline HEAD`
```text
60fc299 feat(godot): complete G5-G6 polish, 15/12 playtest tweaks, sync map3_factory.tmx, and remove rr-project
 .agents/PROJECT_MEMORY.md                          |  31 +-
 DECISIONS.md                                       |   4 +-
 HUONG_DAN_CHO_TOI.md                               |  18 +-
 PROJECT_MEMORY.md                                  |  31 +-
 TASKS.md                                           |  40 ++-
 TESTING.md                                         |   4 +-
 godot/assets/audio/PROVENANCE.md                   |   2 +-
 godot/assets/audio/breaker_clunk.wav               | Bin 0 -> 15478 bytes
 godot/assets/audio/breaker_clunk.wav.import        |  24 ++
 godot/assets/audio/door_creak.wav                  | Bin 0 -> 30912 bytes
 godot/assets/audio/door_creak.wav.import           |  24 ++
 godot/assets/audio/scene_sting_day.wav             | Bin 0 -> 141164 bytes
 godot/assets/audio/scene_sting_day.wav.import      |  24 ++
 godot/assets/audio/scene_sting_night.wav           | Bin 0 -> 176444 bytes
 godot/assets/audio/scene_sting_night.wav.import    |  24 ++
 godot/assets/maps/map3_factory.tmj                 | 312 ++++++++--------
 godot/assets/maps/red_dress_tileset.png            | Bin 1779 -> 1829 bytes
 godot/assets/sprites/flashback_2002_1.png          | Bin 0 -> 141623 bytes
 .../assets/sprites/flashback_2002_1.png.import     |  11 +-
 godot/assets/sprites/flashback_2002_2.png          | Bin 0 -> 155130 bytes
 godot/assets/sprites/flashback_2002_2.png.import   |  40 +++
 godot/assets/sprites/flashback_2002_3.png          | Bin 0 -> 133417 bytes
 godot/assets/sprites/flashback_2002_3.png.import   |  40 +++
 godot/assets/sprites/frag_1_paper.png              | Bin 0 -> 628 bytes
 godot/assets/sprites/frag_1_paper.png.import       |  40 +++
 godot/assets/sprites/frag_2_paper.png              | Bin 0 -> 869 bytes
 godot/assets/sprites/frag_2_paper.png.import       |  40 +++
 godot/assets/sprites/frag_3_paper.png              | Bin 0 -> 653 bytes
 godot/assets/sprites/frag_3_paper.png.import       |  40 +++
 godot/assets/sprites/jumpscare_red_dress.png       | Bin 0 -> 967865 bytes
 .../assets/sprites/jumpscare_red_dress.png.import  |  40 +++
 godot/scenes/Boot.tscn                             |  14 +-
 godot/scenes/Map1Ptit.tscn                         |  43 +--
 godot/scenes/Map2Gate.tscn                         |  45 +--
 godot/scenes/Map3Day.tscn                          | 276 ++++----------
 godot/scenes/Map3Night.tscn                        | 321 ++++++-----------
 godot/scenes/TitleMenu.tscn                        |  30 +-
 godot/scenes/ui/GameHUD.tscn                       |  88 +++--
 godot/scenes/ui/NightUI.tscn                       | 116 +++++-
 godot/scripts/ai/RedDressGhostAI.gd                | 100 ++++++
 godot/scripts/audio/SoundEngine.gd                 |  25 ++
 godot/scripts/core/GameState.gd                    |  32 +-
 godot/scripts/core/Puzzles.gd                      |   6 +
 godot/scripts/maps/GenerateMapScenes.gd            |  24 +-
 godot/scripts/maps/Map1Ptit.gd                     |   1 +
 godot/scripts/maps/Map2Gate.gd                     |   4 +
 godot/scripts/maps/Map3Day.gd                      | 320 ++++++++---------
 godot/scripts/maps/Map3Night.gd                    | 265 ++++++++------
 godot/scripts/ui/GameHUD.gd                        | 165 ++++++++-
 godot/scripts/ui/NightUI.gd                        | 400 ++++++++++++++++++---
 godot/scripts/ui/TitleMenu.gd                      | 153 +++++---
 godot/tests/TestAudioSystem.gd                     |   1 +
 godot/tests/TestAudioSystem.gd.uid                 |   1 +
 godot/tests/TestCoreRules.gd                       |  12 +-
 godot/tests/TestDayScenes.gd                       |   2 +-
 godot/tests/TestNightAndAI.gd                      |  25 +-
 public/assets/maps/map3_factory.tmj                | 312 ++++++++--------
 public/assets/maps/map3_factory.tmx                |  24 +-
 rr-project/.editorconfig                           |   4 -
 rr-project/.gitattributes                          |   2 -
 rr-project/.gitignore                              |   3 -
 rr-project/icon.svg                                |   1 -
 rr-project/project.godot                           |  28 --
 63 files changed, 2296 insertions(+), 1336 deletions(-)
```

### 6.3. `git status --short` cuối phiên
```text
?? .agents/pm/
```

### 6.4. Phát hiện ngoài phạm vi (Không tự sửa do ngoài Whitelist — Chuyển PM ghi nhận)
1. **Tổng số assertion thực đo của 5 bộ test Godot là `176/176`** (`54 + 43 + 48 + 13 + 18 = 176`, 0 fail), chênh 1 so với con số `177/177` từng ghi ở nhật ký G6. Đề xuất PM cập nhật theo số chạy thực tế `176/176` khi đồng bộ sổ nhớ.
2. **Cảnh báo nhỏ khi export từ `godot/export_presets.cfg`:** Khi chạy `--export-release`, Godot in cảnh báo không gây lỗi `ERROR: Couldn't find the given section "preset.0" and key "include_filter", and no default was given.` (quá trình đóng gói vẫn hoàn tất 102/102 bước và thoát mã `0`). Nếu muốn log xuất bản sạch hoàn toàn về sau, PM có thể bổ sung khóa `include_filter=""` trong `[preset.0]` ở một phiếu khác.

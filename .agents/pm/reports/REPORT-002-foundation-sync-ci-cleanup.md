# REPORT-002 — Dọn Nền Móng Kho GitHub (`F1`–`F4`)

- **Ngày thực hiện:** 24/12/2026
- **Vai trò:** `Foundation & Release Worker`
- **Phiếu giao việc:** `.agents/pm/tasks/TASK-002-foundation-sync-ci-cleanup.md`
- **Kết quả:** Đạt 100% (`F1`–`F4` hoàn tất, toàn bộ lệnh kiểm chứng `exit code 0`, không `git commit` / `git push`).

---

## 1. Tóm tắt F1–F4

- **F1 — Kiểm khớp dữ liệu tự động (`tests/asset-sync.test.ts`):** Đã tạo bài kiểm thử Vitest dùng Node built-in (`node:fs`, `node:path`, `node:crypto`) kiểm chứng:
  1. `config/balance.json` khớp SHA-256 100% với `godot/assets/config/balance.json`.
  2. `map1_ptit.tmj`, `map2_gate.tmj`, `map3_factory.tmj` khớp SHA-256 100% giữa `public/assets/maps/` và `godot/assets/maps/`.
  3. `public/assets/maps/map3_factory.tmx` (XML) khớp `public/assets/maps/map3_factory.tmj` (JSON) về kích thước `60×45`, 4 lớp tile (`floor`, `walls`, `props_low`, `props_high`) và toàn bộ đối tượng (`name`, `x`, `y`, `width`, `height`).
- **F2 — Cập nhật tài liệu gốc sang Godot 4.7.2:**
  - `README.md`: Cập nhật trạng thái hiện tại, engine chính **Godot 4.7.2** (`ADR-012`), kho GitHub `https://github.com/Willy2101/Red-dress`, vai trò lớp đối chiếu `src/` + `tests/`, quy trình PM ↔ Worker (`ADR-013`), và tài nguyên thực tế (3 map `.tmx/.tmj`, 16 WAV + `PROVENANCE.md` tại `godot/assets/audio/`, giữ lưu ý bảo vệ `ĐỀ TRIẾT.doc`).
  - `ARCHITECTURE.md`: Cập nhật ngăn xếp công nghệ & cây thư mục đúng thực tế (`godot/` là engine chính & xuất trực tiếp `godot/build/RED-DRESS-2005.exe`; `src/` + `tests/` là lớp đối chiếu TypeScript/Vite/Vitest/Phaser 3; bỏ ghi chú Tauri/Electron cũ), giữ nguyên Hợp đồng Sửa Bản Đồ An Toàn & tách 4 tệp lưu cục bộ.
- **F3 — Gắn đúng link GitHub & dọn cảnh báo xuất game:**
  - `release-manifest.json`: Đổi `OWNER/RED-DRESS-2005` → `Willy2101/Red-dress` (giữ nguyên placeholder `sha256`).
  - `godot/scripts/platform/UpdaterClient.gd`: Đổi `DEFAULT_MANIFEST_URL` sang `https://raw.githubusercontent.com/Willy2101/Red-dress/main/release-manifest.json`.
  - `godot/tests/TestPlatformAndUpdater.gd`: Đổi 2 chuỗi mẫu `OWNER/RED-DRESS-2005` → `Willy2101/Red-dress`.
  - `godot/export_presets.cfg`: Thêm `include_filter=""` ngay dưới `[preset.0]` (cạnh `exclude_filter=...`).
- **F4 — Bật GitHub Actions CI & chuẩn hóa remote `origin`:**
  - Tạo `.github/workflows/ci.yml` (`ubuntu-latest`, Node `22`, cache `npm`, chạy `npm ci`, `npm run typecheck`, `npm test`, `npm run sim` trên `push`/`pull_request` vào `main`).
  - Chạy `git remote rename main origin` — remote `origin` và nhánh `main` tracking `origin/main` đã đúng chuẩn. Không `git commit`, không `git push`.

---

## 2. Danh sách tệp tạo/sửa (nằm 100% trong File Whitelist)

- **Tạo mới:**
  - `tests/asset-sync.test.ts`
  - `.github/workflows/ci.yml`
  - `.agents/pm/reports/REPORT-002-foundation-sync-ci-cleanup.md`
- **Chỉnh sửa:**
  - `README.md`
  - `ARCHITECTURE.md`
  - `release-manifest.json`
  - `godot/scripts/platform/UpdaterClient.gd`
  - `godot/tests/TestPlatformAndUpdater.gd`
  - `godot/export_presets.cfg`
- **Không chạm vào** bất kỳ tệp sổ PM (`TASKS.md`, `TESTING.md`, `DECISIONS.md`, `HUONG_DAN_CHO_TOI.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md`, `.agents/pm/BOARD.md`, `.agents/pm/tasks/*`), tệp gameplay/map hay `ĐỀ TRIẾT.doc`.

---

## 3. Log chạy thật các lệnh kiểm chứng

### `npm run typecheck`, `npm test`, `npm run sim`
```text
> red-dress-2005@0.1.0 typecheck
> tsc --noEmit


> red-dress-2005@0.1.0 test
> vitest run


 RUN  v3.2.7 C:/Red-dress

 ✓ tests/asset-sync.test.ts (3 tests) 23ms
 ✓ tests/puzzles-and-endings.test.ts (5 tests) 5ms
 ✓ tests/survival-and-ai.test.ts (5 tests) 5ms
 ✓ tests/qa-jump-and-night-flow.test.ts (3 tests) 7ms
 ✓ tests/storage-and-updater.test.ts (2 tests) 5ms
 ✓ tests/map-and-simulation.test.ts (3 tests) 36ms

 Test Files  6 passed (6)
      Tests  21 passed (21)
   Start at  14:47:55
   Duration  530ms (transform 275ms, setup 0ms, collect 644ms, tests 81ms, environment 1ms, prepare 627ms)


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
```

### `godot_console --headless --path C:\Red-dress\godot --script res://tests/TestPlatformAndUpdater.gd`
```text
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

GODOT_PLATFORM_UPDATER_TESTS: 13 passed, 0 failed
[MCPRuntimeServer] port: scanning 6570-6585 (default)
[MCPRuntimeServer] listening on 127.0.0.1:6570
[MCPRegistry] runtime port 6570 registered for c:/red-dress/godot
TEST_EXIT=0
```

### `godot_console --headless --path C:\Red-dress\godot --export-release "Windows Desktop" build/RED-DRESS-2005.exe`
```text
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org
...
[ DONE ] savepack
[MCPServer] stopped
[MCPRegistry] deregistered c:/red-dress/godot
EXPORT_EXIT=0
```
- **Kiểm tra cảnh báo `include_filter`:** `Select-String` trên toàn bộ output export xác nhận:
  ```text
  OK: No include_filter warning found in export log.
  ```
- **Tệp xuất ra:**
  ```text
  Name                  Length LastWriteTime        
  ----                  ------ -------------        
  RED-DRESS-2005.exe 111732856 12/24/2026 2:48:09 PM
  ```

---

## 4. Kết quả Git (`git remote -v`, `git branch -vv`, `git status --short`)

```text
---GIT REMOTE---
origin	https://github.com/Willy2101/Red-dress.git (fetch)
origin	https://github.com/Willy2101/Red-dress.git (push)
---GIT BRANCH---
* main 2e191c5 [origin/main] init
---GIT STATUS---
 M .agents/pm/BOARD.md
 M ARCHITECTURE.md
 M README.md
 M godot/export_presets.cfg
 M godot/scripts/platform/UpdaterClient.gd
 M godot/tests/TestPlatformAndUpdater.gd
 M release-manifest.json
?? .agents/pm/tasks/TASK-002-foundation-sync-ci-cleanup.md
?? .github/
?? tests/asset-sync.test.ts
```
*(Ghi chú: `.agents/pm/BOARD.md` và `.agents/pm/tasks/TASK-002-foundation-sync-ci-cleanup.md` là thay đổi có sẵn của PM trước khi Worker chạy; sau khi tạo báo cáo này sẽ có thêm `?? .agents/pm/reports/`.)*

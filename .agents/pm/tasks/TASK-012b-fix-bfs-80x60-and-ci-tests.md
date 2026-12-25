# TASK-012b — Vá Lỗi Lưới Tìm Đường Ma (`60×45` → Tự động `80×60`) & Mở Khóa 2 Test CI `npm test` *(Giao cho Phiên WORKER)*

- **Mã phiếu:** `TASK-012b` *(Phiếu sửa bổ sung để nghiệm thu đạt 100% `TASK-012`)*
- **Trạng thái:** `READY`
- **Phiên phụ trách:** **`WORKER`** *(Godot AI/Map & CI Tests)*
- **Ngày giao:** 26/12/2026
- **Lý do phát sinh (PM phát hiện khi nghiệm thu độc lập `REPORT-012`):**
  1. **`🔴 P0 — Ma áo đỏ bị cắt cụt vùng tìm đường BFS ở `60×45`:** `Map3Night.gd:42–45` gọi `RedDressGhostAI.build_walk_grid_from_layers(floor_layer, blocking_layers)` không truyền kích thước, còn `RedDressGhostAI.gd:49` mặc định `width: int = 60, height: int = 45` → trên bản đồ mới **`80×60`**, toàn bộ Kho Vải (`x=58..75`), Khu Vệ sinh (`x=58..73`), Sảnh vào (`y=45..55`) và Phòng Quản lý (`y=45..55`) bị **ngoài lưới BFS**, Ma không thể tìm đường vào 45% bản đồ!
  2. **`🔴 P0 — `npm test` thất bại `19/21` (CI GitHub sẽ đỏ):** `tests/asset-sync.test.ts:123–126` và `tests/map-and-simulation.test.ts:30–31` vẫn viết cứng kích thước cũ `60×45` (nằm ngoài Whitelist của `TASK-012`).

---

## 1. Yêu cầu Sửa Chính xác (3 Mục Nhỏ — 5 Phút)

1. **Làm `RedDressGhostAI.gd:build_walk_grid_from_layers` tự động đọc kích thước thật của bản đồ (không bao giờ cứng `60×45` nữa):**
   - Trong `godot/scripts/ai/RedDressGhostAI.gd`: khi `width <= 0` hoặc `height <= 0` (hoặc đặt mặc định `width: int = 0, height: int = 0`), tự động lấy `var used := floor_layer.get_used_rect()`, tính `width = maxi(60, used.end.x)` và `height = maxi(45, used.end.y)` (nếu truyền tường minh `width > 0` & `height > 0` vẫn hỗ trợ tương thích ngược 100%).
   - Đảm bảo `Map3Night.gd:42–45` tự nhận đủ toàn bộ lưới **`80×60`** (`walk_grid["width"] >= 80`, `walk_grid["height"] >= 60`).
2. **Bổ sung bài kiểm chứng BFS `80×60` vào `godot/tests/TestNightAndAI.gd`:**
   - Thêm assert kiểm chứng trên cảnh `Map3Night.tscn` thật: `_walk_grid["width"] == 80`, `_walk_grid["height"] == 60`, và hàm BFS của Ma tìm được đường đi hợp lệ (`path.size() > 0`) từ `sewing_hall` sang tới **`fabric_storage` (`x > 60`)**, **`restroom_old_storage` (`x > 60`)**, và **`lobby_guard` (`y > 45`)**!
3. **Cập nhật 2 bài test Vitest & đồng bộ `GenerateMapScenes.gd` sang `80×60`:**
   - `tests/asset-sync.test.ts:123–126`: cập nhật kích thước kỳ vọng sang `80 × 60` (đảm bảo `tmx.width == tmj.width == 80` và `tmx.height == tmj.height == 60`).
   - `tests/map-and-simulation.test.ts:30–31`: cập nhật `widthTiles` → `80`, `heightTiles` → `60`.
   - `godot/scripts/maps/GenerateMapScenes.gd`: cập nhật giá trị mặc định `width/height` sang `80`/`60` (từ `60`/`45`) để tránh lệch nếu dùng lại về sau.

---

## 2. File Whitelist & Forbidden Scope

- **File Whitelist (ĐƯỢC PHÉP SỬA / TẠO — Độc quyền Phiên `WORKER`):**
  - `godot/scripts/ai/RedDressGhostAI.gd`
  - `godot/scripts/maps/GenerateMapScenes.gd`
  - `godot/tests/TestNightAndAI.gd`
  - `tests/asset-sync.test.ts`
  - `tests/map-and-simulation.test.ts`
  - `.agents/pm/reports/REPORT-012b-fix-bfs-80x60-and-ci-tests.md`
- **Forbidden Scope (CẤM ĐỤNG):**
  - Không sửa lại `.tmx`/`.tmj`/`.tscn`, HUD/UI, Audio, `src/*`, sổ quản lý PM, `%APPDATA%\RED-DRESS-2005\`.
  - Không chạy `git commit` / `git push` hay xuất `.exe` (chờ PM ký duyệt `TASK-012` + `TASK-012b` rồi mới mở khóa `TASK-010`).

---

## 3. Tiêu chí Hoàn thành & Lệnh Kiểm chứng Bắt buộc

1. **Chạy đủ 5/5 bộ test Godot (`Godot_v4.7.2-stable_win64_console.exe --headless`)** — **100% PASS (`>= 277` asserts gồm các test BFS `80×60` mới), `EXIT=0`**.
2. **Chạy đủ 3 lệnh CI `npm`:**
   - `npm run typecheck` (`EXIT=0`)
   - `npm test` (**`21/21` PASS — `6/6` tệp xanh hoàn toàn!**)
   - `npm run sim` (**`560/560` PASS, `0` kẹt đường**)
3. **SHA-256 3 tệp `%APPDATA%\RED-DRESS-2005\`** bất biến 100%.
4. **Ghi báo cáo kèm log chạy thật vào:**
   `.agents/pm/reports/REPORT-012b-fix-bfs-80x60-and-ci-tests.md`.

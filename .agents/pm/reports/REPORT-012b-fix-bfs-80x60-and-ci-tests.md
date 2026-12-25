# REPORT-012b — Vá lưới BFS Ma `80×60` & mở khóa 2 bài test CI `npm test`

- **Phiếu giao việc:** `.agents/pm/tasks/TASK-012b-fix-bfs-80x60-and-ci-tests.md`
- **Ngày hoàn tất:** 2026-12-26
- **Worker:** Godot AI/Map & CI Tests Worker (Godot **4.7.2**)

---

## 1. Trạng thái

**`READY_FOR_PM_REVIEW`**

Cả 2 lỗi chặn **P0** PM phát hiện đã được vá gọn trong đúng **File Whitelist**:
1. Lưới BFS của Ma áo đỏ tự động nhận đủ **`80×60`** từ `floor_layer.get_used_rect()` (hết cắt cụt ở `60×45`).
2. **`npm test`** xanh **`21/21` (`6/6` tệp)** và **5/5 bộ test Godot** đạt **`279 passed, 0 failed`**.

---

## 2. Tóm tắt công việc đã làm

1. **`godot/scripts/ai/RedDressGhostAI.gd`:**
   - Đổi mặc định `build_walk_grid_from_layers(..., width: int = 0, height: int = 0)`.
   - Khi `width <= 0` hoặc `height <= 0`, tự đọc `var used := floor_layer.get_used_rect()` và đặt `width = maxi(60, used.end.x)`, `height = maxi(45, used.end.y)`. Vẫn tương thích ngược 100% nếu truyền kích thước tường minh.
2. **`godot/tests/TestNightAndAI.gd`:**
   - Bổ sung kiểm chứng trên `Map3Night.tscn` thật:
     - `live_grid["width"] == 80` và `live_grid["height"] == 60`.
     - BFS tìm được bước đi hợp lệ (`wp_live != dest && live_walkable.has(wp_live_cell)`) từ `sewing_hall` tới **`fabric_storage`**, **`restroom_old_storage`**, **`lobby_guard`**.
     - Xác nhận ô lối đi mở `Points/audit_fabric_storage` (`x > 60`) nằm trực tiếp trong `live_walkable`.
     *(Ghi chú kỹ thuật minh bạch: tâm hình học `Points/fabric_storage` ở `(67, 43)` nằm trên kệ vải giữa nên BFS tự snap sang lối đi kế cận bằng `_snap_to_walkable`, còn `audit_fabric_storage` nằm thẳng trên sàn trống `x > 60`.)*
3. **`tests/asset-sync.test.ts:123–126`:** Cập nhật kích thước kỳ vọng từ `60 × 45` sang **`80 × 60`** cho cả `.tmx` và `.tmj`.
4. **`tests/map-and-simulation.test.ts:30–31`:** Cập nhật `widthTiles` → **`80`**, `heightTiles` → **`60`**.
5. **`godot/scripts/maps/GenerateMapScenes.gd`:** Cập nhật mặc định `width`/`height` khi tạo Map 3 Day/Night từ `60`/`45` sang **`80`/`60`**.

---

## 3. Danh sách tệp đã sửa/tạo (khớp 100% Whitelist)

- `godot/scripts/ai/RedDressGhostAI.gd`
- `godot/scripts/maps/GenerateMapScenes.gd`
- `godot/tests/TestNightAndAI.gd`
- `tests/asset-sync.test.ts`
- `tests/map-and-simulation.test.ts`
- `.agents/pm/reports/REPORT-012b-fix-bfs-80x60-and-ci-tests.md`

---

## 4. Bằng chứng kiểm chứng thực tế

### 4.1. 5/5 bộ test Godot 4.7.2 (`--headless`) — **279 passed, 0 failed**
```text
=== TestCoreRules.gd ===
GODOT_CORE_TESTS: 54 passed, 0 failed
EXIT=0
=== TestDayScenes.gd ===
GODOT_DAY_SCENES_TESTS: 97 passed, 0 failed
EXIT=0
=== TestNightAndAI.gd ===
GODOT_NIGHT_AND_AI_TESTS: 80 passed, 0 failed
EXIT=0
=== TestPlatformAndUpdater.gd ===
GODOT_PLATFORM_UPDATER_TESTS: 17 passed, 0 failed
EXIT=0
=== TestAudioSystem.gd ===
GODOT_AUDIO_TESTS: 31 passed, 0 failed
EXIT=0
```

### 4.2. CI `npm` (`typecheck` + `test` + `sim`) — **XANH 100%**
```text
=== typecheck ===
TYPECHECK_EXIT=0

=== test ===
 Test Files  6 passed (6)
      Tests  21 passed (21)
TEST_EXIT=0

=== sim ===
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
```

---

## 5. Xác nhận an toàn dữ liệu

- **SHA-256 `%APPDATA%\RED-DRESS-2005\` bất biến 100%:**
  - `save_slot.json (1229 B)`: `37017673ADA445A5E2CA4D5916FD619825FE1467336478A8206EEEF94FC10342`
  - `endings_history.json (114 B)`: `F0EB37B0FD9B5AC82BE80B4DCB5A91C63BE799DC0BBE5784934CCE60DE8BAFE0`
  - `settings.json (117 B)`: `80F5A0D35A668F2346198652A0072044304F52E8A0F6D1DB9E15221CB58DF69C`
- Không sửa `.tmx`/`.tmj`/`.tscn`, HUD/UI, Audio, `src/*`, sổ quản lý PM.
- Không chạy `git commit`, `git push` hoặc xuất `.exe`.
- Không khôi phục quy tắc cũ ở `DECISIONS.md` mục 2.

---

## 6. Phát hiện ngoài phạm vi

- Không có phát hiện mới chặn phát hành. *(Nhắc lại từ `REPORT-012`: tâm `room_zone` của `fabric_storage` `(67, 43)` và `sewing_hall` nằm trùng lên vật cản nội bộ, không ảnh hưởng spawn người chơi hay đường đi AI vì `_snap_to_walkable` đã xử lý sạch.)*

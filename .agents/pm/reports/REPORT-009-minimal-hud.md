# REPORT-009 — Báo cáo Thiết kế lại HUD Siêu Tối giản Theo Bản Vẽ Chủ Dự Án

- **Mã phiếu:** `TASK-009` ([TASK-009-minimal-hud-and-build.md](../tasks/TASK-009-minimal-hud-and-build.md))
- **Phiên thực thi:** **`FRONT-END`** *(UI/UX, HUD & VFX 2D — Godot 4.7.2)*
- **Ngày hoàn thành:** 25/12/2026

---

## 1. Trạng thái

- **`READY_FOR_PM_REVIEW` (`PASS` — Hoàn thiện HUD tối giản đúng 100% bản vẽ tay chủ dự án, `273/273` Godot asserts + `21/21` Vitest + `560/560` sim + 3 ảnh OpenGL thật)**

---

## 2. Tóm tắt Thay đổi Giao diện (Trước vs Sau)

| Thành phần | Trước (`TASK-005..008`) | Sau (`TASK-009` — Đúng bản vẽ chủ dự án) |
| :--- | :--- | :--- |
| **2 góc trên màn hình (`GameHUD`)** | Có 2 hộp `TopLeftHud` (tên map) và `TopRightHud` (mục tiêu) cố định ở 2 góc trên. | **Ẩn bỏ hoàn toàn 2 hộp góc trên** lúc đi lại bình thường (`header_panel.visible = false`, `top_right_panel.visible = false`) để khung chơi thoáng sạch 100%. |
| **Icon `Bảng nhiệm vụ` mép trái (`GameHUD`)** | Chưa có nút thu gọn bên mép trái. | Thêm `MissionWidget` tại mép trái (`x = 8`, `y = 100` ~ `37%` từ trên xuống trên `480×270`): nút vuông `22×22px` (`MissionToggleBtn`) vẽ 3 vạch sổ sắc nét + chấm vàng `MissionDot` báo khi mục tiêu đổi. Bấm icon hoặc phím `Q` trượt mở ngang thẻ `MissionDrawer` (`<180ms`, tự co chiều cao vừa khít nội dung); bấm lại / `Q` / `Esc` là thu gọn ngay. Phím `Tab` vẫn mở đầy đủ `TabOverlay` / `Tài liệu & Mảnh ký ức`. |
| **2 thanh sinh tồn góc trái dưới (`NightUI`)** | `SurvivalBars` ở góc trên-trái có khung `PanelContainer` + chữ `Tinh thần 100%`; `StaminaPanel` ở đáy giữa; `NightKeyBar` ở mép đáy. | **Bỏ hoàn toàn `StaminaPanel` & `NightKeyBar`**, dời `SurvivalBars` xuống **góc trái dưới** (`offset_left = 10, offset_bottom = -9`), **không bọc khung hộp to** (`VBoxContainer` sạch với viền `1px` quanh từng thanh `98px`): thanh trên đỏ rực (`5px` ruột — Tinh thần, luôn hiện ban đêm); thanh dưới vàng (`4px` ruột — Sức chạy `[Shift]`, cách `4px`, chỉ hiện khi chạy/hồi + nhãn `Thở gấp!` sát bên phải khi gần cạn). |
| **Ranh giới cũ (`UI-12`, `TASK-008`)** | Ẩn HUD dưới modal/thoại/cutscene/bảng đố; khung đố bán trong suốt `0.42`. | **Giữ nguyên 100%**: `MissionWidget` và `SurvivalBars` tự động ẩn sạch khi mở bất kỳ Modal, Cutscene, Dialogue, Pause, Bảng đố hay Kết thúc; giữ nguyên `PuzzleOverlay` (`alpha = 0.42`), `HeartbeatVignette` 4 mép trên bảng đố và `LockerOverlay` khe nan tủ. |

---

## 3. Danh sách Tệp Đã Sửa (100% Khớp `File Whitelist`)

- `godot/scenes/ui/GameHUD.tscn`
- `godot/scripts/ui/GameHUD.gd`
- `godot/scenes/ui/NightUI.tscn`
- `godot/scripts/ui/NightUI.gd`
- `godot/tests/TestDayScenes.gd`
- `godot/tests/TestNightAndAI.gd`
- `.agents/pm/reports/REPORT-009-minimal-hud.md`

*(Xác nhận không sửa `TitleMenu`, `SettingsModal`, `project.godot`, Audio, Map, Core, AI, `src/`, `tests/`, sổ quản lý PM, không xuất `.exe`, không `git commit`/`push`.)*

---

## 4. Bằng chứng Kiểm chứng Thực tế

### 4.1. Kết quả Kiểm thử Tự động
- **Godot 4.7.2 (5/5 bộ test `--headless` — tổng `273/273` asserts đạt, `EXIT=0`):**
  - `TestCoreRules.gd`: **`54 passed, 0 failed`** (`EXIT=0`)
  - `TestDayScenes.gd`: **`97 passed, 0 failed`** (`EXIT=0`)
  - `TestNightAndAI.gd`: **`74 passed, 0 failed`** (`EXIT=0`)
  - `TestPlatformAndUpdater.gd`: **`17 passed, 0 failed`** (`EXIT=0`)
  - `TestAudioSystem.gd`: **`31 passed, 0 failed`** (`EXIT=0`)
- **Kho đối chiếu TypeScript & Giả lập:**
  - `npm run typecheck`: **`EXIT=0`**
  - `npm test`: **`21 passed (21)`** (`6/6` tệp)
  - `npm run sim`: **`560/560` đạt (`0` lượt kẹt)**

### 4.2. SHA-256 `%APPDATA%\RED-DRESS-2005\` (Bất biến 100%)
- `save_slot.json`: `37017673ADA445A5E2CA4D5916FD619825FE1467336478A8206EEEF94FC10342` (khớp 100% trước & sau)
- `endings_history.json`: `F0EB37B0FD9B5AC82BE80B4DCB5A91C63BE799DC0BBE5784934CCE60DE8BAFE0` (khớp 100% trước & sau)
- `settings.json`: `80F5A0D35A668F2346198652A0072044304F52E8A0F6D1DB9E15221CB58DF69C` (khớp 100% trước & sau)

### 4.3. 3 Ảnh OpenGL Thật (`1280×720`, GL Compatibility — Đã tự soi từng ảnh)
Lưu tại `C:\Users\phamp\AppData\Roaming\RED-DRESS-2005\screenshots\`:
1. `t09_01_day_minimal_hud.png` — Màn Ban ngày trống sạch hoàn toàn 2 góc trên và đáy giữa; chỉ còn Icon vuông nhỏ `Bảng nhiệm vụ` sát mép trái (~37% từ trên xuống).
2. `t09_02_night_minimal_hud.png` — Màn Đêm Ngày 3 chỉ có Icon vuông nhỏ `Bảng nhiệm vụ` mép trái + 2 thanh mảnh đỏ (Tinh thần) & vàng (Sức chạy) + chữ `Thở gấp!` xếp gọn sát góc trái dưới, không bọc khung hộp to.
3. `t09_03_mission_drawer_open.png` — Khi bấm mở Icon `Bảng nhiệm vụ`, thẻ mục tiêu `ĐÊM NGÀY 3 · SINH TỒN` xổ ngang gọn sát bên phải icon, tự co vừa khít chiều cao nội dung không đè xuống 2 thanh góc trái dưới.

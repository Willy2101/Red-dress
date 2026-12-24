# PM BOARD — Bảng Điều phối Công việc RED-DRESS (2005)

> **Quy tắc Single Writer:** Chỉ **Quản lý Dự án (PM)** được phép sửa tệp này cùng bộ sổ dự án (`TASKS.md`, `TESTING.md`, `DECISIONS.md`, `HUONG_DAN_CHO_TOI.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md`).
> **Quy tắc Không Trùng Tệp:** Không phát 2 phiếu `READY` / `IN_PROGRESS` cùng sửa 1 tệp.
> **Luồng làm việc:** Worker đọc phiếu ở `.agents/pm/tasks/TASK-XXX-*.md` → thực thi đúng Whitelist → xuất log chạy thật vào `.agents/pm/reports/REPORT-XXX-*.md` → PM nghiệm thu độc lập trước khi ký `[x]`.

---

## Trạng thái tổng quan (Cập nhật: 24/12/2026)

- **Vừa hoàn thành & nghiệm thu đạt:** `G6.5` ([TASK-001](./tasks/TASK-001-sync-test-build-commit.md) → [REPORT-001](./reports/REPORT-001-sync-test-build-commit.md), commit mốc an toàn `60fc299`, `176/176` Godot + `18/18` Vitest + `560/560` sim, `.exe` mới `24/12 14:01:40`).
- **Mốc hiện tại (`👉 BẠN ĐANG Ở ĐÂY`):** `G7` — Chủ dự án bấm thử `godot/build/RED-DRESS-2005.exe` trên Windows 11 (Tầng 4) & mở thử `map3_factory.tmx` trên Tiled → sau đó chốt link repo GitHub thật để mở khóa `TASK-002`.

---

## Danh sách Phiếu Giao Việc

| Mã phiếu | Trạng thái | Vai trò Worker | Mục tiêu ngắn | File Whitelist (Độc quyền) | Báo cáo đầu ra |
| :--- | :--- | :--- | :--- | :--- | :--- |
| [TASK-001](./tasks/TASK-001-sync-test-build-commit.md) | `DONE` *(Nghiệm thu 24/12)* | `Godot Gameplay & QA Worker` | Đồng bộ `map3_factory.tmx`, xóa `rr-project/`, chạy lại trọn bộ test Godot + Vitest + sim, xuất lại `RED-DRESS-2005.exe` & commit mốc an toàn `60fc299` | `public/assets/maps/map3_factory.tmx`, xóa `rr-project/`, xuất `godot/build/RED-DRESS-2005.exe`, tạo `REPORT-001` | [REPORT-001](./reports/REPORT-001-sync-test-build-commit.md) |
| `TASK-002` | `BLOCKED` *(Chờ Tầng 4 + URL GitHub)* | `Release & GitHub Worker` | Gắn URL GitHub thật & SHA-256 thật cho cập nhật 1 bấm Beta (+ dọn cảnh báo nhỏ `include_filter=""` trong `export_presets.cfg`) | `release-manifest.json`, `godot/scripts/platform/UpdaterClient.gd`, `godot/export_presets.cfg` | `.agents/pm/reports/REPORT-002-github-beta-release.md` |

# TASK-002 — Dọn Nền Móng Kho GitHub (`F1`–`F4` Bảng 1)

- **Trạng thái:** `IN_PROGRESS`
- **Ngày phát phiếu:** 24/12/2026
- **Người phát phiếu:** Quản lý Dự án (PM / Orchestrator)
- **Phê duyệt chủ dự án:** Đã duyệt ngày 24/12/2026 (*"Hoàn thành hết tất cả tasks bảng 1 /goal"*).

---

## 1. Vai trò Worker phù hợp
**`Foundation & Release Worker`**

---

## 2. Bối cảnh & Mục tiêu rõ ràng

Thực hiện trọn vẹn 4 đầu việc dọn nền móng (`F1`–`F4`) trước khi mở rộng tính năng game:

### F1 — Kiểm khớp dữ liệu tự động (`tests/asset-sync.test.ts`)
- Tạo bài kiểm tra Vitest mới `tests/asset-sync.test.ts` (tự động chạy mỗi khi `npm test` / CI chạy) kiểm chứng:
  1. `config/balance.json` khớp SHA-256 100% với `godot/assets/config/balance.json`.
  2. `public/assets/maps/map1_ptit.tmj`, `map2_gate.tmj`, `map3_factory.tmj` khớp SHA-256 100% với các bản tương ứng trong `godot/assets/maps/`.
  3. `public/assets/maps/map3_factory.tmx` (XML Tiled) khớp với `public/assets/maps/map3_factory.tmj` (JSON) về kích thước `60×45`, 4 lớp tile (`floor`, `walls`, `props_low`, `props_high`) và toàn bộ đối tượng (tên, `x`, `y`, `width`, `height`).
- Không phụ thuộc package mới (chỉ dùng Node built-in `node:fs`, `node:path`, `node:crypto` và `vitest`).

### F2 — Cập nhật tài liệu gốc sang Godot 4.7.2 (`README.md`, `ARCHITECTURE.md`)
- **`README.md`:** Cập nhật dòng trạng thái (không còn ghi *"Chưa bắt đầu viết mã nguồn, chưa có Git"*), cập nhật đúng engine chính **Godot 4.7.2** (`ADR-012`), kho GitHub `https://github.com/Willy2101/Red-dress`, vai trò đối chiếu của `src/` + `tests/`, quy trình PM ↔ Worker (`ADR-013`), và ghi nhận tài nguyên thực tế hiện có (3 map `.tmx/.tmj`, 16 WAV + `PROVENANCE.md`, giữ lưu ý bảo vệ `ĐỀ TRIẾT.doc`).
- **`ARCHITECTURE.md`:** Cập nhật Bảng ngăn xếp công nghệ & cây thư mục phản ánh đúng thực tế hiện tại:
  - Engine chính & đóng gói Windows 11: **Godot 4.7.2** (`godot/`, xuất trực tiếp `godot/build/RED-DRESS-2005.exe`).
  - Lớp đối chiếu & kiểm chuẩn không kẹt đường: **TypeScript + Vite + Vitest + Phaser 3** tại `src/` và `tests/` (kèm `tests/asset-sync.test.ts` kiểm khớp dữ liệu song song).
  - Bỏ ghi chú *"Tauri hoặc Electron"* cũ, giữ nguyên Hợp đồng Sửa Bản Đồ An Toàn (Tiled-First) & nguyên tắc tách sạch 4 tệp lưu cục bộ.

### F3 — Gắn đúng link GitHub & dọn cảnh báo xuất game
- `release-manifest.json`: thay `OWNER/RED-DRESS-2005` → `Willy2101/Red-dress` *(vẫn giữ nguyên ghi chú placeholder `sha256` chờ bản release thật trên GitHub Releases)*.
- `godot/scripts/platform/UpdaterClient.gd`: thay `DEFAULT_MANIFEST_URL` thành `https://raw.githubusercontent.com/Willy2101/Red-dress/main/release-manifest.json`.
- `godot/tests/TestPlatformAndUpdater.gd`: thay 2 chuỗi mẫu `OWNER/RED-DRESS-2005` → `Willy2101/Red-dress` để đồng bộ.
- `godot/export_presets.cfg`: thêm `include_filter=""` ngay dưới `[preset.0]` (cạnh `exclude_filter=...`) để xóa cảnh báo `Couldn't find the given section "preset.0" and key "include_filter"` khi export Godot.

### F4 — Bật GitHub Actions CI & chuẩn hóa remote `origin`
- Tạo `.github/workflows/ci.yml` chạy tự động miễn phí 0 đồng trên `push` và `pull_request` vào nhánh `main`:
  - `ubuntu-latest`, `actions/checkout@v4`, `actions/setup-node@v4` (Node `22`, cache `npm`),
  - chạy: `npm ci`, `npm run typecheck`, `npm test` (gồm cả `tests/asset-sync.test.ts`), `npm run sim`.
- Chuẩn hóa remote Git: đổi tên remote `main` → `origin` (`git remote rename main origin`) và kiểm chứng `git remote -v` + `git branch -vv` trỏ đúng `origin/main`. *(KHÔNG tự ý `git push`.)*

---

## 3. File Whitelist & Forbidden Scope

### File Whitelist (ĐƯỢC PHÉP TẠO / SỬA)
- Tạo: `tests/asset-sync.test.ts`
- Sửa: `README.md`, `ARCHITECTURE.md`
- Sửa: `release-manifest.json`, `godot/scripts/platform/UpdaterClient.gd`, `godot/tests/TestPlatformAndUpdater.gd`, `godot/export_presets.cfg`
- Tạo: `.github/workflows/ci.yml`
- Lệnh Git local: `git remote rename main origin` *(KHÔNG `git push`, KHÔNG `git commit` — để PM nghiệm thu trước)*
- Tạo báo cáo: `.agents/pm/reports/REPORT-002-foundation-sync-ci-cleanup.md`

### Forbidden Scope (CẤM ĐỤNG)
- **CẤM sửa bộ sổ quản lý (Single Writer thuộc PM):** `TASKS.md`, `TESTING.md`, `DECISIONS.md`, `HUONG_DAN_CHO_TOI.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md`, `.agents/pm/BOARD.md`, `.agents/pm/tasks/*`.
- **CẤM sửa gameplay/scene/map:** `godot/scenes/*`, `godot/scripts/maps/*`, `godot/scripts/ui/*`, `godot/scripts/ai/*`, `godot/scripts/core/*`, `godot/scripts/audio/*`, `public/assets/maps/*`, `config/*`, `src/*`.
- **CẤM động chạm `ĐỀ TRIẾT.doc`**, **CẤM khôi phục quy tắc cũ** ở `DECISIONS.md` mục 2.

---

## 4. Lệnh kiểm chứng bắt buộc phải chạy thật
```powershell
npm run typecheck
npm test
npm run sim
godot_console --headless --path C:\Red-dress\godot --script res://tests/TestPlatformAndUpdater.gd
godot_console --headless --path C:\Red-dress\godot --export-release "Windows Desktop" build/RED-DRESS-2005.exe
git remote -v
git branch -vv
git status --short
```
*(Lưu ý: kiểm tra log `--export-release` không còn dòng `Couldn't find the given section "preset.0" and key "include_filter"`.)*

---

## 5. Yêu cầu xuất báo cáo
Ghi đầy đủ bằng chứng chạy thật vào:
**`.agents/pm/reports/REPORT-002-foundation-sync-ci-cleanup.md`**
gồm: (1) Tóm tắt F1–F4, (2) Danh sách tệp tạo/sửa, (3) Log chạy thật của `typecheck`, `test`, `sim`, `TestPlatformAndUpdater.gd`, export check, (4) Kết quả `git remote -v`, `git branch -vv`, `git status --short`.

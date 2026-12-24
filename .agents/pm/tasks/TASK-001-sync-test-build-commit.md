# TASK-001 — Đồng bộ Map Tiled, Dọn `rr-project/`, Tái kiểm thử Toàn bộ, Xuất lại `.exe` & Commit Mốc An Toàn

- **Trạng thái:** `READY`
- **Ngày phát phiếu:** 24/12/2026
- **Người phát phiếu:** Quản lý Dự án (PM / Orchestrator)
- **Phê duyệt chủ dự án:** Đã duyệt ngày 24/12/2026 (Ý 1 đồng ý + Ý 2 Phương án A xóa `rr-project/`).

---

## 1. Vai trò Worker phù hợp
**`Godot Gameplay & QA Worker`**

---

## 2. Bối cảnh & Mục tiêu rõ ràng

### Nguồn chính thức cần tuân thủ
- [AGENTS.md](../../../AGENTS.md) — 4 Luật Vàng bắt buộc.
- [DECISIONS.md](../../../DECISIONS.md) — Đặc biệt **ADR-012** (Godot 4.7.2 là engine chính) và **Mục 2** (tuyệt đối không khôi phục quy tắc cũ: `705`, `II → III → I`, 3 kết thúc cũ, chọn phòng ngẫu nhiên cho sổ...).
- [TESTING.md](../../../TESTING.md) & [DATA_MODEL.md](../../../DATA_MODEL.md) — Quy chuẩn kiểm thử 4 tầng và hợp đồng bản đồ Tiled.

### Tình trạng thực tế cần xử lý
Sau commit `ee35446`, kho Git đang có **57 tệp thay đổi chưa commit** (toàn bộ G5 + G6 + đợt tinh chỉnh playtest tối 15/12 lúc `22:15`):
1. `public/assets/maps/map3_factory.tmx` (`15/12 21:15`) đang **cũ hơn 1 tiếng** so với `public/assets/maps/map3_factory.tmj` và `godot/assets/maps/map3_factory.tmj` (`15/12 22:15`).
2. `godot/build/RED-DRESS-2005.exe` (`15/12 21:34`) **cũ hơn code 41 phút** so với các `.tscn` đã chỉnh lúc `15/12 22:15`.
3. Thư mục `C:\Red-dress\rr-project\` là vỏ dự án Godot rỗng tạo ngày 07/12, chủ dự án đã chốt xóa sạch (Phương án A).

### 5 Đầu việc bắt buộc thực hiện theo đúng thứ tự
1. **Chụp SHA-256 bảo vệ dữ liệu người chơi (nếu tồn tại):** Trước khi chạy bất kỳ lệnh test/export nào, kiểm tra thư mục `%APPDATA%\RED-DRESS-2005\` (nếu có `save_slot.json`, `endings_history.json`, `settings.json`, ghi lại SHA-256 trước và sau để chứng minh bất biến 100%).
2. **Đồng bộ `public/assets/maps/map3_factory.tmx` khớp 100% với `public/assets/maps/map3_factory.tmj`:**
   - Kiểm tra sự khác biệt giữa `.tmx` (XML) và `.tmj` (JSON) — đặc biệt đợt tinh chỉnh tối 15/12 (xóa 75 ô tường ngang `GID 9`, lấp gạch sàn liền mạch, dời cặp bàn `GID 20` và `clue_note_power_code` về `(24, 41)–(25, 41)`).
   - Cập nhật `public/assets/maps/map3_factory.tmx` khớp hoàn toàn dữ liệu lớp tile và đối tượng với `map3_factory.tmj` (bảo toàn cấu trúc XML Tiled hợp lệ để chủ dự án mở bằng Tiled không lỗi).
   - Xác minh `public/assets/maps/map3_factory.tmj` và `godot/assets/maps/map3_factory.tmj` giống nhau 100% (so SHA-256).
3. **Xóa sạch thư mục vỏ rỗng `C:\Red-dress\rr-project\`** (đảm bảo không còn tồn tại trong cây thư mục).
4. **Chạy lại trọn bộ kiểm thử tự động & xuất lại `.exe` bản release mới nhất:**
   - Chạy đủ **5 tệp test Godot** + **3 lệnh kiểm thử đối chiếu Node/Phaser** (`typecheck`, `test`, `sim`).
   - **QUY TẮC DỪNG AN TOÀN:** Nếu có bất kỳ bài test nào **FAIL**, **KHÔNG tự ý sửa mã nguồn game vượt Whitelist và KHÔNG commit**. Dừng lại, ghi nguyên văn log lỗi + chẩn đoán vào `REPORT-001` để PM xem xét và phát phiếu sửa hẹp.
   - Nếu toàn bộ test **PASS 100%**: Xuất lại `godot/build/RED-DRESS-2005.exe` bằng preset `"Windows Desktop"` (`--export-release`), kiểm tra timestamp mới hơn `Map3Night.tscn`, ghi dung lượng thật và chạy kiểm chứng khởi động `--headless --quit` thoát mã `0`.
5. **Tạo 1 commit Git mốc an toàn (chỉ khi bước 1–4 đạt 100%):**
   - Stage toàn bộ thành quả dự án hiện có (`godot/`, `public/assets/maps/map3_factory.tmx`, `public/assets/maps/map3_factory.tmj`, và các tệp tài liệu quản lý đã được PM đồng bộ sẵn ở trạng thái `M`).
   - **TUYỆT ĐỐI KHÔNG `git add` thư mục `.agents/pm/`** (hộp thư giao việc/báo cáo quản lý giữ riêng bên ngoài commit game).
   - **TUYỆT ĐỐI KHÔNG ép add (`-f`) các tệp bị `.gitignore` bỏ qua** (`godot/build/`, `godot/.godot/`, `ĐỀ TRIẾT.doc` nếu có).
   - Commit với thông điệp rõ ràng, ví dụ: `feat(godot): complete G5-G6 polish, 15/12 playtest tweaks, and sync map3_factory.tmx`.

---

## 3. File Whitelist & Forbidden Scope

### File Whitelist (ĐƯỢC PHÉP SỬA / XÓA / XUẤT)
- Sửa: `public/assets/maps/map3_factory.tmx` *(chỉ để đồng bộ 1-1 theo `map3_factory.tmj`)*
- Xóa: `rr-project/`
- Xuất bản dựng: `godot/build/RED-DRESS-2005.exe` *(và tệp wrapper console đi kèm nếu export tạo trong `godot/build/`)*
- Tạo báo cáo: `.agents/pm/reports/REPORT-001-sync-test-build-commit.md`
- Thao tác Git: `git add` (trừ `.agents/pm/`) + `git commit` 1 mốc an toàn *(chỉ sau khi 100% test đạt)*.

### Forbidden Scope (CẤM ĐỤNG)
- **CẤM chỉnh sửa nội dung bộ sổ quản lý (Single Writer thuộc PM):** `TASKS.md`, `TESTING.md`, `DECISIONS.md`, `HUONG_DAN_CHO_TOI.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md`, `.agents/pm/BOARD.md`, `.agents/pm/tasks/*`. *(Khi commit, chỉ stage nguyên trạng các sổ đã được PM sửa sẵn, không sửa thêm dù 1 ký tự.)*
- **CẤM sửa mã nguồn game & scene:** `godot/scripts/*`, `godot/scenes/*`, `godot/tests/*`, `src/*`, `tests/*`, `config/*`.
- **CẤM sửa cấu hình phát hành Beta:** `release-manifest.json`, `godot/scripts/platform/UpdaterClient.gd` *(dành cho `TASK-002`)*.
- **CẤM động chạm/xóa/add vào Git tệp ngoài game** (`ĐỀ TRIẾT.doc` nếu tồn tại) và **CẤM khôi phục bất kỳ quy tắc cũ nào** tại `DECISIONS.md` mục 2.

---

## 4. Tiêu chí hoàn thành (Definition of Done) & Lệnh kiểm chứng bắt buộc

Worker **bắt buộc chạy thật** toàn bộ các lệnh dưới đây trên Windows PowerShell (không dùng kết quả cũ, không ước lượng) và dán bản tóm tắt kết quả kèm log thật vào báo cáo:

1. **So khớp bản đồ:**
   - SHA-256 `public/assets/maps/map3_factory.tmj` == `godot/assets/maps/map3_factory.tmj`.
   - Kiểm chứng dữ liệu tile & object trong `public/assets/maps/map3_factory.tmx` khớp 100% với `map3_factory.tmj` (0 ô tường ngang `GID 9` còn sót, vị trí `GID 20` và `clue_note_power_code` khớp).
2. **Xóa `rr-project/`:**
   - `Test-Path C:\Red-dress\rr-project` trả về `False`.
3. **5 Bộ kiểm thử Godot 4.7.2 (tất cả đạt 100%, 0 lỗi script):**
   ```powershell
   godot_console --headless --path C:\Red-dress\godot --script res://tests/TestCoreRules.gd
   godot_console --headless --path C:\Red-dress\godot --script res://tests/TestDayScenes.gd
   godot_console --headless --path C:\Red-dress\godot --script res://tests/TestNightAndAI.gd
   godot_console --headless --path C:\Red-dress\godot --script res://tests/TestPlatformAndUpdater.gd
   godot_console --headless --path C:\Red-dress\godot --script res://tests/TestAudioSystem.gd
   ```
4. **Bộ kiểm thử & giả lập đối chiếu (đạt 100%, 0 kẹt đường):**
   ```powershell
   npm run typecheck
   npm test
   npm run sim
   ```
5. **Xuất & kiểm tra `.exe` bản release mới nhất:**
   ```powershell
   godot_console --headless --path C:\Red-dress\godot --export-release "Windows Desktop" build/RED-DRESS-2005.exe
   Get-Item C:\Red-dress\godot\build\RED-DRESS-2005.exe | Select-Object FullName, LastWriteTime, Length
   & C:\Red-dress\godot\build\RED-DRESS-2005.exe --headless --quit; Write-Output "EXIT=$LASTEXITCODE"
   ```
6. **Kiểm tra dữ liệu người chơi & Git sạch sau commit:**
   - SHA-256 `%APPDATA%\RED-DRESS-2005\*.json` (nếu có) trước và sau bằng nhau 100%.
   - `git log -n 2 --oneline` hiển thị commit mốc an toàn mới.
   - `git status --short` không còn file code/map nào chưa commit (chỉ còn `.agents/pm/` chưa track).

---

## 5. Yêu cầu xuất báo cáo

Ghi đầy đủ bằng chứng chạy thật vào tệp:
**`.agents/pm/reports/REPORT-001-sync-test-build-commit.md`**

Báo cáo bắt buộc có đủ 6 mục:
1. Trạng thái hoàn thành (`PASS` / `BLOCKED`) và tóm tắt từng đầu việc (1–5).
2. Kết quả so khớp `map3_factory.tmx` ↔ `map3_factory.tmj` và xác nhận xóa `rr-project/`.
3. Log chạy thật (số lượng đạt/tổng + exit code) của cả 5 bộ test Godot và 3 lệnh `npm`.
4. Thông số tệp `godot/build/RED-DRESS-2005.exe` mới (`LastWriteTime`, `Length`, mã thoát `--headless --quit`).
5. Bằng chứng SHA-256 dữ liệu người chơi (`%APPDATA%\RED-DRESS-2005\`) trước và sau.
6. Hash commit mới (`git log -n 2 --oneline`), danh sách file trong commit (`git show --stat --oneline HEAD`) và `git status --short` cuối phiên.

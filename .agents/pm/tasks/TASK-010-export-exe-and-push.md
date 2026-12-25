# TASK-010 — Xuất Bản `RED-DRESS-2005.exe` Mới Nhất & Khóa Commit / Đẩy GitHub *(Giao cho Phiên WORKER)*

- **Mã phiếu:** `TASK-010`
- **Trạng thái:** `READY` *(PM đã nghiệm thu đạt 100% `TASK-006` + `008` + `009` + `011` + `012` + `012b` và đồng bộ sẵn 7 sổ nhớ ngày 26/12/2026)*
- **Phiên phụ trách:** **`WORKER`** *(Build, Export & Release DevOps — Godot 4.7.2 + Git)*
- **Ngày giao:** 26/12/2026
- **Mục tiêu:**
  1. Xuất lại bản chạy Windows 11 **`C:\Red-dress\godot\build\RED-DRESS-2005.exe`** mới nhất chứa trọn vẹn toàn bộ chuỗi nâng cấp (`TASK-005`..`012b`: UI/VFX, Map/Hitbox, Âm thanh 44.1kHz, Cắt cảnh & Thoại 3 ngày, HUD tối giản, sửa 6 lỗi `M1–M6` & Map 3 `80×60` `ADR-014`), kiểm thử khói `--headless --quit` mã thoát `0` và đo SHA-256 của `.exe`.
  2. Đóng gói 1 commit mốc hoàn thiện sạch sẽ (cho `TASK-006` + `008` + `009` + `011` + `012` + `012b` + bộ sổ PM đã đồng bộ) và đẩy thường lên **`origin main`** (`https://github.com/Willy2101/Red-dress.git`).

---

## 1. Phạm vi & Luật An Toàn (BẮT BUỘC)

- **File Whitelist (ĐƯỢC PHÉP TẠO / CẬP NHẬT):**
  - `godot/build/RED-DRESS-2005.exe` *(xuất mới cục bộ — đã được `.gitignore` loại trừ khỏi Git)*
  - `.agents/pm/reports/REPORT-010-export-exe-and-push.md` *(báo cáo kèm bằng chứng chạy thật)*
- **Forbidden Scope (CẤM TUYỆT ĐỐI):**
  - **CẤM sửa nội dung bất kỳ tệp mã nguồn, cảnh, bản đồ, ảnh, âm thanh, cấu hình hay sổ quản lý PM nào** — chỉ xuất `.exe`, kiểm thử khói, kiểm sạch staged, commit & push nguyên trạng!
  - **CẤM dùng `git push --force`, `git reset --hard`, `git commit --amend`, `--no-verify` hay viết lại lịch sử Git.**
  - **CẤM đưa vào Git:** `ĐỀ TRIẾT.doc` (hay bất kỳ `*.doc`/`*.docx`), `*.exe`, `godot/build/`, `godot/.godot/`, `node_modules/`, `.env`, `mcp_token`, hay dữ liệu trong `%APPDATA%\RED-DRESS-2005\`.
  - **CẤM đụng vào `%APPDATA%\RED-DRESS-2005\`** (`save_slot.json`, `endings_history.json`, `settings.json`).

---

## 2. Quy trình 5 Bước & Lệnh Kiểm chứng Bắt buộc (Windows PowerShell 5.1)

1. **Bước 1 — Xuất lại `godot/build/RED-DRESS-2005.exe` (Release) & Kiểm thử khói:**
   ```powershell
   $godot = "C:\Users\phamp\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe"
   & $godot --headless --path C:\Red-dress\godot --export-release "Windows Desktop" "C:\Red-dress\godot\build\RED-DRESS-2005.exe" 2>&1
   Write-Output "EXPORT_EXIT=$LASTEXITCODE"
   Get-ChildItem "C:\Red-dress\godot\build\RED-DRESS-2005.exe" | Select-Object Name, Length, LastWriteTime
   (Get-FileHash "C:\Red-dress\godot\build\RED-DRESS-2005.exe" -Algorithm SHA256).Hash
   & "C:\Red-dress\godot\build\RED-DRESS-2005.exe" --headless --quit
   Write-Output "SMOKE_EXIT=$LASTEXITCODE"
   ```
   *(Phải đạt: `EXPORT_EXIT=0`, `0` cảnh báo `include_filter`, `SMOKE_EXIT=0`, timestamp mới ngày 26/12/2026.)*

2. **Bước 2 — Kiểm tra nhanh bộ CI (`npm`) & thông tin remote Git:**
   ```powershell
   git remote -v
   git branch --show-current
   npm run typecheck; if ($LASTEXITCODE -eq 0) { npm test }; if ($LASTEXITCODE -eq 0) { npm run sim }
   ```
   *(Phải xác nhận: `origin` = `https://github.com/Willy2101/Red-dress.git`, nhánh `main`, `typecheck` `0`, `npm test` **21/21**, `npm run sim` **560/560**.)*

3. **Bước 3 — Stage & Quét tệp cấm trước khi commit:**
   ```powershell
   git add -A
   git diff --cached --name-only
   git diff --cached --name-only | Select-String -Pattern "\.doc|\.exe|\.env|save_slot|mcp_token|ĐỀ TRIẾT|godot/build"
   ```
   *(Kết quả quét tệp cấm PHẢI RỖNG `0` dòng! Nếu có bất kỳ tệp cấm nào → chạy `git reset` dừng ngay và báo `BLOCKED`.)*

4. **Bước 4 — Commit mốc hoàn thiện & Đẩy lên `origin main`:**
   ```powershell
   git commit -m "feat(godot): complete 44.1kHz audio, cutscenes, minimal HUD, and 80x60 Map 3 (TASK-006..012b)"
   git push -u origin main
   git log -n 3 --oneline
   git ls-remote origin refs/heads/main
   ```
   *(Xác nhận SHA của `HEAD` khớp 100% SHA của `origin/main`.)*

5. **Bước 5 — Xác nhận nguyên vẹn dữ liệu người chơi thật `%APPDATA%\RED-DRESS-2005\`:**
   ```powershell
   (Get-FileHash "$env:APPDATA\RED-DRESS-2005\save_slot.json" -Algorithm SHA256).Hash
   (Get-FileHash "$env:APPDATA\RED-DRESS-2005\endings_history.json" -Algorithm SHA256).Hash
   (Get-FileHash "$env:APPDATA\RED-DRESS-2005\settings.json" -Algorithm SHA256).Hash
   ```
   *(Phải khớp 100% 3 mã SHA-256 cũ: `37017673...FC10342`, `F0EB37B0...FE0`, `80F5A0D3...F69C`.)*

---

## 3. Yêu cầu Báo cáo Đầu ra

Ghi đầy đủ bằng chứng chạy thật (log export, kích thước + timestamp + SHA-256 của `RED-DRESS-2005.exe`, `SMOKE_EXIT=0`, commit SHA, log `git push`, `git ls-remote`, kết quả `npm` và SHA-256 3 tệp `%APPDATA%`) vào:
`.agents/pm/reports/REPORT-010-export-exe-and-push.md` *(không tự sửa sổ quản lý của PM)*.

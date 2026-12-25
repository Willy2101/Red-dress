# TASK-007b — Khóa Mốc An Toàn Git & Đẩy Lên GitHub (`TASK-002` + `TASK-005` + `TASK-007`)

- **Mã phiếu:** `TASK-007b`
- **Trạng thái:** `READY` *(Chủ dự án đã duyệt đẩy lên GitHub ngày 25/12/2026)*
- **Vai trò Worker:** `DevOps & Release Checkpoint Worker`
- **Ngày giao:** 25/12/2026
- **Mục tiêu:** Đóng gói commit mốc an toàn sạch sẽ cho toàn bộ thành quả đã được PM nghiệm thu đạt (`TASK-002` + `TASK-003` + `TASK-003b` + `TASK-004` + `TASK-005` + `TASK-007` cùng bộ sổ PM đã đồng bộ) và đẩy lên `origin main` (`https://github.com/Willy2101/Red-dress.git`) để kích hoạt kiểm thử tự động `.github/workflows/ci.yml` trước khi chạy tiếp `TASK-006` & `TASK-008`.

---

## 1. Phạm vi & Luật An Toàn Git (BẮT BUỘC)

- **File Whitelist (ĐƯỢC PHÉP TẠO):**
  - `.agents/pm/reports/REPORT-007b-git-checkpoint-push.md` *(chỉ ghi báo cáo kèm bằng chứng commit SHA + log push thật)*
- **Forbidden Scope (CẤM TUYỆT ĐỐI):**
  - **CẤM sửa nội dung bất kỳ tệp mã nguồn, cảnh, bản đồ, ảnh, âm thanh, cấu hình hay sổ quản lý PM nào** — chỉ kiểm tra, stage, commit và push nguyên trạng đã được PM nghiệm thu!
  - **CẤM dùng `git push --force`, `git reset --hard`, `git commit --amend`, `--no-verify` hay viết lại lịch sử Git.**
  - **CẤM đưa vào Git:** `ĐỀ TRIẾT.doc` (hay bất kỳ `.doc`/`.docx` nào), `.exe`, `godot/.godot/`, `node_modules/`, tệp bí mật (`.env`, token), hay dữ liệu trong `%APPDATA%\RED-DRESS-2005\`.
  - **CẤM đụng vào `%APPDATA%\RED-DRESS-2005\`** (`save_slot.json`, `endings_history.json`, `settings.json`).

---

## 2. Quy trình 5 Bước & Lệnh Kiểm chứng Bắt buộc (Windows PowerShell 5.1)

1. **Bước 1 — Kiểm tra nhanh trước khi commit (đảm bảo CI GitHub chắc chắn xanh):**
   ```powershell
   git remote -v
   git branch --show-current
   npm run typecheck; if ($LASTEXITCODE -eq 0) { npm test }; if ($LASTEXITCODE -eq 0) { npm run sim }
   ```
   *(Phải xác nhận: remote `origin` = `https://github.com/Willy2101/Red-dress.git`, nhánh `main`, `typecheck` mã `0`, `npm test` **21/21**, `npm run sim` **560/560**.)*

2. **Bước 2 — Stage & Rà soát danh sách tệp trước khi commit:**
   ```powershell
   git add -A
   git diff --cached --name-only
   ```
   - Kiểm tra danh sách staged **0 tệp cấm**: KHÔNG có `ĐỀ TRIẾT.doc`, `*.doc`, `*.docx`, `*.exe`, `.env`, `mcp_token`, `save_slot.json`.
   - Nếu phát hiện bất kỳ tệp cấm nào lọt vào staged → chạy `git reset` dừng ngay và báo `BLOCKED` cho PM.

3. **Bước 3 — Tạo 1 commit mốc an toàn rõ ràng:**
   ```powershell
   git commit -m "feat(godot): complete foundation CI, UI/UX & VFX polish, and map hitbox/cutscene upgrades (TASK-002/005/007)"
   ```

4. **Bước 4 — Đẩy lên GitHub (`origin main`) & Kiểm chứng khớp SHA giữa local và remote:**
   ```powershell
   git push -u origin main
   git log -n 3 --oneline
   git ls-remote origin refs/heads/main
   git status --short
   ```
   *(Nếu `git push` báo lỗi xác thực/mạng, dừng và ghi nguyên văn lỗi vào báo cáo — tuyệt đối không tự cấu hình lại token hay bypass xác thực.)*

5. **Bước 5 — Xác nhận nguyên vẹn ô lưu thật `%APPDATA%\RED-DRESS-2005\`:**
   ```powershell
   (Get-FileHash "$env:APPDATA\RED-DRESS-2005\save_slot.json" -Algorithm SHA256).Hash
   (Get-FileHash "$env:APPDATA\RED-DRESS-2005\endings_history.json" -Algorithm SHA256).Hash
   ```
   *(Phải khớp `37017673ADA445A5E2CA4D5916FD619825FE1467336478A8206EEEF94FC10342` và `F0EB37B0FD9B5AC82BE80B4DCB5A91C63BE799DC0BBE5784934CCE60DE8BAFE0`.)*

---

## 3. Yêu cầu Báo cáo Đầu ra

Ghi toàn bộ bằng chứng chạy thật (commit SHA, số tệp đã commit, log `git push`, `git ls-remote origin refs/heads/main`, kết quả `npm` và SHA-256 2 tệp lưu thật) vào:
`.agents/pm/reports/REPORT-007b-git-checkpoint-push.md` *(không sửa bất kỳ sổ quản lý nào của PM)*.

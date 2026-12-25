# TASK-003b — Cấu hình `GODOT_MCP_PROJECT_PATH` cho `godot-mcp-toolkit`

- **Mã phiếu:** `TASK-003b`
- **Trạng thái:** `READY`
- **Vai trò Worker:** `DevOps & MCP Environment Worker`
- **Ngày giao:** 25/12/2026
- **Lý do phát sinh:** Phiếu `TASK-003` (Blind Playtest) bị chặn `AUTH_FAILED` vì MCP server `@npgamedev/godot-mcp-server` đang rơi về `process.cwd()` (`C:\Users\phamp\AppData\Local\Programs\antigravity`) thay vì dự án Godot `C:/Red-dress/godot`.

---

## 1. Bối cảnh & Mục tiêu

- Godot Editor 4.7.2 đang đăng ký đúng dự án `"c:/red-dress/godot"` tại `C:\Users\phamp\AppData\Roaming\godot-mcp-toolkit\projects.json`.
- Tệp `C:\Users\phamp\AppData\Roaming\npm\node_modules\@npgamedev\godot-mcp-server\dist\startup\projectPath.js` ưu tiên biến môi trường `GODOT_MCP_PROJECT_PATH` trước khi rơi về `cwd`.
- **Mục tiêu:** Thêm cấu hình `"env": { "GODOT_MCP_PROJECT_PATH": "C:/Red-dress/godot" }` vào khối `mcpServers["godot-mcp-toolkit"]` trong `C:\Users\phamp\.gemini\config\mcp_config.json`, kiểm chứng cú pháp JSON và đường dẫn khớp 100%, không làm ảnh hưởng các MCP server khác (nếu có) và không đụng tới mã nguồn game.

---

## 2. File Whitelist & Forbidden Scope

- **File Whitelist (CHỈ ĐƯỢC PHÉP SỬA / TẠO):**
  1. `C:\Users\phamp\.gemini\config\mcp_config.json`
  2. `.agents/pm/reports/REPORT-003b-fix-godot-mcp-config.md`
- **Forbidden Scope (CẤM ĐỤNG):**
  - Toàn bộ mã nguồn, cảnh, cấu hình và test trong `C:\Red-dress\godot\`, `src\`, `tests\`, `config\`, `public\`, `.github\`.
  - Toàn bộ bộ sổ quản lý của PM: `.agents/pm/BOARD.md`, `TASKS.md`, `TESTING.md`, `DECISIONS.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md`, `HUONG_DAN_CHO_TOI.md`.
  - Thư mục lưu dữ liệu người chơi `%APPDATA%\RED-DRESS-2005\`.
  - Không cài lại gói npm, không sửa file trong `node_modules\`, không sửa plugin `godot_mcp_toolkit`.

---

## 3. Tiêu chí Hoàn thành (Definition of Done) & Lệnh Kiểm chứng Bắt buộc

1. **Ghi lại bản gốc trước khi sửa:** Đọc toàn bộ `C:\Users\phamp\.gemini\config\mcp_config.json` và lưu nguyên văn bản gốc vào báo cáo để có thể hoàn tác trong 5 giây nếu cần.
2. **Cập nhật đúng khối `godot-mcp-toolkit`:** Thêm trường `"env": { "GODOT_MCP_PROJECT_PATH": "C:/Red-dress/godot" }` vào `mcpServers["godot-mcp-toolkit"]`, giữ nguyên `command`, `args` và mọi MCP server khác (nếu có).
3. **Chạy đủ 4 lệnh kiểm chứng thật (Windows PowerShell 5.1) và dán log thật vào báo cáo:**
   - **Kiểm 1 (JSON hợp lệ & đúng giá trị):**
     ```powershell
     $cfg = Get-Content "C:\Users\phamp\.gemini\config\mcp_config.json" -Raw | ConvertFrom-Json
     $cfg.mcpServers.'godot-mcp-toolkit'.env.GODOT_MCP_PROJECT_PATH
     ```
     *(Phải in đúng `C:/Red-dress/godot`, không lỗi parse.)*
   - **Kiểm 2 (Khớp registry Godot & tiến trình Editor):**
     ```powershell
     Get-Content "$env:APPDATA\godot-mcp-toolkit\projects.json" -Raw
     Get-Process | Where-Object { $_.ProcessName -match 'godot' } | Select-Object ProcessName, Id, MainWindowTitle
     ```
     *(Xác nhận `projects.json` có `"c:/red-dress/godot"` và Godot Editor đang chạy.)*
   - **Kiểm 3 (Kiểm thử hàm `resolveProjectPath` của chính server MCP với biến mới):**
     ```powershell
     node --input-type=module -e "import { resolveProjectPath } from 'file:///C:/Users/phamp/AppData/Roaming/npm/node_modules/@npgamedev/godot-mcp-server/dist/startup/projectPath.js'; console.log(resolveProjectPath({ GODOT_MCP_PROJECT_PATH: 'C:/Red-dress/godot' }, 'C:\\Users\\phamp\\AppData\\Local\\Programs\\antigravity'));"
     ```
     *(Phải in đúng `C:/Red-dress/godot`.)*
   - **Kiểm 4 (Sạch kho dự án & nguyên vẹn ô lưu thật):**
     ```powershell
     git status --short
     Get-ChildItem "$env:APPDATA\RED-DRESS-2005\save_slot.json" | Select-Object Name, Length, LastWriteTime
     ```
     *(Không phát sinh thay đổi ngoài `REPORT-003b`; `save_slot.json` không đổi.)*
4. **Lưu ý vận hành sau khi sửa:** Vì Antigravity chỉ nạp lại `mcp_config.json` khi Reload MCP, hãy ghi rõ bước nhắc chủ dự án bấm **Reload / Refresh MCP** (hoặc mở lại Antigravity) trước khi cho Blind Tester chạy lại `TASK-003`.

---

## 4. Yêu cầu Báo cáo Đầu ra

Ghi báo cáo đầy đủ kèm log chạy thật vào `.agents/pm/reports/REPORT-003b-fix-godot-mcp-config.md` (không sửa bất kỳ sổ quản lý nào của PM).

# TASK-004 — Kiểm toán Chuyên sâu UI/UX & Âm thanh (Đọc & Phân tích Độc lập — Chạy Song song An toàn)

- **Mã phiếu:** `TASK-004`
- **Trạng thái:** `READY`
- **Vai trò Worker:** `UI/UX & Audio Audit Specialist`
- **Ngày giao:** 25/12/2026
- **Mục tiêu:** Rà soát toàn diện **UI/UX** và **Hệ thống Âm thanh (16 tệp WAV + `SoundEngine.gd` + điểm kích hoạt trong scene/script)** của bản **Godot 4.7.2 (`RED-DRESS (2005)`)**, xuất thành **bảng báo cáo tách riêng rõ từng mảng kèm số đo thật và phương án đề xuất để chủ dự án duyệt trước khi sửa/thiết kế lại**.

---

## 1. LUẬT AN TOÀN CHẠY SONG SONG (BẮT BUỘC — KHÔNG ĐƯỢC VI PHẠM)

> **CẢNH BÁO:** Phiên `TASK-003` (Blind Tester) đang chạy chơi trực tiếp trên cửa sổ **Godot Editor + MCP `godot-mcp-toolkit`**.

1. **CẤM TUYỆT ĐỐI gọi bất kỳ công cụ nào của `godot-mcp-toolkit`** (`game_start`, `game_stop`, `input_simulate`, `runtime_screenshot`, `editor_*`, `scene_*`, `node_*`, `execute_code`...) và **CẤM chạy tiến trình Godot CLI / export `.exe`** trong suốt phiên này.
2. **100% CHỈ ĐỌC (Read-Only) trên toàn bộ mã nguồn, cảnh, bản đồ và âm thanh:** KHÔNG sửa bất kỳ tệp game nào. Đây là phiếu **kiểm toán & đề xuất phương án để chủ dự án duyệt**, không phải phiếu sửa code.
3. **KHÔNG khôi phục quy tắc cũ đã bỏ (`DECISIONS.md` mục 2):** Đọc kỹ `DECISIONS.md` trước khi đề xuất. Tuyệt đối KHÔNG đề xuất khôi phục mã `705`, `II→III→I`, 3 kết thúc cũ, chọn phòng ngẫu nhiên cho sổ, thêm minimap bản v1, thêm phím cảm ứng ảo trên Windows v1, hay thêm dòng chữ "Đang bị nhìn thấy / Đã khuất tầm nhìn".

---

## 2. Nguồn Tham chiếu Chính thức Cần Đọc

1. **Tài liệu quy chuẩn:** `AGENTS.md`, `DESIGN.md`, `REQUIREMENTS.md`, `DECISIONS.md`.
2. **Toàn bộ UI Godot:**
   - `godot/project.godot` (cấu hình hiển thị `480×270` → `1280×720`, InputMap, font/stretch)
   - `godot/scenes/TitleMenu.tscn`, `godot/scenes/ui/GameHUD.tscn`, `godot/scenes/ui/NightUI.tscn`
   - `godot/scripts/ui/TitleMenu.gd`, `godot/scripts/ui/GameHUD.gd`, `godot/scripts/ui/NightUI.gd`
   - Các điểm gắn HUD/UI trong `godot/scripts/maps/Map1Ptit.gd`, `Map2Gate.gd`, `Map3Day.gd`, `Map3Night.gd`
   - *(Tùy chọn, nếu MCP `figma_figma` đang đăng nhập sẵn)* Đối chiếu thêm bộ thiết kế Figma tại `https://www.figma.com/design/jIIELtn1BlkSesYLTmS9oZ`. Nếu Figma chưa đăng nhập/không truy cập được thì ghi rõ là *"Chưa kết nối Figma MCP — đối chiếu theo `DESIGN.md`"*, tuyệt đối không đoán nội dung Figma.
3. **Toàn bộ Hệ thống Âm thanh Godot:**
   - `godot/scripts/audio/SoundEngine.gd`
   - `godot/assets/audio/PROVENANCE.md`
   - `godot/tests/TestAudioSystem.gd`
   - Toàn bộ 16 tệp `.wav` và `.wav.import` trong `godot/assets/audio/`
   - Tất cả điểm gọi `SoundEngine` / `AudioStreamPlayer` trong `godot/scripts/` và `godot/scenes/`.

---

## 3. File Whitelist & Forbidden Scope

- **File Whitelist (DUY NHẤT ĐƯỢC TẠO/GHI):**
  - `.agents/pm/reports/REPORT-004-ui-ux-audio-audit.md`
- **Forbidden Scope (CẤM ĐỤNG):**
  - Mọi tệp trong `godot/`, `src/`, `tests/`, `config/`, `public/`, `.github/`.
  - Mọi sổ quản lý PM: `.agents/pm/BOARD.md`, `TASKS.md`, `TESTING.md`, `DECISIONS.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md`, `HUONG_DAN_CHO_TOI.md`.
  - Mọi tệp báo cáo/phiếu khác (`REPORT-003*`, `TASK-*`) và thư mục `%APPDATA%\RED-DRESS-2005\`.

---

## 4. Yêu cầu Đo đạc Thực tế & Cấu trúc Báo cáo Bắt buộc

Ghi toàn bộ kết quả vào `.agents/pm/reports/REPORT-004-ui-ux-audio-audit.md` bằng **tiếng Việt đời thường, thẳng thắn, không tô hồng** (giải thích thuật ngữ kỹ thuật trong 1 câu ngắn nếu dùng, vì chủ dự án sẽ đọc trực tiếp bảng này để duyệt thiết kế).

Báo cáo **BẮT BUỘC tách thành 3 phần riêng biệt, rõ ràng và có bảng cụ thể**:

### PHẦN A — KIỂM TOÁN UI/UX *(Tách riêng 6 mục con kèm bảng chi tiết)*
- **A1. Menu chính & Các Hộp thoại (`TitleMenu`):** Bố cục, nhãn nút, khoảng cách, trạng thái nút mờ/sáng (`Tiếp tục`), hộp thoại Kết thúc / Bảng tra phím / Cài đặt / Cập nhật / QA.
- **A2. HUD Ban ngày, Hội thoại & Cắt cảnh (`GameHUD` + `Map1/Map2/Map3Day`):** Bong bóng cảm thán, khung thoại đáy màn hình, hiệu ứng hiện chữ, nhắc phím `[E]`, biểu ngữ chuyển cảnh, Danh sách hàng hóa, Sổ tay Sang, nút Xem gợi ý.
- **A3. HUD Ban đêm, 4 Bảng Câu đố & Kết thúc (`NightUI` + `Map3Night`):** Thanh Tinh thần / Sức chạy (ẩn/hiện đúng luật?), viền đỏ nhịp tim, bảng Ghép 3 mảnh giấy rách, Khóa số, Cầu dao, Két điện tử, bảng Kết thúc + 3 tranh Hồi tưởng 2002 + `ToBeContinueOverlay`.
- **A4. Chữ tiếng Việt, Độ phân giải (`480×270` → `1280×720`), Anti-Overflow & Độ tương phản (WCAG AA):** Kiểm tra cỡ chữ (`font_size`), nguy cơ vỡ/nhòe dấu tiếng Việt, nguy cơ tràn hộp/trôi nút (`ScrollContainer`, ghim thanh nút cố định), độ dễ đọc khi trời tối hoặc viền đỏ đang chớp.
- **A5. Điều khiển 100% Bàn phím & Ma trận 5 Trạng thái UI:** Kiểm tra kỹ `WASD` vs Phím mũi tên trong Menu/Modal/Câu đố (ví dụ `ui_up`/`ui_down` có nhận `W/S` không?), `grab_focus()`, xung đột `Tab`/`Esc`, và đủ 5 trạng thái (`Empty / Loading / Partial / Error / Completed`).
- **A6. Đối chiếu Thiết kế (`DESIGN.md` & Figma nếu truy cập được):** Nêu rõ chỗ nào game đang làm tốt so với bản thiết kế và chỗ nào còn thô/lệch cần nâng cấp thẩm mỹ.

### PHẦN B — KIỂM TOÁN ÂM THANH *(Tách riêng 4 mục con, BẮT BUỘC chạy lệnh đo số liệu WAV thật)*
- **B1. Bảng Thông số Kỹ thuật Thực tế của Đủ 16 Tệp `.wav`:**
  - Chạy lệnh chỉ đọc bằng Python (dùng module chuẩn `wave`, `struct`, `math` — hoặc PowerShell) đọc trực tiếp 16 tệp trong `godot/assets/audio/*.wav` để xuất **số liệu đo thật 100%** (không ước lượng!):
    - Tên tệp | Sample Rate (Hz) | Bit/Kênh | Thời lượng (s) | Peak (dBFS) | RMS (dBFS) | Có bị rè/clipping không? | Nguy cơ "tách/khựng" điểm nối lặp (cho file loop: `title_bgm`, `rain_ambience`, `heartbeat`) | Cài đặt `loop_mode` trong `.wav.import`.
  - Đối chiếu nguồn gốc/bản quyền trong `godot/assets/audio/PROVENANCE.md`.
- **B2. Bảng Kiểm tra Đấu nối Âm thanh trong Mã nguồn (`SoundEngine.gd` & Call-sites vs `DESIGN.md` mục 3):**
  - Xác minh từng yêu cầu: nhạc nền menu `fade-out ~1000ms`; không lặp nhạc nền trong màn chơi; sting mở cảnh `3–6s`; bước chân đi bộ vs chạy `Shift`; tiếng thở gấp khi gần cạn sức; chuông điện thoại ngắt ngay khi bấm `E`; tiếng tích thoại; tiếng nhặt đồ / mở cửa / gạt cầu dao; mưa gió lớn gần Hành lang Kính nhỏ dần khi ra xa; nhịp tim tăng tốc theo khoảng cách Ma áo đỏ; âm lượng jumpscare không vượt trần gây chói tai; và 3 thanh trượt (`Tổng / Nhạc / Hiệu ứng`) có áp dụng thật vào đúng bus/player hay không.
- **B3. Đánh giá Chất lượng "Kinh dị Tĩnh lặng" (Silent Horror Feel):**
  - Phân tích thẳng thắn độ ngắn/lặp của các tệp tổng hợp hiện tại (ví dụ file 1–2 giây lặp lại có bị lộ vòng lặp hay nghe giống tiếng bíp điện tử không?), đề xuất rõ tệp nào **nên thay bằng âm thanh thu thật/CC0** và tệp nào **chỉ cần chỉnh lại âm lượng/bus/cách phát trong code**.
- **B4. Phần Giới hạn AI không nghe được loa:** Ghi rõ những điểm chủ dự án cần đeo tai nghe tự kiểm chứng (độ rợn jumpscare, độ êm khi nghe mưa 5 phút liên tục).

### PHẦN C — BẢNG TỔNG HỢP PHƯƠNG ÁN SỬA & THIẾT KẾ LẠI ĐỂ CHỦ DỰ ÁN DUYỆT *(Tách 2 bảng riêng: Bảng UI/UX và Bảng Âm thanh)*
Mỗi bảng đánh mã riêng (`UI-01`, `UI-02`... và `AUD-01`, `AUD-02`...) gồm đúng các cột:
`| Mã | Hạng mục | Mức độ (🔴 P0 / 🟡 P1 / 🟢 P2) | Vấn đề đo được (kèm file:dòng hoặc số đo WAV) | Phương án A (Sửa nhanh, ít đổi thiết kế) | Phương án B (Nâng tầm thiết kế/trải nghiệm) | Khuyến nghị của Audit | Duyệt (A / B / Bỏ qua) |`

---

## 5. Tiêu chí Hoàn thành (Definition of Done)

1. Đọc đủ mã nguồn UI, scene UI, `SoundEngine.gd`, `PROVENANCE.md` và chạy lệnh đo thật đủ 16/16 tệp `.wav`.
2. Không gọi bất kỳ tool nào của `godot-mcp-toolkit`, không sửa bất kỳ file nào ngoài `.agents/pm/reports/REPORT-004-ui-ux-audio-audit.md`.
3. Cuối báo cáo dán kết quả `git status --short` xác nhận kho game sạch nguyên vẹn, chỉ thêm duy nhất tệp báo cáo này.

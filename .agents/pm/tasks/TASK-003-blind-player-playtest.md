# TASK-003 — Chơi thử Thực tế Như Người Dùng Mới (Blind Black-Box Playtest)

- **Mã phiếu:** `TASK-003`
- **Trạng thái:** `READY`
- **Vai trò Worker:** `Blind Player UX & Playtest Specialist` (Người chơi mới hoàn toàn — Black-Box Tester)
- **Ngày giao:** 24/12/2026
- **Mục tiêu tối thượng:** Trải nghiệm game **RED-DRESS (2005)** như một người chơi thật lần đầu tải game về máy — **chỉ nhìn màn hình, bấm phím và tự suy luận từ những gì game hiển thị** — rồi lập báo cáo phản biện thẳng thắn những điểm khó hiểu, bất tiện, chưa đẹp, kẹt đường hoặc tụt cảm xúc để làm cơ sở nâng cấp game.

---

## 1. LUẬT CẤM TUYỆT ĐỐI (BLACK-BOX LOCK — VI PHẠM = HỦY BÁO CÁO)

Để giữ trải nghiệm **100% như người chơi thật không biết nội dung bên trong**, bạn bị **CẤM TUYỆT ĐỐI**:

1. **CẤM đọc mã nguồn và tài liệu thiết kế dự án:**
   - CẤM dùng `read_file`, `grep`, `find_by_name`, `run_command` hay bất kỳ lệnh nào để đọc: `godot/scripts/*`, `godot/scenes/*`, `godot/assets/*`, `godot/tests/*`, `src/*`, `tests/*`, `config/*`, `public/*`.
   - CẤM đọc các tài liệu chứa đáp án/cốt truyện: `REQUIREMENTS.md`, `DESIGN.md`, `DATA_MODEL.md`, `DECISIONS.md`, `ARCHITECTURE.md`, `TASKS.md`, `TESTING.md`, `PROJECT_MEMORY.md`, `HUONG_DAN_CHO_TOI.md`.
   - *(Bạn CHỈ được đọc phiếu giao việc này và `AGENTS.md` để nắm luật chung.)*
2. **CẤM dùng công cụ "ăn gian" (White-Box MCP Tools):**
   - CẤM gọi `execute_code`, `runtime_get_script_vars`, `node_get_property`, `node_set_property`, `node_get_property_list`, `scene_get_tree`, `scene_query`, `scene_spatial_map`, `script_read`, `script_edit`, `script_write`.
   - Bạn **KHÔNG** được đọc tọa độ ẩn, tên node ẩn, biến nội bộ hay đáp án câu đố từ bộ nhớ game.
3. **CẤM sửa mã nguồn game hoặc sổ quản lý:**
   - Đây là phiên **chơi thử & đánh giá**, KHÔNG phải phiên sửa lỗi. Nếu gặp bug/kẹt, hãy chụp ảnh, ghi rõ cách tái hiện và đi tiếp (hoặc báo cáo) — **tuyệt đối không tự sửa code**.
4. **CẤM làm hỏng ô lưu thật của chủ dự án:**
   - Máy chủ dự án đang có sẵn ô lưu thật (`save_slot.json`).
   - Khi chơi qua Menu chính: kiểm tra giao diện Menu, các nút hộp thoại (`Bảng tra phím`, `Kết thúc`, `Cài đặt` — không đổi vĩnh viễn cài đặt đang có).
   - Khi bắt đầu chơi từ đầu: **hãy bấm vào nút menu thử nhanh nội bộ (QA) trên Menu chính và chọn chặng 1 (lễ tốt nghiệp PTIT)** để chơi từ giây đầu tiên nhưng mọi lần lưu đều đi vào tệp tạm riêng (`qa_temp_slot.json`), **bảo toàn 100% ô lưu thật**.
   - Nếu có thử bấm `Chơi mới`, **tuyệt đối KHÔNG xác nhận ghi đè** lên ô lưu thật nếu game hỏi ghi đè.

---

## 2. CÔNG CỤ ĐƯỢC PHÉP DÙNG (CHỈ ĐÓNG VAI MẮT & TAY NGƯỜI CHƠI)

Bạn CHỈ được dùng đúng nhóm công cụ mô phỏng người chơi sau (từ MCP `godot-mcp-toolkit`):
1. `game_start` (`scene_path: "main"`, `wait_for_runtime: true`): Mở cửa sổ game thật (Godot Editor đang mở sẵn trên máy).
   - **Nếu `game_start` lỗi hoặc không kết nối được Godot Editor:** DỪNG NGAY và ghi trạng thái `BLOCKED` vào báo cáo (tuyệt đối không tự đọc code hay chạy unit test thay thế).
2. `runtime_screenshot`: Chụp ảnh màn hình game thật để bạn **tự nhìn bằng mắt** (dùng `image_response_mode: "both"` kèm `save_path: "user://screenshots/pt_XX_<ten>.png"` cho các khoảnh khắc quan trọng để chủ dự án xem lại bằng chứng; dùng `"inline"` cho các bước đi nhỏ để tiết kiệm).
3. `input_simulate`: Nhấn phím thật của người chơi (`action`, `key`, hoặc `click` theo vị trí thấy trên ảnh nếu dùng chuột ở Menu).
   - Phím di chuyển & hành động của game (đúng như ghi trong Bảng tra phím của game):
     - Di chuyển: `move_up`, `move_down`, `move_left`, `move_right` (hoặc phím `WASD` / Mũi tên)
     - Chạy nhanh: `sprint` (`Shift`)
     - Tương tác / Nghe máy / Thoại / Nhặt đồ / Nấp: `interact` (`E` hoặc `Space`)
     - Đèn pin: `flashlight` (`F`)
     - Danh sách / Sổ tay / Tài liệu: `tab_menu` (`Tab`)
     - Đóng bảng / Tạm dừng: `pause_menu` (`Esc`)
   - **Kỹ thuật di chuyển mượt:** Gộp chuỗi sự kiện trong 1 lần gọi `input_simulate` (ví dụ: nhấn `action` với `pressed: true`, `delay_after_ms: 500–900`, rồi `pressed: false`) sau đó chụp `runtime_screenshot` để quan sát vị trí mới.
4. `debugger_get_log`: **CHỈ gọi 1 lần ở cuối phiên** (sau khi chơi xong, trước khi tắt game) để kiểm tra xem có lỗi đỏ/cảnh báo ngầm nào trong console hay không.
5. `game_stop`: Đóng cửa sổ game gọn gàng khi hoàn thành.

---

## 3. HƯỚNG DẪN XỬ LÝ GIỚI HẠN CỦA AI TESTER (TRUNG THỰC TUYỆT ĐỐI)

- **Chống chết oan do độ trễ suy nghĩ ở chặng kinh dị (Đêm):** Trong lúc bạn "đọc ảnh và suy nghĩ" (5–15 giây), thời gian thực trong game vẫn chạy. Vì vậy, khi vào phần ban đêm có nguy hiểm:
  - Ngay sau mỗi lượt di chuyển + chụp ảnh, nếu chưa kịp nghĩ hướng tiếp theo, hãy nhấn `pause_menu` (`Esc`) để tạm dừng game trong lúc suy nghĩ, rồi bấm `Esc` bỏ tạm dừng ngay trước chuỗi phím di chuyển kế tiếp.
  - Nếu vẫn bị bắt do độ trễ gửi lệnh theo từng lượt (không phải vì game vô lý), hãy ghi thẳng là **`[Giới hạn độ trễ AI — cần chủ dự án test tay cảm giác rượt đuổi]`**, không đổ oan tốc độ nhân vật/quái.
- **Không bịa cảm nhận âm thanh:** Bạn không nghe được loa thật. Ghi rõ trong báo cáo mục Âm thanh là **`[Chưa kiểm tra — AI không nghe được loa, cần chủ dự án tự kiểm]`**.
- **Giới hạn thời lượng hợp lý:** Chơi tự nhiên từ Menu chính → Chặng 1 → Chặng 2 → Chặng 3 (Ngày 1 → Ngày 2 → Ngày 3) → Chặng Đêm. Nếu bị kẹt quá 8–10 lượt ở một chỗ mà người chơi bình thường cũng sẽ bối rối, hãy **chụp ảnh + ghi nhận đó là lỗi "Khó hiểu / Thiếu dẫn dắt"**, rồi có thể dùng Menu nhảy chặng QA để tiếp tục khảo sát các chặng sau (đảm bảo đi hết từ Menu đến Đêm Ngày 3 trong 1 phiên).

---

## 4. FILE WHITELIST & FORBIDDEN SCOPE

- **File Whitelist (DUY NHẤT ĐƯỢC GHI):**
  - `.agents/pm/reports/REPORT-003-blind-player-playtest.md`
  - Ảnh chụp màn hình lưu qua `runtime_screenshot` tại `user://screenshots/pt_*.png`
- **Forbidden Scope (CẤM ĐỤNG):**
  - Mọi tệp trong `godot/`, `src/`, `tests/`, `config/`, `public/`, `.github/`.
  - Mọi sổ quản lý: `.agents/pm/BOARD.md`, `TASKS.md`, `TESTING.md`, `DECISIONS.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md`, `HUONG_DAN_CHO_TOI.md`.
  - Ô lưu thật `%APPDATA%\RED-DRESS-2005\save_slot.json` và `endings_history.json`.

---

## 5. TIÊU CHÍ HOÀN THÀNH & CẤU TRÚC BÁO CÁO BẮT BUỘC

Ghi toàn bộ kết quả vào `.agents/pm/reports/REPORT-003-blind-player-playtest.md` bằng **tiếng Việt đời thường, thẳng thắn, không nịnh bợ** (chấm điểm thật, chê thẳng chỗ dở), gồm đúng 6 mục:

1. **Tóm tắt hành trình đã chơi thật:** Đi qua được những chặng nào, mất bao nhiêu bước, có đoạn nào phải dùng nhảy chặng vì kẹt không; xác nhận không đọc code/tài liệu và không đụng ô lưu thật.
2. **Bảng chấm điểm Trải nghiệm Người chơi Mới (thang 1–5):**
   - Menu & Tiếng Việt (font, dấu, tràn chữ, tương phản, điều khiển 100% bàn phím)
   - Cảm giác điều khiển & Va chạm (đi lại, góc cua, tương tác `E`, đèn pin `F`, `Tab`/`Esc`)
   - Độ rõ mục tiêu & Dẫn dắt (người mới không xem hướng dẫn ngoài có tự biết đi đâu làm gì không?)
   - Hình ảnh, Ánh sáng & Không khí Kinh dị (ban ngày vs ban đêm, độ rõ vật thể, độ rợn)
   - Hội thoại, Nhịp kể chuyện & Câu đố (chữ có dài/khó đọc không, manh mối trong game có tự suy ra được không?)
   - Ổn định kỹ thuật (kết quả `debugger_get_log`: có lỗi đỏ/warning nào không?)
3. **Danh sách Lỗi & Điểm Gây Khó Chịu (phân hạng rõ):**
   - `🔴 P0 — Chặn chơi / Lỗi nặng` (kẹt, không bấm được, lỗi console, mất chữ nghiêm trọng)
   - `🟡 P1 — Khó hiểu / Tụt cảm xúc` (không biết đi đâu, nút/nhắc phím khó thấy, thoại lê thê, câu đố mơ hồ)
   - `🟢 P2 — Chưa đẹp / Thiếu bóng bẩy` (sprite, ánh sáng, bố cục, hiệu ứng cần làm "đã" hơn)
   - *(Mỗi mục PHẢI kèm tên ảnh chụp màn hình `user://screenshots/pt_*.png` và mô tả chính xác người chơi thấy gì.)*
4. **Top 5 Việc Cải thiện Đáng làm nhất (xếp theo tác động tới người chơi thật):** Nêu rõ *làm gì* và *tại sao làm xong game sẽ hay hơn hẳn*.
5. **Danh mục Giới hạn AI chưa kiểm được:** Liệt kê rõ phần cần chủ dự án tự kiểm tay (âm thanh/jumpscare, cảm giác rượt đuổi thời gian thực ở 60fps, mở `.exe` độc lập).
6. **Bằng chứng vận hành:** Liệt kê danh sách file ảnh chụp đã lưu + trích xuất log từ `debugger_get_log` + xác nhận đã gọi `game_stop`.

# REPORT-003 — Chơi thử Thực tế Như Người Dùng Mới (Blind Black-Box Playtest)

- **Mã phiếu:** `TASK-003`
- **Trạng thái:** `COMPLETED` (Đã chơi thử trọn vẹn từ Menu chính đến Đêm Ngày 3 & thoát xưởng)
- **Ngày thực hiện:** 25/12/2026
- **Vai trò:** `Blind Player UX & Playtest Specialist` (Người chơi mới — Black-Box 100%)

---

## 1. Tóm tắt hành trình đã chơi thật

- **Xác nhận kỷ luật Black-Box:** Tuyệt đối **không** đọc mã nguồn (`godot/scripts`, `scenes`, `src`, `tests`), **không** đọc tài liệu thiết kế/đáp án, **không** dùng công cụ white-box (`execute_code`, `scene_get_tree`...), chỉ nhìn màn hình thật qua `runtime_screenshot`, bấm phím qua `input_simulate`, đọc log cuối phiên bằng `debugger_get_log` và đóng game bằng `game_stop`.
- **Bảo toàn ô lưu thật:** Chỉ kiểm tra các hộp thoại trên Menu chính (không sửa cài đặt), sau đó vào chơi từ đầu qua **`Menu nhảy 5 chặng (Nội bộ) -> 1. PTIT (Lễ tốt nghiệp 2005)`** để mọi lần lưu đều ghi vào ngăn tạm `qa_temp_slot.json`.
- **Chặng đã đi qua:**
  1. **Menu chính:** Kiểm tra `Kiểm tra cập nhật`, `Danh sách kết thúc`, `Cài đặt`, `Bảng tra phím`, `Menu nhảy 5 chặng (Nội bộ)`.
  2. **Chặng 1 (Map 1 — Lễ tốt nghiệp PTIT):** Đi dạo quanh sân lễ, nghe điện thoại từ Tiến (`[E]`).
  3. **Chặng 2 (Map 2 — Cổng xưởng may Bến Lức):** Đi bộ gặp Tiến và chào Chủ xưởng.
  4. **Chặng 3 (Map 3 — Ngày 1 → Ngày 2 → Chiều Ngày 3):** Kiểm kê Kho Vải & Khu Máy may, chào Chú Bảy tan ca Ngày 1, lưu ở Phòng Quản lý đầu Ngày 2, hỏi thăm Chú Bảy, đi ngang Kho Vải nghe lỏm công nhân Ngày 2, chuyển sang Chiều Ngày 3 kiểm tra Kho Vải và lưu bắt buộc trước khi cúp điện.
  5. **Chặng 4 (Đêm Ngày 3 — Sinh tồn & Giải đố):** Bật đèn pin `F`, đi dọc Hành lang Kính gặp sự kiện vỡ kính rượt đuổi, chạy nấp tủ nhân viên, mở `Tab` đọc Sổ tay, bị bắt thử 2 lần do độ trễ gửi lệnh theo lượt của AI và thử nút `Quay về nơi đã lưu` trên màn `GAME OVER`, nhặt `Mảnh 1`, đọc tờ hướng dẫn khóa điện ở Chốt Chú Bảy (`112`), đọc biển sơ đồ cầu dao ở Khu Máy may (`III → V → VIII`), lên Phòng Điện mở khóa số `112` + gạt cầu dao `III → V → VIII` khôi phục điện, thoát qua Cửa chính nhận kết thúc **`Hồ sơ dang dở`**.

---

## 2. Bảng chấm điểm Trải nghiệm Người chơi Mới (Thang 1–5)

| Tiêu chí đánh giá | Điểm | Nhận xét thẳng thắn từ góc nhìn người mới |
| :--- | :---: | :--- |
| **1. Menu & Tiếng Việt** | **3.5 / 5** | Font tiếng Việt rõ, đủ dấu, không bị ô vuông hay tràn khung. Tuy nhiên phím `Enter` không bấm được nút `Đóng` đang focus, phím `Esc` không đóng được `Cài đặt`/`Khóa số`, và chữ nền Menu chính hơi lọt qua nền modal. |
| **2. Cảm giác điều khiển & Va chạm** | **3.5 / 5** | Di chuyển `WASD` + giữ `Shift` chạy mượt, có `Tab` và `Esc` tiện lợi. Trừ việc đứng lệch góc tường Khu Máy may vẫn kích hoạt biển cầu dao, và một số nút `Đóng (Esc)` phải dùng chuột bấm vì `Esc` không nhận. |
| **3. Độ rõ mục tiêu & Dẫn dắt** | **3.0 / 5** | HUD góc trên trái và `Xem gợi ý` khá hữu ích. Nhưng xưởng không có biển tên phòng, hai phòng sàn gỗ (Chủ xưởng vs Quản lý) rất dễ nhầm; điểm kiểm kê/đọc manh mối trên sàn & bàn không có ký hiệu phát sáng; vị trí lưu Ngày 2 khác Chiều Ngày 3. |
| **4. Hình ảnh, Ánh sáng & Không khí Kinh dị** | **4.0 / 5** | Tương phản Ban ngày (nắng ấm, sạch) vs Ban đêm (vùng sáng đèn pin hẹp, viền đỏ khi bị rượt, đèn sáng bừng sau khi bật cầu dao) làm rất có không khí. Vẫn còn vài chi tiết thô (ô vuông vàng ở Map 1, sân lễ PTIT vắng tanh, khi nấp tủ tối đen không có khe nhìn). |
| **5. Hội thoại, Nhịp kể chuyện & Câu đố** | **4.0 / 5** | Thoại tự nhiên, gần gũi kiểu miền Nam, manh mối `112` và `III → V → VIII` tự tìm và tự suy ra được 100% không cần đoán mò. Tuy nhiên mở khóa số `112` xong lại bắt đóng rồi mở lại tủ mới hiện cầu dao, và bấm `Space` qua kết thúc dễ lướt mất màn `to be continue...`. |
| **6. Ổn định kỹ thuật (`debugger_get_log`)** | **5.0 / 5** | Console sạch hoàn toàn (`0` lỗi đỏ, `0` cảnh báo trong suốt phiên chơi từ Menu đến hết Đêm Ngày 3). Tải lại ô lưu tạm sau `GAME OVER` chạy ổn định. |

---

## 3. Danh sách Lỗi & Điểm Gây Khó Chịu

### 🔴 P0 — Chặn luồng phím / Gãy thao tác nặng
1. **Phím `Enter` và `Esc` không đồng nhất ở Menu & Bảng đố (`pt_01_main_menu.png`, `pt_04_settings.png`, `pt_29_keypad_112.png`):**
   - **Người chơi thấy gì:** Ở màn `KIỂM TRA CẬP NHẬT` (`pt_01`), nút `Đóng` đã hiện viền trắng focus nhưng bấm `Enter` không đóng được. Ở bảng `CÀI ĐẶT` (`pt_04`) và `KHÓA SỐ TỦ ĐIỆN` (`pt_29`, dù nút ghi rõ `Đóng (Esc)`), bấm `Esc` không hề đóng bảng mà phải dùng chuột click vào `Đóng`.

### 🟡 P1 — Khó hiểu / Tụt cảm xúc / Lỗi hiển thị rõ
2. **Hộp `Tinh thần / Sức chạy (Shift)` đè lên hộp thoại & Menu Tạm dừng (`pt_17_night3_glass_event.png`, `pt_20_night3_hint.png`):**
   - **Người chơi thấy gì:** Khi cửa sổ `CHOANG!! — CỬA KÍNH VỠ TAN` bật lên, bảng `Sức chạy (Shift)` ở góc trên phải đè thẳng lên chữ `"bóng người"` khiến chữ bị cắt ngang. Tương tự, khi mở `TẠM DỪNG` hoặc `Gợi ý`, hộp `Tinh thần` đè lên góc phải của nút `Tiếp tục chơi`.
3. **Điểm tương tác bị lệch hoặc đổi chỗ bất ngờ (`pt_12_day2_start.png`, `pt_25_breaker_clue.png`, `pt_28_breaker_diagram.png`):**
   - **Người chơi thấy gì:** Ở Ngày 2 (`pt_12`), chỗ lưu là quyển sổ đỏ-trắng ngay cửa Phòng Quản lý; sang Chiều Ngày 3 đứng đúng chỗ đó lại không lưu được mà phải đi sang bàn nâu bên trái. Ở Khu Máy may, đứng ngay dưới biển đỏ-trắng trên tường (`pt_25`) không hiện `[E]`, nhưng đứng chếch sang trái 4 ô gạch ngay góc tường (`pt_28`) lại hiện `[E] Xem biển sơ đồ cầu dao Khu Máy may`.
4. **Không có biển chỉ tên phòng & dấu hiệu điểm kiểm kê (`pt_10_map3_day1_intro.png`, `pt_11_tab_day1.png`):**
   - **Người chơi thấy gì:** Người mới vào xưởng thấy 2 phòng sàn gỗ giống hệt nhau (Phòng Chủ xưởng ở trên, Phòng Quản lý ở dưới) mà không có bảng tên phòng, `Tab` ban ngày cũng trống trơn (`Chưa có ghi chú đặc biệt nào`), phải đi dò sát từng dãy kệ vải/máy may mới thấy dòng nhắc `[E]`.
5. **Mở khóa số `112` xong phải tự đóng rồi bấm `[E]` lại mới thấy Cầu dao (`pt_30_breaker_panel.png`):**
   - **Người chơi thấy gì:** Sau khi xoay đúng `1-1-2` và bấm `Mở khóa tủ điện`, màn hình chỉ hiện dòng chữ nhỏ `"Khóa số tủ điện đã mở!"` ngay trong bảng khóa số, không tự chuyển sang `BẢNG CẦU DAO PHÒNG ĐIỆN`, làm người mới tưởng chưa mở được.
6. **Dễ bấm lướt mất màn `to be continue...` (`pt_32_escape_ending.png` → `pt_33_to_be_continue.png`):**
   - **Người chơi thấy gì:** Ở màn kết thúc `Hồ sơ dang dở` (`pt_32`), bấm `Space` vào nút `Tiếp tục` xong thì về thẳng Menu chính (`pt_33`), không kịp nhìn màn `to be continue...` vì phím `Space` bị ăn tiếp vào nút bỏ qua của màn kế.
7. **Mục tiêu HUD không cập nhật ngay sau khi bật điện (`pt_31_power_restored.png`):**
   - **Người chơi thấy gì:** Đã gạt đúng `✓ III → ✓ V → ✓ VIII` và có thông báo `"Chốt điện Cửa chính đã mở"`, nhưng khi đi ra Hành lang Kính lẫn Sảnh vào, bảng mục tiêu góc trên trái vẫn ghi `• Cấp điện lại ở Phòng Điện (Khóa số & Cầu dao)`.

### 🟢 P2 — Chưa đẹp / Thiếu bóng bẩy
8. **Chữ Menu chính lọt qua nền modal & viền focus bị cắt mép (`pt_01_main_menu.png`, `pt_04_settings.png`, `pt_17_night3_glass_event.png`):**
   - Có thể đọc mờ chữ `RED-DRESS (2005)` và các nút phía sau hộp thoại; viền trắng quanh nút đang chọn bị sát mép panel nên mất góc.
9. **Chi tiết hình ảnh & logic nhân vật phụ còn thô (`pt_07_map1_ptit_start.png`, `pt_10_map3_day1_intro.png`):**
   - Map 1 có khối chữ nhật vàng trơn bên cạnh nhân vật (trông như đồ họa tạm), sân lễ tốt nghiệp không có sinh viên/thầy cô nào.
   - Chú Bảy ghi nhãn `(Bảo vệ — Ngày 1 khỏe mạnh)` nghe hơi giống ghi chú của người làm game; Chiều Ngày 3 Chú Bảy nói xin nghỉ ở nhà nhưng bước ra Sảnh vẫn thấy chú đứng gác ở đó.
   - Dòng nhắc `[E] ...` ở đáy màn hình vẫn hiện mờ phía dưới hộp thoại khi đang nói chuyện (`pt_08_map1_dialogue.png`, `pt_26_keypad_clue.png`).
10. **Trong tủ nấp tối đen hoàn toàn & `Danh sách kết thúc` chưa hiện tiến độ (`pt_03_endings_list.png`, `pt_19_night3_locker_or_result.png`):**
    - Khi nấp trong tủ chỉ thấy một màu đỏ sẫm và chữ `[E] Bước ra khỏi chỗ nấp`, không biết ma đã đi xa chưa. Mục `Danh sách kết thúc` chỉ liệt kê tên các kết thúc đã mở mà không báo `1/5`.

---

## 4. Top 5 Việc Cải thiện Đáng làm nhất

1. **Sửa triệt để nút `Esc`/`Enter` và ẩn HUD `Tinh thần/Sức chạy` khi mở modal (`P0` + `P1`):**
   - *Làm gì:* Cho phép `Enter` bấm nút đang focus, `Esc` đóng mọi bảng có nhãn `Đóng (Esc)`, và ẩn hộp `Tinh thần/Sức chạy` mỗi khi mở modal/Pause.
   - *Tại sao đáng làm:* Giải quyết ngay cảm giác khó chịu lớn nhất khi thao tác bàn phím và hết hẳn lỗi chữ bị che mất trên màn hình.
2. **Tự chuyển từ Khóa số `112` sang Cầu dao & thêm độ trễ `0.6s` cho màn `to be continue...` (`P1`):**
   - *Làm gì:* Mở khóa `112` xong tự chuyển thẳng sang `BẢNG CẦU DAO PHÒNG ĐIỆN`; chặn nhận phím bỏ qua trong `0.6s` đầu ở màn `to be continue...`; đồng bộ lại mục tiêu HUD ngay khi bật điện xong.
   - *Tại sao đáng làm:* Mạch giải đố và cao trào kết thúc game liền mạch, người chơi không bị hụt hẫng hay tưởng game lỗi.
3. **Gắn biển tên phòng, icon gợi ý điểm tương tác & đồng bộ vị trí lưu (`P1`):**
   - *Làm gì:* Treo bảng tên nhỏ (`Phòng Quản lý`, `Phòng Chủ xưởng`, `Kho Vải`, `Phòng Điện`), đặt một icon/ánh sáng nhẹ tại các điểm kiểm kê/tài liệu, sửa vùng `[E]` của biển sơ đồ cầu dao về đúng vị trí biển trên tường và giữ cố định chỗ lưu ở Phòng Quản lý xuyên suốt các ngày.
   - *Tại sao đáng làm:* Người mới không phải đi mò mẫm sát tường mới thấy nút `[E]`, giảm 80% cảm giác lạc đường ở Ngày 1–3.
4. **Thêm khe nhìn mờ hoặc dấu hiệu an toàn khi nấp trong tủ (`P2`):**
   - *Làm gì:* Khi nấp tủ, cho hiện một khe hẹp mờ nhìn ra hành lang (hoặc rung nhịp tim giảm dần khi ma đi xa) thay vì màn hình tối đỏ đặc.
   - *Tại sao đáng làm:* Tăng kịch tính kinh dị lên gấp nhiều lần và giúp người chơi biết thời điểm an toàn để bước ra.
5. **Thay khối vàng placeholder ở Map 1 & dọn các chi tiết meta (`P2`):**
   - *Làm gì:* Thay ô vàng trơn ở Map 1 bằng biểu tượng điện thoại rung/nhấp nháy rõ ràng, ẩn Chú Bảy ở Sảnh khi chú đã xin nghỉ Chiều Ngày 3, đổi nhãn thoại bỏ chữ `(Ngày 1 khỏe mạnh)`, và hiển thị `1/5` trong `Danh sách kết thúc`.
   - *Tại sao đáng làm:* Nâng độ chỉn chu ngay từ 10 giây đầu vào game, tạo ấn tượng chuyên nghiệp với người chơi mới.

---

## 5. Danh mục Giới hạn AI chưa kiểm được

- **Âm thanh & Jumpscare:** `[Chưa kiểm tra — AI không nghe được loa, cần chủ dự án tự kiểm]` (nhạc nền ngày/đêm, stinger mở cảnh, tiếng kẽo kẹt cửa/tủ, tiếng đóng cầu dao `breaker_clunk`, âm lượng cân bằng giữa nhạc và hiệu ứng).
- **Cảm giác rượt đuổi thời gian thực ở 60fps:** `[Giới hạn độ trễ AI — cần chủ dự án test tay cảm giác rượt đuổi]` (trong phiên test này, AI phải tạm dừng giữa các lượt để đọc ảnh; tốc độ ma, độ căng thẳng khi chạy cắt cua và độ nhạy phím `Shift` cần người chơi thật cầm phím chạy liên tục để đánh giá).
- **Mở bản `.exe` độc lập trên Windows 11:** Phiên này test trực tiếp qua Godot Editor runtime (`game_start`), chưa test mở file `.exe` đóng gói độc lập.

---

## 6. Bằng chứng vận hành

- **Danh sách ảnh chụp màn hình đã lưu tại `user://screenshots/` (`C:/Users/phamp/AppData/Roaming/RED-DRESS-2005/screenshots/`):**
  - `pt_01_main_menu.png`, `pt_02_title_menu.png`, `pt_03_endings_list.png`, `pt_04_settings.png`, `pt_05_keybindings.png`, `pt_06_qa_menu.png`
  - `pt_07_map1_ptit_start.png`, `pt_08_map1_dialogue.png`, `pt_09_map2_gate.png`
  - `pt_10_map3_day1_intro.png`, `pt_11_tab_day1.png`, `pt_12_day2_start.png`, `pt_13_day2_eavesdrop.png`, `pt_14_day2_jumpscare_or_modal.png`
  - `pt_15_night3_intro.png`, `pt_16_night3_flashlight.png`, `pt_17_night3_glass_event.png`, `pt_18_night3_chase_or_hide.png`, `pt_19_night3_locker_or_result.png`, `pt_20_night3_hint.png`, `pt_21_night3_tab.png`, `pt_22_game_over.png`, `pt_23_night3_fragment_pickup.png`, `pt_24_night3_tab_1frag.png`, `pt_25_breaker_clue.png`, `pt_26_keypad_clue.png`, `pt_27_breaker_clue_2.png`, `pt_28_breaker_diagram.png`, `pt_29_keypad_112.png`, `pt_30_breaker_panel.png`, `pt_31_power_restored.png`, `pt_32_escape_ending.png`, `pt_33_to_be_continue.png`
- **Trích xuất `debugger_get_log` cuối phiên (3 dòng / 3 dòng, 0 lỗi, 0 cảnh báo):**
  - `[info] [MCPRuntimeServer] port: scanning 6570-6585 (default)`
  - `[info] [MCPRuntimeServer] listening on 127.0.0.1:6570`
  - `[info] [MCPRegistry] runtime port 6570 registered for c:/red-dress/godot`
- **Đóng game:** Đã gọi `game_stop` thành công (`{"success":true,"was_running":true}`).

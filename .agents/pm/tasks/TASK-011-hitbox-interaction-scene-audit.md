# TASK-011 — Kiểm định Chuyên sâu Hitbox, Tương tác `[E]` & Chụp Trọn Bộ Phân Cảnh Map 1 → Map 3 *(Giao cho Phiên TESTER)*

- **Mã phiếu:** `TASK-011`
- **Trạng thái:** `READY` *(Khởi chạy trên cửa sổ game thật qua `godot-mcp-toolkit`)*
- **Phiên phụ trách:** **`TESTER`** *(Live Hitbox, Interaction & Full Scene QA Specialist)*
- **Ngày giao:** 25/12/2026
- **Mục tiêu:** Chơi trực tiếp trên cửa sổ game thật sau chuỗi nâng cấp lớn (`TASK-005` → `TASK-009`) để **ép kiểm toàn bộ hitbox va chạm, vùng bấm `[E]` và chụp trọn bộ ảnh nét từng phân cảnh/phòng từ Map 1 → Map 2 → Map 3 (Ngày & Đêm)** làm hồ sơ trực quan chuẩn bị cho chủ dự án chỉnh sửa lại bản đồ và đối tượng trong game.

---

## 1. KỶ LUẬT KIỂM THỬ THỰC TẾ (BẮT BUỘC)

1. **Chơi 100% qua cửa sổ game thật (`godot-mcp-toolkit`):**
   - CHỈ dùng: `game_start(scene_path="main", wait_for_runtime=true)`, `input_simulate`, `runtime_screenshot`, `debugger_get_log` *(1 lần cuối phiên)*, `game_stop`.
   - **CẤM** gọi công cụ white-box (`execute_code`, `runtime_get_script_vars`, `runtime_set_property`, `scene_get_tree`, `node_*`, `script_*`).
   - **CẤM** đọc hoặc sửa mã nguồn game (`godot/scripts/*`, `godot/scenes/*`, `godot/assets/maps/*`, `src/*`, `tests/*`) hay bộ sổ quản lý PM.
   - Nếu `game_start` lỗi không kết nối được Godot Editor → DỪNG NGAY báo `BLOCKED`.
2. **Bảo vệ 100% ô lưu thật (`save_slot.json` & `endings_history.json`):**
   - Luôn vào chơi từ **`Menu nhảy 5 chặng (Nội bộ)` (`QaBtn`)** để mọi thao tác lưu ghi vào `qa_temp_slot.json`.
   - Có thể nhảy giữa 5 chặng QA (`stage1_ptit` → `stage2_bus_gate` → `stage3_day1` → `stage4_day2` → `stage5_night3`) để đi hết đủ 100% các phòng và đối tượng nhanh, chuẩn xác mà không bỏ sót khu nào.
3. **Quy tắc chụp ảnh rõ nét cho chủ dự án dễ soi map:**
   - Mọi ảnh quan trọng lưu full-res bằng `runtime_screenshot(image_response_mode="both", save_path="user://screenshots/t11_<ten>.png")`.
   - Khi chụp **Map 3 Ban đêm**, **BẮT BUỘC bật đèn pin (`F`)** ở mọi ảnh kiểm tra đối tượng/tủ/cửa/biển để nhìn rõ sàn, tường và vị trí đứng (trừ ảnh tủ nấp), và dùng mẹo bấm `Esc` tạm dừng giữa các lượt suy nghĩ để không bị ma bắt oan do độ trễ gửi lệnh.

---

## 2. Lộ trình Kiểm định Hitbox, Tương tác `[E]` & Chụp Ảnh Bắt buộc

### Chặng A — Map 1: Sân lễ Tốt nghiệp PTIT (`t11_m1_01..04.png`)
1. `t11_m1_01_overview.png`: Chụp lúc mới vào Map 1 — xác nhận dấu chấm than `!` trên đầu Sang & HUD tối giản mép trái.
2. **Ép thử 4 biên va chạm (giữ phím di chuyển đâm thẳng vào vật cản `500–900ms`):**
   - Ép sang **trái** (dãy ghế xanh/nâu trái) → chụp `t11_m1_02_hitbox_chairs_left.png`.
   - Ép sang **phải** (dãy ghế phải) & ép lên **trên** (bục sân khấu) & ép xuống **dưới** (biên/bồn hoa) → chụp `t11_m1_03_hitbox_stage_right.png`.
   - *Ghi rõ:* Sang có bị **xuyên ghế/bục/cây** ở góc nào không, hay bị **chặn hụt cách vật thể quá xa (tường tàng hình)** không?
3. Bấm `[E]` nghe máy (xác nhận `!` tắt ngay) → qua thoại → chụp Thẻ Chương chuyển sang Map 2 (`t11_m1_04_transition_to_m2.png`).

### Chặng B — Map 2: Bến xe & Cổng Xưởng may Bến Lức (`t11_m2_01..04.png`)
1. `t11_m2_01_bus_cutscene.png`: Chụp cắt cảnh Letterbox `cutscene_bus_2005.png` (kiểm xem nền phía sau có bị lộ cổng không).
2. `t11_m2_02_gate_overview.png`: Chụp tổng quan Cổng xưởng ngay khi xuống xe.
3. **Ép thử va chạm & tương tác:** Ép đi sát rìa trái, rìa phải, hàng rào cổng sắt, đứng sát Tiến và Chủ xưởng → kiểm xem có xuyên rào/cột điện/NPC hay bị cấn không hiện `[E] Chào chủ xưởng` không → chụp `t11_m2_03_gate_hitbox_owner.png`.
4. Chào Chủ xưởng xong → chụp Thẻ Chương chuyển vào Map 3 (`t11_m2_04_transition_to_m3.png`).

### Chặng C — Map 3 Ban ngày: Khảo sát ĐỦ 7 Khu vực & Toàn bộ Điểm Tương tác (`t11_m3d_01..10.png`)
*(Đi tận nơi từng phòng dưới ánh sáng ban ngày để chủ dự án có bộ ảnh bản đồ rõ từng góc & đồ vật!)*
1. `t11_m3d_01_lobby_chubay.png`: **Sảnh vào & Chốt Chú Bảy** — ép thử tường chốt, cổng chính, kiểm `[E]` Chú Bảy & bàn chốt.
2. `t11_m3d_02_manager_room_save.png`: **Phòng Quản lý** — ép thử tường/bàn sổ, kiểm góc đứng bấm `[E]` lưu Danh sách hàng hóa.
3. `t11_m3d_03_sewing_hall.png`: **Khu Máy may chính** — ép thử dãy bàn máy may, kiểm `[E]` điểm kiểm kê, đứng sát **biển sơ đồ cầu dao treo tường**, kiểm `[E]` trò chuyện Chị Tư / Sen Lei / Su Ân (ghi nhận thoại mới).
4. `t11_m3d_04_fabric_storage.png`: **Kho Vải & Thành phẩm** — ép thử các dãy kệ vải & lối đi vòng quanh kệ, kiểm `[E]` điểm kiểm kê kho.
5. `t11_m3d_05_owner_room.png`: **Phòng Chủ xưởng (Bắc)** — ép thử bàn Chủ xưởng, két sắt, tủ hồ sơ.
6. `t11_m3d_06_toilet_sidegate.png`: **Khu Vệ sinh & Đồ cũ (Đông Bắc) + Cổng phụ** — ép thử tủ đồ Cô Ba, buồng nấp, lối ra Cổng phụ.
7. `t11_m3d_07_glass_corridor_power.png`: **Hành lang Kính (Tây) & Phòng Điện (Tây Bắc)** — ép thử tường cửa sổ, cửa phòng điện, tủ cầu dao.
8. `t11_m3d_08_mission_drawer.png`: Bấm Icon vuông `Bảng nhiệm vụ` mép trái (hoặc phím `Q`) chụp trạng thái xổ ngang; thử bấm lại / `Esc` để thu gọn.
9. `t11_m3d_09_day2_chubay_cutscene.png` & `t11_m3d_10_day2_eavesdrop.png`: Vào Chặng 4 QA (`Ngày 2`) kiểm tra 2 cắt cảnh mới (Chú Bảy zoom sát → Jumpscare, Nghe lỏm Letterbox) và kiểm xem **Chiều Ngày 3** Chú Bảy đã ẩn khỏi Sảnh sau khi xin nghỉ chưa & vị trí lưu Phòng Quản lý có khớp Ngày 2 không.

### Chặng D — Map 3 Ban đêm: Hitbox Tủ Nấp, Biển Cầu Dao, Khóa Số & Lối Thoát (`t11_m3n_01..06.png`)
*(Vào Chặng 5 QA `Đêm Ngày 3`, **bật đèn pin `F`** khi chụp phòng/đồ vật!)*
1. `t11_m3n_01_blackout_and_glass.png`: Chụp cảnh cúp điện / cảnh vỡ kính Hành lang Kính (xác nhận không còn modal chặn nhịp & thấy Ma lao vào + nhắc `CHẠY! [Shift]`).
2. `t11_m3n_02_locker_hide.png`: Chạy tới **Tủ nấp tập**, kiểm góc đứng bấm `[E]` chui vào tủ (dễ bấm hay bị cấn góc?), xác nhận Sang đã ẩn khỏi sàn + khe nan tủ + 2 thanh mảnh đỏ/vàng góc trái dưới.
3. `t11_m3n_03_breaker_sign_hitbox.png`: **Kiểm chứng trọng điểm sau `TASK-007`:** Đi tới Khu Máy may (bật đèn pin `F`), đứng **ngay dưới biển sơ đồ cầu dao treo tường** xem đã hiện `[E]` chuẩn ngay dưới biển chưa hay vẫn bị lệch!
4. `t11_m3n_04_keypad_clue_and_fragment.png`: Kiểm vùng `[E]` của Tờ hướng dẫn khóa điện ở Chốt Chú Bảy & 1 Mảnh ký ức (kiểm xem đứng sát có dễ nhặt không).
5. `t11_m3n_05_power_room_keypad.png`: Lên Phòng Điện kiểm vùng `[E]` mở Khóa số `112` (chụp khung đố lộ hành lang 2 bên) và kiểm tự chuyển sang bảng Cầu dao.
6. `t11_m3n_06_safe_or_exit.png`: Kiểm vùng `[E]` tại Két điện tử Phòng Chủ xưởng hoặc Cửa chính Sảnh vào.
7. Cuối phiên: gọi `debugger_get_log` 1 lần + gọi `game_stop` đóng game gọn.

---

## 3. File Whitelist & Cấu trúc Báo cáo Bắt buộc

- **File Whitelist (DUY NHẤT ĐƯỢC GHI):**
  - `.agents/pm/reports/REPORT-011-hitbox-interaction-scene-audit.md`
  - Ảnh chụp `user://screenshots/t11_*.png`
- **Forbidden Scope:** Toàn bộ mã nguồn, cảnh, bản đồ, cấu hình, bộ sổ quản lý PM, và `%APPDATA%\RED-DRESS-2005\save_slot.json` / `endings_history.json` / `settings.json`.

Ghi báo cáo tại `.agents/pm/reports/REPORT-011-hitbox-interaction-scene-audit.md` bằng **tiếng Việt đời thường, thẳng thắn, cực kỳ cụ thể để chủ dự án nhìn vào là sửa map được ngay**, gồm đúng 5 phần:
1. **Bảng 1 — Toàn bộ Lỗi Hitbox Va chạm (Map 1 / Map 2 / Map 3):** Cột: `Map / Khu vực` | `Vật thể` | `Loại lỗi (Xuyên qua / Chặn hụt tường tàng hình / Kẹt góc)` | `Mô tả chính xác vị trí` | `Ảnh bằng chứng` | `Mức độ (P0/P1/P2)`.
2. **Bảng 2 — Toàn bộ Lỗi Hitbox Tương tác `[E]`:** Cột: `Map / Khu vực` | `Đối tượng tương tác` | `Hiện trạng đứng sát bấm [E]` | `Độ lệch / Cấn góc (nếu có)` | `Ảnh bằng chứng` | `Đề xuất chỉnh`.
3. **Bảng 3 — Album Toàn Bộ Phân Cảnh (Map 1 → Map 3) để Chuẩn bị Sửa Map & Đối tượng:** Liệt kê đủ mọi ảnh `t11_*.png` theo thứ tự từ Map 1 đến Map 3 Đêm, kèm nhận xét bố cục/đồ vật/thẩm mỹ từng phòng để chủ dự án dễ chọn chỗ sửa.
4. **Đánh giá nhanh các nâng cấp mới (`TASK-005..009`):** HUD tối giản mới (Icon mép trái + 2 thanh đỏ/vàng), dấu `!`, chuyển cảnh Thẻ Chương, 2 tranh cắt cảnh, 3 cắt cảnh mới & khung đố lộ hành lang.
5. **Bằng chứng vận hành:** Toàn bộ danh sách ảnh `t11_*.png`, log `debugger_get_log`, xác nhận `game_stop` và không đụng ô lưu thật.

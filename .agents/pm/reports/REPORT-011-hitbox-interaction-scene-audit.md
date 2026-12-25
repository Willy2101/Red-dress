# REPORT-011 — Kiểm định Chuyên sâu Hitbox, Tương tác `[E]` & Chụp Trọn Bộ Phân Cảnh Map 1 → Map 3

- **Mã phiếu:** `TASK-011`
- **Trạng thái:** `COMPLETED` *(Đã kiểm định trực tiếp trên cửa sổ game thật từ Map 1 → Map 2 → đủ 7 khu Map 3 Ban ngày → Map 3 Ban đêm)*
- **Ngày thực hiện:** 25/12/2026
- **Phiên phụ trách:** `TESTER` *(Live Hitbox, Interaction & Full Scene QA Specialist)*

---

## 1. Bảng 1 — Toàn bộ Lỗi Hitbox Va chạm (Map 1 / Map 2 / Map 3)

| Map / Khu vực | Vật thể | Loại lỗi | Mô tả chính xác vị trí | Ảnh bằng chứng | Mức độ |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **Map 1 — Sân lễ PTIT** | Dãy ghế xanh/nâu bên trái | **Chặn hụt tường tàng hình** | Ép sang trái đụng tường tàng hình ngay mép thảm cam, bị chặn **cách dãy ghế trái ~2 ô gạch (~60–70 px)** không đi sát ghế được. | `t11_m1_02_hitbox_chairs_left.png` | **🟡 P1** |
| **Map 2 — Đường nhựa cổng xưởng** | Hai bên lề đường (trái vs phải) | **Chặn hụt không đối xứng** | Lề trái bị tường tàng hình chặn ngay mép nhựa đường (không bước lên lề đất được); trong khi lề phải lại bước lên lề đất sát bụi cây được. | `t11_m2_03_gate_hitbox_owner.png` | **🟢 P2** |
| **Map 2 — Cổng xưởng** | Tiến & Chủ xưởng | **Xuyên qua NPC** | Hai NPC đứng giữa đường hoàn toàn không có va chạm, Sang đi xuyên thẳng qua người Tiến và Chủ xưởng lên sát cổng sắt. | `t11_m2_03_gate_hitbox_owner.png` | **🟢 P2** |
| **Map 3 — Phòng Chủ xưởng (Đêm)** | Két điện tử | **Xuyên qua một phần** | Khi đi sát lên Két điện tử ở góc Đông Bắc Phòng Chủ xưởng, đầu/thân Sang đè lên nửa dưới mặt két thay vì chặn ở mép trước. | `t11_m3n_06_safe_or_exit.png` | **🟢 P2** |
| **Map 3 — Phòng Chủ xưởng (Đêm)** | Mảnh ký ức & 2 bàn nâu | **Vật phẩm đè lên bàn** | Một mảnh giấy ký ức nằm đè ngay trên mép dưới giữa 2 bàn nâu Phòng Chủ xưởng (dễ gây hiểu nhầm trang trí hoặc kẹt góc). | `t11_m3n_06_safe_or_exit.png` | **🟡 P1** |
| **Map 3 — Khu Máy may / Kho Vải / Sảnh** | Bàn máy may, kệ vải, tủ, tường | **Đạt (Chặn chuẩn)** | Ép thử 4 hướng đều chặn sát mép vật thể, không xuyên tường/kệ và không bị kẹt góc. | `t11_m3d_03_sewing_hall.png`, `t11_m3d_04_fabric_storage.png` | **Tốt** |

---

## 2. Bảng 2 — Toàn bộ Lỗi Hitbox Tương tác `[E]`

| Map / Khu vực | Đối tượng tương tác | Hiện trạng đứng sát bấm `[E]` | Độ lệch / Cấn góc (nếu có) | Ảnh bằng chứng | Đề xuất chỉnh |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Map 1 — Sân lễ PTIT** | Nghe máy (`[E] Nghe máy`) | Bấm được mọi nơi trong sân, dấu `!` tắt ngay khi nghe máy. | Không lỗi | `t11_m1_01_overview.png`, `t11_m1_04_transition_to_m2.png` | Giữ nguyên |
| **Map 2 — Cổng xưởng** | Chủ xưởng (`[E] Chào chủ xưởng`) | Hiện rõ ngay khi tới gần, không bị cấn góc. | Có thể đứng sau lưng Chủ xưởng (do đi xuyên NPC) vẫn bấm `[E]` được. | `t11_m2_03_gate_hitbox_owner.png` | Thêm va chạm nhẹ cho NPC để đứng đối diện nói chuyện tự nhiên hơn. |
| **Map 3 — Phòng Quản lý (Ngày 1)** | Sổ lưu bàn quản lý | Đầu Ngày 1 chưa hiện `[E]` lưu (chỉ hiện sau khi kiểm kê xong / sang Ngày 2–3). | Vị trí lưu Ngày 2 (sổ đỏ-trắng ở cửa) vs Chiều Ngày 3 (bàn nâu bên trái) khác điểm đứng. | `t11_m3d_02_manager_room_save.png` | Thống nhất 1 vị trí lưu duy nhất ở bàn nâu hoặc sổ cửa xuyên suốt cả 3 ngày. |
| **Map 3 — Khu Máy may (Đêm)** | Biển sơ đồ cầu dao treo tường | **Đã cải thiện tốt:** Đứng sát dưới vùng biển (~1.5 ô phía dưới-phải biển) đã hiện ngay `[E] Xem biển sơ đồ cầu dao Khu Máy may`. | Khắc phục được lỗi lệch 4 ô như trước đây. | `t11_m3n_03_breaker_sign_hitbox.png` | Giữ nguyên hoặc đặt thêm icon bảng sáng nhẹ trên biển. |
| **Map 3 — Sảnh vào (Đêm)** | Tờ hướng dẫn khóa điện Chốt Chú Bảy | Hiện ngay khi đứng sát góc trên bàn chốt Chú Bảy (`[E] Đọc tờ hướng dẫn khóa điện ở Chốt Chú Bảy`). | Không lỗi | `t11_m3n_04_keypad_clue_and_fragment.png` | Giữ nguyên |
| **Map 3 — Hành lang Kính (Đêm)** | Tủ nấp tập (`[E] Nấp` / `[E] Bước ra`) | Chui vào tủ mượt, ẩn Sang khỏi sàn, hiện khe nan tủ. | Cần đi sát cửa tủ mới hiện `[E]`; lúc chạy gấp dễ lỡ 1–2 ô nếu cua hẹp. | `t11_m3n_02_locker_hide.png` | Mở rộng nhẹ bán kính nhận `[E]` trước cửa tủ thêm ~8–12 px. |
| **Map 3 — Phòng Điện (Đêm)** | Tủ Khóa số `112` & Cầu dao | Đứng trước tủ bấm `[E]` mở Khóa số mượt; mở `112` xong tự sang Cầu dao và `Esc` đóng được ngay. | Không lỗi | `t11_m3n_05_power_room_keypad.png` | Giữ nguyên |
| **Map 3 — Phòng Chủ xưởng (Đêm)** | Két điện tử | Hiện `[E] Mở khóa Két điện tử Phòng Chủ xưởng` ngay khi đứng sát. | Hitbox va chạm của két hơi thụt lên trên khiến Sang đè lên cạnh dưới két. | `t11_m3n_06_safe_or_exit.png` | Đẩy collision box của Két xuống khớp đáy sprite két. |
| **HUD mép trái (Ban ngày)** | Nút `Bảng nhiệm vụ` (`[Q]`) | Click chuột mở/đóng xổ ngang mượt; phím `Q` khi gửi sự kiện phím hoa chưa tự bung. | Phím `Q` cần kiểm tra nhận cả chữ thường/hoa không phân biệt `Shift`. | `t11_m3d_08_mission_drawer.png` | Đảm bảo nhận phím `Q` ổn định ở cả `KEY_Q`. |

---

## 3. Bảng 3 — Album Toàn Bộ Phân Cảnh (Map 1 → Map 3) để Chuẩn bị Sửa Map & Đối tượng

| STT | Tên tệp ảnh (`user://screenshots/`) | Phân cảnh / Khu vực | Nhận xét bố cục, đồ vật & gợi ý sửa map/đối tượng |
| :---: | :--- | :--- | :--- |
| 1 | `t11_m1_01_overview.png` | Map 1 — Tổng quan Sân lễ PTIT | Sân gạch cam sáng đẹp, icon `!` trên đầu Sang rõ ràng, HUD trái gọn. Nên thêm vài NPC sinh viên/thầy cô đứng xa trên sân khấu cho bớt trống. |
| 2 | `t11_m1_02_hitbox_chairs_left.png` | Map 1 — Ép biên dãy ghế trái | Lộ rõ tường tàng hình chặn cách ghế trái ~2 ô gạch — cần dời đường bao va chạm sát vào mép ghế ngoài cùng. |
| 3 | `t11_m1_03_hitbox_stage_right.png` | Map 1 — Ép biên bục sân khấu & phải | Chân bục sân khấu chặn rất chuẩn, lối đi sau dãy ghế phải thông thoáng. |
| 4 | `t11_m1_04_transition_to_m2.png` | Map 1 — Nghe máy & chuyển cảnh | Dấu `!` tắt ngay khi nghe máy, hộp thoại navy viền vàng rất nét và dễ đọc. |
| 5 | `t11_m2_01_bus_cutscene.png` | Map 2 — Cắt cảnh bến xe 2005 | Tranh `cutscene_bus_2005.png` đẹp, đúng chất miền Nam 2005, nền ngoài đen tuyền không bị lộ map cổng. |
| 6 | `t11_m2_02_gate_overview.png` | Map 2 — Tổng quan Cổng xưởng | Đường nhựa, bóng cây và cột điện rất có chiều sâu. |
| 7 | `t11_m2_03_gate_hitbox_owner.png` | Map 2 — Ép cổng & Chủ xưởng | Cho thấy Sang đi xuyên qua lưng Chủ xưởng; nên bật va chạm cho Chủ xưởng & Tiến, đồng thời cân đối lề trái/phải đường nhựa. |
| 8 | `t11_m2_04_transition_to_m3.png` | Map 2 → Map 3 — Chuyển vào xưởng | Chuyển thẳng vào thoại Chú Bảy Ngày 1; nhãn thoại `Chú Bảy (Bảo vệ)` đã sạch hoàn toàn. |
| 9 | `t11_m3d_01_lobby_chubay.png` | Map 3 Ngày — Sảnh vào & Chốt Chú Bảy | Bố cục thoáng; nên thêm biển tên nhỏ trên tường hoặc thảm chùi chân trước Cửa chính để nhận diện lối ra ngay. |
| 10 | `t11_m3d_02_manager_room_save.png` | Map 3 Ngày — Phòng Quản lý | Hai bàn nâu + sổ đỏ-trắng ở cửa. Nên treo bảng `"PHÒNG QUẢN LÝ"` để không nhầm với Phòng Chủ xưởng. |
| 11 | `t11_m3d_03_sewing_hall.png` | Map 3 Ngày — Khu Máy may chính | 6 máy may thẳng hàng, Chị Tư/Sen Lei/Su Ân đứng rõ vị trí, biển cầu dao đỏ-trắng trên tường dễ thấy. |
| 12 | `t11_m3d_04_fabric_storage.png` | Map 3 Ngày — Kho Vải & Thành phẩm | Các dãy kệ vải 3 màu rõ ràng, lối đi giữa các kệ rộng rãi không kẹt. |
| 13 | `t11_m3d_05_owner_room.png` | Map 3 Ngày — Phòng Chủ xưởng (Bắc) | Có tủ xám, 2 bàn nâu và 2 két khóa vàng; giống sàn gỗ Phòng Quản lý nên rất cần biển tên phòng riêng. |
| 14 | `t11_m3d_06_toilet_sidegate.png` | Map 3 Ngày — Khu Vệ sinh & Cổng phụ | Cô Ba áo bà ba mận, gạch bông xám xanh tách biệt rõ hẳn với các khu khác — bố cục rất ổn. |
| 15 | `t11_m3d_07_glass_corridor_power.png` | Map 3 Ngày — Hành lang Kính & Phòng Điện | Nền xám công nghiệp + 2 tủ điện 3 màu rõ; cửa sổ kính xanh dọc hành lang dễ nhận diện. |
| 16 | `t11_m3d_08_mission_drawer.png` | Map 3 — Bảng nhiệm vụ xổ ngang | Ngăn kéo nhiệm vụ gọn đẹp, không che nhân vật, có gợi ý `[Tab]` và `[Q / Esc] Thu gọn`. |
| 17 | `t11_m3d_09_day2_chubay_cutscene.png` | Map 3 Ngày 2 — Thoại & cắt cảnh Chú Bảy | Chú Bảy run giọng kể chuyện xong chuyển sang bảng `SANG MUA ĐỒ ĂN CHO CHÚ BẢY`; kiểm tra Chiều Ngày 3 xác nhận Chú Bảy đã **ẩn khỏi Sảnh**. |
| 18 | `t11_m3d_10_day2_eavesdrop.png` | Map 3 Ngày 2 — Nghe lỏm 2 công nhân | Đi qua khe giữa 2 công nhân kích hoạt thoại thì thầm tự nhiên; nền hộp thoại mới đọc rất rõ. |
| 19 | `t11_m3n_01_blackout_and_glass.png` | Map 3 Đêm — Vỡ kính Hành lang Kính | **Cải thiện cực tốt:** Không còn modal chặn nhịp, Ma áo đỏ lao thẳng vào hành lang trước mặt Sang kèm viền đỏ kịch tính. |
| 20 | `t11_m3n_02_locker_hide.png` | Map 3 Đêm — Nấp trong tủ nhân viên | Đã có các đường khe nan tủ ngang tối giản + nút `[E] Bước ra khỏi chỗ nấp` + thanh đỏ góc trái dưới. |
| 21 | `t11_m3n_03_breaker_sign_hitbox.png` | Map 3 Đêm — Biển cầu dao Khu Máy may | Đèn pin soi rõ tường & máy may; đứng dưới-phải biển ~1.5 ô đã hiện `[E]` chuẩn xác. |
| 22 | `t11_m3n_04_keypad_clue_and_fragment.png` | Map 3 Đêm — Chốt Chú Bảy ban đêm | Đèn pin soi rõ 2 bàn chốt & cửa sắt; `[E] Đọc tờ hướng dẫn khóa điện` hiện chuẩn ngay cạnh bàn. |
| 23 | `t11_m3n_05_power_room_keypad.png` | Map 3 Đêm — Khóa số `112` Phòng Điện | Khung đố navy-vàng gọn, lộ 2 bên phòng/hành lang; nhập `112` tự chuyển sang Cầu dao và `Esc` đóng được ngay. |
| 24 | `t11_m3n_06_safe_or_exit.png` | Map 3 Đêm — Két điện tử Phòng Chủ xưởng | `[E] Mở khóa Két điện tử` hiện chuẩn; nhưng phát hiện **mảnh giấy ký ức nằm đè lên bàn nâu** và Sang đè lên cạnh dưới két. |

---

## 4. Đánh giá nhanh các Nâng cấp mới (`TASK-005..009`)

- **HUD tối giản mới (Icon mép trái + thanh đỏ/vàng góc trái dưới):** Rất sạch, không còn che hộp thoại hay Menu Tạm dừng như trước! Ngăn kéo `Bảng nhiệm vụ` xổ ngang nhìn chuyên nghiệp.
- **Dấu `!` Map 1 & nhãn thoại:** Khối vàng thô cũ đã biến mất, thay bằng badge `!` sắc nét và tự tắt ngay khi nghe máy; nhãn meta của Chú Bảy cũng đã sạch.
- **Chuyển cảnh & Cắt cảnh:** Tranh `cutscene_bus_2005.png` đẹp và không bị lộ cổng; tình huống vỡ kính Đêm 3 không còn modal chặn nhịp tạo cảm giác rượt đuổi liền mạch hơn hẳn.
- **Khung đố & Phím tắt:** Khung đố mới rất sang, lộ 2 bên hành lang, **đã tự chuyển từ Khóa số `112` sang Cầu dao** và **phím `Esc` đã đóng được bảng Cầu dao**.

---

## 5. Bằng chứng vận hành

- **24 ảnh chụp màn hình full-res** đã lưu tại `C:/Users/phamp/AppData/Roaming/RED-DRESS-2005/screenshots/`:
  - `t11_m1_01_overview.png`, `t11_m1_02_hitbox_chairs_left.png`, `t11_m1_03_hitbox_stage_right.png`, `t11_m1_04_transition_to_m2.png`
  - `t11_m2_01_bus_cutscene.png`, `t11_m2_02_gate_overview.png`, `t11_m2_03_gate_hitbox_owner.png`, `t11_m2_04_transition_to_m3.png`
  - `t11_m3d_01_lobby_chubay.png`, `t11_m3d_02_manager_room_save.png`, `t11_m3d_03_sewing_hall.png`, `t11_m3d_04_fabric_storage.png`, `t11_m3d_05_owner_room.png`, `t11_m3d_06_toilet_sidegate.png`, `t11_m3d_07_glass_corridor_power.png`, `t11_m3d_08_mission_drawer.png`, `t11_m3d_09_day2_chubay_cutscene.png`, `t11_m3d_10_day2_eavesdrop.png`
  - `t11_m3n_01_blackout_and_glass.png`, `t11_m3n_02_locker_hide.png`, `t11_m3n_03_breaker_sign_hitbox.png`, `t11_m3n_04_keypad_clue_and_fragment.png`, `t11_m3n_05_power_room_keypad.png`, `t11_m3n_06_safe_or_exit.png`
- **Kết quả `debugger_get_log` cuối phiên (4 dòng / 4 dòng, 0 lỗi đỏ, 0 cảnh báo):**
  - `[info] [MCPRuntimeServer] port: scanning 6570-6585 (default)`
  - `[info] [MCPRuntimeServer] listening on 127.0.0.1:6570`
  - `[info] [MCPRegistry] runtime port 6570 registered for c:/red-dress/godot`
  - `[info] Embedded window only supports Windowed mode.`
- **Đóng game & bảo toàn dữ liệu:** Đã gọi `game_stop` (`{"success":true,"was_running":true}`), 100% thao tác chơi qua `Menu nhảy 5 chặng (Nội bộ)` (`qa_temp_slot.json`), không đọc/sửa mã nguồn hay ô lưu thật.

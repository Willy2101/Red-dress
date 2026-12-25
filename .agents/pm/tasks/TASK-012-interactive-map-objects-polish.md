# TASK-012 — Chỉnh sửa Trực tiếp Maps, Hitbox & Đối tượng Theo Chỉ định của Chủ Dự Án *(Giao cho Phiên WORKER)*

- **Mã phiếu:** `TASK-012`
- **Trạng thái:** `READY` *(Chế độ cộng tác trực tiếp từng điểm với chủ dự án)*
- **Phiên phụ trách:** **`WORKER`** *(Map, Hitbox, Props & Scene Assembly — Godot 4.7.2 + Tiled)*
- **Ngày giao:** 25/12/2026
- **Mục tiêu:** Thực hiện các chỉnh sửa về **bản đồ (Map 1 / Map 2 / Map 3), hitbox va chạm, vị trí đối tượng, NPC và đạo cụ** theo đúng những điểm chủ dự án trực tiếp chỉ định (kèm danh sách 6 lỗi hitbox/vị trí đã xác minh từ [REPORT-011](../reports/REPORT-011-hitbox-interaction-scene-audit.md) nếu chủ dự án duyệt sửa luôn), đảm bảo **đồng bộ 100% 3 bản Tiled** và **0 vỡ kiểm thử / 0 kẹt đường**.

---

## 1. Danh sách 6 Điểm Lỗi Sẵn Có từ `REPORT-011` *(Chờ chủ dự án chốt làm hết hay chọn từng mục + bổ sung ý riêng)*

1. **`M1` (Map 1 — `t11_m1_02`):** Đẩy collider khối ghế trái (`CollisionObstacles` trong `Map1Ptit.tscn`) sang sát mép dãy ghế xanh/nâu trái, xóa khoảng tường tàng hình rộng ~2 ô gạch trên mép thảm cam.
2. **`M2` (Map 2 — `t11_m2_03`):** Cân đối collider lề đường trái/phải của `Map2Gate.tscn` cho đối xứng và gắn collider nhẹ cho 2 NPC `Tiến` & `Chủ xưởng` để Sang đứng đối diện trò chuyện, không đi xuyên qua lưng NPC.
3. **`M3` (Map 3 — Khu Máy may, `t11_m3d_03`):** Dời vị trí đứng của `NPCs/SenLei` và `NPCs/SuAn` xuống sàn trống (hiện đang đứng đè trực tiếp lên 2 bàn máy may bên phải).
4. **`M4` (Map 3 — Phòng Chủ xưởng, `t11_m3n_06`):** Dời Mảnh ký ức #3 (`clue_frag_3`) ra sàn trống (hiện đang đè mép dưới giữa 2 bàn nâu) và chỉnh lại collision/vị trí Két điện tử để thân Sang không đè lên nửa dưới mặt két.
5. **`M5` (Map 3 — Phòng Quản lý, `t11_m3d_02`):** Thống nhất **1 vị trí lưu duy nhất** (`save_checklist_manager`) xuyên suốt Ngày 1, Ngày 2, Chiều Ngày 3 và Đêm Ngày 3 (không lệch giữa sổ cửa Ngày 2 và bàn nâu trái Chiều Ngày 3).
6. **`M6` (Map 3 — Tủ nấp Đêm 3, `t11_m3n_02`):** Nới nhẹ bán kính nhận `[E]` trước cửa tủ nấp (+8–12 px) cho dễ bấm khi đang chạy gấp.

*(Cộng thêm mọi yêu cầu sửa map, thay gạch nền, thêm/dời bàn ghế, đạo cụ, vật thể mà chủ dự án chỉ định trực tiếp trong phiên chat với `Phiên WORKER`!)*

---

## 2. QUY TẮC BẮT BUỘC KHI SỬA MAP & ĐỐI TƯỢNG (KHÔNG ĐƯỢC VI PHẠM)

1. **Đồng bộ 100% 3 bản Map 3 & 2 Scene (Luật sắt — tránh vỡ `asset-sync.test.ts` & `npm run sim`):**
   - Mọi thay đổi gạch nền, tường, đạo cụ hay tọa độ vật thể/NPC/cửa/tủ trên **Map 3** BẮT BUỘC cập nhật đồng bộ đủ 5 nơi:
     1. `public/assets/maps/map3_factory.tmx`
     2. `public/assets/maps/map3_factory.tmj`
     3. `godot/assets/maps/map3_factory.tmj` *(phải trùng SHA-256 100% với bản `public/`)*
     4. `godot/scenes/Map3Day.tscn`
     5. `godot/scenes/Map3Night.tscn`
   - Không viết cứng tọa độ bản đồ trong mã nguồn nếu có thể đọc từ `Points/*` / lớp đối tượng Tiled (Luật Vàng #4).
2. **Bảo vệ trải nghiệm chơi & tài nguyên:**
   - Sau mỗi đợt sửa xong theo chỉ định của chủ dự án, kiểm tra đường đi thực tế đảm bảo hành lang đủ rộng không kẹt góc, `npm run sim` đạt **560/560 (`0` kẹt đường)** và giữ nguyên **5 kết thúc**.
   - Nếu tạo/thay ảnh đạo cụ hoặc tileset mới trong `godot/assets/maps/` hoặc `godot/assets/sprites/`, ghi nguồn sạch bản quyền vào `PROVENANCE.md` tương ứng.
   - Giữ đúng 4 Luật Vàng và **TUYỆT ĐỐI KHÔNG khôi phục quy tắc cũ** tại `DECISIONS.md` mục 2 (`705`, `II→III→I`, 3 kết thúc cũ, minimap v1, phím cảm ứng ảo Windows v1, chữ «Đang bị nhìn thấy», `ĐỀ TRIẾT.doc`).
3. **Cách làm việc với Chủ Dự Án trong phiên:**
   - Giao tiếp bằng **tiếng Việt đời thường, ngắn gọn**.
   - Chủ dự án sẽ chỉ từng điểm muốn sửa (bằng lời hoặc gửi ảnh khoanh chỗ). Trước mỗi thay đổi lớn (như đổi toàn bộ tileset/bố cục phòng), tóm tắt ngắn 3 dòng chỗ sẽ sửa để chủ dự án gật đầu rồi mới làm; với lỗi hitbox/dời vị trí rõ ràng thì sửa ngay và chụp ảnh đối chứng cho chủ dự án xem.

---

## 3. File Whitelist & Forbidden Scope

- **File Whitelist (ĐƯỢC PHÉP SỬA / TẠO — Độc quyền Phiên `WORKER`):**
  - `godot/scenes/Map1Ptit.tscn`, `godot/scenes/Map2Gate.tscn`, `godot/scenes/Map3Day.tscn`, `godot/scenes/Map3Night.tscn`
  - `godot/scripts/maps/Map1Ptit.gd`, `Map2Gate.gd`, `Map3Day.gd`, `Map3Night.gd`
  - `public/assets/maps/map3_factory.tmx`, `public/assets/maps/map3_factory.tmj`, `godot/assets/maps/map3_factory.tmj` *(và `map1_ptit.*` / `map2_gate.*` nếu chủ dự án yêu cầu sửa map 1–2)*
  - `godot/assets/maps/*`, `godot/assets/sprites/*` *(đạo cụ/tileset/artwork map mới nếu chủ dự án yêu cầu, kèm `PROVENANCE.md`)*
  - `godot/tests/TestDayScenes.gd`, `godot/tests/TestNightAndAI.gd` *(cập nhật/thêm test nếu đổi vị trí/hitbox, cấm làm yếu test cũ)*
  - `.agents/pm/reports/REPORT-012-map-and-objects-edits.md`
- **Forbidden Scope (CẤM ĐỤNG):**
  - Không đụng HUD/UI của Phiên `FRONT-END` (`GameHUD.*`, `NightUI.*`, `TitleMenu.*`, `SettingsModal.*`, `godot/assets/ui/*`, `godot/project.godot`). *(Lưu ý: riêng lỗi nhỏ phím `Q` ở `GameHUD.gd` từ `REPORT-011` để dành cho `FRONT-END` nếu cần.)*
  - Không đụng mảng Audio (`godot/scripts/audio/*`, `godot/assets/audio/*`, `default_bus_layout.tres`, `TestAudioSystem.gd`).
  - Không đụng `src/*`, `tests/*`, `config/balance.json`, `public/assets/maps/ĐỀ TRIẾT.doc`.
  - Không đụng bộ sổ quản lý PM (`.agents/pm/BOARD.md`, `TASKS.md`, `TESTING.md`, `DECISIONS.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md`, `HUONG_DAN_CHO_TOI.md`).
  - Không đụng `%APPDATA%\RED-DRESS-2005\save_slot.json`, `endings_history.json`, `settings.json`.
  - Không tự ý chạy `git commit` / `git push` hay xuất `.exe` (đợi PM nghiệm thu `REPORT-012` xong rồi chạy chốt ở `TASK-010`).

---

## 4. Tiêu chí Hoàn thành Khi Chủ Dự Án Chốt Xong Đợt Sửa Map

Khi chủ dự án báo xong đợt chỉnh sửa và yêu cầu tổng kết báo cáo cho PM:
1. **Chạy đủ 5/5 bộ test Godot (`Godot_v4.7.2-stable_win64_console.exe --headless`)** — **100% PASS (`>= 273` asserts), `EXIT=0`**.
2. **Chạy đủ 3 lệnh kiểm chuẩn kho & đồng bộ 3 bản Tiled:**
   - `npm run typecheck` (`EXIT=0`)
   - `npm test` (**21/21**, gồm `tests/asset-sync.test.ts` **3/3**)
   - `npm run sim` (**560/560**, `0` kẹt đường, đủ 5 kết thúc)
3. **Chụp ảnh OpenGL đối chứng các khu đã sửa** (`user://screenshots/t12_*.png`).
4. **Kiểm tra SHA-256 3 tệp `%APPDATA%\RED-DRESS-2005\`** bất biến 100%.
5. **Ghi toàn bộ danh sách điểm đã sửa + log chạy thật + tên ảnh đối chứng vào:**
   `.agents/pm/reports/REPORT-012-map-and-objects-edits.md`.

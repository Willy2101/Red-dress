# TASKS — Lộ trình Thực thi & Kiểm chứng RED-DRESS (2005) v1

> **Quy tắc bắt buộc:** Chỉ đánh dấu `[x]` sau khi đã chạy kiểm chứng thực tế và ghi bằng chứng. Sau mỗi bước hoàn tất, đồng bộ ngay `TASKS.md`, [HUONG_DAN_CHO_TOI.md](./HUONG_DAN_CHO_TOI.md), [PROJECT_MEMORY.md](./PROJECT_MEMORY.md) và [.agents/PROJECT_MEMORY.md](./.agents/PROJECT_MEMORY.md), rồi dời mốc **«BẠN ĐANG Ở ĐÂY»** tới bước kế tiếp.

---

## Chặng 0 — Chốt Phạm vi v1, Bản vẽ 3 Map & Bộ 12 Tài liệu Chuẩn
- [x] **0.1** Chốt toàn bộ 7 mục mở (Chân tướng 1 có sổ vs Chân tướng 2, màn `to be continue...`, tên «Hồ sơ dang dở», sợi chỉ đỏ, phím cảm ứng chỉ cho điện thoại sau, cách ly nhảy 5 chặng, đường cứu bản cập nhật lỗi). *(Bằng chứng: [DECISIONS.md](./DECISIONS.md) ADR-002..ADR-008, ngày 03/12/2026.)*
- [x] **0.2** Phác thảo và chốt bản vẽ 3 map (đặc biệt **Map 3 dạng nhánh tách cánh nối bằng hành lang**). *(Bằng chứng: [DESIGN.md](./DESIGN.md) mục 4 & [DECISIONS.md](./DECISIONS.md) ADR-009, ngày 03/12/2026.)*
- [x] **0.3** Lập đủ bộ 12 tài liệu chuẩn ở thư mục gốc và đồng bộ `.agents/PROJECT_MEMORY.md`. *(Bằng chứng: kiểm tra sự tồn tại, cấu trúc nguồn chính thức duy nhất và liên kết chéo ngày 03/12/2026.)*

---

## Chặng 1 — Khởi tạo Dự án, Luật Lõi & Giả lập Không Kẹt
- [x] **1.1** Cài 3 skill Phaser uy tín từ GitHub (`phaser-core`, `phaser-arcade-physics`, `phaserjs/phaser@tilemaps`, 0 cảnh báo bảo mật) và khởi tạo kho Git với `.gitignore` loại trừ `public/assets/maps/ĐỀ TRIẾT.doc`. *(Bằng chứng: `git status --short --ignored public/assets/maps/` hiện `!!` cho `ĐỀ TRIẾT.doc`; plugin Figma chờ chủ dự án bấm cài từ thẻ Marketplace.)*
- [x] **1.2** Khởi tạo dự án **Vite + TypeScript + Vitest + Zod** và tệp cấu hình cân bằng `config/balance.json`. *(Bằng chứng: `package.json`, `tsconfig.json`, `vitest.config.ts`, `config/balance.json`, `npm run typecheck` thoát mã `0`.)*
- [x] **1.3** Lập trình tầng lõi `src/core/` và nền tảng `src/platform/` (lưu/khôi phục 4 tệp tách biệt, cách ly nhảy chặng `qa_temp_slot.json`, 3 Mảnh ký ức & ghép mảnh, Cuốn sổ định mệnh, Khóa số/Cầu dao/Két, sinh tồn tinh thần/sức chạy/ẩn nấp, AI Ma áo đỏ dẫn hướng ngầm, điều kiện 5 kết thúc, 7 trạng thái cập nhật GitHub). *(Bằng chứng: `npm test` đạt `15/15` bài kiểm tra ở `4/4` tệp test.)*
- [x] **1.4** Xây đồ thị nhánh Map 3 & trình kiểm chuẩn `src/maps/validator.ts` + chạy **Kiểm thử Tầng 1** và **Tầng 2** (`560/560` lượt giả lập không kẹt đường cho cả 5 kết thúc dù bỏ qua 100% thoại tùy chọn ban ngày). *(Bằng chứng: `npm run sim` đạt `560/560`, `0` soft-lock, ngày 03/12/2026.)*

---

## Chặng 2 — Tạo 3 Bản đồ Tiled Hoàn chỉnh, Mẫu Hình/UI Figma & Khung Game Ban ngày
- [x] **2.1** Tạo tệp Figma chính thức `RED-DRESS (2005) — UI & 2D Character-Prop Kit` (`https://www.figma.com/design/jIIELtn1BlkSesYLTmS9oZ`) gồm 3 màn UI (Title Menu, HUD Ban ngày + Thoại/Danh sách, HUD Ban đêm + Câu đố) dùng biến màu & component tái sử dụng + bảng 16 mẫu model 2D pixel-grid chỉnh sửa được (10 nhân vật `24×48` + 6 đạo cụ VN 2005), đồng bộ 1-1 sang `src/styles/ui.css`, `src/engine/ui/UIOverlay.ts` và 12 ảnh sprite `public/assets/sprites/*.png`. *(Bằng chứng: ảnh chụp kiểm chứng trực tiếp từ Figma không tràn chữ/chồng lớp, ngày 04/12/2026.)*
- [x] **2.2** Tạo bộ tileset `red_dress_tileset.png/.tsx` và 3 bản đồ Tiled thật chơi được (`map1_ptit.tmx/.tmj`, `map2_gate.tmx/.tmj`, `map3_factory.tmx/.tmj` dạng nhánh nối hành lang `60×45` ô) theo đúng hợp đồng [DATA_MODEL.md](./DATA_MODEL.md), nối `src/maps/tiled-loader.ts` vào `validator.ts` và chạy giả lập `560/560` lượt không kẹt trực tiếp trên `map3_factory.tmj`. *(Bằng chứng: `npm test` 15/15 đạt & `npm run sim` 560/560 đạt trên tệp thật, ngày 04/12/2026.)*
- [x] **2.3** Dựng khung **Phaser 3.90** (`480×270`, `pixelArt: true`, Y-Sorting, camera zoom `1.38`, `InputManager` PC-first chừa cổng Mobile, `SoundEngine` tĩnh lặng) + luồng chơi đầy đủ Map 1 (nghe máy) → Map 2 (bến xe, tập đi, chào Chủ xưởng) → Map 3 Ngày 1, Ngày 2 (cảm thán, Chú Bảy + hồi tưởng Jumpscare, giao đồ ăn, nghe lỏm), Chiều Ngày 3 (bàn giao Chú Bảy vào Sổ tay, kiểm hàng, lưu bắt buộc trước cúp điện). *(Bằng chứng: `npm run typecheck` 0 lỗi, `npm run build` thành công `4.13s`.)*
- [ ] **2.4** *(Chờ chủ dự án bấm thử)* Mở thử `public/assets/maps/map3_factory.tmx` trên phần mềm **Tiled** và chạy `npm run dev` bấm thử trên máy Windows 11 để xác nhận cảm giác đi lại và chỉnh sửa map.

---

## Chặng 3 — Ca đêm Sinh tồn, AI Ma áo đỏ, Giải đố, 5 Kết thúc & Nhảy 5 Chặng Nội bộ
- [x] **3.1** Hệ thống bóng tối phủ động `480×270`, đèn pin (`F`) chiếu theo hướng mặt + vùng sáng mờ gần chân + vùng sáng phòng có điện (`isPoweredLightZone`), thanh tinh thần luôn hiện sáng rõ lúc giảm, thanh sức chạy (`Shift`) chỉ hiện lúc chạy/hồi + tiếng thở gấp, nhịp tim & viền đỏ cảnh báo khoảng cách, mưa gió định hướng gần cửa kính vỡ. *(Bằng chứng: `src/engine/scenes/Map3NightScene.ts`, `src/engine/audio/SoundEngine.ts`, `src/styles/ui.css`, `npm run build` đạt `4.13s`.)*
- [x] **3.2** Đoạn vỡ kính + rượt tập & nấp tập được bảo vệ tại Hành lang Kính & Ngã rẽ tủ nhân viên (`hide_tutorial_locker`), chặn ra sớm khi ma chưa đi qua, bỏ qua cắt cảnh vỡ kính đã xem vẫn vào đúng đoạn tập nếu chưa hoàn thành. *(Bằng chứng: `Map3NightScene.ts` nối `resolveBrokenWindowCutsceneEnd` & `exitHidingSpot`, kiểm thử Tầng 1 đạt.)*
- [x] **3.3** AI Ma áo đỏ thời gian thực trên `map3_factory.tmj` (3 tuyến tuần từ lớp `patrol_routes`, dò tia che chắn tường `walls`, tầm nhìn tăng theo đèn pin/điện phòng, thính giác chỉ tiếng chạy gần, khựng 1 nhịp, tìm kiếm, ẩn nấp 5 chỗ, Phòng Quản lý cắt rượt, dẫn hướng ngầm về Mảnh/Sổ). *(Bằng chứng: `Map3NightScene.ts` tích hợp `src/core/ai.ts`, `npm run typecheck` 0 lỗi.)*
- [x] **3.4** Màn ghép 3 Mảnh ký ức trong `Tab` (tạm dừng ma), lấy Cuốn sổ định mệnh cố định ở tủ Cô Ba, bảng Khóa số (`112`) / Cầu dao (`III → V → VIII` + bật/tắt điện) / Két điện tử (`112358`) hoạt động bằng bàn phím & chuột (ma vẫn di chuyển ngoài nền, `Esc` đóng bảng đố trước), mở Cửa chính / Cổng phụ + bấm **`Rời xưởng`**, đủ **5 kết thúc** (Chân tướng 1 có sổ không hồi tưởng 2002, Chân tướng 2 giữ riêng hồi tưởng 2002, màn `to be continue...` cho cả 4 nhánh thoát, Kết thúc xấu đúng 2 nút, bỏ qua chỉ cắt cảnh đã xem). *(Bằng chứng: `UIOverlay.ts`, `Map3NightScene.ts`, `npm test` 18/18 đạt.)*
- [x] **3.5** Chế độ kiểm thử nội bộ **Menu nhảy 5 chặng** (`src/core/qa-jump.ts`, chỉ bật ở bản nội bộ `DEV`/`VITE_ENABLE_QA_MENU`, cách ly tuyệt đối vào `qa_temp_slot.json`) + chạy lại Kiểm thử Tầng 1 (`18/18`) & Tầng 2 (`560/560` lượt không kẹt trên `map3_factory.tmj`). *(Bằng chứng: `tests/qa-jump-and-night-flow.test.ts`, `npm test` & `npm run sim` ngày 07/12/2026.)*

---

## 👉 BẠN ĐANG Ở ĐÂY — Chuyển đổi sang Godot 4.7.2 (Chặng G0–G4, giữ nguyên bản Phaser cũ làm đối chiếu)

- [x] **G0** Khởi tạo dự án Godot `4.7.2` tại `godot/` (`project.godot`, `scenes/Boot.tscn`, `scripts/Boot.gd`, copy toàn bộ 12 sprite, `red_dress_tileset.png`, 3 map `.tmj`, `config/balance.json`), cài `addons/godot_mcp_toolkit` v1.1.2, chạy import không lỗi và mở Godot Editor (`127.0.0.1:6550`). *(Bằng chứng: `godot_console --headless --editor --quit --path c:\Red-dress\godot` thoát mã `0`, `[MCPServer] listening on 127.0.0.1:6550`, `[MCPRegistry] registered c:/red-dress/godot on port 6550`, ngày 07/12/2026.)*
- [x] **G1** Chuyển tầng lõi `scripts/core/` (`BalanceConfig.gd`, `GameState.gd`, `SaveManager.gd` 4 tệp tách biệt, `Puzzles.gd`, `Endings.gd`, `QAJump.gd`) và chạy bộ kiểm thử tự động `tests/TestCoreRules.gd` trong Godot. *(Bằng chứng: `godot_console --headless --path c:\Red-dress\godot --script res://tests/TestCoreRules.gd` đạt **48/48 bài test**, 0 lỗi script, ngày 07/12/2026.)*
- [x] **G2** Dựng 3 bản đồ trực quan trong Godot (`scenes/Map1Ptit.tscn`, `scenes/Map2Gate.tscn`, `scenes/Map3Day.tscn` kèm `TileMapLayer` + `Points` kéo-thả), Menu chính (`scenes/TitleMenu.tscn`), hộp thoại tiếng Việt & Sổ danh sách (`scenes/ui/GameHUD.tscn`) và toàn bộ luồng Ban ngày (Map 1 → Map 2 → Map 3 Ngày 1–3). *(Bằng chứng: `godot_console --headless --path c:\Red-dress\godot --script res://tests/TestDayScenes.gd` đạt **43/43 bài kiểm tra**, `TestCoreRules.gd` đạt **48/48**, 0 lỗi script, ngày 07/12/2026.)*
- [x] **G3** Dựng `Map3Night` (`scenes/Map3Night.tscn`, `scripts/maps/Map3Night.gd`, `scripts/ai/RedDressGhostAI.gd`, `scenes/ui/NightUI.tscn`): bóng tối & đèn pin `F`, vùng sáng điện, thanh tinh thần & sức chạy `Shift`, vỡ kính + rượt tập, AI Ma áo đỏ (3 tuyến tuần, dò tia che chắn tường, 5 chỗ nấp, Phòng Quản lý Khu An Toàn, dẫn hướng ngầm), ghép 3 mảnh, Khóa số `112` / Cầu dao `III → V → VIII` / Két `112358`, đủ **5 kết thúc + `to be continue...`** và nối Menu nhảy 5 chặng sang Đêm Ngày 3. *(Bằng chứng: `TestCoreRules.gd` **48/48**, `TestDayScenes.gd` **43/43**, `TestNightAndAI.gd` **31/31** — tổng **122/122 đạt**, 0 lỗi script, ngày 07/12/2026.)*
- [x] **G4** Đóng gói `.exe` Windows 11 từ Godot (`export_presets.cfg` → `godot/build/RED-DRESS-2005.exe`), lưu bền vững tại `%APPDATA%\RED-DRESS-2005\`, gắn `UpdaterClient.gd` + `release-manifest.json` (7 trạng thái cập nhật GitHub, khóa dính `stickyRequiredVersion`, rút bản lỗi ≤ 1 phút), và chạy kiểm thử 4 tệp test Godot. *(Bằng chứng: `godot/build/RED-DRESS-2005.exe` (`109.6 MB`) xuất thành công & chạy `--headless --quit` mã `0`; `TestCoreRules` **48/48**, `TestDayScenes` **43/43**, `TestNightAndAI` **31/31**, `TestPlatformAndUpdater` **13/13** — tổng **135/135 đạt**, 0 lỗi, ngày 07/12/2026.)*

---

## (Lưu trữ đối chiếu) Chặng 4 bản Phaser cũ — Tạm dừng khi chuyển sang Godot 4.7.2
- [ ] **4.1** Chọn và kiểm chứng khung đóng gói Windows 11 (**Tauri** hoặc **Electron**) + cơ chế lưu cục bộ bền vững tại `%APPDATA%\RED-DRESS-2005\`.
- [ ] **4.2** Lập trình và kiểm thử kết hợp (**Tầng 3**) toàn bộ luồng kiểm tra mạng, cập nhật bắt buộc 1 bấm, khóa dính (`stickyRequiredVersion`), mất mạng giữa lượt.
- [ ] **4.3** Diễn tập thực tế quy trình **rút bản lỗi ≤ 1 phút** trên GitHub + đường cứu người đã lỡ cài bản lỗi (đẩy bản ổn định số phiên bản cao hơn + link cài đè giữ nguyên file lưu).
- [ ] **4.4** Thực hiện **Tầng 4** (bấm thử Windows 11 + bản beta gửi nhóm mời, ghi số liệu thật và thời lượng lượt thoát đầu vào [TESTING.md](./TESTING.md)).

---

## Bàn giao Kỹ thuật cho Bước Tiếp Theo (Chặng 4)

- **Điều kiện mở khóa Chặng 4:** Chủ dự án xác nhận cho phép đóng gói ứng dụng Windows 11 (kiểm chứng chọn **Tauri** hoặc **Electron** trên máy thật) và hoàn thiện luồng cập nhật 1 bấm + diễn tập rút bản lỗi ≤ 1 phút qua GitHub.
- **Trạng thái gameplay đã hoàn chỉnh từ Chặng 1–3:** Chơi được trọn vẹn từ Menu chính → Map 1 PTIT → Map 2 Cổng xưởng → Map 3 Ngày 1, Ngày 2, Chiều Ngày 3 → **Đêm Ngày 3 sinh tồn + giải đố + 5 kết thúc + `to be continue...` + Menu nhảy 5 chặng nội bộ**.
- **Trạng thái kiểm chứng (07/12/2026):** `npm run typecheck` (0 lỗi), `npm run build` (`4.13s`), `npm test` (`5/5` tệp, **18/18 bài test đạt**), `npm run sim` (**560/560 lượt không kẹt** trên `map3_factory.tmj`).
- **Tồn đọng cần xử lý ở Chặng 4:** Mục `2.4` (chủ dự án mở thử Tiled trên máy), kiểm chứng Tauri vs Electron trên Windows 11, nối lưu cục bộ `%APPDATA%\RED-DRESS-2005\`, kiểm thử Tầng 3 (mạng/cập nhật/giữ file lưu) và Tầng 4 (bấm thử Windows 11 & beta). Tệp `ĐỀ TRIẾT.doc` vẫn nguyên vẹn và bị `.gitignore` bỏ qua.

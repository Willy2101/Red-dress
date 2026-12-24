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

## Chuyển đổi sang Godot 4.7.2 (Chặng G0–G4, giữ nguyên bản Phaser cũ làm đối chiếu)

- [x] **G0** Khởi tạo dự án Godot `4.7.2` tại `godot/` (`project.godot`, `scenes/Boot.tscn`, `scripts/Boot.gd`, copy toàn bộ 12 sprite, `red_dress_tileset.png`, 3 map `.tmj`, `config/balance.json`), cài `addons/godot_mcp_toolkit` v1.1.2, chạy import không lỗi và mở Godot Editor (`127.0.0.1:6550`). *(Bằng chứng: `godot_console --headless --editor --quit --path c:\Red-dress\godot` thoát mã `0`, `[MCPServer] listening on 127.0.0.1:6550`, `[MCPRegistry] registered c:/red-dress/godot on port 6550`, ngày 07/12/2026.)*
- [x] **G1** Chuyển tầng lõi `scripts/core/` (`BalanceConfig.gd`, `GameState.gd`, `SaveManager.gd` 4 tệp tách biệt, `Puzzles.gd`, `Endings.gd`, `QAJump.gd`) và chạy bộ kiểm thử tự động `tests/TestCoreRules.gd` trong Godot. *(Bằng chứng: `godot_console --headless --path c:\Red-dress\godot --script res://tests/TestCoreRules.gd` đạt **48/48 bài test**, 0 lỗi script, ngày 07/12/2026.)*
- [x] **G2** Dựng 3 bản đồ trực quan trong Godot (`scenes/Map1Ptit.tscn`, `scenes/Map2Gate.tscn`, `scenes/Map3Day.tscn` kèm `TileMapLayer` + `Points` kéo-thả), Menu chính (`scenes/TitleMenu.tscn`), hộp thoại tiếng Việt & Sổ danh sách (`scenes/ui/GameHUD.tscn`) và toàn bộ luồng Ban ngày (Map 1 → Map 2 → Map 3 Ngày 1–3). *(Bằng chứng: `godot_console --headless --path c:\Red-dress\godot --script res://tests/TestDayScenes.gd` đạt **43/43 bài kiểm tra**, `TestCoreRules.gd` đạt **48/48**, 0 lỗi script, ngày 07/12/2026.)*
- [x] **G3** Dựng `Map3Night` (`scenes/Map3Night.tscn`, `scripts/maps/Map3Night.gd`, `scripts/ai/RedDressGhostAI.gd`, `scenes/ui/NightUI.tscn`): bóng tối & đèn pin `F`, vùng sáng điện, thanh tinh thần & sức chạy `Shift`, vỡ kính + rượt tập, AI Ma áo đỏ (3 tuyến tuần, dò tia che chắn tường, 5 chỗ nấp, Phòng Quản lý Khu An Toàn, dẫn hướng ngầm), ghép 3 mảnh, Khóa số `112` / Cầu dao `III → V → VIII` / Két `112358`, đủ **5 kết thúc + `to be continue...`** và nối Menu nhảy 5 chặng sang Đêm Ngày 3. *(Bằng chứng: `TestCoreRules.gd` **48/48**, `TestDayScenes.gd` **43/43**, `TestNightAndAI.gd` **31/31** — tổng **122/122 đạt**, 0 lỗi script, ngày 07/12/2026.)*
- [x] **G4** Đóng gói `.exe` Windows 11 từ Godot (`export_presets.cfg` → `godot/build/RED-DRESS-2005.exe`), lưu bền vững tại `%APPDATA%\RED-DRESS-2005\`, gắn `UpdaterClient.gd` + `release-manifest.json` (7 trạng thái cập nhật GitHub, khóa dính `stickyRequiredVersion`, rút bản lỗi ≤ 1 phút), và chạy kiểm thử 4 tệp test Godot. *(Bằng chứng: `godot/build/RED-DRESS-2005.exe` (`109.6 MB`) xuất thành công & chạy `--headless --quit` mã `0`; `TestCoreRules` **48/48**, `TestDayScenes` **43/43**, `TestNightAndAI` **31/31**, `TestPlatformAndUpdater` **13/13** — tổng **135/135 đạt**, 0 lỗi, ngày 07/12/2026.)*

---

## Hoàn thiện Hồi tưởng 2002, Màn Kết & Âm thanh (Chặng G5–G6, ngày 15/12/2026)

- [x] **G5** Sửa trọn 10 lỗi phát hiện từ chơi thử thực tế & phản biện `Red-Team Challenger` và xuất lại bản phát hành sạch `godot/build/RED-DRESS-2005.exe`:
  1. Dời `clue_frag_1` ra sàn trống Khu Máy may (`x=400, y=432`) trên cả `public/assets/maps/map3_factory.{tmx,tmj}`, `godot/assets/maps/map3_factory.tmj` và `Map3Day/Night.tscn`; ưu tiên chọn đồ vật gần Sang nhất và thu bán kính lưu Đêm 3 tránh trùng chỗ xuất hiện.
  2. Chống kẹt file lưu sau Nghe lỏm Ngày 2 (`Map3Day.gd`), dùng đúng `ghost_safe_reload_spawn` khi tải lưu Đêm 3 và giữ truy đuổi nếu ma thấy Sang chui vào tủ nấp.
  3. Gắn `CollisionShape2D` cho `Ghost` + thuật toán tìm đường BFS trên lưới `60×45` đọc từ `FloorLayer/WallsLayer/PropsLowLayer` trong `RedDressGhostAI.gd` để ma đi theo hành lang không xuyên tường.
  4. Sửa giao diện & bàn phím 100%: `ScrollContainer` + cỡ chữ `8 px` + mô tả vết rách cho bảng Ghép mảnh `NightUI`, chặn `Tab` đè `Tạm dừng`, làm đục nền modal, dời `ToastLabel`, ẩn `TopLeftHud` khi cắt cảnh, cắt khung Jumpscare Ngày 2, cân `StageBanner` Map 1, gắn `grab_focus()` toàn bộ menu/câu đố, nhập phím số `0–9` cho Két sắt, tô xanh nút Cầu dao đã gạt, nối nút `Xem gợi ý` + `Bảng tra phím` + đủ 3 thanh âm lượng (`Tổng/Nhạc/Hiệu ứng`) cả ở Menu chính & Tạm dừng, và ẩn `QaBtn` ở bản phát hành release.
- [x] **G6** Hoàn tất Đợt 2 (mục 11–13) nâng cấp trải nghiệm kể chuyện, kết thúc & âm thanh, và xuất lại `godot/build/RED-DRESS-2005.exe`:
  1. **Mục 11 — Tranh pixel hồi tưởng 2002 (Chân tướng 2) & 3 mảnh giấy rách khớp răng cưa:** Vẽ 3 tranh pixel hồi tưởng 2002 (`flashback_2002_1..3.png`) hiển thị tuần tự theo từng bước của Chân tướng 2 trong `NightUI` + 3 ảnh mảnh giấy rách khớp nhau (`frag_1_paper.png`, `frag_2_paper.png`, `frag_3_paper.png`) và khung ghép trực quan khi thu thập mảnh.
  2. **Mục 12 — Màn đen `to be continue...` riêng sau 4 kết thúc thoát:** Thêm `ToBeContinueOverlay` toàn màn hình đen hiển thị sau khi đóng bảng tổng kết của cả 4 kết thúc thoát (`showToBeContinueScreen == true`), tự mở khóa menu chính sau `3.8s` hoặc bấm phím/nút sớm (`[E / Space]`), còn `Kết thúc xấu` giữ nguyên 2 nút tải lại/menu.
  3. **Mục 13 — Âm thanh mở cảnh, kẽo kẹt cửa/tủ & đóng cầu dao:** Bổ sung `scene_sting_day.wav`, `scene_sting_night.wav`, `door_creak.wav`, `breaker_clunk.wav` (ghi nguồn CC0/tổng hợp tại `godot/assets/audio/PROVENANCE.md`), nối vào `SoundEngine.gd`, các cảnh ngày/đêm và `NightUI.gd`.
  *(Bằng chứng chạy thật sau Đợt 2 ngày 15/12/2026: **177/177** test Godot (`TestCoreRules` 54, `TestDayScenes` 44, `TestNightAndAI` 48, `TestPlatformAndUpdater` 13, `TestAudioSystem` 18), `npm test` **18/18**, `npm run sim` **560/560** không kẹt; kiểm chứng ảnh chụp OpenGL Đợt 2 `w2_01`–`w2_07` và chạy `godot/build/RED-DRESS-2005.exe --headless --quit` thoát mã `0` (`111,739,224` byte ~ `111.7 MB`), `save_slot.json` & `endings_history.json` nguyên vẹn SHA-256.)*

---

## Khóa Mốc An Toàn Hậu Playtest 15/12 (Chặng G6.5, ngày 24/12/2026)

- [x] **G6.5** *(Phiếu [TASK-001](./.agents/pm/tasks/TASK-001-sync-test-build-commit.md) — Nghiệm thu đạt tại [REPORT-001](./.agents/pm/reports/REPORT-001-sync-test-build-commit.md))* Sau đợt tinh chỉnh playtest tối 15/12 (`22:15`): đồng bộ `public/assets/maps/map3_factory.tmx` khớp 100% với `map3_factory.tmj` (0 sai lệch 4 lớp tile, 47/47 đối tượng, 0 ô `GID 9`, khớp `GID 20` & `clue_note_power_code`), xóa sạch thư mục vỏ rỗng `rr-project/`, chạy lại trọn bộ kiểm thử tự động, xuất lại `godot/build/RED-DRESS-2005.exe` mới nhất và commit mốc an toàn `60fc299`. *(Bằng chứng chạy thật ngày 24/12/2026: **176/176** test Godot [`TestCoreRules` 54 + `TestDayScenes` 43 + `TestNightAndAI` 48 + `TestPlatformAndUpdater` 13 + `TestAudioSystem` 18, 0 fail], `npm run typecheck` 0 lỗi, `npm test` **18/18**, `npm run sim` **560/560** không kẹt; `RED-DRESS-2005.exe` xuất lúc `24/12/2026 14:01:40` dung lượng `111,732,840` byte chạy `--headless --quit` thoát mã `0`; SHA-256 3 tệp dữ liệu người chơi tại `%APPDATA%\RED-DRESS-2005\` bất biến 100%; commit `60fc299` gồm 63 tệp sạch.)*

---

## 👉 BẠN ĐANG Ở ĐÂY — Kiểm thử Tầng 4 trên Windows 11 & Phát hành Beta GitHub (Chặng G7)

- [ ] **G7** Thực hiện **Kiểm thử Tầng 4** (chủ dự án bấm thử tay `godot/build/RED-DRESS-2005.exe` bản mới `24/12/2026` trên Windows 11 + mở thử `public/assets/maps/map3_factory.tmx` trên Tiled), sau đó phát phiếu **`TASK-002`** gắn URL repo GitHub thật & SHA-256 vào `release-manifest.json` và `UpdaterClient.gd` (kèm bổ sung `include_filter=""` trong `godot/export_presets.cfg` để sạch log export), rồi diễn tập rút bản lỗi ≤ 1 phút.

---

## (Lưu trữ đối chiếu) Chặng 4 bản Phaser cũ — Đã thay thế bằng Godot 4.7.2 (`ADR-012`)
- [ ] **4.1–4.4** *(Không còn áp dụng — đã chuyển sang xuất `.exe` trực tiếp bằng Godot 4.7.2 ở G4–G7; giữ nhánh `src/` và `tests/` để đối chiếu kiểm thử `npm test` & `npm run sim`.)*

---

## Bàn giao Kỹ thuật Hiện tại (Godot 4.7.2 & Điều phối PM ↔ Worker)

- **Mô hình vận hành (`ADR-013`):** Quản lý Dự án điều phối qua [.agents/pm/BOARD.md](./.agents/pm/BOARD.md) và là Single Writer cho bộ sổ quản lý; Worker thực hiện đúng phiếu `.agents/pm/tasks/TASK-XXX-*.md` và trả bằng chứng chạy thật vào `.agents/pm/reports/REPORT-XXX-*.md`.
- **Mốc an toàn vừa khóa (`TASK-001` = `DONE`, commit `60fc299`):** Toàn bộ G5 + G6 + tinh chỉnh playtest 15/12 + bản đồng bộ `map3_factory.tmx` + dọn `rr-project/` đã được kiểm chứng (**176/176** Godot, **18/18** Vitest, **560/560** sim) và đóng gói vào `godot/build/RED-DRESS-2005.exe` (`24/12/2026 14:01:40`, `111.7 MB`).
- **Tồn đọng chờ ở Chặng `G7`:** Chủ dự án bấm thử tay Windows 11 (Tầng 4) + mở thử `map3_factory.tmx` trên Tiled (mục `2.4`); sau đó cấp URL repo GitHub thật để PM phát `TASK-002` thay placeholder `OWNER/RED-DRESS-2005` / `REPLACE_WITH_REAL_SHA256_AFTER_RELEASE` và dọn cảnh báo nhỏ `include_filter=""` ở `godot/export_presets.cfg`. Tệp cá nhân `ĐỀ TRIẾT.doc` bị `.gitignore` loại trừ và không có trong kho Git.

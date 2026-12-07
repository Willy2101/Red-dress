# Project Memory — RED-DRESS (2005)

> Đồng bộ 100% với [.agents/PROJECT_MEMORY.md](./.agents/PROJECT_MEMORY.md). Nguồn chi tiết từng mảng xem danh mục tại [README.md](./README.md).

## 1. Tóm tắt Sản phẩm & Quy tắc Đã chốt (07/12/2026)
- **Game:** `RED-DRESS (2005)` (`LONG AN — NĂM 2005`), Windows 11, chơi một người cục bộ, 2D pixel art 3/4 (`480×270` + HTML/CSS chữ Việt sắc nét), kinh dị sinh tồn + giải đố thời gian thực, hài miền Tây ban ngày dừng khi rượt thật.
- **3 Map & Bản vẽ đã dựng:** `map1_ptit.tmx/.tmj`, `map2_gate.tmx/.tmj`, `map3_factory.tmx/.tmj` (**dạng nhánh tách cánh nối bằng hành lang**, `60×45` ô, dùng chung ngày/đêm, 3 tuyến tuần, 5 điểm nấp, Phòng Quản lý là Khu An Toàn). Chủ dự án mở **Tiled** chỉnh sửa trực tiếp.
- **Figma & Công cụ đã kết nối:** Tệp Figma chính thức `https://www.figma.com/design/jIIELtn1BlkSesYLTmS9oZ` (3 màn UI + 16 model 2D pixel-grid chỉnh sửa được); Phaser `3.90.0` + 3 skill Phaser (`phaser-core`, `phaser-arcade-physics`, `tilemaps`).
- **7 quyết định đã chốt ([DECISIONS.md](./DECISIONS.md)):** Chân tướng 1 (có sổ) không chiếu hồi tưởng 2002 (giữ riêng cho Cổng phụ Chân tướng 2); hiện `to be continue...` ở cả 4 nhánh thoát thân; giữ tên «Hồ sơ dang dở»; sợi chỉ đỏ Cô Ba chỉ tạo không khí ban ngày; không hiện phím cảm ứng ảo trên Windows v1; Menu nhảy 5 chặng tách riêng vào `qa_temp_slot.json`; cứu bản lỗi bằng bản ổn định số phiên bản cao hơn + link cài đè giữ nguyên file lưu.

## 2. 4 Luật Vàng (Golden Rules)
1. **Khóa quyền viết mã:** Không tự ý viết mã hay đổi phạm vi khi chưa được chủ dự án cho phép rõ ràng; luôn trình đề xuất 2 lớp trước khi làm chặng mới.
2. **Chỉ đánh dấu `[x]` sau kiểm chứng thật:** Đủ 4 tầng kiểm thử ([TESTING.md](./TESTING.md)), không ghi số liệu đoán/chưa chạy.
3. **Một nguồn chính thức & đồng bộ 4 tệp nhớ:** Sau mỗi chặng hoàn tất, đồng bộ `TASKS.md`, `HUONG_DAN_CHO_TOI.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md` và dời `👉 BẠN ĐANG Ở ĐÂY`.
4. **Bảo vệ dữ liệu & tài nguyên:** Tách sạch 4 tệp dữ liệu cục bộ; không viết cứng tọa độ bản đồ Tiled; **tuyệt đối không chạm tệp ngoài game `public/assets/maps/ĐỀ TRIẾT.doc`**.

## 3. Kiến trúc & Tệp Bảo vệ (Đã dựng xong Chặng 1–3)
- **Tầng lõi & nền tảng:** `config/balance.json`, `src/core/{types,balance,state,puzzles,endings,ai,qa-jump}.ts`, `src/core/sim/*`, `src/platform/{storage,browser-storage,updater}.ts`, `src/maps/{graph,validator,tiled-loader}.ts`, `tests/*.test.ts`.
- **Tầng hiển thị & bản đồ:** `index.html`, `src/main.ts`, `src/styles/ui.css`, `src/engine/{GameAppContext,input/InputManager,audio/SoundEngine,ui/UIOverlay,scenes/{BootScene,TitleScene,Map1PtitScene,Map2GateScene,Map3DayScene,Map3NightScene}}.ts`, `public/assets/maps/*`, `public/assets/sprites/*.png`.
- **Tệp bảo vệ:** `public/assets/maps/ĐỀ TRIẾT.doc` (loại trừ trong `.gitignore`), `PROMPT_BAN_GIAO_RED_DRESS.txt`, `map1_ptit_bg_layer1*.png`. Cấm khôi phục từ sổ cũ: `705`, `II→III→I`, 3 kết thúc cũ, chọn phòng ngẫu nhiên cho sổ.

## 4. Nhật ký Việc Đã Xong
- **03–04/12/2026 (Chặng 0–2):** Chốt 7 mục mở, lập 12 tài liệu, dựng Figma UI + 16 model 2D, sinh tileset/sprite/3 bản đồ Tiled, dựng Phaser 3 Ban ngày.
- **07/12/2026 (Chặng 3):** Dựng trọn vẹn `Map3NightScene` (bóng tối/đèn pin `F`, vùng sáng điện, tinh thần, sức chạy, rượt tập & nấp tập, AI Ma áo đỏ dẫn hướng ngầm, ghép 3 Mảnh, Sổ định mệnh, Khóa số/Cầu dao/Két, 5 kết thúc + `to be continue...`, Menu nhảy 5 chặng nội bộ cách ly `qa_temp_slot.json`). Bằng chứng: `tsc --noEmit` 0 lỗi, `npm run build` (`4.13s`), `npm test` **18/18 đạt (`5/5` tệp)**, `npm run sim` **560/560 lượt không kẹt trên `map3_factory.tmj`**.

## 5. 👉 BẠN ĐANG Ở ĐÂY & Bàn giao Kỹ thuật
- **Mốc hiện tại:** Hoàn tất toàn bộ **Chặng G0–G4** trên Godot `4.7.2`! Đã xuất thành công `godot/build/RED-DRESS-2005.exe` (`109.6 MB`), lưu bền vững tại `%APPDATA%\RED-DRESS-2005\`, gắn `UpdaterClient.gd` + `release-manifest.json`, và chạy đạt **135/135** bài kiểm thử tự động (`TestCoreRules` 48 + `TestDayScenes` 43 + `TestNightAndAI` 31 + `TestPlatformAndUpdater` 13, 0 lỗi). Bản Phaser cũ tại thư mục gốc vẫn giữ nguyên làm đối chiếu; `ĐỀ TRIẾT.doc` nguyên vẹn.
- **Việc còn lại trước khi gửi Beta:** Chủ dự án bấm thử `godot/build/RED-DRESS-2005.exe` trên Windows 11, cập nhật URL repo GitHub thật vào `UpdaterClient.gd` (`DEFAULT_MANIFEST_URL`) & `release-manifest.json`, và (nếu muốn) gắn bộ âm thanh SFX/BGM thật + tắt nút QA Menu ở bản phát hành chính thức.

# Project Memory — RED-DRESS (2005)

> Đồng bộ 100% với [.agents/PROJECT_MEMORY.md](./.agents/PROJECT_MEMORY.md). Nguồn chi tiết từng mảng xem danh mục tại [README.md](./README.md).

## 1. Tóm tắt Sản phẩm & Quy tắc Đã chốt (Cập nhật 24/12/2026)
- **Game:** `RED-DRESS (2005)` (`LONG AN — NĂM 2005`), Windows 11, chơi một người cục bộ, 2D pixel art 3/4, kinh dị sinh tồn + giải đố thời gian thực, hài miền Tây ban ngày dừng khi rượt thật, đủ **5 kết thúc**.
- **Engine chính (`ADR-012`):** **Godot 4.7.2** tại `godot/` (xuất trực tiếp `godot/build/RED-DRESS-2005.exe`). **Đối chiếu kiểm chuẩn:** Bản Phaser 3 cũ tại `src/` (`18/18` Vitest + `560/560` sim) và bộ Figma `https://www.figma.com/design/jIIELtn1BlkSesYLTmS9oZ` (3 màn UI + 16 model 2D).
- **3 Map & Bản vẽ đã dựng:** `map1_ptit.tmx/.tmj`, `map2_gate.tmx/.tmj`, `map3_factory.tmx/.tmj` (**dạng nhánh tách cánh nối bằng hành lang**, `60×45` ô, dùng chung ngày/đêm, 3 tuyến tuần, 5 điểm nấp, Phòng Quản lý là Khu An Toàn). Chủ dự án mở **Tiled** chỉnh sửa trực tiếp.
- **Quyết định đã chốt ([DECISIONS.md](./DECISIONS.md) ADR-001..013):** Chân tướng 1 (có sổ) không chiếu hồi tưởng 2002 (giữ riêng cho Chân tướng 2); hiện màn đen `to be continue...` ở cả 4 nhánh thoát; giữ tên «Hồ sơ dang dở»; sợi chỉ đỏ Cô Ba chỉ tạo không khí ban ngày; không hiện phím cảm ứng ảo trên Windows v1; Menu nhảy 5 chặng cách ly vào `qa_temp_slot.json`; cứu bản lỗi bằng bản ổn định số phiên bản cao hơn + link cài đè giữ nguyên file lưu; chuyển chính sang Godot 4.7.2; xóa vỏ rỗng `rr-project/`; điều phối PM ↔ Worker qua `.agents/pm/BOARD.md`.

## 2. 4 Luật Vàng (Golden Rules)
1. **Khóa quyền viết mã:** Không tự ý viết mã hay đổi phạm vi khi chưa được chủ dự án cho phép rõ ràng; luôn trình đề xuất rõ ràng trước khi làm chặng mới.
2. **Chỉ đánh dấu `[x]` sau kiểm chứng thật:** Đủ 4 tầng kiểm thử ([TESTING.md](./TESTING.md)), không ghi số liệu đoán/chưa chạy.
3. **Một nguồn chính thức & đồng bộ 4 tệp nhớ:** Sau mỗi chặng/phiếu đạt, PM (Single Writer) đồng bộ `TASKS.md`, `HUONG_DAN_CHO_TOI.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md` và dời `👉 BẠN ĐANG Ở ĐÂY`.
4. **Bảo vệ dữ liệu & tài nguyên:** Tách sạch 4 tệp dữ liệu cục bộ; không viết cứng tọa độ bản đồ Tiled; **tuyệt đối không chạm tệp ngoài game `ĐỀ TRIẾT.doc`**.

## 3. Kiến trúc & Tệp Bảo vệ
- **Bản Godot chính (`godot/`):** `scenes/` (`Boot`, `TitleMenu`, `Map1Ptit`, `Map2Gate`, `Map3Day`, `Map3Night`, `ui/GameHUD`, `ui/NightUI`), `scripts/{core,maps,ai,audio,ui,platform}`, `assets/{maps,sprites,audio}` (16 WAV + `PROVENANCE.md`, 3 tranh 2002, 3 mảnh giấy rách, jumpscare), `tests/` (5 bộ test), `export_presets.cfg`.
- **Kho đối chiếu (`src/`, `tests/`, `public/assets/maps/`):** Luật lõi TypeScript + `tiled-loader.ts` + `validator.ts` + bộ giả lập 560 lượt không kẹt.
- **Tệp bảo vệ & Cấm khôi phục:** `public/assets/maps/ĐỀ TRIẾT.doc` (loại trừ trong `.gitignore`), `PROMPT_BAN_GIAO_RED_DRESS.txt`, `map1_ptit_bg_layer1*.png`. Cấm khôi phục từ sổ cũ: `705`, `II→III→I`, 3 kết thúc cũ, chọn phòng ngẫu nhiên cho sổ.

## 4. Nhật ký Việc Đã Xong
- **03–07/12/2026 (Chặng 0–3 & G0–G4):** Chốt 12 tài liệu, Figma UI + 16 model, 3 map Tiled, bản đối chiếu Phaser (`18/18` Vitest, `560/560` sim), chuyển trọn vẹn sang Godot `4.7.2` (`135/135` test) và xuất `.exe` + `UpdaterClient.gd`.
- **15/12/2026 (G5 + G6 + Playtest 22:15):** Sửa 10 lỗi G5 (BFS `60×45`, chống kẹt reload, bàn phím 100%, ẩn `QaBtn` bản release), hoàn thiện G6 (3 tranh 2002, 3 mảnh giấy rách, `ToBeContinueOverlay`, 16 WAV + `PROVENANCE.md`), và tinh chỉnh playtest (`CircleShape2D(4.5)`, bỏ 75 ô `GID 9`, dời bàn `GID 20`, bỏ `RoomLabels`, `NightDarkness` đen tuyệt đối + `FeetGlow`, jumpscare toàn màn hình).
- **24/12/2026 (G6.5 — `TASK-001` ĐẠT, commit `60fc299`):** Đồng bộ `map3_factory.tmx` khớp 100% `.tmj` (0 sai lệch 4 lớp tile, 47/47 đối tượng), xóa `rr-project/`, tái kiểm chứng **176/176** Godot (`54+43+48+13+18`) + `tsc` 0 lỗi + **18/18** Vitest + **560/560** sim, xuất lại `godot/build/RED-DRESS-2005.exe` (`24/12 14:01:40`, `111,732,840` byte, `--headless --quit` mã `0`), SHA-256 3 tệp dữ liệu tại `%APPDATA%\RED-DRESS-2005\` bất biến 100%.

## 5. 👉 BẠN ĐANG Ở ĐÂY & Bàn giao Kỹ thuật
- **Mốc hiện tại (24/12/2026 — Chặng `G7`):** Đã khóa mốc an toàn `60fc299`. Chờ chủ dự án bấm thử tay `godot/build/RED-DRESS-2005.exe` bản `24/12/2026` trên Windows 11 (Kiểm thử Tầng 4) và mở thử `public/assets/maps/map3_factory.tmx` trên Tiled.
- **Bước kế tiếp (sau khi Tầng 4 đạt):** Chủ dự án chốt URL repo GitHub thật để PM phát **`TASK-002`** (`Release & GitHub Worker`) thay placeholder `OWNER/RED-DRESS-2005` & `REPLACE_WITH_REAL_SHA256_AFTER_RELEASE` trong `release-manifest.json` / `UpdaterClient.gd`, đồng thời bổ sung `include_filter=""` trong `godot/export_presets.cfg` để sạch cảnh báo export.

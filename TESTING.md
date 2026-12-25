# TESTING — Chiến lược Kiểm thử 4 Tầng RED-DRESS (2005)

> Đây là **nguồn chính thức duy nhất** cho phương pháp kiểm thử, tiêu chí chứng minh bằng số liệu thật và tách bạch dữ liệu thử nghiệm. Luật kiểm thử tham chiếu từ [REQUIREMENTS.md](./REQUIREMENTS.md) và [DEPLOYMENT.md](./DEPLOYMENT.md).

---

## Nguyên tắc Bắt buộc về Bằng chứng Kiểm thử

1. **Không bao giờ ghi số liệu ước lượng hoặc chưa chạy:** Mọi kết quả đánh dấu đạt đều phải đi kèm lệnh đã chạy, ngày chạy và kết quả đo thật.
2. **Tách sạch kết quả beta khỏi lượt nhảy chặng nội bộ:** Thời lượng chơi, lỗi gặp phải và tỷ lệ mở kết thúc của người chơi beta (đi từ đầu đến cuối) được ghi riêng bảng với các lượt dùng Menu nhảy 5 chặng.
3. **Chỉ đánh dấu `[x]` trong [TASKS.md](./TASKS.md) sau khi kiểm tra thực tế đạt.**

---

## Tầng 1 — Kiểm thử Luật riêng (Unit Tests cho Tầng Lõi `src/core` & `src/platform`)

Chạy nhanh hoàn toàn không cần mở giao diện game (`npm test`):
- **Lưu & khôi phục:** Ghi đè ô lưu chỉ xảy ra khi xác nhận; «Chơi mới» không tự xóa ô cũ; thoát chưa lưu kích hoạt hộp xác nhận; tải lưu giữa đêm hồi đầy tinh thần & sức chạy.
- **Cách ly dữ liệu:** Nhảy 5 chặng ghi vào `qa_temp_slot.json`, xác nhận `save_slot.json`, `endings_history.json`, `settings.json` không đổi byte nào.
- **Mảnh ký ức & Sổ định mệnh:** Không cho mở màn ghép khi < 3 mảnh; giữ trạng thái xếp dở khi đóng/mở Tab; chỉ cho lấy Cuốn sổ định mệnh sau khi ghép đúng cả 3 mảnh.
- **Câu đố:** Khóa số và Cầu dao giữ tiến độ khi thoát `Esc`; gạt sai báo lỗi bước sai nhưng giữ nguyên bước đúng; tắt điện không xóa tiến độ cầu dao; mở két đòi đủ điều kiện (có sổ + có điện + đúng mã).
- **5 kết thúc & hậu truyện:** Xác minh điều kiện phân nhánh của cả 5 kết thúc; màn `to be continue...` chỉ kích hoạt ở 4 nhánh thoát thân; *Chân tướng 1 (có sổ)* không chiếu hồi tưởng 2002, *Chân tướng 2* có chiếu hồi tưởng 2002; bỏ qua cảnh vỡ kính vẫn vào đoạn rượt tập nếu lượt đó chưa hoàn thành phần tập.
- **Chính sách cập nhật:** Kiểm tra đủ 6 trạng thái (mất mạng khi mở, GitHub lỗi khi chưa biết bản bắt buộc, có bản mới bắt buộc, tải lỗi giữ bản cũ, mở lại vẫn khóa dính khi đã biết bản bắt buộc, gỡ khóa khi xác nhận bản lỗi đã rút và bản đang cài được phép).

---

## Tầng 2 — Hàng trăm Lượt Giả lập Không Kẹt (Headless Reachability Simulation)

**Bắt buộc chạy và đạt 100% trước khi ghép hoàn thiện giao diện phức tạp:**
- Đọc trực tiếp đồ thị phòng, cửa, chỗ nấp, vật phẩm và tuyến tuần từ tệp Tiled thật (`map3_factory.tmx`).
- Chạy **tối thiểu 300 lượt giả lập tự động** phủ qua các kịch bản:
  - Bỏ qua toàn bộ trò chuyện tùy chọn ban ngày (Chị Tư, Cô Ba, Sen Lei, Su Ân).
  - Các tổ hợp thu thập `0`, `1`, `2`, `3` Mảnh ký ức, trạng thái chưa ghép / đã ghép / đã lấy sổ / chưa lấy sổ, và cả 2 lối thoát (Cửa chính & Cổng phụ).
  - Đoạn rượt tập: chứng minh hành lang từ vị trí vỡ kính tới Tủ nấp tập ngắn hơn quãng đường chạy tối đa trước khi cạn sức.
  - Kiểm chứng điểm sinh Ma áo đỏ khi tải lại bản lưu giữa đêm luôn nằm ngoài Phòng Quản lý và đủ xa cửa.
- **Tiêu chí đạt Tầng 2:** `0` lượt bị kẹt đường (soft-lock), cả **5 kết thúc đều đạt được**, và mọi lỗi bản đồ khi chủ dự án tự sửa Tiled đều bị `validator.ts` bắt được rõ ràng.

---

## Tầng 3 — Kiểm thử Kết hợp (Integration: Lưu / Khôi phục / Mạng / Cập nhật)

- Kiểm thử lưu → đóng ứng dụng → mở lại → tải đúng trạng thái câu đố, vật phẩm và vị trí ma ngoài khu an toàn.
- Kiểm thử mất mạng **sau khi đã vào lượt chơi** → game vẫn chạy, lưu và kết thúc bình thường.
- Mô phỏng phản hồi GitHub cục bộ (mock server):
  - Trả về bản mới bắt buộc → thử bấm cập nhật 1 lần.
  - Ngắt giữa chừng lúc tải cập nhật → kiểm tra bản cũ và `save_slot.json` nguyên vẹn 100%.
  - Trạng thái rút bản lỗi → kiểm tra máy ở bản ổn định được gỡ chặn ở lần kiểm tra thành công tiếp theo.

---

## Tầng 4 — Bấm thử Thực tế trên Windows 11 & Nhóm Beta

### Checklist kiểm tra tay trên Windows 11 thật
- [ ] Hiển thị tiếng Việt đủ dấu trên toàn bộ màn hình (menu, thoại, bong bóng, sổ tay, gợi ý, thông báo lỗi) — không mất dấu, không tràn hộp, không che đường chạy.
- [ ] Viền màn hình chớp đỏ theo nhịp tim khi ma ở gần: nhịp chớp vừa mắt, chữ và nút chính vẫn dễ đọc.
- [ ] Chơi 100% bằng bàn phím (`WASD`/mũi tên, `Shift`, `E`, `F`, `Tab`, `Esc`), không cần chuột trong màn chơi, không xuất hiện phím cảm ứng ảo trên Windows.
- [ ] Thử mở `map3_factory.tmx` bằng phần mềm **Tiled**, dời thử 1 vật phẩm/tủ nấp, lưu lại và mở game xác nhận thay đổi có hiệu lực ngay.
- [ ] Diễn tập phát hành & rút bản lỗi trong **≤ 1 phút** trên GitHub thật + diễn tập đường cứu người đã lỡ cài bản lỗi (xác nhận không mất `save_slot.json` và `settings.json`).

### Bảng ghi nhận kết quả thực tế *(Chỉ ghi số liệu đo thật sau khi chạy)*

| Tầng kiểm thử | Ngày chạy | Phiên bản | Kết quả đo thật | Bằng chứng / Ghi chú |
| :--- | :---: | :---: | :--- | :--- |
| Tầng 1 (Luật riêng) | 07/12/2026 | `0.3.0-night` | **Đạt 18/18 bài test** (`5/5` tệp test), `tsc --noEmit` 0 lỗi | Lệnh `npm run typecheck` và `npm test` (phủ lưu/ghi đè, cách ly Menu nhảy 5 chặng nội bộ `qa_temp_slot.json`, khôi phục Đêm Ngày 3, ghép mảnh, câu đố, AI ma, 5 kết thúc, 7 trạng thái cập nhật GitHub). |
| Tầng 2 (Giả lập ≥300 lượt) | 07/12/2026 | `0.3.0-night` | **Đạt 560/560 lượt, 0 kẹt đường trực tiếp trên tệp Tiled thật `map3_factory.tmj` (`60×45` ô)** | Lệnh `npm run sim` và `npm test` đọc trực tiếp `public/assets/maps/map3_factory.tmj` qua `tiled-loader.ts` (bỏ qua 100% thoại tùy chọn ban ngày; đủ cả 5 kết thúc); kèm `npm run build` thành công (`4.13s`, 0 lỗi kiểu). |
| Tầng 3 (Kết hợp Lưu/Mạng/Cập nhật — G6) | 15/12/2026 | `0.1.0-godot-g6` | **Đạt `177/177` Godot tests** + `npm test` **18/18** + `npm run sim` **560/560** | Kiểm chứng render OpenGL ảnh chụp Đợt 1 & Đợt 2 (`w2_01`–`w2_07`) trước đợt tinh chỉnh playtest 22:15. |
| Tầng 3 (Tái kiểm chứng hậu Playtest 15/12 — G6.5 / `TASK-001`) | 24/12/2026 | `0.1.0-godot-g6.5` (`60fc299`) | **Đạt `176/176` Godot tests** (`TestCoreRules` 54, `TestDayScenes` 43, `TestNightAndAI` 48, `TestPlatformAndUpdater` 13, `TestAudioSystem` 18) + `tsc --noEmit` 0 lỗi + `npm test` **18/18** + `npm run sim` **560/560** | Xuất lại `RED-DRESS-2005.exe` mới nhất (`24/12 14:01:40`, `111,732,840` byte, `--headless --quit` mã `0`), đồng bộ `map3_factory.tmx` khớp 100% `.tmj` (0 sai lệch 4 lớp tile & 47 đối tượng), xóa `rr-project/`, SHA-256 3 tệp dữ liệu tại `%APPDATA%\RED-DRESS-2005\` bất biến 100%. *(Bằng chứng: `.agents/pm/reports/REPORT-001-sync-test-build-commit.md`.)* |
| Tầng 3 (Dọn nền móng & CI — G6.6 / `TASK-002`) | 24/12/2026 | `0.1.0-godot-g6.6` | **Đạt `21/21` Vitest (`6/6` tệp, gồm `asset-sync.test.ts` 3/3)** + `tsc --noEmit` 0 lỗi + `npm run sim` **560/560** + `TestPlatformAndUpdater.gd` **13/13** | Xuất lại `RED-DRESS-2005.exe` (`24/12 14:48:09`, `111,732,856` byte, exit `0`, **0 cảnh báo `include_filter`**); cập nhật URL `Willy2101/Red-dress`, thêm `.github/workflows/ci.yml`, đổi remote `main` → `origin`. *(Bằng chứng: `.agents/pm/reports/REPORT-002-foundation-sync-ci-cleanup.md`.)* |
| Tầng 3 (Nâng cấp Front-End UI/UX & VFX 2D — G7.2a / `TASK-005`) | 25/12/2026 | `0.1.0-godot-g7.2a` | **Đạt `222/222` Godot tests** (`TestCoreRules` 54, `TestDayScenes` 69, `TestNightAndAI` 64, `TestPlatformAndUpdater` 17, `TestAudioSystem` 18) + `tsc --noEmit` 0 lỗi + `npm test` **21/21** + `npm run sim` **560/560** | Kiểm chứng trực tiếp 8/8 ảnh OpenGL `1280×720` (`ui05_01..08.png`: Theme Figma + `Be Vietnam Pro` OFL, `SettingsModal`, Tab Danh sách, Radial Vignette đè trên bảng đố, khe nan tủ nấp, bàn ghép 3 mảnh 2 cột hết lộ `112358`); SHA-256 `save_slot.json` & `endings_history.json` bất biến 100%. *(Bằng chứng: `.agents/pm/reports/REPORT-005-frontend-ui-ux-vfx-polish.md`.)* |
| Tầng 3 (Hitbox 3 Map, Dấu `!`, Chuyển cảnh Điện ảnh & 2 Tranh 2005 — G7.2b / `TASK-007`) | 25/12/2026 | `0.1.0-godot-g7.2b` | **Đạt `243/243` Godot tests** (`TestCoreRules` 54, `TestDayScenes` 88, `TestNightAndAI` 66, `TestPlatformAndUpdater` 17, `TestAudioSystem` 18) + `tsc --noEmit` 0 lỗi + `npm test` **21/21** (`asset-sync.test.ts` 3/3) + `npm run sim` **560/560** | Kiểm chứng trực tiếp 6/6 ảnh OpenGL (`t07_01..06.png`: Map 1 chặn ghế + dấu `!`, Thẻ Chương điện ảnh, cắt cảnh Letterbox `cutscene_bus_2005.png` & `cutscene_blackout_2005.png`, biển cầu dao Khu Máy may đúng vị trí, ẩn Sang trong tủ); SHA-256 cả 3 tệp dữ liệu `%APPDATA%` bất biến 100%. *(Bằng chứng: `.agents/pm/reports/REPORT-007-map-hitbox-transitions-art.md`.)* |
| Tầng 3 (Âm thanh 44.1kHz + 3 Bus & Cắt cảnh/Khung đố/Thoại 3 ngày — G7.3 / `TASK-006` + `TASK-008`) | 25/12/2026 | `0.1.0-godot-g7.3` | **Đạt `265/265` Godot tests** (`TestCoreRules` 54, `TestDayScenes` 94, `TestNightAndAI` 69, `TestPlatformAndUpdater` 17, `TestAudioSystem` 31) + `tsc --noEmit` 0 lỗi + `npm test` **21/21** + `npm run sim` **560/560** | Đo Python độc lập `16/16` WAV đạt `44100 Hz`, `0` clipping, `rain_ambience` `16.50s` & `title_bgm` `20.00s` đều `edgeJump = 0.00000`, `heartbeat` `DC = 0.00000`; kiểm chứng 4 ảnh OpenGL (`t08_01..04.png`) + `CutsceneDirector.gd` (`130` dòng) + `DayDialogues.gd`; SHA-256 cả 3 tệp `%APPDATA%` bất biến 100%. *(Bằng chứng: `REPORT-006` & `REPORT-008`.)* |
| Tầng 3 (HUD Siêu tối giản theo bản vẽ tay — G7.4a / `TASK-009` Phiên `FRONT-END`) | 25/12/2026 | `0.1.0-godot-g7.4a` | **Đạt `273/273` Godot tests** (`TestCoreRules` 54, `TestDayScenes` 97, `TestNightAndAI` 74, `TestPlatformAndUpdater` 17, `TestAudioSystem` 31) + `tsc --noEmit` 0 lỗi + `npm test` **21/21** + `npm run sim` **560/560** | Soi trực tiếp 3/3 ảnh OpenGL (`t09_01..03.png`) khớp 100% bản vẽ chủ dự án; SHA-256 3 tệp `%APPDATA%` bất biến 100%. *(Bằng chứng: `.agents/pm/reports/REPORT-009-minimal-hud.md`.)* |
| Tầng 3 (Sửa `M1–M6`, Mở rộng Map 3 `80×60` & Tự nhận BFS — G7.4c / `TASK-012` + `TASK-012b` Phiên `WORKER`) | 26/12/2026 | `0.1.0-godot-g7.4c` | **Đạt `279/279` Godot tests** (`TestCoreRules` 54, `TestDayScenes` 97, `TestNightAndAI` 80, `TestPlatformAndUpdater` 17, `TestAudioSystem` 31) + `tsc --noEmit` 0 lỗi + `npm test` **21/21** (`asset-sync` 3/3 `80×60`) + `npm run sim` **560/560** | Đồng bộ 100% 5 bản Map 3 `80×60` (`1280×960` px, `ADR-014`), `RedDressGhostAI` tự nhận `get_used_rect()` đi đủ Kho Vải/Khu Vệ sinh/Sảnh, soi ảnh `t12_*.png` đạt hết `M1–M6`; SHA-256 3 tệp `%APPDATA%` bất biến 100%. *(Bằng chứng: `REPORT-012` & `REPORT-012b`.)* |
| Tầng 4 (Windows 11 & Beta — tách nhảy chặng) | — | Chờ xuất `.exe` ở `TASK-010` Phiên `WORKER` | Chưa ghi số liệu beta người ngoài (mục tiêu tham khảo 30–45 phút/lượt thoát đầu) | Sẵn sàng xuất `RED-DRESS-2005.exe` mới nhất chứa trọn bộ `TASK-005..012b` (kể cả Map 3 `80×60`) để chủ dự án test tay Windows 11. |

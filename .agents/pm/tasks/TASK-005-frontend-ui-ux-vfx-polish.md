# TASK-005 — Cải thiện Toàn diện Giao diện UI/UX, VFX 2D & Cảm giác Người chơi (Front-End Polish)

- **Mã phiếu:** `TASK-005`
- **Trạng thái:** `READY` *(Đã gộp đủ phát hiện thực tế từ cả `REPORT-004` lẫn `REPORT-003` — Sẵn sàng chạy ngay!)*
- **Vai trò Worker:** `Front-End UI/UX & VFX Polish Worker` (Godot 4.7.2)
- **Ngày giao:** 25/12/2026
- **Mục tiêu:** Khắc phục trọn bộ lỗi UI P0/P1 và nâng cấp giao diện + VFX 2D cảm giác người chơi (`UI-01` → `UI-15`, tổng hợp từ [REPORT-004](../reports/REPORT-004-ui-ux-audio-audit.md) & [REPORT-003](../reports/REPORT-003-blind-player-playtest.md)) khớp bộ thiết kế Figma `jIIELtn1BlkSesYLTmS9oZ` & [DESIGN.md](../../../DESIGN.md), làm sạch và đẹp trước để chủ dự án dễ tự tinh chỉnh tay về sau.

---

## 1. Tóm tắt Công việc Các Worker Trước Đã Hoàn Thành

1. **`TASK-001` (`DONE` — commit `60fc299`, push `2e191c5`):** Đồng bộ `map3_factory.tmx` ↔ `.tmj`, xóa `rr-project/`, xác nhận `176/176` test Godot + `560/560` sim, xuất `RED-DRESS-2005.exe`.
2. **`TASK-002` (`DONE`):** Thêm kiểm khớp tự động `tests/asset-sync.test.ts` (`21/21` Vitest), cập nhật `README.md`/`ARCHITECTURE.md` sang Godot 4.7.2, sửa URL `Willy2101/Red-dress`, thêm `include_filter=""` trong `export_presets.cfg`, dựng GitHub Actions CI `.github/workflows/ci.yml`.
3. **`TASK-003b` (`DONE`):** Gắn `GODOT_MCP_PROJECT_PATH=C:/Red-dress/godot` vào `mcp_config.json`, thông kết nối `godot-mcp-toolkit`.
4. **`TASK-004` (`DONE` — [REPORT-004](../reports/REPORT-004-ui-ux-audio-audit.md)):** Kiểm toán chỉ đọc 6 mảng UI/UX (đối chiếu trực tiếp Figma) & 16 tệp âm thanh `.wav`, phát hiện 5 lỗi UI P0 + 5 hạng mục nâng cấp P1/P2 (`UI-01` → `UI-10`) và 8 hạng mục âm thanh (`AUD-01` → `AUD-08`, sẽ tách riêng sang phiếu Audio Worker để không đụng tệp).
5. **`TASK-003` (`DONE` — [REPORT-003](../reports/REPORT-003-blind-player-playtest.md)):** Blind Black-Box Tester đã chơi trọn vẹn từ Menu chính → Map 1 → Map 2 → Ngày 1–3 → Đêm Ngày 3 → Thoát cửa chính (`Hồ sơ dang dở`), chụp 33 ảnh thật, `0` lỗi console, `save_slot.json` nguyên vẹn. Các lỗi UI/UX/VFX thực tế từ `REPORT-003` đã được PM sàng lọc theo `DECISIONS.md` và gộp thẳng vào Nhóm 3 (`UI-11` → `UI-15`) bên dưới. *(Lưu ý: Đề xuất hiện tiến độ `1/5` ở Danh sách kết thúc bị **LOẠI BỎ** vì trái luật ẩn tổng nhánh kết thúc của `REQUIREMENTS.md`/`DESIGN.md`; lỗi hitbox map & Chú Bảy Chiều Ngày 3 tách riêng sang phiếu Gameplay/Map sau này.)*

---

## 2. Phạm vi Triển khai Chi tiết (`UI-01` → `UI-10` + VFX 2D Cảm giác Người chơi)

> **Ranh giới thiết kế bắt buộc:**
> - Đọc trước [DESIGN.md](../../../DESIGN.md), [DECISIONS.md](../../../DECISIONS.md) và [REPORT-004](../reports/REPORT-004-ui-ux-audio-audit.md).
> - **TUYỆT ĐỐI KHÔNG** khôi phục quy tắc cũ ở `DECISIONS.md` mục 2 (`705`, `II→III→I`, 3 kết thúc cũ, chọn phòng ngẫu nhiên cho sổ, minimap bản v1, phím cảm ứng ảo trên Windows v1, hay dòng chữ «Đang bị nhìn thấy / Đã khuất tầm nhìn»).
> - **KHÓA 3D/WebGL nặng:** Mọi VFX phải là 2D nhẹ (`CanvasItem` / shader 2D nhẹ / `Tween < 250ms`), giữ sắc nét pixel art `480×270` (`canvas_items` stretch lên `1280×720`) và `NightDarkness` đen sâu.

### Nhóm 1 — 5 Lỗi Nặng Bắt buộc (`🔴 P0`)
1. **`UI-01` (Phương án B — Điều hướng 100% Bàn phím):**
   - Nối phím `W / A / S / D` bổ sung vào `ui_up / ui_left / ui_down / ui_right` trong `godot/project.godot` (giữ nguyên phím mũi tên).
   - Sửa `GameHUD.gd:handle_esc()` để khi đang mở hộp thoại con (`choice_overlay`) từ Pause, bấm `Esc` đóng hộp thoại con và trả focus về lại `PauseOverlay` thay vì bị liệt phím.
   - Sửa Két điện tử (`NightUI.gd`) bắt phím `0–9`, `Backspace`, `Enter` trong `_input()` (chặn lan truyền `set_input_as_handled()` khi bảng Két đang mở) để bấm `Enter` nộp mã chuẩn xác, không bị nút số đang focus ăn `ui_accept`.
   - Khóa vòng focus (Focus Trap) khi mở `ModalOverlay` / `PauseOverlay` / `PuzzleOverlay` / `SettingsModal` để phím mũi tên/`Tab` không nhảy ra nút phía sau màn che.
   - Cho phép bấm `E` (`interact`) xác nhận nút tiếp tục ở cắt cảnh/thoại, và thêm viền sáng focus rõ ràng (vàng kem/đỏ sáng) trên toàn bộ nút.
2. **`UI-02` (Phương án B — Viền đỏ Nhịp tim Radial Vignette không bị che):**
   - Đưa `HeartbeatVignette` trong `NightUI.tscn` lên **TRÊN** `PuzzleOverlay` (`z_index` / thứ tự cây cao hơn) và hạ độ đục nền bảng câu đố xuống `~0.76–0.80` để người chơi vẫn cảm nhận không gian xung quanh khi giải đố.
   - Thay `ColorRect` đỏ phẳng bằng **shader 2D Radial Vignette** (hoặc texture viền mượt) chỉ chớp đỏ ở **4 mép màn hình** theo nhịp tim, giữ **tâm màn hình trong suốt 100%** để Sang chạy không bị lóa/mờ.
3. **`UI-03` (Phương án B — Bịt lộ đáp án Két & Nâng cấp bàn Ghép 3 Mảnh):**
   - Sửa ngay dòng `NightUI.gd:427`: **XÓA** chữ lộ đáp án `112358`, chỉ giữ gợi ý nhòe **`1 ? ? 3 5 ?`** kèm lời nhắc tìm ghi chú quy luật số tại bàn Chủ xưởng.
   - Đổi nhãn nút chọn mảnh trong bảng Ghép 3 Mảnh sang trung tính (`Mảnh A`, `Mảnh B`, `Mảnh C`, bỏ câu gợi ý lộ thứ tự trên/giữa/dưới) và bố trí gọn **2 cột** (trái: khung xem ghép 3 mảnh giấy rách trực quan; phải: chọn ô & đổi chỗ nhanh bằng bàn phím, hạn chế tối đa phải cuộn).
4. **`UI-04` (Phương án B — Chống tràn khung 100% & Tách `SettingsModal.tscn` dùng chung):**
   - Tạo `godot/scenes/ui/SettingsModal.tscn` + `godot/scripts/ui/SettingsModal.gd` dùng chung cho cả `TitleMenu` và `GameHUD` (Pause), có `ScrollContainer`, ghim cố định nút `Đóng [Esc]` ở đáy, không bao giờ tràn trên `480×270`.
   - Bọc `ScrollContainer` cho vùng nội dung dài trong `ChoiceOverlay`, `DialoguePanel`, `EndingOverlay`, và để `SurvivalBars` tự giãn chiều cao theo nội dung (không khóa cứng `58px`).
5. **`UI-05` (Phương án A — Áp Toàn màn hình lúc mở & Đủ nút lỗi Cập nhật):**
   - Áp `displayMode` (`fullscreen` / `windowed`) trong `GameSession._ready()` theo `settings.json` *(chú ý: bỏ qua gọi `DisplayServer.window_set_mode` khi đang chạy `--headless` hoặc test CLI để không sinh cảnh báo/lỗi headless)*.
   - Gắn đầy đủ các nút xử lý trạng thái từ `decision["buttonsVi"]` (`Kiểm tra lại`, `Chơi bản hiện tại`, `Thử cập nhật lại`, `Thoát game`, `Cập nhật ngay`) vào hộp thoại Kiểm tra cập nhật trong `TitleMenu.gd`.

### Nhóm 2 — Nâng cấp Thẩm mỹ, Bố cục Figma & Cảm giác Người chơi (`🟡 P1` + `🟢 P2` + VFX 2D)
6. **`UI-06` (Phương án A — Tab Ban ngày đủ Danh sách & Giữ số Khóa tủ điện):**
   - Khi bấm `Tab` ban ngày (`GameHUD.gd`), hiển thị rõ **Danh sách hàng hóa (`✓` / `○`)** theo tiến độ Ngày 1/2/3 ở phía trên, **Sổ tay Sang** ở phía dưới, kèm nút **`Xem gợi ý`** ngay trong bảng Tab (giữ nguyên quy tắc gợi ý không lộ đáp án bí mật).
   - Lưu trực tiếp `_combo_digits` vào `save` mỗi khi người chơi xoay `+ / -` trên Khóa số tủ điện (để `Esc` chạy ma quay lại không mất số đang xoay).
7. **`UI-07` (Phương án B — Font tiếng Việt chuẩn, Tương phản WCAG AA & Theme khớp Figma):**
   - Tích hợp 1 bộ font bản quyền mở (`SIL OFL` / `Apache 2.0`, ưu tiên `Be Vietnam Pro` hoặc `Noto Sans`) vào `godot/assets/ui/` và ghi rõ nguồn/giấy phép trong `godot/assets/ui/PROVENANCE.md`. **CẤM copy font độc quyền của Windows (`C:\Windows\Fonts\*`).** *(Nếu môi trường không có mạng để tải font OFL, ghi rõ trong báo cáo và tối ưu cỡ chữ + khoảng dòng tốt nhất có thể.)*
   - Nâng tương phản các nhãn đỏ (`TitleMenu/EraTag`, `NightUI/EndingTitle`, chữ cảnh báo) lên sáng hơn (`#F87171` / `#FCA5A5` trên nền tối `#0B0E14`, đạt WCAG AA ≥ `4.5:1`).
   - Tạo bộ `Theme` thống nhất tại `godot/assets/ui/red_dress_theme.tres` khớp Figma `00 — UI Components`: nền hộp tối sâu viền mỏng sắc nét, **Nút Chính** đỏ sẫm (`#991B1B` / `#B91C1C` hover), **Nút Phụ** xám than tối, viền sáng khi focus bằng bàn phím, bo góc gọn, đủ thoáng cho `480×270`.
8. **`UI-08` (Phương án B — Thoại Typewriter, Bong bóng cảm thán & Hết chồng Toast):**
   - Dời `ToastLabel` hết trùng vùng `OverheadBubble`.
   - Thêm hiệu ứng chạy chữ từng ký tự (**typewriter**) cho `DialoguePanel` (`~45–55` ký tự/giây; bấm `E` / `Space` lần 1 hiện trọn câu ngay lập tức, bấm lần 2 chuyển sang câu sau).
   - Thiết kế `OverheadBubble` nền trắng kem chữ tối viền mảnh (đúng `DESIGN.md` mục 2) có hiệu ứng nảy mở gọn (`<180ms`) và bám phía trên vị trí nhân vật khi khả dụng (hoặc neo gọn không bao giờ che mặt nhân vật hay đè Toast).
9. **`UI-09` (Phương án B — Bố cục HUD Ngày/Đêm chuẩn Figma & Độ nét tranh 2002):**
   - Sắp lại vị trí HUD theo đúng `DESIGN.md` & Figma `02`/`03`:
     - **Ban đêm:** `Thanh Tinh thần` kèm `%` ở góc trên-trái; `Mục tiêu hiện tại` ở góc trên-phải; `Thanh Sức chạy` ở dưới-giữa (chỉ hiện khi chạy/hồi); dải nhắc phím mờ tinh gọn ở mép đáy (`[F] Đèn pin · [E] Tương tác · [Tab] Sổ · [Esc] Tạm dừng`).
     - **Ban ngày:** Nhãn ngày/địa điểm góc trên-trái; thẻ tóm tắt Danh sách hàng hóa gọn góc trên-phải.
   - Đổi nhãn nút Kết thúc xấu (`NightUI.gd:567`) thành `"Quay lại trước đó"` đúng `REQUIREMENTS.md`.
   - Hiển thị dòng tiến trình trực quan `III ✓ → V ✓ → VIII ○` trên bảng Cầu dao.
   - Bật `texture_filter = LINEAR` riêng cho các tranh minh họa độ phân giải cao (`flashback_2002_1..3`, `jumpscare_red_dress`) để hết răng cưa khi thu nhỏ.
10. **`UI-10` (Phương án B — Bỏ qua cắt cảnh đã xem & VFX chuyển cảnh / phản hồi `<250ms`):**
    - Nối nút `[Esc/Space] Bỏ qua (đã xem)` cho các cắt cảnh thỏa `Endings.can_skip_cutscene()` (tuyệt đối giữ luật: bỏ qua cảnh vỡ kính vẫn vào đoạn rượt tập nếu chưa hoàn thành phần tập!).
    - Thêm lớp `FadeTransition` (`180ms` đen mờ mượt) khi chuyển cảnh trong `GameSession.go_to_scene()`.
    - Thêm VFX 2D phản hồi tay nhẹ (`<200ms`): rung nhẹ ngang panel khi nhập sai mật mã/gạt sai cầu dao, chuyển màu/scale nút tinh tế khi focus/press, mờ hiện êm cho modal (`<160ms`).

### Nhóm 3 — Bổ sung Thực tế từ Blind Playtest `REPORT-003` (`UI-11` → `UI-15`)
11. **`UI-11` (`🔴 P0` — Sửa triệt để `Enter` / `Esc` tại mọi bảng Menu, Cài đặt & Khóa số):**
    - Sửa lỗi nút `Đóng` đang focus ở màn `Kiểm tra cập nhật` bấm `Enter` không đóng (`pt_01`).
    - Sửa lỗi bảng `Cài đặt` (`pt_04`) và bảng `Khóa số tủ điện` (`pt_29`, dù nút ghi `Đóng (Esc)`) bấm `Esc` không đóng được — đảm bảo **100% modal có nút Đóng đều nhận `Esc` mượt mà** không cần chuột.
12. **`UI-12` (`🟡 P1` — Ẩn HUD Ban đêm & dòng `[E]` khi đang mở Modal / Cắt cảnh / Thoại):**
    - Ẩn `SurvivalBars` (`Tinh thần` / `Sức chạy`) và `ObjectivesPanel` mỗi khi bất kỳ modal nào của `GameHUD` (`CutsceneOverlay`, `PauseOverlay`, `ChoiceOverlay`, `DialoguePanel`) hoặc `NightUI` đang mở — chấm dứt hoàn toàn lỗi hộp `Sức chạy` đè chữ `"bóng người"` (`pt_17`) và đè nút `"Tiếp tục chơi"` (`pt_20`).
    - Ẩn `PromptPill` (`[E] ...`) ở đáy màn hình ngay khi `DialoguePanel` hoặc bất kỳ modal nào đang mở (`pt_08`, `pt_26`).
13. **`UI-13` (`🟡 P1` — Luồng giải đố & Kết thúc liền mạch):**
    - Trong `NightUI.gd`: ngay khi nhập đúng Khóa số `112` và bấm Mở khóa tủ điện, **tự động chuyển thẳng sang `BẢNG CẦU DAO PHÒNG ĐIỆN`** (sau ~`0.35s` hiển thị trạng thái mở khóa thành công) thay vì bắt người chơi tự đóng rồi bấm `[E]` lại (`pt_30`).
    - Cập nhật ngay danh sách Mục tiêu trên `NightUI` sau khi gạt đúng cầu dao bật điện (`III → V → VIII`) — xóa ngay dòng `Cấp điện lại ở Phòng Điện` để hiện mục tiêu thoát thân (`pt_31`).
    - Thêm **khóa chống bấm lướt (`0.6s` cooldown)** khi vào `ToBeContinueOverlay` (`to be continue...`) để phím `Space`/`E` vừa bấm ở nút `"Tiếp tục"` màn kết thúc không tự ăn sang bỏ qua màn hậu truyện (`pt_32` → `pt_33`).
14. **`UI-14` (`🟢 P2` — VFX 2D Khe nhìn tủ nấp & Nền modal sạch không lọt chữ):**
    - Khi Sang đang nấp trong tủ (`isHiding`), thay màn đỏ đặc mờ mịt (`pt_19`) bằng **lớp phủ 2D khe nan tủ tối (locker slats vignette)** giữ vùng khe nhìn mờ ở giữa kết hợp viền đỏ nhịp tim co giãn theo khoảng cách ma (không thêm chữ cảnh báo cấm).
    - Tăng độ đục nền che modal Menu chính (`alpha >= 0.88`) để chữ `RED-DRESS (2005)` phía sau không bị lọt qua (`pt_01`, `pt_04`) và chừa đệm (`padding >= 4–6px`) cho nút để viền focus trắng/vàng không bị cắt sát mép panel.
15. **`UI-15` (`🚫 Ranh giới giữ nguyên`):**
    - **KHÔNG** hiện tổng số `1/5` trong `Danh sách kết thúc` (giữ đúng luật ẩn số nhánh còn thiếu của `REQUIREMENTS.md`/`DESIGN.md`).
    - **KHÔNG** sửa tọa độ bản đồ `.tmx/.tmj` hay thêm `RoomLabels` nổi đè trên sàn map (phần lỗi hitbox biển cầu dao, Chú Bảy Chiều Ngày 3 & khối vàng điện thoại Map 1 sẽ tách sang phiếu Gameplay/Map riêng để không gây xung đột đồng bộ map).

---

## 3. File Whitelist & Forbidden Scope

- **File Whitelist (ĐƯỢC PHÉP SỬA / TẠO):**
  - `godot/project.godot` *(chỉ phần `[input]` bổ sung `WASD` vào `ui_*` và `[gui]` nếu gán `red_dress_theme.tres`)*
  - `godot/assets/ui/*` *(tạo mới: `red_dress_theme.tres`, `heartbeat_vignette.gdshader`, font OFL `.ttf`, `PROVENANCE.md`)*
  - `godot/scenes/TitleMenu.tscn`, `godot/scenes/ui/GameHUD.tscn`, `godot/scenes/ui/NightUI.tscn`, `godot/scenes/ui/SettingsModal.tscn` *(tạo mới)*
  - `godot/scripts/ui/TitleMenu.gd`, `godot/scripts/ui/GameHUD.gd`, `godot/scripts/ui/NightUI.gd`, `godot/scripts/ui/SettingsModal.gd` *(tạo mới)*
  - `godot/scripts/core/GameSession.gd` *(chỉ áp `displayMode` lúc mở và `FadeTransition` khi chuyển cảnh)*
  - `godot/tests/TestCoreRules.gd`, `godot/tests/TestDayScenes.gd`, `godot/tests/TestNightAndAI.gd`, `godot/tests/TestPlatformAndUpdater.gd` *(cập nhật/bổ sung test cho hành vi UI mới; cấm xóa hay làm yếu test hiện có)*
  - `.agents/pm/reports/REPORT-005-frontend-ui-ux-vfx-polish.md`
- **Forbidden Scope (CẤM ĐỤNG — Giữ sạch cho Audio Worker & PM):**
  - `godot/scripts/audio/*`, `godot/assets/audio/*`, `godot/tests/TestAudioSystem.gd`
  - `godot/scripts/ai/*`, `godot/scripts/maps/*` *(nếu thật sự cần 1 dòng truyền vị trí nhân vật cho OverheadBubble thì chỉ dùng API sẵn có hoặc nêu rõ trong báo cáo, không sửa logic gameplay/AI/map!)*
  - `godot/assets/maps/*`, `public/assets/maps/*`, `config/balance.json`, `src/*`, `tests/*`
  - Bộ sổ PM: `.agents/pm/BOARD.md`, `TASKS.md`, `TESTING.md`, `DECISIONS.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md`, `HUONG_DAN_CHO_TOI.md`
  - Ô lưu thật `%APPDATA%\RED-DRESS-2005\save_slot.json`, `endings_history.json`, `settings.json`.

---

## 4. Tiêu chí Hoàn thành (Definition of Done) & Lệnh Kiểm chứng Bắt buộc

1. **Đo SHA-256 `%APPDATA%\RED-DRESS-2005\save_slot.json` trước và sau** — phải bất biến 100%.
2. **Chạy thật trọn bộ 5 bài test Godot** (dùng `Godot_v4.7.2-stable_win64.exe --headless --path C:\Red-dress\godot -s res://tests/<File>.gd`):
   - `TestCoreRules.gd`, `TestDayScenes.gd`, `TestNightAndAI.gd`, `TestPlatformAndUpdater.gd`, `TestAudioSystem.gd` — **100% PASS, 0 lỗi, 0 warning parse**.
3. **Chạy thật kiểm chuẩn kho đối chiếu:**
   - `npm run typecheck` (exit `0`)
   - `npm test` (21/21 pass)
   - `npm run sim` (560/560 pass)
4. **Kiểm chứng trực quan (Screenshot):** Sau khi sửa xong (và đảm bảo `TASK-003` đã hoàn tất, không tranh phiên), chụp lại tối thiểu 5 ảnh giao diện mới (Menu chính Theme mới, HUD Ban ngày + Tab có Danh sách + Thoại Typewriter, HUD Ban đêm + Viền đỏ Radial Vignette đè trên bảng Câu đố, Bàn Ghép 3 mảnh 2 cột, `SettingsModal`) để chủ dự án xem trực tiếp trước khi tự chỉnh tay.
5. **Xuất báo cáo đầy đủ kèm log chạy thật & danh sách file sửa (`git diff --stat`) vào:**
   `.agents/pm/reports/REPORT-005-frontend-ui-ux-vfx-polish.md` *(không tự sửa sổ quản lý của PM)*.

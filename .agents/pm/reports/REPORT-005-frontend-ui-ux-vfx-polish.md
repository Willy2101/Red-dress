# REPORT-005 — Báo cáo Hoàn thiện Giao diện UI/UX & VFX 2D (`RED-DRESS 2005`)

- **Mã phiếu:** `TASK-005` ([TASK-005-frontend-ui-ux-vfx-polish.md](../tasks/TASK-005-frontend-ui-ux-vfx-polish.md))
- **Vai trò thực thi:** `Front-End UI/UX & VFX Polish Worker` (Godot 4.7.2)
- **Ngày hoàn thành:** 25/12/2026

---

## 1. Trạng thái

- **`READY_FOR_PM_REVIEW` (`PASS` — Hoàn thành trọn bộ `UI-01` → `UI-15`, 100% test tự động đạt + 8 ảnh kiểm chứng OpenGL thật)**

---

## 2. Tóm tắt Cải tiến Frontend (UI/UX & VFX 2D — Trước vs Sau)

| Hạng mục | Trước khi sửa | Sau khi triển khai `TASK-005` |
| :--- | :--- | :--- |
| **`UI-01` & `UI-11` (Bàn phím 100%, Focus Trap, `Enter`/`Esc`)** | `WASD` chưa gắn vào `ui_*`; `Esc` liệt khi mở hộp thoại con Pause, Cài đặt, Khóa số; `Enter` ở Két bị nút số ăn mất và ở `Đóng` đôi lúc trơ; focus lọt ra sau modal. | Gắn đủ `W/A/S/D` + Mũi tên vào `ui_up/down/left/right` (`project.godot`). Xử lý `Esc` & `Enter` trực tiếp trong `_input()` ở `TitleMenu`, `SettingsModal`, `GameHUD`, `NightUI` (kèm khóa chống lặp `160ms` không mở nhầm Pause). Khóa focus nền (`focus_behavior_recursive`), vòng lặp focus nút chính, và bắt `0–9`/`Backspace`/`Enter` ở Két trong `_input()` trước nút số. |
| **`UI-02` (Viền đỏ Nhịp tim Radial Vignette)** | `HeartbeatVignette` là `ColorRect` đỏ phẳng phủ đục cả tâm màn hình và nằm **dưới** `PuzzleOverlay` (alpha `0.94`) nên mất cảnh báo khi giải đố. | Viết shader 2D nhẹ `heartbeat_vignette.gdshader` (100% `GL Compatibility`) chỉ chớp đỏ ở **4 mép màn hình**, giữ tâm màn hình trong suốt 100%. Đặt `HeartbeatVignette` **lên trên** `PuzzleOverlay` và giảm nền bảng đố xuống `0.78`. |
| **`UI-03` (Bịt lộ mã Két & Bàn Ghép 3 Mảnh 2 cột)** | `NightUI.gd` lộ thẳng mật mã `112358` trong Sổ tay; bàn Ghép 3 Mảnh ghi sẵn tên/gợi ý trên-giữa-dưới và dài phải cuộn nhiều. | **Xóa sạch** chuỗi lộ `112358`, chỉ giữ gợi ý nhòe `«1 ? ? 3 5 ?»` + nhắc tìm ghi chú ở bàn Chủ xưởng. Thiết kế lại bàn Ghép 3 Mảnh dạng **2 cột gọn** (trái: 3 mảnh giấy rách trực quan; phải: nút trung tính `Mảnh A / Mảnh B / Mảnh C`, vừa khít `480×270` không cần cuộn). |
| **`UI-04` (Anti-Overflow & `SettingsModal` dùng chung)** | `ChoiceOverlay` (`140px`), `DialoguePanel` (`72px`), `EndingOverlay` (`216px`) không có cuộn; Cài đặt nhanh trong Pause tràn khung; `SurvivalBars` khóa cứng `58px`. | Tạo `SettingsModal.tscn/.gd` dùng chung cho cả `TitleMenu` & `GameHUD` (có `ScrollContainer`, ghim nút `Đóng [Esc]`, đổi chế độ màn hình tại chỗ không tái dựng phá focus). Bọc `ScrollContainer` cho `ChoiceOverlay`, `DialoguePanel`, `EndingOverlay`; để `SurvivalBars` & `StaminaPanel` tự giãn chiều cao. |
| **`UI-05` (Toàn màn hình lúc mở & Nút Cập nhật)** | `GameSession` chưa áp `displayMode` lúc mở; hộp thoại Cập nhật thiếu nút xử lý trạng thái lỗi (`Kiểm tra lại`, `Chơi bản hiện tại`, `Thử cập nhật lại`, `Thoát game`). | `GameSession._ready()` tự áp `displayMode` theo `settings.json` (có chặn an toàn khi chạy `--headless`). `TitleMenu.render_updater_decision()` tạo đủ nút từ `decision["buttonsVi"]`. |
| **`UI-06` (Tab Ban ngày & Giữ số Khóa tủ điện)** | `Tab` ban ngày trống ở Ngày 1–2 (không thấy Danh sách hàng hóa); xoay Khóa số rồi `Esc` mất số đang xoay. | `Tab` ban ngày hiển thị rõ `DANH SÁCH HÀNG HÓA (✓ / ○)` + `SỔ TAY SANG` + nút `Xem gợi ý` ngay chân bảng. Khóa số ghi thẳng `_combo_digits` vào `save` mỗi khi bấm `+ / -`. |
| **`UI-07` (Font OFL tiếng Việt, WCAG AA & Theme Figma)** | Dùng font mặc định Godot cỡ nhỏ; nhãn đỏ chưa đạt tương phản `4.5:1`; toàn bộ khung/nút xám mặc định. | Tích hợp bộ font **Be Vietnam Pro** (`Regular`, `SemiBold`, `Bold`, `SIL OFL 1.1` từ Google Fonts + `PROVENANCE.md`, 0 copy font Windows). Tạo `red_dress_theme.tres` khớp Figma `jIIELtn1BlkSesYLTmS9oZ` (nền tối sâu `#10141E`, `PrimaryButton` đỏ `#991B1B`, `Secondary` xám than `#1A2130`, viền focus vàng `#FDE047`, nhãn đỏ sáng `#F87171` đạt WCAG AA `> 6:1`). |
| **`UI-08` (Thoại Typewriter, Bong bóng & Toast)** | Thoại hiện nguyên cục; `OverheadBubble` nền tối đè `ToastLabel`. | Thêm hiệu ứng chạy chữ typewriter (`52 ký tự/giây`, bấm `E/Space` lần 1 hiện trọn câu, lần 2 chuyển câu). `OverheadBubble` nền trắng kem `#F8F4EC` chữ tối viền mảnh bám phía trên đầu Sang (`<180ms` pop-in); `ToastLabel` tách hẳn sang vùng dưới-giữa hết chồng lấn. |
| **`UI-09` (Bố cục HUD Ngày/Đêm Figma & Lọc tranh)** | Góc HUD bị đảo; thiếu `%` Tinh thần, dải nhắc phím đêm, tiến trình Cầu dao; nút Kết thúc xấu ghi sai nhãn; ảnh 2002 dùng lọc Nearest răng cưa. | Sắp chuẩn Figma: **Đêm** — `Tinh thần (%)` trên-trái, `Mục tiêu hiện tại` trên-phải, `Sức chạy [Shift]` dưới-giữa, dải nhắc phím mờ ở đáy; **Ngày** — nhãn ngày trên-trái, `DANH SÁCH HÀNG HÓA [Tab]` trên-phải. Thêm tiến trình `III ✓ → V ✓ → VIII ○` trên bảng Cầu dao; sửa nút Kết thúc xấu thành `"Quay lại trước đó"`; bật `TEXTURE_FILTER_LINEAR` cho tranh hồi tưởng 2002 & jumpscare. |
| **`UI-10` (Bỏ qua cắt cảnh đã xem & Fade `180ms`)** | Chưa nối `Endings.can_skip_cutscene()`; chuyển cảnh đột ngột; sai mật mã chưa có phản hồi thị giác. | Nối nút `[Esc / Space] Bỏ qua (đã xem)` cho cắt cảnh đã ghi `seenCutscenes` (vẫn chạy đủ callback vào đoạn rượt tập). Thêm `FadeTransition` đen mờ `180ms` (`GameSession.go_to_scene()`, bỏ qua ở headless). Thêm rung nhẹ panel (`<180ms`) khi sai mật mã/cầu dao và fade-in modal (`140ms`). |
| **`UI-12` (Ẩn HUD & `[E]` dưới Modal/Thoại)** | Hộp `Sức chạy` đè chữ cutscene (`pt_17`) & nút Pause (`pt_20`); `[E]` vẫn hiện dưới khung thoại (`pt_08`, `pt_26`). | Ẩn tự động `SurvivalBars`, `StaminaPanel`, `NightKeyBar`, `TopLeftHud`, `TopRightHud` khi mở bất kỳ modal/cutscene/bảng đố/kết thúc nào; ẩn `PromptPill` ngay khi `DialoguePanel` hoặc bất kỳ modal nào đang mở. |
| **`UI-13` (Luồng `112` → Cầu dao, Mục tiêu & Cooldown TBC)** | Mở `112` xong phải đóng mở lại; bật điện xong mục tiêu chưa đổi ngay; bấm `Space` ở kết thúc dễ lướt mất `to be continue...`. | Nhập đúng `112` tự mở thẳng `BẢNG CẦU DAO PHÒNG ĐIỆN` sau `0.35s`. Gạt đúng cầu dao/bật điện gọi ngay `_refresh_hud()` & `_refresh_powered_lights()` cập nhật mục tiêu tức thì. Thêm khóa chống bấm lướt **`0.6s` (`600ms`)** trên `ToBeContinueOverlay`. |
| **`UI-14` (VFX Khe tủ nấp 2D & Nền modal sạch)** | Trong tủ nấp tối đỏ mịt; chữ Menu chính lọt mờ qua modal; viền focus sát mép cắt góc. | Tạo shader 2D `locker_slats.gdshader` đặt trên `LockerLayer` (`layer = 9`, nằm dưới HUD để giữ rõ chữ `[E] Bước ra khỏi chỗ nấp` & `Tinh thần`) tạo khe nan tủ tối kết hợp viền đỏ nhịp tim ngoài mép. Tăng độ đục nền modal (`0.92`) + thẻ tối đặc (`0.97`) + đệm `4–8px` quanh nút để viền focus vàng trọn vẹn 4 góc. |
| **`UI-15` (Ranh giới giữ nguyên)** | — | Giữ nguyên luật ẩn tổng nhánh trong Danh sách kết thúc (không hiển thị `1/5`); không sửa map/Tiled, không thêm `RoomLabels`, không chạm Audio/AI/Gameplay. |

---

## 3. Danh sách Tệp Đã Tạo / Sửa (100% Khớp `File Whitelist`)

### Tệp tạo mới
- `godot/assets/ui/BeVietnamPro-Regular.ttf` (SIL OFL 1.1) + `.import`
- `godot/assets/ui/BeVietnamPro-SemiBold.ttf` (SIL OFL 1.1) + `.import`
- `godot/assets/ui/BeVietnamPro-Bold.ttf` (SIL OFL 1.1) + `.import`
- `godot/assets/ui/OFL.txt`
- `godot/assets/ui/PROVENANCE.md`
- `godot/assets/ui/red_dress_theme.tres`
- `godot/assets/ui/heartbeat_vignette.gdshader`
- `godot/assets/ui/locker_slats.gdshader`
- `godot/scenes/ui/SettingsModal.tscn`
- `godot/scripts/ui/SettingsModal.gd` (+ `.uid`)
- `.agents/pm/reports/REPORT-005-frontend-ui-ux-vfx-polish.md`

### Tệp chỉnh sửa trong Whitelist
- `godot/project.godot` *(chỉ `[gui]` gán `red_dress_theme.tres` và `[input]` thêm `WASD` + Arrows cho `ui_*`)*
- `godot/scenes/TitleMenu.tscn`, `godot/scripts/ui/TitleMenu.gd`
- `godot/scenes/ui/GameHUD.tscn`, `godot/scripts/ui/GameHUD.gd`
- `godot/scenes/ui/NightUI.tscn`, `godot/scripts/ui/NightUI.gd`
- `godot/scripts/core/GameSession.gd` *(chỉ `apply_display_mode()` & `FadeTransition`)*
- `godot/tests/TestDayScenes.gd`, `godot/tests/TestNightAndAI.gd`, `godot/tests/TestPlatformAndUpdater.gd` *(bổ sung 46 assert kiểm UI-01..15, giữ nguyên 100% test cũ)*

### Trích xuất `git status --short -- godot/` & `git diff --stat -- godot/`
*(Lưu ý: `godot/export_presets.cfg` và `godot/scripts/platform/UpdaterClient.gd` là thay đổi có sẵn từ `TASK-002` chưa commit trước phiên này; Worker `TASK-005` không sửa 2 tệp đó.)*
```text
 godot/project.godot                     |  28 ++
 godot/scenes/TitleMenu.tscn             |  73 ++--
 godot/scenes/ui/GameHUD.tscn            | 251 +++++++++++---
 godot/scenes/ui/NightUI.tscn            | 181 +++++++---
 godot/scripts/core/GameSession.gd       |  56 +++
 godot/scripts/ui/GameHUD.gd             | 549 ++++++++++++++++++++++-------
 godot/scripts/ui/NightUI.gd             | 588 ++++++++++++++++++++++++++------
 godot/scripts/ui/TitleMenu.gd           | 237 ++++++++-----
 godot/tests/TestDayScenes.gd            |  79 ++++-
 godot/tests/TestNightAndAI.gd           |  93 ++++-
 godot/tests/TestPlatformAndUpdater.gd   |  41 ++-
?? godot/assets/ui/
?? godot/scenes/ui/SettingsModal.tscn
?? godot/scripts/ui/SettingsModal.gd
?? godot/scripts/ui/SettingsModal.gd.uid
```

---

## 4. Bằng chứng Kiểm chứng Thực tế

### 4.1. Bộ Kiểm thử Tự động (100% PASS, 0 lỗi, 0 warning parse, 0 rò rỉ)
- **Godot 4.7.2 (5/5 bộ test — tổng `222/222` đạt):**
  - `TestCoreRules.gd`: **`54 passed, 0 failed`** (`EXIT=0`)
  - `TestDayScenes.gd`: **`69 passed, 0 failed`** (`EXIT=0`, tăng +26 assert UI mới)
  - `TestNightAndAI.gd`: **`64 passed, 0 failed`** (`EXIT=0`, tăng +16 assert UI/VFX/puzzle mới)
  - `TestPlatformAndUpdater.gd`: **`17 passed, 0 failed`** (`EXIT=0`, tăng +4 assert updater/endings mới)
  - `TestAudioSystem.gd`: **`18 passed, 0 failed`** (`EXIT=0`)
- **Kho đối chiếu TypeScript & Giả lập không kẹt đường:**
  - `npm run typecheck`: **`EXIT=0`** (0 lỗi `tsc --noEmit`)
  - `npm test`: **`21 passed (21)`** trên `6/6` tệp test (gồm `asset-sync.test.ts` 3/3)
  - `npm run sim`: **`560/560` lượt đạt (`0` lượt kẹt)**, đủ 5 kết thúc (`bad_ending: 160`, `thoat_than_trong_dem: 80`, `ho_so_dang_do: 80`, `chan_tuong_1: 160`, `chan_tuong_2: 80`)

### 4.2. Kiểm chứng SHA-256 Dữ liệu Người chơi Thật (`%APPDATA%\RED-DRESS-2005\`)
| Tệp dữ liệu | SHA-256 Trước `TASK-005` | SHA-256 Sau `TASK-005` | Kết quả |
| :--- | :--- | :--- | :---: |
| `save_slot.json` | `37017673ADA445A5E2CA4D5916FD619825FE1467336478A8206EEEF94FC10342` | `37017673ADA445A5E2CA4D5916FD619825FE1467336478A8206EEEF94FC10342` | **BẤT BIẾN 100%** |
| `endings_history.json` | `F0EB37B0FD9B5AC82BE80B4DCB5A91C63BE799DC0BBE5784934CCE60DE8BAFE0` | `F0EB37B0FD9B5AC82BE80B4DCB5A91C63BE799DC0BBE5784934CCE60DE8BAFE0` | **BẤT BIẾN 100%** |
| `settings.json` | `80F5A0D35A668F2346198652A0072044304F52E8A0F6D1DB9E15221CB58DF69C` | `80F5A0D35A668F2346198652A0072044304F52E8A0F6D1DB9E15221CB58DF69C` | **BẤT BIẾN 100%** |

### 4.3. 8 Ảnh Chụp Màn hình OpenGL Thật (`1280×720`, GL Compatibility — Đã tự soi từng ảnh)
Toàn bộ ảnh lưu tại `C:\Users\phamp\AppData\Roaming\RED-DRESS-2005\screenshots\`:
1. `ui05_01_title_menu.png` — Menu chính Theme Figma mới, font tiếng Việt `Be Vietnam Pro` sắc nét đủ dấu, `LONG AN — NĂM 2005` sáng dễ đọc (WCAG AA), nút chính đỏ sẫm + viền focus vàng `#FDE047` rõ nét không cắt mép.
2. `ui05_02_settings_modal.png` — `SettingsModal` dùng chung: nền tối sạch 0 lọt chữ phía sau, 3 thanh trượt đỏ gọn không tràn khung/không thừa thanh cuộn, nút `Đóng [Esc]` ghim cố định ở đáy.
3. `ui05_03_day_hud_dialogue_bubble.png` — HUD Ban ngày tách góc chuẩn Figma (`MAP 3 · NGÀY 1` trái + `DANH SÁCH HÀNG HÓA [Tab]` phải), `OverheadBubble` trắng kem viền tối gọn phía trên Sang, `DialoguePanel` tiếng Việt sắc nét và **đã ẩn sạch** `[E]` `PromptPill` phía dưới.
4. `ui05_04_day_tab_checklist.png` — Tab Ban ngày hiện đủ `DANH SÁCH HÀNG HÓA (✓ / ○)` + `SỔ TAY SANG` + dòng `Gợi ý:` xanh lá sau khi bấm `Xem gợi ý`, HUD nền ẩn hoàn toàn dưới modal.
5. `ui05_05_night_hud_radial_vignette.png` — HUD Ban đêm chuẩn Figma (`Tinh thần 74%` góc trên-trái đổi đỏ khi giảm, `MỤC TIÊU HIỆN TẠI` góc trên-phải, `Sức chạy [Shift]` + `Thở gấp!` dưới-giữa) cùng `HeartbeatVignette` chớp đỏ 4 mép giữ tâm hành lang trong suốt 100%.
6. `ui05_06_night_locker_slats.png` — VFX 2D khe nan tủ nấp (`LockerLayer` layer 9 nằm dưới HUD) cho khe nhìn mờ qua nan tủ kết hợp viền đỏ nhịp tim, chữ `Tinh thần 80%`, `Mục tiêu` và `[E] Bước ra khỏi chỗ nấp` vẫn sáng rõ hoàn toàn, 0 chữ cảnh báo cấm.
7. `ui05_07_night_breaker_vignette_top.png` — `BẢNG CẦU DAO PHÒNG ĐIỆN` với tiến trình `III ✓ → V ✓ → VIII ○`, nền mờ `0.78`, **viền đỏ Radial Vignette hiện rõ TRÊN bảng đố**, và HUD `Tinh thần`/`Mục tiêu` đã ẩn sạch không đè chữ.
8. `ui05_08_night_fragment_2col.png` — Bàn Ghép 3 Mảnh **2 cột gọn vừa khít không cuộn** (trái: 3 mảnh giấy rách; phải: nút trung tính `Mảnh A / B / C`), dòng Cuốn sổ chỉ hiện gợi ý nhòe `«1 ? ? 3 5 ?»` (**không còn lộ `112358`**).

---

## 5. Xác nhận An toàn & Kỷ luật Phạm vi

- **Không sửa Audio:** 0 thay đổi tại `godot/scripts/audio/*`, `godot/assets/audio/*`, `godot/tests/TestAudioSystem.gd`.
- **Không sửa Logic lõi / AI / Map / Kho đối chiếu:** 0 thay đổi tại `GameState.gd`, `Puzzles.gd`, `Endings.gd`, `SaveManager.gd`, `QAJump.gd`, `RedDressGhostAI.gd`, `Map*.gd`, `godot/assets/maps/*`, `public/assets/maps/*`, `src/*`, `tests/*`.
- **Không sửa Sổ quản lý PM:** 0 thay đổi tại `.agents/pm/BOARD.md`, `TASKS.md`, `TESTING.md`, `DECISIONS.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md`, `HUONG_DAN_CHO_TOI.md`.
- **Không vi phạm luật game (`DECISIONS.md` & `UI-15`):** Không nút cảm ứng ảo Windows v1; không hiện dòng «Đang bị nhìn thấy»; không hiện tổng `1/5` trong Danh sách kết thúc; không khôi phục mã cũ `705`, `II→III→I` hay 3 kết thúc cũ; không chạm `ĐỀ TRIẾT.doc`.
- **Không chạy `git commit`:** Chờ PM nghiệm thu, gom/chốt và đồng bộ sổ nhớ.

---

## 6. Đề xuất Phối hợp cho PM & Lưu ý Tự kiểm Tay

1. **Cho `TASK-006` (Audio Worker):** `TitleMenu.gd` đã có `fade_out_bgm()` ở nhánh QA Jump; phần rò rỉ mưa/chuông điện thoại khi thoát về Menu và chuẩn hóa 3 Audio Bus (`Master/Music/SFX`) vẫn giữ nguyên sạch cho Audio Worker xử lý tập trung tại `SoundEngine.gd`.
2. **Cho `TASK-007` (Gameplay/Map Worker):** Các lỗi tách từ `REPORT-003` ngoài phạm vi Frontend (nhãn thoại meta `(Bảo vệ — Ngày 1 khỏe mạnh)` trong `Map3Day.gd`, ẩn Chú Bảy Chiều Ngày 3, hitbox biển cầu dao, điểm lưu Ngày 2/3, sprite điện thoại Map 1) chưa đụng vào theo đúng Whitelist.
3. **Điểm chủ dự án nên bấm thử trực tiếp trên Windows 11:** Chạy thử từ Menu chính → Cài đặt → Ban ngày → Đêm Ngày 3 bằng **100% bàn phím (`WASD` + `E` + `Tab` + `Esc` + `0–9` + `Enter`)** để tự cảm nhận tốc độ chạy chữ typewriter (`52 ký tự/giây`), độ đậm viền đỏ nhịp tim và độ tối khe nan tủ nấp theo gu riêng trước khi tự tinh chỉnh thêm.

# REPORT-004 — Báo cáo Kiểm toán Chuyên sâu UI/UX & Âm thanh `RED-DRESS (2005)`

- **Mã phiếu:** `TASK-004` ([TASK-004-ui-ux-audio-audit.md](../tasks/TASK-004-ui-ux-audio-audit.md))
- **Vai trò thực thi:** `UI/UX & Audio Audit Specialist`
- **Ngày kiểm toán:** 25/12/2026
- **Trạng thái:** **`READY_FOR_PM_REVIEW` (`PASS` — 100% Chỉ đọc & Đo thật)**
- **An toàn chạy song song:** **Tuyệt đối không gọi bất kỳ công cụ nào của `godot-mcp-toolkit`**, không chạy Godot CLI / export, không sửa bất kỳ tệp game hay sổ quản lý nào của PM.
- **Đối chiếu Figma:** Đã kết nối đọc trực tiếp tài liệu Figma `jIIELtn1BlkSesYLTmS9oZ` (trang `0:1: RED-DRESS (2005) — UI & 2D Models`) cùng `DESIGN.md`, `REQUIREMENTS.md` và `DECISIONS.md`.

---

## Tóm tắt Điều hành (Đọc nhanh trong 30 giây)

- **UI/UX:** Game đã chạy đủ khung chức năng cốt lõi và giữ tốt các quy tắc cấm (`DECISIONS.md` mục 2), **nhưng đang có 4 lỗi trải nghiệm lớn cần xử lý sớm**:
  1. Bảng tra phím ghi dùng `WASD` chọn nút menu/câu đố, nhưng game **chưa nối `WASD` vào `ui_up/down/left/right`** (người chơi bấm `W/S/A/D` trong menu bị trơ).
  2. Lớp nền đen `0.94` của bảng Câu đố nằm **đè lên trên lớp viền đỏ nhịp tim**, khiến khi giải Khóa số/Cầu dao/Két lúc ma đang đi tuần, người chơi bị **mất cảnh báo thị giác**.
  3. Màn `Tab` ban đêm ở `NightUI.gd:411` **lộ thẳng đáp án mật mã két `112358`** thay vì chỉ ghi gợi ý nhòe `1 ? ? 3 5 ?`; còn màn `Tab` ban ngày lại **không hiển thị Danh sách hàng hóa**.
  4. Chưa gắn font tiếng Việt riêng (đang dùng font mặc định Godot ở cỡ rất nhỏ `7–10`), một số hộp thoại (`ChoiceOverlay` / Cài đặt nhanh, `DialoguePanel`, `EndingOverlay`) **không có vùng cuộn** nên dễ tràn khung, và màu chữ đỏ tiêu đề trên nền tối chưa đạt chuẩn dễ đọc WCAG AA (`4.5:1`).
- **Âm thanh:** Đủ `16/16` tệp `.wav` sạch bản quyền (`CC0` tự tổng hợp), **0 lỗi vỡ tiếng (clipping)**, **nhưng đang có 3 lỗi đấu nối thật + hạn chế rõ về chất âm «kinh dị tĩnh lặng»**:
  1. `pickup_chime.wav` đã nạp nhưng **không hề được gọi ở bất kỳ chỗ nào trong game** (nhặt mảnh/sổ/chìa khóa bị câm).
  2. **Rò rỉ âm thanh khi thoát về Menu:** Thoát bằng `Esc → Về menu` lúc Đêm Ngày 3 hoặc Map 1 khiến tiếng mưa / chuông điện thoại kêu chồng mãi ngoài Menu; dùng QA Jump cũng không tắt nhạc Menu.
  3. **3 thanh trượt Âm lượng không cập nhật ngay tiếng mưa đang phát** (vì chưa dùng Audio Bus riêng), và cả 16 tệp đều là âm tổng hợp `22050 Hz` Mono ngắn (`rain_ambience` chỉ dài `2.0s`, `title_bgm` dài `4.0s` bị giật biên độ `0.0849` dễ gây tiếng «tách» mỗi 4 giây).

---

# PHẦN A — KIỂM TOÁN UI/UX (6 Mảng chi tiết)

## A1. Menu chính & Các Hộp thoại (`TitleMenu.tscn`, `TitleMenu.gd`)

| Hạng mục | Hiện trạng đo được trong mã nguồn | Đánh giá |
| :--- | :--- | :---: |
| **Bố cục & phân cấp nút** | `TitleMenu.tscn:59-105` dùng 7 nút dọc (`ContinueBtn`..`QaBtn`) trong khung `480×270`, dùng giao diện xám mặc định của Godot — **không phân biệt Nút Chính (đỏ sẫm) và Nút Phụ** như Figma (`2:11`, `2:13`). Khi bật `QaBtn` (bản debug), cột 7 nút + tiêu đề rất sát mép trên/dưới `270px`. | 🟡 Cần chỉnh |
| **Trạng thái nút `Tiếp tục`** | `TitleMenu.gd:19` tự làm mờ (`disabled = true`) khi chưa có file lưu thật và đưa focus thẳng vào `Chơi mới` (`TitleMenu.gd:57-61`). | 🟢 Đạt |
| **Chế độ Toàn màn hình lúc mở game** | `SaveManager.gd:13` mặc định `"displayMode": "fullscreen"`, nhưng `GameSession.gd:20-25` chỉ đọc `settings` mà **không gọi `DisplayServer.window_set_mode(...)`** lúc khởi động (chỉ đổi khi người chơi bấm nút trong Cài đặt ở `TitleMenu.gd:136`). | 🔴 Lỗi luật |
| **Danh sách kết thúc** | `TitleMenu.gd:99-109` chỉ hiện tên các kết thúc đã mở khóa, không đếm hay lộ số nhánh còn thiếu — khớp 100% `REQUIREMENTS.md` mục 6. | 🟢 Đạt |
| **Hộp thoại Kiểm tra cập nhật** | `project.godot:14` vào thẳng `TitleMenu.tscn`, bỏ qua `Boot.tscn` (`Boot.gd:7` vẫn ghi dòng chữ cũ *«Chặng G0 đã sẵn sàng»*), nên **không tự kiểm tra cập nhật khi mở game**. Trong `TitleMenu.gd:178-208`, khi gặp trạng thái lỗi (`blocked_offline`, `manifest_error_allow_current`, `blocked_update_retry`), UI **không tạo các nút hành động tương ứng** (`Kiểm tra lại` / `Chơi bản hiện tại` / `Thoát game`) mà chỉ có nút `Đóng`. | 🔴 Thiếu trạng thái |
| **Hộp thoại Cài đặt & QA** | `TitleMenu.gd:127-171` đủ 1 nút màn hình + 3 thanh trượt (`Tổng / Nhạc / Hiệu ứng`). Tuy nhiên khi đổi màn hình, hàm gọi đệ quy `_on_settings_pressed()` xóa tạo lại toàn bộ nút con. Ở `TitleMenu.gd:216`, bấm nhảy chặng QA **không gọi `fade_out_bgm()`**. Nhãn nút đóng ở `TitleMenu.tscn:156` chỉ ghi `"Đóng"` (nên ghi `"Đóng [Esc]"` cho đồng nhất). | 🟡 Cần chỉnh |

## A2. HUD Ban ngày, Hội thoại & Cắt cảnh (`GameHUD.tscn`, `GameHUD.gd`, `Map1/Map2/Map3Day.gd`)

| Hạng mục | Hiện trạng đo được trong mã nguồn | Đánh giá |
| :--- | :--- | :---: |
| **Bong bóng cảm thán** | `GameHUD.tscn:63-78` đặt `OverheadBubble` cố định ở đỉnh giữa màn hình (`y = 48..70`), nền tối mặc định — chưa phải bong bóng nền trắng viền tối hiện trên đầu nhân vật (`DESIGN.md` mục 2). | 🟡 Lệch thiết kế |
| **Chồng lớp Bubble & Toast** | `OverheadBubble` nằm ở `y = 48..70` (`GameHUD.tscn:69-71`) còn `ToastLabel` nằm ở `y = 68..96` (`GameHUD.tscn:86-88`) → **trùng đè nhau tại vùng `y = 68..70`** nếu hiện gần nhau. | 🟡 Lỗi bố cục |
| **Khung thoại đáy & hiệu ứng hiện chữ** | `GameHUD.gd:155-161` hiển thị nguyên đoạn chữ ngay lập tức (không có hiệu ứng chạy chữ từng ký tự — typewriter — như `DESIGN.md` mục 2). Khung `DialoguePanel` cao cố định `72px` (`GameHUD.tscn:103-131`), **không có `ScrollContainer`** → các câu thoại dài >200 ký tự (`Map1Ptit.gd:80`, `Map3Day.gd:75`) dễ tràn hoặc ép dòng `[E / Space] Tiếp tục` xuống mép dưới. | 🟡 Cần nâng cấp |
| **Nhắc phím `[E]` & hướng dẫn đi** | Map 1 có `[E] Nghe máy`, Map 2 có `WASD hoặc phím mũi tên để đi` và ẩn ngay khi Sang bước (`Map2Gate.gd:44,69`), `PromptPill` ghim gọn dưới-giữa màn hình. | 🟢 Đạt |
| **Cắt cảnh & Bỏ qua cắt cảnh** | `GameHUD.gd:164-200` ẩn HUD tốt khi vào cắt cảnh và có hiệu ứng rung/chớp đỏ cho hồi tưởng Chú Bảy. Tuy nhiên: (1) nếu lỡ mất focus khỏi `CutsceneBtn`, bấm `E` không qua được; (2) chưa nối nút **«Bỏ qua cắt cảnh»** cho cảnh đã xem dù `Endings.can_skip_cutscene()` đã viết sẵn. | 🟡 Thiếu tính năng |
| **Tab Ban ngày (Danh sách hàng hóa & Sổ tay)** | `GameHUD.gd:252-267` mở `TabOverlay` chỉ liệt kê `notebookEntries`. Trong Ngày 1 và Ngày 2, mảng này rỗng nên người chơi bấm `Tab` chỉ thấy *«Chưa có ghi chú đặc biệt nào trong sổ tay»* — **không hề thấy 2 mục Kiểm kê Ngày 1 hay trạng thái Danh sách hàng hóa** như Chú Bảy giới thiệu (`Map3Day.gd:55`). Nút `Xem gợi ý` không có trong Tab mà giấu trong `Esc` (Tạm dừng). | 🔴 Lỗi UX rõ |
| **Cài đặt nhanh trong Pause (`ChoiceOverlay`)** | `GameHUD.tscn:206-237` đặt `ChoiceOverlay/Card` cao cố định **`140px` không có `ScrollContainer`**. Khi mở «Cài đặt nhanh» (`GameHUD.gd:358-420`), hộp phải nhồi 7 thành phần (tiêu đề + mô tả + nút màn hình + 3 thanh trượt + nút quay lại) → **chắc chắn tràn khung hoặc ép nút ra ngoài đáy hộp**. | 🔴 Lỗi tràn khung |

## A3. HUD Ban đêm, 4 Bảng Câu đố & Kết thúc (`NightUI.tscn`, `NightUI.gd`, `Map3Night.gd`)

| Hạng mục | Hiện trạng đo được trong mã nguồn | Đánh giá |
| :--- | :--- | :---: |
| **Thanh Tinh thần & Sức chạy** | **Đạt luật ẩn/hiện:** Thanh Tinh thần luôn hiện, đổi đỏ khi giảm (`NightUI.gd:141`); Sức chạy chỉ hiện khi đang chạy hoặc đang hồi (`NightUI.gd:142`); hiện `Thở gấp!` khi gần cạn; **không có** các dòng chữ cấm («Đang bị nhìn thấy»...). **Lỗi bố cục:** Góc đặt bị đảo so với `DESIGN.md` & Figma (Mục tiêu ở trái, 2 thanh sinh tồn gộp ở phải trong hộp cao cố định `58px` ở `NightUI.tscn:28-36` — khi hiện đủ cả `StaminaRow` + `BreathLabel`, nội dung cần ~`72px` làm hộp nhảy cỡ). | 🟡 Lệch bố cục |
| **Viền đỏ nhịp tim (`HeartbeatVignette`)** | (1) `NightUI.tscn:18-26` dùng `ColorRect` phủ **đỏ đều toàn màn hình** (`alpha` lên tới `0.45`) thay vì chỉ đỏ ở 4 viền (vignette), làm mờ tầm nhìn ở tâm màn hình nơi Sang đang chạy. (2) **Lỗi nghiêm trọng:** `HeartbeatVignette` nằm **dưới** `PuzzleOverlay` (`alpha = 0.94`), nên khi mở bảng Khóa số/Cầu dao/Két (lúc ma vẫn di chuyển), **cảnh báo đỏ bị che khuất 100%**. | 🔴 P0 — Rủi ro chết oan |
| **Khóa số tủ điện (3 số)** | Giao diện `+ / -` gọn, có `Xem gợi ý` & `Đóng (Esc)` ghim cố định. **Lỗi nhỏ:** `NightUI.gd:185-193` chỉ lưu `_combo_digits` vào biến tạm, chỉ ghi vào `save` khi bấm «Mở khóa tủ điện» → nếu người chơi xoay dở rồi bấm `Esc` chạy ma, số chưa lưu vào `save`. | 🟡 Lỗi giữ tiến độ |
| **Bảng Cầu dao (`I–VIII`)** | Đánh dấu `✓` xanh lá các bước đúng (`NightUI.gd:218-224`), gạt sai giữ nguyên bước đúng, có nút Bật/Tắt điện riêng, giữ đủ quy chuẩn. | 🟢 Đạt |
| **Két điện tử (6 số)** | Hỗ trợ cả lưới số lẫn gõ phím `0–9`/`Backspace`/`Enter`. **Lỗi 1 (Lộ đáp án):** Trong `Tab`, `NightUI.gd:411` in thẳng **`Dãy số mật mã két là 112358 (gợi ý 1 ? ? 3 5 ?)`** — làm mất hoàn toàn phần giải đố quy luật số! **Lỗi 2 (Trùng phím Enter):** Khi focus đang trên một nút số, bấm `Enter` có thể bị nút số ăn `ui_accept` trước `_unhandled_input` (`NightUI.gd:125`) → gõ thêm số thay vì nộp mã. | 🔴 P0 — Lộ đáp án & lỗi phím |
| **Bảng Ghép 3 Mảnh ký ức** | Có 3 ảnh giấy rách riêng (`frag_1_paper`..`frag_3_paper`) dùng lọc Nearest sắc nét, có `ScrollContainer` và ghim nút đáy. **Hạn chế UX:** (1) Tên nút ghi thẳng `Mảnh 1 / Mảnh 2 / Mảnh 3` kèm mô tả ghi sẵn `Mảnh 1 (Mép trên thẳng...)`, `Mảnh 2 (giữa)`, `Mảnh 3 (dưới)` → lộ đáp án `1-2-3` quá dễ; (2) tổng chiều cao nội dung rất dài (~`260px+`) phải cuộn nhiều mới thấy đủ 3 ảnh và 3 hàng nút cùng lúc. | 🟡 Cần thiết kế gọn hơn |
| **Kết thúc, Hồi tưởng 2002 & `to be continue...`** | Đúng 5 kết thúc, 3 tranh Hồi tưởng 2002 chỉ chạy ở Chân tướng 2 (`ADR-002`), màn đen `ToBeContinueOverlay` `3.8s` cho bấm `[E / Space]` về sớm (`ADR-003`). **Lệch nhỏ:** (1) Màn Kết thúc xấu (`NightUI.gd:567`) ghi nút `"Quay về nơi đã lưu"` thay vì `"Quay lại trước đó"` (`REQUIREMENTS.md` mục 6); (2) `EndingOverlay/Card` cao cố định `216px` không có `ScrollContainer`, khi hiện ảnh `96px` + tóm tắt dài dễ chật nút. | 🟡 Cần chỉnh |

## A4. Chữ tiếng Việt, Độ phân giải (`480×270` → `1280×720`), Anti-Overflow & Tương phản (WCAG AA)

- **Kiến trúc độ phân giải:** `project.godot:24-28` dùng `viewport = 480×270`, phóng lên `1280×720` bằng `stretch/mode = "canvas_items"` (tỉ lệ `2.67×`). Ưu điểm là chữ vector vẫn nét hơn `viewport` stretch; nhược điểm là tọa độ UI đang thiết kế trực tiếp trên khung nhỏ `480×270` nên mọi cỡ chữ đang phải ép xuống `font_size = 7..10`.
- **Font tiếng Việt:** Kiểm tra toàn bộ `godot/` xác nhận **chưa có bất kỳ tệp font `.ttf` / `.otf` nào** (`Be Vietnam Pro` / `JetBrains Mono` / `Noto Sans`) — game đang dựa 100% vào font mặc định của Godot. Ở `font_size = 7` (`ObjectivesLabel`, `SanityLabel`, `StaminaLabel`, `Status`, ghi chú Sổ tay), các ký tự có 2 dấu tiếng Việt (`ệ`, `ể`, `ữ`, `ặ`, `ở`) rất mảnh và dễ dính nét trên màn hình cửa sổ.
- **Lọc ảnh tranh độ phân giải cao:** `project.godot:94` đặt `default_texture_filter = 0` (Nearest — rất chuẩn cho pixel art `16×16` và `24×48`). Tuy nhiên `flashback_2002_1..3.png` (~133–155 KB) và `jumpscare_red_dress.png` (967 KB) khi thu nhỏ về `200×96` bằng `texture_filter = 1` (`NightUI.tscn:212`, Nearest) sẽ bị răng cưa mạnh — nên bật lọc mượt (`Linear`) riêng cho tranh minh họa cỡ lớn nếu chúng không phải pixel art đúng tỉ lệ `1:1`.
- **Kiểm tra độ tương phản (WCAG AA yêu cầu ≥ `4.5:1` cho chữ nhỏ):**

| Vị trí chữ | Màu chữ | Màu nền gần nhất | Tỷ lệ tương phản ước đo | Kết luận |
| :--- | :--- | :--- | :---: | :---: |
| `TitleMenu/EraTag` (`font_size=9`) | `#DC2626` | `#07090E` | **`4.21 : 1`** | 🟡 Dưới chuẩn `4.5:1` |
| `NightUI/EndingTitle` (`font_size=11`) | `#DC2626` | Panel xám `#262930` | **`~3.10 : 1`** | 🔴 Không đạt WCAG AA |
| `TitleMenu/GameTitle`, chữ thoại trắng | `#F3EFE6` / `#FFFFFF` | `#07090E` / `#262930` | **`> 10.5 : 1`** | 🟢 Đạt AAA |
| Tiêu đề vàng nhạt (`#FEF08A`) | `#FEF08A` | `#262930` | **`~11.5 : 1`** | 🟢 Đạt AAA |
| Nhãn ô trống mảnh ghép (`NightUI.gd:362`) | `#999EAD` (90%) | `#262930` | **`~4.40 : 1`** | 🟡 Sát ngưỡng thấp |

- **Danh sách hộp thoại thiếu Anti-Overflow (`ScrollContainer`):**
  1. `GameHUD/ChoiceOverlay/Card` (`140px`, không cuộn — tràn rõ khi mở Cài đặt nhanh).
  2. `GameHUD/DialoguePanel` (`72px`, không cuộn — dễ cắt câu thoại dài).
  3. `NightUI/EndingOverlay/Card` (`216px`, không cuộn — chật khi kèm ảnh Hồi tưởng `96px`).
  4. `NightUI/SurvivalBars` (`58px` cố định — bị chật khi hiện thêm `StaminaRow` + `BreathLabel`).

## A5. Điều khiển 100% Bàn phím & Ma trận 5 Trạng thái UI

### Kiểm tra Điều khiển Bàn phím (Đo trực tiếp từ `project.godot` & các script UI)
1. **🔴 P0 — `WASD` không điều hướng được UI:** `project.godot:34-90` chỉ gán `W/A/S/D` cho `move_up/down/left/right`, **không gán cho `ui_up/down/left/right`**. Trong khi `TitleMenu.gd:116` ghi *«WASD / Phím mũi tên: Di chuyển & chọn nút»*, thực tế người chơi chỉ bấm được phím mũi tên trong mọi Menu, Pause, Lựa chọn và Câu đố.
2. **🔴 P0 — Kẹt phím `Esc` trong hộp thoại con của Pause:** Khi đang mở `PauseOverlay` rồi bấm vào `Cài đặt` / `Bảng tra phím` / `Xem gợi ý` (`choice_overlay.visible = true`), bấm `Esc` bị `GameHUD.gd:274` chặn im lặng → **phím `Esc` mất tác dụng**, buộc người chơi phải tìm đúng nút «Quay lại».
3. **🟡 P1 — Nút `E` không bấm được nút UI:** `interact` gồm `E` và `Space`, nhưng `ui_accept` của Godot chỉ nhận `Enter` và `Space` (không nhận `E`). Người chơi đang quen bấm `E` mở thoại/cắt cảnh dễ hụt tay khi tới nút bấm `Tiếp tục` ở cắt cảnh hoặc menu.
4. **🟡 P1 — Không khóa vòng focus (Focus Trap) trong Modal:** Khi mở `ModalOverlay` (`TitleMenu`) hoặc `PauseOverlay` (`GameHUD`), các nút nằm dưới lớp nền mờ không tắt `focus_mode`, nên nhấn `Tab` hoặc phím mũi tên liên tục có thể làm nhảy vùng chọn ra sau màn che.
5. **🟡 P1 — Xung đột phím `Enter` ở Két điện tử:** Như nêu tại A3, `_unhandled_input` chạy sau khi nút số đang focus nhận `ui_accept` (`Enter`).

### Đối chiếu Ma trận 5 Trạng thái UI (`DESIGN.md` mục 5)
| Trạng thái | Đã có & hoạt động tốt | Còn thiếu / lệch |
| :--- | :--- | :--- |
| **1. Empty / Initial** | Mờ nút `Tiếp tục` khi chưa có save; Danh sách kết thúc rỗng không lộ số thiếu; Khóa số/Két khởi tạo sạch. | Thiếu luồng tự kiểm tra cập nhật lúc mở game (`Boot.tscn` chưa dùng). |
| **2. Loading / Pending** | Chuyển cảnh có intro sting ngày/đêm. | Chưa có hiệu ứng chuyển cảnh mờ mượt (fade đen ngắn `<250ms`) và chưa có thanh tiến độ tải cập nhật. |
| **3. Partial / In-Progress** | Khóa `Tab` khi đang bị rượt kèm toast; giữ mảnh xếp dở; giữ bước cầu dao đúng. | Ban ngày bấm `Tab` không hiện tiến độ 1/2 Danh sách hàng hóa; Khóa số mất số đang xoay nếu `Esc` trước khi bấm Mở khóa. |
| **4. Error** | Gạt cầu dao sai báo rõ bước sai & giữ bước đúng; rời lượt chưa lưu hỏi đúng 2 nút (`Tiếp tục chơi` / `Rời đi không lưu`). | Hộp thoại Cập nhật thiếu hoàn toàn các nút lỗi (`Kiểm tra lại`, `Chơi bản hiện tại`, `Thử cập nhật lại`, `Thoát game`). |
| **5. Completed / Success** | Đủ 5 kết thúc, `Rời xưởng`, `to be continue...`, cấp điện bật đèn khu quy định. | Lệch tên nút Kết thúc xấu (`Quay về nơi đã lưu` thay vì `Quay lại trước đó`). |

## A6. Đối chiếu Thiết kế (`DESIGN.md` & Figma `jIIELtn1BlkSesYLTmS9oZ`)

- **Những điểm bản Godot đã làm khớp thiết kế:**
  - Giữ đúng cấu trúc 3 màn chính (`TitleMenu`, `Day HUD`, `Night HUD & Puzzles`), đúng tiêu đề `RED-DRESS (2005)` / `LONG AN — NĂM 2005`, tỉ lệ `16:9` sắc nét pixel art, đủ 5 kết thúc và tranh pixel 2002.
  - Giữ nguyên 100% kỷ luật của `DECISIONS.md` (không minimap v1, không phím cảm ứng ảo Windows v1, không chữ «Đang bị nhìn thấy»).
- **Những điểm còn thô / lệch so với Figma (`2:10`..`2:68`) & `DESIGN.md`:**
  1. **Chưa có bộ `Theme` riêng (`StyleBoxFlat`):** Mọi panel/nút vẫn mang màu xám vuông mặc định của Godot, chưa giống phong cách khung tối viền mỏng + nút đỏ máu (`Button Primary`) / xám than (`Button Secondary`) trong Figma `00 — UI Components`.
  2. **Vị trí HUD Ngày & Đêm bị đảo so với Figma:**
     - Figma `02` (`2:30`): Góc trên-trái là nhãn ngày gọn (`NGÀY 1 · XƯỞNG MAY BẾN LỨC`), góc trên-phải là thẻ `DANH SÁCH HÀNG HÓA (Tab)` liệt kê sẵn `✓ / ○`. Godot đang gộp chung cả hai ở góc trên-trái.
     - Figma `03` (`2:45`, `2:63`): Góc trên-trái là `Thanh Tinh thần` (kèm `%`), góc trên-phải là `Mục tiêu hiện tại`, đáy màn hình có thanh `Sức chạy` + dải nhắc phím gọn (`[F] Đèn pin · [E] Tương tác · [Tab] Sổ & Tài liệu · [Esc] Tạm dừng`). Godot đang đảo trái/phải và bỏ trống dải nhắc phím đáy.
  3. **Bảng Câu đố chưa trực quan như Figma `03` (`2:55`, `2:59`):** Chưa hiển thị trực quan chuỗi tiến độ cầu dao `III ✓ → V ✓ → VIII ○` trên cùng 1 dòng hay khung số lớn `[ 1 ] [ 1 ] [ 2 ]`.

---

# PHẦN B — KIỂM TOÁN ÂM THANH (100% Số đo thật trên 16/16 tệp `.wav`)

## B1. Bảng Thông số Kỹ thuật Thực tế của Đủ 16 Tệp `.wav`

> Đo trực tiếp bằng script Python chỉ đọc (`wave`, `struct`, `math`) trên `godot/assets/audio/*.wav` và đọc nguyên văn tệp `.wav.import`.
> *Giải thích nhanh cho chủ dự án:* **Peak (dBFS)** là đỉnh âm lớn nhất (`0 dBFS` là kịch trần, chạm `0` là rè/vỡ tiếng); **RMS (dBFS)** là độ to trung bình cảm nhận được; **Độ giật nối lặp (`edgeJump`)** là mức chênh giữa điểm đầu và điểm cuối file — nếu lớn trên file lặp sẽ tạo tiếng **«tách»** mỗi khi hết vòng.

| # | Tên tệp `.wav` | Sample Rate | Bit / Kênh | Thời lượng | Peak (dBFS) | RMS (dBFS) | Rè / Clipping | Giật nối lặp (`edgeJump`) & Đánh giá Loop | `loop_mode` trong `.import` |
| :-: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :---: |
| 1 | `breaker_clunk.wav` | 22050 Hz | 16-bit / Mono | `0.350s` | `-1.07` | `-19.94` | Không (0 mẫu) | One-shot (`s0=0.0705`, đánh mạnh đầu) | `0` (comp=2) |
| 2 | `dialogue_tick.wav` | 22050 Hz | 16-bit / Mono | `0.025s` | `-11.39` | `-22.53` | Không (0 mẫu) | One-shot sạch (`ZCR ~900 Hz`) | `0` (comp=2) |
| 3 | `door_creak.wav` | 22050 Hz | 16-bit / Mono | `0.700s` | `-9.96` | `-18.43` | Không (0 mẫu) | One-shot sạch (`edgeJump=0.0001`) | `0` (comp=2) |
| 4 | `footstep_sprint.wav` | 22050 Hz | 16-bit / Mono | `0.090s` | **`-0.73`** | `-15.81` | Không (0 mẫu) | One-shot — **nhảy đầu gắt (`s0=0.2860`)**, rất to | `0` (comp=2) |
| 5 | `footstep_walk.wav` | 22050 Hz | 16-bit / Mono | `0.090s` | `-5.12` | `-20.21` | Không (0 mẫu) | One-shot — **nhảy đầu gắt (`s0=0.1668`)** | `0` (comp=2) |
| 6 | `glass_shatter_scream.wav` | 22050 Hz | 16-bit / Mono | `0.900s` | **`-0.45`** | **`-13.52`** | Không (0 mẫu) | One-shot — rất lớn, hơi ngắn cho cảnh vỡ kính | `0` (comp=2) |
| 7 | `heartbeat.wav` | 22050 Hz | 16-bit / Mono | `0.280s` | `-4.62` | `-15.99` | Không (0 mẫu) | One-shot theo timer — **DC offset cao (`0.0120`)** | `0` (comp=2) |
| 8 | `heavy_breath.wav` | 22050 Hz | 16-bit / Mono | `0.450s` | `-12.05` | `-24.94` | Không (0 mẫu) | One-shot sạch (`edgeJump=0.0000`), hơi nhỏ & ngắn | `0` (comp=2) |
| 9 | `jumpscare_sting.wav` | 22050 Hz | 16-bit / Mono | `0.750s` | **`-0.45`** | **`-14.96`** | Không (0 mẫu) | One-shot — rất lớn so với nền yên tĩnh (`+12 dB` RMS) | `0` (comp=2) |
| 10 | `phone_ring.wav` | 22050 Hz | 16-bit / Mono | `1.400s` | `-9.07` | `-19.91` | Không (0 mẫu) | **Loop (code ép):** Sạch (`edgeJump=0.0000`, nghỉ cuối `550ms`) | `0` *(ép ở code)* |
| 11 | `pickup_chime.wav` | 22050 Hz | 16-bit / Mono | `0.460s` | `-9.94` | `-19.93` | Không (0 mẫu) | One-shot (`sN=0.0198`) — **CHƯA ĐƯỢC GỌI TRONG GAME** | `0` (comp=2) |
| 12 | `rain_ambience.wav` | 22050 Hz | 16-bit / Mono | **`2.000s`** | `-14.22` | `-27.03` | Không (0 mẫu) | **Loop (code ép): 🔴 RỦI RO CAO** — `edgeJump=0.0295`, quá ngắn (`2s`) lộ chu kỳ lặp rõ | `0` *(ép ở code)* |
| 13 | `scene_sting_day.wav` | 22050 Hz | 16-bit / Mono | `3.200s` | `-9.16` | `-23.25` | Không (0 mẫu) | One-shot (đúng khung `3–6s`) | `0` (comp=2) |
| 14 | `scene_sting_night.wav` | 22050 Hz | 16-bit / Mono | `4.000s` | `-2.30` | `-15.21` | Không (0 mẫu) | One-shot (đúng khung `3–6s`), to hơn sting ngày `+8 dB` RMS | `0` (comp=2) |
| 15 | `switch_click.wav` | 22050 Hz | 16-bit / Mono | `0.045s` | `-6.44` | `-20.11` | Không (0 mẫu) | One-shot (`s0=0.0590`, tiếng bấm đèn pin gọn) | `0` (comp=2) |
| 16 | `title_bgm.wav` | 22050 Hz | 16-bit / Mono | **`4.000s`** | `-7.81` | `-14.42` | Không (0 mẫu) | **Loop (code ép): 🔴 RỦI RO CAO** — **`edgeJump=0.0849`** (gây tiếng «tách» mỗi 4s) | `0` *(ép ở code)* |

- **Đối chiếu bản quyền (`godot/assets/audio/PROVENANCE.md`):** Đủ `16/16` tệp đã khai báo nguồn gốc rõ ràng — 100% tổng hợp cục bộ bằng Python (`CC0 / Project-Owned`), không có rủi ro bản quyền bên thứ 3.
- **Cảnh báo cấu hình `.wav.import`:** Cả 16 tệp đang để `compress/mode=2` (nén QOA mất dữ liệu) và `edit/loop_mode=0`. Khi kết hợp file `22050 Hz` + nén QOA + ép `loop_mode` bằng code ở `SoundEngine.gd:33-36`, nguy cơ lệch mẫu ở điểm nối vòng lặp (`rain_ambience`, `title_bgm`) càng cao.

## B2. Bảng Kiểm tra Đấu nối Âm thanh trong Mã nguồn (`SoundEngine.gd` & Call-sites vs `DESIGN.md` mục 3)

| Yêu cầu theo `DESIGN.md` mục 3 | Điểm đấu nối thực tế trong mã nguồn | Trạng thái | Vấn đề cụ thể đo được |
| :--- | :--- | :---: | :--- |
| Nhạc nền Menu lặp & `fade-out ~1000ms` khi vào chơi | `TitleMenu.gd:40,46,53` → `SoundEngine.gd:85-103` (`0.9s`) | 🟡 Thiếu 1 nhánh | Vào bằng `Tiếp tục`/`Chơi mới` có fade-out `0.9s`, **nhưng `start_qa_stage()` (`TitleMenu.gd:216`) quên tắt nhạc**. Nếu quay lại Menu trong lúc tween `0.9s` chưa xong, callback `stop()` cũ có thể cắt ngang nhạc mới bật. |
| Không dùng nhạc nền lặp trong màn chơi; sting mở cảnh `3–6s` | `Map1Ptit.gd:26`, `Map2Gate.gd:34`, `Map3Day.gd:27`, `Map3Night.gd:61` (`3.2s` / `4.0s`) | 🟡 Dễ bị cắt | Thời lượng đúng chuẩn `3–6s`, **nhưng `play_scene_stinger` dùng chung `_sfx_pool` 6 kênh** (`SoundEngine.gd:66-74`) → người chơi bước chân/tương tác 6 lần trong 3 giây sẽ **cắt cụt tiếng sting mở cảnh**. |
| Bước chân đi bộ vs chạy `Shift` | `Map1/Map2/Map3Day/Map3Night` gọi `play_footstep(is_sprinting)` (`0.36s` / `0.24s`) | 🟡 Đều tăm tắp | Đã phân biệt 2 file, **nhưng không đổi nhẹ cao độ (`pitch_scale`) và âm lượng giữa các bước** nên nghe giống tiếng gõ máy lặp y hệt nhau; file chạy `Peak -0.73 dBFS` hơi chói. |
| Thở gấp khi sức chạy gần cạn | `Map3Night.gd:230-234` gọi `play_sfx("heavy_breath", 0.65)` mỗi `0.75s` | 🟢 Đạt cơ bản | Đấu nối đúng luật, nhưng âm lượng gốc file nhỏ (`RMS -24.94 dBFS`) × `0.65` có thể bị tiếng mưa lớn đè mất. |
| Chuông điện thoại ngắt ngay khi bấm `E` | `Map1Ptit.gd:27` bật, `Map1Ptit.gd:70` gọi `stop_phone_ring()` | 🔴 Rò rỉ khi thoát | Bấm `E` ngắt ngay — tốt; **nhưng thoát về Menu qua `Esc` trước khi nghe máy không gọi `stop_phone_ring()` → chuông reo mãi ở Menu**. |
| Tiếng «tích» thoại | `GameHUD.gd:161` gọi `play_sfx("dialogue_tick", 0.65)` | 🟡 Mới 1 tiếng/câu | Chỉ kêu 1 tiếng `25ms` khi mở câu, chưa kêu theo nhịp chữ (do chưa có typewriter). |
| Tiếng nhặt đồ (`pickup_chime`) | **KHÔNG CÓ CALL-SITE NÀO** (chỉ có ở `SoundEngine.gd:27`) | 🔴 **P0 — CÂM 100%** | Nhặt Mảnh ký ức (`Map3Night.gd:451`), nhặt Cuốn sổ (`Map3Night.gd:460`), lấy Chìa khóa két (`NightUI.gd:318`) **đều không phát âm thanh**. |
| Tiếng mở cửa / gạt cầu dao (âm thanh cảnh) | `Map3Night.gd:429,448,510,521,529,545` (`door_creak`); `NightUI.gd:252,270` (`breaker_clunk`) | 🟢 Đạt | Đấu nối đầy đủ, không báo động thính giác cho AI Ma áo đỏ (đúng luật `REQUIREMENTS.md` mục 4). |
| Mưa gió lớn gần Hành lang Kính, nhỏ dần khi xa | `Map3Night.gd:62,228-229` → `SoundEngine.gd:119-134` | 🔴 Rò rỉ khi thoát | Co giãn theo khoảng cách tới `zone_tutorial_window_break` hoạt động đúng; **nhưng bấm `Esc → Về menu` không gọi `stop_rain()` → mưa kêu xuyên Menu & sang màn Ban ngày**. |
| Nhịp tim tăng tốc theo khoảng cách Ma áo đỏ | `Map3Night.gd:268-275` (`lerpf(1.1, 0.35, hb)`, gain `hb * 0.9`) | 🟢 Đạt | Tăng tốc và lớn dần theo khoảng cách đúng luật (kể cả khi đi tuần/sau tường/đang nấp). |
| Jumpscare chịu thanh trượt Hiệu ứng, không gây chói tai | `Map3Day.gd:316` (`0.85`), `Map3Night.gd:563` (`0.95`), `Map3Night.gd:315` (`glass_shatter_scream` `0.90`) | 🟡 Chênh độ lớn lớn | Có chịu thanh trượt `sfx`, nhưng Peak `-0.45 dBFS` × `0.95` cao hơn nền mưa tới `~12–14 dB` RMS và **không có bộ giới hạn trần (Limiter)** trên Audio Bus Master → dễ gây giật chói tai khi đeo tai nghe. |
| 3 thanh trượt (`Tổng / Nhạc / Hiệu ứng`) hoạt động thật | `TitleMenu.gd:160-168`, `GameHUD.gd:398-406`, `SoundEngine.gd:39-49` | 🔴 Chưa đồng bộ bus | **Không dùng Audio Bus (`Master/Music/SFX`)** (dự án chưa có `default_bus_layout.tres`). Kéo thanh trượt chỉ gọi `refresh_bgm_volume()` → **không cập nhật ngay cho `_rain_player`, `_phone_player` hay âm đang phát trong `_sfx_pool`**. |

## B3. Đánh giá Chất lượng «Kinh dị Tĩnh lặng» (Silent Horror Feel)

Thẳng thắn: toàn bộ 16 tệp hiện tại là **âm tổng hợp bằng công thức toán học (Python `sin`/nhiễu trắng ở `22050 Hz` Mono)** nên đạt vai trò «đủ chỗ test chức năng», nhưng **chưa tạo được cảm giác rờn rợn chân thật của xưởng may Việt Nam năm 2005**:
- Tần số lấy mẫu `22050 Hz` cắt sạch dải trên `11 kHz`, làm tiếng mưa, tiếng kính vỡ và tiếng thở bị «bí» và giống tiếng nhiễu đài radio cũ hơn là không gian thật.
- Vòng lặp quá ngắn (`rain_ambience` `2.0s`, `title_bgm` `4.0s`) kèm độ giật đầu-cuối (`edgeJump`) khiến người chơi dễ phát hiện nhịp lặp nhân tạo chỉ sau 10–15 giây, phá vỡ không khí căng thẳng tĩnh lặng.
- Phân loại đề xuất xử lý rõ từng nhóm:

| Nhóm xử lý | Danh sách tệp cụ thể | Lý do thực tế |
| :--- | :--- | :--- |
| **NÊN THAY bằng âm thanh thu thật / thư viện CC0 chuẩn `44100/48000 Hz`** *(9 tệp)* | `rain_ambience`, `title_bgm`, `glass_shatter_scream`, `jumpscare_sting`, `heavy_breath`, `door_creak`, `breaker_clunk`, `footstep_walk`, `footstep_sprint` | Đây là các âm quyết định 90% cảm giác rợn thật: cần mưa đêm đập mái tôn/kính dài `20–30s` nối mượt; nhạc menu dark ambient `25–45s`; tiếng kính vỡ & thét đủ lực `1.8–2.5s`; 3–4 mẫu bước chân trên gạch/bê tông thật; tiếng thở gấp người thật và tiếng tủ sắt/cầu dao công nghiệp thật. |
| **CHỈ CẦN CHỈNH TRONG CODE / XỬ LÝ NHẸ FILE** *(7 tệp)* | `pickup_chime`, `dialogue_tick`, `switch_click`, `phone_ring`, `heartbeat`, `scene_sting_day`, `scene_sting_night` | Đấu nối `pickup_chime` vào code; khử DC offset `0.012` ở `heartbeat`; thêm fade-in/out `2ms` cho các click; tách `scene_sting_*` ra player riêng không bị cắt ngang bởi `_sfx_pool`; có thể nâng cấp tiếng `phone_ring` sang chuông điện thoại phím 2005 nếu chọn Phương án B. |

## B4. Giới hạn AI Không Nghe Được Loa — Danh sách Chủ Dự Án Tự Đeo Tai Nghe Kiểm Chứng

Vì AI chỉ đo được sóng âm và mã nguồn, không cảm nhận được độ rợn hay độ mỏi tai qua tai nghe thật, **chủ dự án nên tự đeo tai nghe kiểm 5 điểm sau** trên Windows 11 (ở mức loa `70–80%`):
1. **Nghe Menu chính liên tục 20 giây:** Kiểm xem mỗi `4` giây có nghe tiếng **«tách»** nhỏ ở `title_bgm.wav` không và độ u ám đã hợp không khí chưa.
2. **Đứng trong Đêm Ngày 3 nghe mưa 2–3 phút:** Kiểm xem vòng lặp `2` giây của `rain_ambience.wav` có bị lộ chu kỳ «rào-rào» đều đặn gây khó chịu không, và tiếng mưa gần Hành lang Kính có đè mất tiếng thở gấp (`heavy_breath`) không.
3. **Thử 1 cú hù (hồi tưởng Chú Bảy hoặc để ma bắt) & cảnh vỡ kính:** Kiểm xem `jumpscare_sting` và `glass_shatter_scream` có quá chói tai/gây giật mình quá gắt hay ngược lại nghe quá «điện tử» chưa đủ rợn.
4. **Đi bộ và chạy `Shift` liên tục 10 giây:** Kiểm xem tiếng bước chân hiện tại có bị chói/nhàm kiểu lặp y hệt từng nhịp không.
5. **Thử kéo thanh trượt Cài đặt lúc Đêm Ngày 3:** Kéo `Tổng` về `0%` xem toàn bộ âm thanh (kể cả mưa) đã im tuyệt đối chưa sau khi nâng cấp Audio Bus.

---

# PHẦN C — BẢNG TỔNG HỢP PHƯƠNG ÁN SỬA & THIẾT KẾ LẠI ĐỂ CHỦ DỰ ÁN DUYỆT

> **Cách duyệt cho chủ dự án:** Bạn chỉ cần nhắn ngắn gọn cho PM theo mã (ví dụ: *"UI: làm hết P0 theo khuyến nghị, UI-05 chọn B; Âm thanh: làm hết AUD-01..05 theo khuyến nghị, AUD-06 chọn B"*).

## Bảng C1 — Hạng mục UI/UX (`UI-01` → `UI-10`)

| Mã | Hạng mục | Mức độ | Vấn đề đo được (kèm file:dòng) | Phương án A (Sửa nhanh, ít đổi thiết kế) | Phương án B (Nâng tầm thiết kế/trải nghiệm) | Khuyến nghị của Audit | Duyệt (A / B / Bỏ qua) |
| :--- | :--- | :---: | :--- | :--- | :--- | :---: | :---: |
| **UI-01** | **Điều hướng bàn phím `WASD` + `Esc` + `Enter` Két** | 🔴 P0 | `project.godot:34-90` không nối `WASD` vào `ui_up/down/left/right` (trái Bảng tra phím `TitleMenu.gd:116`); `GameHUD.gd:274` liệt `Esc` khi mở hộp thoại con của Pause; `NightUI.gd:125` xung đột `Enter` ở Két; thiếu khóa focus trong Modal. | Thêm phím `WASD` vào `ui_*` trong `project.godot`, sửa `Esc` đóng hộp thoại con về lại Pause, đổi Két sang `_input` để `Enter` nộp mã chuẩn, khóa focus modal. | Làm toàn bộ Phương án A + cho phép dùng thêm phím `E` xác nhận nút cắt cảnh/thoại và hiện viền sáng rõ nút đang chọn (focus ring vàng/đỏ). | **Phương án B** *(ít công nhưng cảm giác chơi bàn phím 100% sướng hơn hẳn)* | |
| **UI-02** | **Viền đỏ nhịp tim bị che khi mở Câu đố & bị phủ đục tâm màn hình** | 🔴 P0 | `NightUI.tscn:18` đặt `HeartbeatVignette` **dưới** `PuzzleOverlay` (`alpha=0.94`) nên mở Khóa số/Cầu dao/Két mất sạch cảnh báo đỏ; dùng `ColorRect` đỏ phẳng phủ cả tâm màn hình. | Đẩy `HeartbeatVignette` lên trên `PuzzleOverlay` và hạ độ đục nền bảng đố xuống `0.78` để vẫn thấy ánh sáng/bóng xung quanh. | Làm Phương án A + thay `ColorRect` phẳng bằng **ảnh/shader viền đỏ (radial vignette)** chỉ chớp đỏ ở 4 mép màn hình, giữ tâm màn hình trong suốt rõ đường chạy. | **Phương án B** *(đúng chuẩn `DESIGN.md` & tránh chết oan)* | |
| **UI-03** | **Lộ đáp án mật mã Két (`112358`) & lộ thứ tự Ghép 3 mảnh** | 🔴 P0 | `NightUI.gd:411` ghi thẳng *"Dãy số mật mã két là 112358"* trong Tab; `NightUI.gd:364-409` ghi thẳng nút `Mảnh 1/2/3` kèm gợi ý trên/giữa/dưới lộ thứ tự `1-2-3`. | Sửa chuỗi `NightUI.gd:411` thành chỉ ghi gợi ý nhòe `1 ? ? 3 5 ?` + nhắc tìm ghi chú quy luật số tại Phòng Chủ xưởng; đổi nhãn nút ghép mảnh sang chữ trung tính (`Mảnh A / B / C`). | Làm Phương án A + thiết kế lại bàn ghép 3 mảnh gọn 2 cột (trái: xem ghép 3 mảnh giấy chồng khít trực quan; phải: chọn ô & đổi chỗ bằng 1 phím) để không phải cuộn dài. | **Phương án A trước, B nếu ưu tiên câu đố** | |
| **UI-04** | **Chống tràn khung (`ChoiceOverlay`, `DialoguePanel`, `EndingOverlay`, `SurvivalBars`)** | 🔴 P0 | `GameHUD.tscn:206` (`140px` không cuộn — tràn rõ ở Cài đặt nhanh); `GameHUD.tscn:103` (`72px` thoại không cuộn); `NightUI.tscn:188` (`216px` kết thúc không cuộn); `NightUI.tscn:28` (`58px` không đủ khi hiện `Thở gấp!`). | Bọc `ScrollContainer` cho nội dung trong `ChoiceOverlay`, `DialoguePanel`, `EndingOverlay` và để `SurvivalBars` tự giãn chiều cao theo nội dung. | Làm Phương án A + tách riêng hộp thoại Cài đặt (dùng chung 1 scene `SettingsModal.tscn` cho cả Menu chính lẫn Pause) để không nhét vào `ChoiceOverlay` chật hẹp. | **Phương án B** *(sạch mã, dễ bảo trì, hết hẳn lỗi tràn)* | |
| **UI-05** | **Áp dụng Toàn màn hình lúc khởi động & Luồng Kiểm tra Cập nhật** | 🔴 P0 | `GameSession.gd:20-25` không áp `displayMode` lúc mở game; `project.godot:14` bỏ qua `Boot.tscn`; `TitleMenu.gd:178-208` thiếu các nút lỗi (`Kiểm tra lại` / `Chơi bản hiện tại` / `Thoát game`). | Áp `displayMode` ngay trong `GameSession._ready()`; gắn đầy đủ nút `decision["buttonsVi"]` trong hộp thoại Kiểm tra cập nhật tại `TitleMenu.gd`. | Làm Phương án A + kích hoạt màn khởi động `Boot.tscn` kiểm tra cập nhật tự động (có thanh trạng thái loading, nút xử lý lỗi đúng Ma trận 5 trạng thái) rồi tự vào `TitleMenu`. | **Phương án A** *(v1 thử nội bộ)* → lên **B** khi phát hành Beta GitHub | |
| **UI-06** | **Tab Ban ngày thiếu Danh sách hàng hóa & Khóa số mất số khi bấm `Esc`** | 🟡 P1 | `GameHUD.gd:252-267` chỉ in `notebookEntries` (rỗng ở Ngày 1–2, không hiện mục kiểm kê); `NightUI.gd:185` không lưu `_combo_digits` vào `save` trước khi bấm Mở khóa. | Cho `TabOverlay` ban ngày hiển thị luôn trạng thái `✓ / ○` của Danh sách hàng hóa + nút «Xem gợi ý»; ghi thẳng `_combo_digits` vào `save` mỗi khi bấm `+ / -`. | Làm Phương án A + chia `TabOverlay` thành 2 ngăn rõ (`Danh sách hàng hóa` | `Sổ tay Sang`) có phím chuyển ngang `A/D` hoặc `←/→`. | **Phương án A** *(đủ gọn, sửa dứt điểm)* | |
| **UI-07** | **Font tiếng Việt riêng, Tương phản WCAG AA & Theme UI theo Figma** | 🟡 P1 | Chưa có file font tiếng Việt (dùng font mặc định ở `7–10px`); `EraTag` (`4.21:1`) & `EndingTitle` (`~3.1:1`) chưa đạt chuẩn `4.5:1`; toàn bộ nút/panel đang dùng theme xám mặc định Godot. | Tăng tương phản chữ đỏ lên sắc sáng hơn (`#F87171` hoặc nền tối hơn ≥ `5.5:1`), gắn font tiếng Việt miễn phí (`Be Vietnam Pro` / `Noto Sans`) vào `project.godot` và tăng cỡ chữ tối thiểu lên `8–9`. | Làm Phương án A + tạo `res://assets/ui/red_dress_theme.tres` đồng bộ 100% màu sắc, viền mỏng, Nút Chính (đỏ sẫm) / Nút Phụ (xám than) theo đúng Figma `00 — UI Components`. | **Phương án B** *(nâng diện mạo game lên hẳn 1 bậc)* | |
| **UI-08** | **Khung thoại Typewriter, Bong bóng cảm thán & Sửa chồng Toast** | 🟡 P1 | `GameHUD.gd:155` hiện nguyên cục chữ không chạy từng chữ; `OverheadBubble` (`y=48..70`) đè `ToastLabel` (`y=68..96`) và nằm cố định trên đỉnh màn hình thay vì trên đầu nhân vật. | Dời `ToastLabel` xuống `y=78` hết chồng lấn; giữ bong bóng ở trên nhưng đổi nền trắng chữ đen viền tối; thêm hiệu ứng hiện chữ typewriter (bấm `E` lần 1 hiện hết câu, lần 2 sang câu sau). | Làm Phương án A + gắn bong bóng cảm thán bám theo vị trí đầu Sang/Tiến trong không gian màn hình kèm hiệu ứng nảy nhẹ `<200ms`. | **Phương án B** *(đúng `DESIGN.md` mục 2 & rất có hồn)* | |
| **UI-09** | **Bố cục HUD Ngày/Đêm đồng bộ Figma & Dải nhắc phím đáy** | 🟡 P1 | `NightUI` & `GameHUD` đảo góc trái/phải so với Figma `02` & `03`; thiếu `%` Tinh thần, thiếu dải nhắc phím ngắn ban đêm, thiếu khung trực quan `III ✓ → V ✓ → VIII ○` ở Cầu dao. | Sắp lại vị trí HUD theo đúng `DESIGN.md`/Figma (Tinh thần trên-trái, Mục tiêu trên-phải, Sức chạy dưới-giữa), sửa nhãn nút Kết thúc xấu thành `"Quay lại trước đó"` (`NightUI.gd:567`). | Làm Phương án A + thêm dải nhắc phím mờ ở đáy ca đêm, thêm tiến trình `III ✓ → V ✓ → VIII ○` trên bảng Cầu dao và bật lọc mượt cho ảnh hồi tưởng 2002. | **Phương án B** | |
| **UI-10** | **Bỏ qua cắt cảnh đã xem & Hiệu ứng chuyển cảnh mượt** | 🟢 P2 | `Endings.can_skip_cutscene()` chưa nối vào `GameHUD.show_cutscene()`; chuyển cảnh đổi scene đột ngột chưa có fade đen ngắn. | Hiện nút nhỏ `[Esc/Space] Bỏ qua (đã xem)` ở cắt cảnh đã ghi trong `seenCutscenes` (vẫn đưa vào đoạn rượt tập Đêm Ngày 3 đúng luật). | Làm Phương án A + thêm lớp `FadeTransition` (`180ms` đen mờ) trong `GameSession.go_to_scene()`. | **Phương án A** *(B làm kèm khi rảnh)* | |

---

## Bảng C2 — Hạng mục Âm thanh (`AUD-01` → `AUD-08`)

| Mã | Hạng mục | Mức độ | Vấn đề đo được (kèm file:dòng hoặc số đo WAV) | Phương án A (Sửa nhanh, ít đổi tài nguyên) | Phương án B (Nâng tầm chất lượng Kinh dị Tĩnh lặng) | Khuyến nghị của Audit | Duyệt (A / B / Bỏ qua) |
| :--- | :--- | :---: | :--- | :--- | :--- | :---: | :---: |
| **AUD-01** | **Đấu nối `pickup_chime.wav` đang bị bỏ quên** | 🔴 P0 | `pickup_chime.wav` (`0.460s`, Peak `-9.94 dBFS`) chỉ tải ở `SoundEngine.gd:27`, **0 lần gọi** trong game (`Map3Night.gd:451,460`, `NightUI.gd:318` im lặng khi nhặt đồ). | Gọi `SoundEngine.play_sfx("pickup_chime", 0.8)` khi nhặt 3 Mảnh ký ức, Cuốn sổ định mệnh và Chìa khóa Cổng phụ. | Làm Phương án A + tách 2 sắc thái nhẹ (nhặt giấy sột soạt cho Mảnh/Sổ, tiếng leng keng chìa khóa cho Két). | **Phương án A** *(sửa ngay 5 phút)* | |
| **AUD-02** | **Sửa rò rỉ âm thanh khi chuyển cảnh / thoát Menu / QA Jump** | 🔴 P0 | `GameHUD.gd:439` về Menu không tắt `_rain_player` và `_phone_player`; `TitleMenu.gd:216` nhảy QA không tắt `_bgm_player`; tween `fade_out_bgm()` (`SoundEngine.gd:101`) không hủy khi mở lại Menu. | Thêm hàm `SoundEngine.stop_scene_loops()` gọi tự động trong `GameSession.go_to_scene()` để tắt sạch mưa/chuông/nhạc cũ; hủy tween fade cũ trước khi bật nhạc mới. | Làm Phương án A + thêm fade-out êm `250ms` cho tiếng mưa và chuông điện thoại khi rời cảnh để không bị cắt cụp tai. | **Phương án B** *(an toàn tuyệt đối, chống rò rỉ về sau)* | |
| **AUD-03** | **Chuẩn hóa 3 Audio Bus (`Master / Music / SFX`) + Bộ chống chói tai (Limiter)** | 🔴 P0 | Chưa có `default_bus_layout.tres`; kéo 3 thanh trượt ở Cài đặt (`TitleMenu.gd:167`, `GameHUD.gd:405`) chỉ gọi `refresh_bgm_volume()`, **không đổi ngay âm lượng tiếng mưa/chuông/SFX đang phát**; không có trần an toàn cho jumpscare (`Peak -0.45 dBFS`). | Tạo `default_bus_layout.tres` gồm 3 bus (`Master`, `Music`, `SFX`), gán `_bgm_player` & stinger vào `Music`, còn lại vào `SFX`; kéo thanh trượt áp thẳng vào `AudioServer.set_bus_volume_db` (mức `0%` sẽ `mute` thật). | Làm Phương án A + gắn thêm hiệu ứng `AudioEffectLimiter` (trần `-2.0 dB`) trên bus `Master` để bảo vệ tai người chơi khi jumpscare/vỡ kính nổ cùng tiếng mưa & nhịp tim. | **Phương án B** *(chuẩn chuyên nghiệp, bảo vệ tai)* | |
| **AUD-04** | **Tách kênh riêng cho Scene Stinger & chống cắt ngang SFX quan trọng** | 🟡 P1 | `SoundEngine.gd:66-74` phát `scene_sting_day` (`3.2s`) và `scene_sting_night` (`4.0s`) chung `_sfx_pool` 6 kênh xoay vòng mù → bước chân + thở gấp có thể cắt ngang stinger hoặc jumpscare. | Thêm riêng 1 `_stinger_player` (bus `Music`) và 1 `_priority_sfx_player` (cho jumpscare/vỡ kính), tăng `_sfx_pool` lên 8 kênh. | Làm Phương án A + cho `_sfx_pool` ưu tiên chọn kênh đang rảnh (`not p.playing`) trước khi ghi đè kênh cũ nhất. | **Phương án B** *(code cực gọn, chấm dứt cắt tiếng)* | |
| **AUD-05** | **Biến thiên bước chân, tiếng thoại Typewriter & cân bằng độ to (`heavy_breath` / `footstep_sprint`)** | 🟡 P1 | `footstep_sprint.wav` (`Peak -0.73 dBFS`, `s0=0.286`) & `footstep_walk.wav` (`s0=0.167`) nhảy mẫu gắt đầu file và lặp y hệt `pitch=1.0`; `heavy_breath.wav` quá nhỏ (`RMS -24.94 dBFS`); `heartbeat.wav` có DC offset `0.012`. | Thêm biến thiên nhẹ `pitch_scale` (`0.93–1.07`) + `gain` ngẫu nhiên ±10% cho bước chân; hạ gain `footstep_sprint` xuống `0.55`; nâng gain `heavy_breath` lên `0.95`; chạy lọc xóa DC offset + fade đầu `2ms` cho các tệp bị giật biên. | Làm Phương án A + đồng bộ tiếng `dialogue_tick` kêu nhẹ cách 2–3 ký tự theo hiệu ứng chữ typewriter (kèm random pitch nhỏ `0.96–1.04`). | **Phương án B** *(đi cặp với `UI-08` rất mượt)* | |
| **AUD-06** | **Khắc phục lỗi "tách" & vòng lặp ngắn của `rain_ambience` (`2s`) và `title_bgm` (`4s`)** | 🟡 P1 | `rain_ambience.wav` chỉ dài **`2.000s`** (`edgeJump=0.0295`); `title_bgm.wav` chỉ dài **`4.000s`** (**`edgeJump=0.0849`** chắc chắn gây «tách» mỗi 4s); cả hai đang nén QOA và `loop_mode=0` trong `.import`. | Dùng script tái tổng hợp `rain_ambience` lên `12–16s` và `title_bgm` lên `16–24s` ở chuẩn `44100 Hz` có crossfade điểm nối (`edgeJump = 0.0000`), bật `edit/loop_mode=1` + `compress/mode=0` trong `.wav.import`. | **Thay bằng âm thanh thu thật / thư viện CC0 chuẩn `44100 Hz`** (mưa đêm mái tôn/kính `25–30s` seamless loop + dark ambient kinh dị `30–45s`), ghi đầy đủ giấy phép CC0 vào `PROVENANCE.md`. | **Phương án B** *(nâng không khí kinh dị rõ rệt nhất)* | |
| **AUD-07** | **Nâng cấp chất âm 7 hiệu ứng thực tế (Foley) lên `44100 Hz` chân thật** | 🟢 P2 | 7 tệp (`glass_shatter_scream`, `jumpscare_sting`, `heavy_breath`, `door_creak`, `breaker_clunk`, `footstep_walk`, `footstep_sprint`) hiện là âm tổng hợp `22050 Hz` Mono, dễ mang cảm giác «điện tử» khi đeo tai nghe. | Tinh chỉnh nhẹ cân bằng âm lượng & lọc tần số cao trên 7 tệp hiện có, giữ nguyên nguồn tự tổng hợp. | Thay bộ 7 tệp bằng âm thanh CC0 thu thật `44100 Hz` (nhiều mẫu bước chân gạch/bê tông, tiếng kính vỡ thật + thét, thở gấp thật, tủ sắt kẹt, cầu dao công nghiệp) & cập nhật `PROVENANCE.md`. | **Phương án B** *(làm sau khi chốt P0/P1)* | |
| **AUD-08** | **Âm thanh không gian mưa theo phòng & chất Việt Nam 2005** | 🟢 P2 | `Map3Night.gd:229` tính cường độ mưa theo khoảng cách đường chim bay (chưa làm dịu nhẹ khi đóng kín cửa Phòng Quản lý/tủ nấp); `phone_ring.wav` là âm chuông tổng hợp đơn giản. | Giữ công thức khoảng cách hiện tại, chỉ giảm nhẹ tiếng mưa thêm `-4 dB` khi đang ở trong tủ nấp hoặc Khu An Toàn. | Đổi `phone_ring.wav` sang âm chuông điện thoại phím bấm thập niên 2000 (CC0) + thêm bộ lọc dịu tiếng (Low-Pass nhẹ khi đang chui trong tủ nấp để tạo cảm giác chật chội, nghẹt thở). | **Phương án B** *(điểm nhấn đắt giá cho kinh dị tĩnh lặng)* | |

---

## Xác nhận An toàn Dữ liệu & Trạng thái Kho Git Cuối Phiên

- **Không gọi bất kỳ tool nào của `godot-mcp-toolkit`**, không chạy Godot CLI / export.
- **Không sửa bất kỳ tệp mã nguồn game, scene, âm thanh hay sổ quản lý PM nào.**
- **Không đụng `%APPDATA%\RED-DRESS-2005\`.**
- **Không đề xuất khôi phục quy tắc cũ tại `DECISIONS.md` mục 2.**

### `git status --short` cuối phiên
```text
 M .agents/PROJECT_MEMORY.md
 M .agents/pm/BOARD.md
 M ARCHITECTURE.md
 M HUONG_DAN_CHO_TOI.md
 M PROJECT_MEMORY.md
 M README.md
 M TASKS.md
 M TESTING.md
 M godot/export_presets.cfg
 M godot/scripts/platform/UpdaterClient.gd
 M godot/tests/TestPlatformAndUpdater.gd
 M release-manifest.json
?? .agents/pm/reports/REPORT-002-foundation-sync-ci-cleanup.md
?? .agents/pm/reports/REPORT-003-blind-player-playtest.md
?? .agents/pm/reports/REPORT-003b-fix-godot-mcp-config.md
?? .agents/pm/reports/REPORT-004-ui-ux-audio-audit.md
?? .agents/pm/tasks/TASK-002-foundation-sync-ci-cleanup.md
?? .agents/pm/tasks/TASK-003-blind-player-playtest.md
?? .agents/pm/tasks/TASK-003b-fix-godot-mcp-config.md
?? .agents/pm/tasks/TASK-004-ui-ux-audio-audit.md
?? .github/
?? tests/asset-sync.test.ts
```
*(Xác nhận: toàn bộ các tệp `M` và `??` khác là trạng thái tồn tại sẵn từ trước khi nhận `TASK-004`; phiên này chỉ tạo duy nhất 1 tệp mới là `.agents/pm/reports/REPORT-004-ui-ux-audio-audit.md`, không sửa bất kỳ tệp game hay sổ quản lý PM nào.)*

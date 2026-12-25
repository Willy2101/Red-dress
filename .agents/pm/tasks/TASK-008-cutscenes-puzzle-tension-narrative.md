# TASK-008 — 3 Đòn Nâng Tầm Gameplay & Cốt Truyện Việt Nam 2005 (`CutsceneDirector`, Khung Đố Lộ Hành Lang & Thoại 3 Ngày)

- **Mã phiếu:** `TASK-008`
- **Trạng thái:** `READY` *(Chạy SONG SONG an toàn 100% với `TASK-006` Audio — 0 trùng tệp)*
- **Vai trò Worker:** `Cutscene, Puzzle Tension & Vietnamese Narrative Worker` (Godot 4.7.2)
- **Ngày giao:** 25/12/2026
- **Mục tiêu:** Triển khai đúng **3 mục 🟢 đã được chủ dự án chốt** (rút lọc qua `/ultrathinking-pro` từ *Mori's Nightmare: Hide and Seek* và *Người ở lại ngày Tết*) nhằm nâng độ điện ảnh của 3 cắt cảnh trọng tâm, tăng áp lực giải đố thời gian thực mà không phá AI/sim `560` lượt, và thổi hồn đời sống miền Tây 2005 qua hệ thống thoại đổi theo 3 ngày.

---

## 1. LUẬT AN TOÀN CHẠY SONG SONG VỚI `TASK-006` (BẮT BUỘC)

1. **CẤM sửa bất kỳ tệp nào thuộc mảng Âm thanh:** `godot/scripts/audio/*`, `godot/assets/audio/*`, `godot/default_bus_layout.tres`, `godot/tests/TestAudioSystem.gd`.
2. **CẤM sửa bản đồ Tiled, AI, Luật lõi hay các UI khác:** `godot/scripts/ai/*`, `godot/scripts/core/{GameState,Puzzles,Endings,SaveManager,QAJump,GameSession}.gd`, `godot/scripts/ui/{TitleMenu,GameHUD,SettingsModal}.gd`, `godot/assets/{maps,ui,sprites}/*`, `godot/project.godot`, `public/*`, `src/*`, `tests/*`.
3. **Gọi âm thanh an toàn với `TASK-006`:** Vì `TASK-006` chạy song song, khi gọi hàm mới của `SoundEngine` (như `set_hiding_muffle`), luôn bọc kiểm tra `if se != null and se.has_method("set_hiding_muffle"): se.call("set_hiding_muffle", ...)`. Riêng `se.play_sfx("pickup_chime", 0.85)` đã có sẵn trong `SoundEngine.gd` từ trước nên gọi trực tiếp an toàn 100%!
4. **CẤM vi phạm `DECISIONS.md` mục 2:** Không thêm minigame việc vặt ban ngày, không thêm ném đồ đánh lạc hướng/đóng cửa chặn ma, không khôi phục mã `705`/`II→III→I`/3 kết thúc cũ/minimap v1/chữ «Đang bị nhìn thấy».

---

## 2. Yêu cầu Triển khai Chi tiết (3 Đòn Nâng Tầm + 2 Nối Âm Gọn)

### Đòn 1 — Tách `godot/scripts/core/CutsceneDirector.gd` (< 180 dòng) cho ĐÚNG 3 Cắt Cảnh Tại Chỗ Đắt Giá Nhất
Tạo `class_name CutsceneDirector` gọn, tái sử dụng (tự bỏ qua an toàn tween chờ khi chạy `--headless` để 5 bộ test chạy nhanh và không treo!), hỗ trợ viền Letterbox mỏng tạm thời, di chuyển/zoom/rung `Camera2D` mượt và chớp sấm:
1. **Cảnh 1 — Hồi tưởng Chú Bảy Ngày 2 (`Map3Day.gd`):**
   - Khớp 100% mô tả trong [REQUIREMENTS.md](../../../REQUIREMENTS.md) mục 3 (*«máy quay tiến sát chú rồi khuôn mặt Ma áo đỏ hiện lên như một cú hù»*):
   - Khi Chú Bảy kể tới đoạn bà áo đỏ lộ mặt, bật Letterbox mỏng + `Camera2D` **zoom chậm và lia sát vào `NPCs/ChuBay`** (`~1.0s`, tối nhẹ rìa) → cắt dứt khoát sang khung **Jumpscare Ma áo đỏ** + rung camera nhẹ + `jumpscare_sting` → trả camera êm về Sang để tiếp diễn Ngày 2.
2. **Cảnh 2 — Nghe lỏm nhóm công nhân Ngày 2 (`Map3Day.gd`):**
   - Khi Sang bước vào vùng `zone_eavesdrop_day2`, bật viền Letterbox mỏng + **lia nhẹ `Camera2D` sang nhóm công nhân mới** (zoom nhẹ `1.38 → 1.48`) + hiện bong bóng cảm thán ngắn tại chỗ trước khi vào các câu thoại nghe lỏm → kết thúc thoại tự trả camera + tắt Letterbox mượt.
3. **Cảnh 3 — Vỡ kính Hành lang Kính Đêm Ngày 3 (`Map3Night.gd`):**
   - **Bỏ hộp thoại modal tĩnh `"CHOANG!! — CỬA KÍNH VỠ TAN"` làm khựng mất nhịp hoảng loạn** (khi vào lượt rượt tập trực tiếp); thay bằng chuỗi cắt cảnh tại chỗ **`~1.8s`** cực căng:
     - Chớp sấm sáng trắng ngắn + rung `Camera2D` + phát `glass_shatter_scream` + đẩy `ghost_body` lao rõ ràng từ phía cửa kính vỡ (`zone_tutorial_window_break`) vào hành lang →
     - Trả quyền điều khiển NGAY LẬP TỨC kèm lời nhắc nổi rõ **`CHẠY! [Shift] tới Tủ nấp góc cua!`** (giữ nguyên 100% luật bảo vệ không bị bắt trong đoạn rượt tập theo `REQUIREMENTS.md` mục 3!).

### Đòn 2 — Khung Giải Đố Lộ Hành Lang 2 Bên (Học Áp Lực *Mori's Nightmare*, 0 Sửa AI / 0 Phá Sim 560)
- Trong `godot/scenes/ui/NightUI.tscn` & `godot/scripts/ui/NightUI.gd`:
  - Giữ nguyên 100% logic giải đố (`112`, `III→V→VIII`, `112358`, bàn ghép 3 mảnh 2 cột) và giữ nguyên `RedDressGhostAI.gd`.
  - Khi mở **3 bảng câu đố thời gian thực (ma vẫn di chuyển)** gồm Khóa số (`combo_lock`), Cầu dao (`breaker`) và Két điện tử (`safe`):
    - **Thu gọn bề ngang thẻ bảng đố** (còn ~`62–68%` chiều ngang màn hình `480px`, căn giữa gọn, vẫn không tràn chữ/nút) và **hạ độ tối lớp nền che ngoài rìa màn hình (`panel_overlay` backdrop alpha xuống `~0.42`)** — trong khi **giữ nền thẻ bên trong đục rõ (`~0.93`)** để chữ & nút đạt chuẩn tương phản WCAG AA ≥ `4.5:1`!
    - Kết quả: Người chơi đang xoay mã `112` hay gõ `112358` **nhìn thấy rõ 2 bên hành lang/cửa phòng, ánh đèn và bóng áo đỏ tiến sát vào** cùng lúc viền đỏ `HeartbeatVignette` đập dồn phía trên!
  - *(Riêng bảng `Tab` / Ghép 3 mảnh mà ma tạm dừng thì giữ độ tối nền đục `~0.86` để đọc tài liệu thoải mái.)*

### Đòn 3 — Thoại Miền Tây 2005 Đổi Theo 3 Ngày (Học Chất Việt Nam Hóa *Người ở lại ngày Tết*)
- Tạo `godot/scripts/core/DayDialogues.gd` (`class_name DayDialogues`) chứa bộ thoại **tùy chọn** đổi theo từng ngày (`map3_day1`, `map3_day2`, `map3_day3_afternoon`) cho đủ 4 NPC ban ngày tại `Map3Day.gd`:
  - **Chị Tư** (tổ trưởng tổ may, áo xanh ngọc): Ngày 1 hướng dẫn hài ấm đời thường miền Tây năm 2005 → Ngày 2 kể thoáng chuyện công nhân ngại tăng ca tối, nhắc vụ cúp điện cũ → Ngày 3 giọng gấp gáp trước cơn giông, dặn Sang đóng kỹ cửa sổ hành lang kính.
  - **Cô Ba** (nhân viên vệ sinh, áo bà ba mận): Ngày 1 nói chuyện dí dỏm về gạch bông/xưởng cũ → Ngày 2 nhắc **sợi chỉ đỏ** kỳ lạ vướng hành lang *(giữ đúng `ADR-005`: chỉ tạo không khí ban ngày, không biến thành vật phẩm/manh mối bắt buộc)* → Ngày 3 thu dọn sớm, nét mặt lo âu dặn Sang giữ mình ca đêm.
  - **Sen Lei & Su Ân** (vợ chồng công nhân người Hoa làm lâu năm — giữ đúng `REQUIREMENTS.md` §2, KHÔNG tự đồng nhất với nhóm công nhân mới ở cảnh nghe lỏm): Ngày 1 chào đón chân tình kiểu người Hoa miền Tây → Ngày 2 nhắc nhẹ xưởng thời chủ cũ năm 2002 từng có chuyện buồn đóng cửa lâu → Ngày 3 khép máy sớm về trước mưa, chúc Sang bình an qua đêm.
- Đảm bảo bấm `[E]` vẫn có thể trò chuyện lại khi họ còn ở đó, **100% tùy chọn** (bỏ qua toàn bộ vẫn đi hết game bình thường theo `REQUIREMENTS.md` §3).

### Bổ sung 2 Nối Âm Thanh Gọn (Phối hợp sạch với `TASK-006` — `AUD-01` & `AUD-08`)
- Trong `Map3Night.gd` (nhặt 3 Mảnh ký ức & Cuốn sổ định mệnh) và `NightUI.gd` (lấy Chìa khóa Cổng phụ từ Két điện tử): gọi `se.play_sfx("pickup_chime", 0.85)`.
- Trong `Map3Night.gd` (lúc chui vào / bước ra tủ nấp): gọi an toàn `if se != null and se.has_method("set_hiding_muffle"): se.call("set_hiding_muffle", is_hiding)`.

---

## 3. File Whitelist & Forbidden Scope

- **File Whitelist (ĐỘC QUYỀN — 0 trùng `TASK-006`):**
  - `godot/scripts/core/CutsceneDirector.gd` *(tạo mới, `< 180` dòng)*
  - `godot/scripts/core/DayDialogues.gd` *(tạo mới)*
  - `godot/scripts/maps/Map3Day.gd`
  - `godot/scripts/maps/Map3Night.gd`
  - `godot/scenes/ui/NightUI.tscn`, `godot/scripts/ui/NightUI.gd`
  - `godot/tests/TestDayScenes.gd`, `godot/tests/TestNightAndAI.gd` *(bổ sung test mới, cấm xóa/làm yếu test cũ)*
  - `.agents/pm/reports/REPORT-008-cutscenes-puzzle-tension-narrative.md`
- **Forbidden Scope (CẤM ĐỤNG):**
  - Toàn bộ mảng Audio (`godot/scripts/audio/*`, `godot/assets/audio/*`, `godot/default_bus_layout.tres`, `godot/tests/TestAudioSystem.gd`).
  - `godot/project.godot`, `godot/scripts/ai/*`, `godot/scenes/Map*.tscn`, `godot/scenes/ui/{GameHUD,SettingsModal}.tscn`, `godot/scripts/ui/{TitleMenu,GameHUD,SettingsModal}.gd`, `godot/scripts/core/GameSession.gd`, `godot/assets/*`, `public/*`, `src/*`, `tests/*`, mọi sổ quản lý PM, và `%APPDATA%\RED-DRESS-2005\`.

---

## 4. Tiêu chí Hoàn thành & Lệnh Kiểm chứng Bắt buộc

1. **SHA-256 `%APPDATA%\RED-DRESS-2005\save_slot.json` & `endings_history.json`** bất biến 100%.
2. **Chạy thật các bộ test liên quan bằng `Godot_v4.7.2-stable_win64_console.exe --headless`:**
   - `TestCoreRules.gd`, `TestDayScenes.gd`, `TestNightAndAI.gd`, `TestPlatformAndUpdater.gd` — **100% PASS (`>= 225` asserts + các test mới kiểm `CutsceneDirector`, 3 tầng thoại 4 NPC không trùng ngày, vỡ kính không còn modal chặn, khung đố có backdrop bán trong suốt `~0.42`, và `pickup_chime`), `EXIT=0`, 0 error**.
3. **Chạy thật `npm run typecheck`, `npm test` (21/21), `npm run sim` (560/560)** — đảm bảo 0 gãy quy tắc & 0 kẹt đường.
4. **Kiểm chứng trực quan bằng tối thiểu 4 ảnh OpenGL thật (`user://screenshots/t08_*.png`):**
   - `t08_01_day2_chubay_zoom_cutscene.png`: Cắt cảnh Letterbox zoom sát Chú Bảy trước Jumpscare.
   - `t08_02_day2_eavesdrop_letterbox.png`: Cắt cảnh Nghe lỏm Ngày 2 với viền Letterbox & lia camera sang nhóm công nhân.
   - `t08_03_night3_glass_break_live.png`: Cảnh vỡ kính Đêm 3 không còn hộp thoại modal che màn hình, hiện trực tiếp hành lang + Ma lao vào + nhắc `CHẠY! [Shift]`.
   - `t08_04_night3_keypad_open_corridor.png`: Khung Khóa số `112` gọn rõ (thẻ đục dễ đọc) nhưng rìa 2 bên mở sáng/bán trong suốt nhìn thấy hành lang + viền đỏ nhịp tim.
5. **Ghi báo cáo đầy đủ kèm log chạy thật & `git diff --stat` vào:**
   `.agents/pm/reports/REPORT-008-cutscenes-puzzle-tension-narrative.md` *(không sửa sổ PM)*.

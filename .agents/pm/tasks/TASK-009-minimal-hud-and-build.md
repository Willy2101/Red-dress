# TASK-009 — Thiết kế lại HUD Tối giản Theo Bản Vẽ Chủ Dự Án *(Giao cho Phiên FRONT-END)*

- **Mã phiếu:** `TASK-009`
- **Trạng thái:** `READY` *(Chủ dự án đã gửi bản vẽ tay chính thức ngày 25/12/2026)*
- **Phiên phụ trách:** **`FRONT-END`** *(UI/UX, HUD & VFX 2D — Godot 4.7.2)*
- **Ngày giao:** 25/12/2026
- **Mục tiêu:** Chuyển toàn bộ HUD trong màn chơi (cả Ban ngày `GameHUD` lẫn Ban đêm `NightUI`) sang **bố cục siêu tối giản theo đúng bản vẽ tay của chủ dự án** để giải phóng tối đa không gian màn hình, kiểm chứng 5/5 bộ test + 3 ảnh OpenGL thật (`t09_01..03.png`). *(Phần xuất `.exe` & commit/push GitHub tách riêng sang **`TASK-010`** cho Phiên `WORKER` sau khi nghiệm thu `TASK-009`.)*

---

## 1. Đặc tả Chính xác Theo Bản Vẽ Tay Của Chủ Dự Án

Bố cục màn hình chơi (`480×270` → `1280×720`) khi đi lại bình thường **CHỈ giữ đúng 2 cụm gọn ở cạnh trái**, dọn trống hoàn toàn góc trên-trái, góc trên-phải và đáy giữa:

```text
┌──────────────────────────────────────────────────────────┐
│                                                          │
│                                                          │
│  ┌──┐                                                    │
│  │📋│ ◄─ Icon vuông nhỏ "Bảng nhiệm vụ" ở mép trái       │
│  └──┘    (cao ~36–42% từ trên xuống, sát mép trái)       │
│          • Bấm click vào icon → xổ ngang thẻ mục tiêu    │
│          • Bấm [Tab] → mở bảng Danh sách / Sổ tay đủ     │
│                                                          │
│                                                          │
│  ════════════  ◄─ Thanh đỏ mảnh (Tinh thần)              │
│  ══════════    ◄─ Thanh vàng mảnh (Sức chạy [Shift])     │
│                   (cả 2 gộp gọn ở góc trái dưới, KHÔNG   │
│                    bọc khung hộp to chiếm chỗ)           │
└──────────────────────────────────────────────────────────┘
```

### Chi tiết kỹ thuật bắt buộc
1. **Icon vuông nhỏ `Bảng nhiệm vụ` (áp dụng đồng bộ cho CẢ `GameHUD` Ban ngày lẫn `NightUI` Ban đêm):**
   - Đặt ở **mép trái màn hình** (khoảng `x = 8`, căn dọc khoảng `36%–42%` từ trên xuống — đúng vị trí ô vuông xanh trong bản vẽ chủ dự án).
   - Kích thước siêu gọn (`~22×22px` đến `24×24px` trên viewport `480×270`): nền tối viền mỏng sắc nét (đồng bộ Theme `TASK-005`), biểu tượng sổ/nhiệm vụ rõ nét kèm chấm vàng/đỏ nhỏ nhấp nhẹ khi mục tiêu vừa thay đổi.
   - **Tương tác (100% bàn phím + chuột tùy ý):**
     - **Bấm vào icon** (hoặc phím `Q` mở nhanh, không đụng phím cũ): trượt mở ngang ngay bên phải icon (`<180ms`) một thẻ mục tiêu nhỏ gọn liệt kê danh sách việc hiện tại; bấm lại hoặc bấm `Esc` là thu gọn ngay thành icon vuông.
     - **Bấm `Tab`**: vẫn mở bảng `TabOverlay` / `Tài liệu & Mảnh ký ức` đầy đủ đúng luật `REQUIREMENTS.md` (khóa `Tab` khi đang bị rượt kèm lời nhắc ngắn).
   - **Bỏ các hộp chữ to cố định ở 2 góc trên lúc đi lại** (`TopLeftHud`/`TopRightHud` ở `GameHUD`, `ObjectivesPanel` ở `NightUI`) để màn hình thoáng sạch 100%.
2. **2 Thanh mảnh ở góc trái dưới (`NightUI` — Tinh thần đỏ + Sức chạy vàng):**
   - Gộp chung vào 1 cụm **`SurvivalBars`** đặt tại **góc trái dưới** (`anchor_left = 0, anchor_top = 1, anchor_bottom = 1`, `offset_left = 10`, `offset_bottom = -10`, bề rộng gọn `~92–104px`).
   - **KHÔNG dùng khung hộp `PanelContainer` to đùng có padding dày bao ngoài!** Chỉ dùng rãnh tối mảnh + viền `1px` quanh từng thanh, bỏ tiêu đề chữ dài (`Tinh thần` / `Sức chạy [Shift]`) để siêu gọn đúng bản vẽ:
     - **Thanh trên (Đỏ — Tinh thần):** Cao **`4–5px`**, màu đỏ rực (`#EF4444` / `#DC2626`, nhấp sáng rõ khi đang giảm), luôn hiện trong ca đêm.
     - **Thanh dưới (Vàng — Sức chạy `[Shift]`):** Cao **`3–4px`**, màu vàng tươi (`#FACC15`), xếp ngay dưới thanh đỏ cách `4px`. Giữ đúng luật `REQUIREMENTS.md` §4: **chỉ hiện khi đang chạy `Shift` hoặc đang hồi sức**, kèm nhãn nhỏ `Thở gấp!` sát bên phải thanh vàng khi gần cạn sức.
3. **Giữ nguyên 100% luật cũ & Anti-Regression (`UI-12` + `TASK-008` + `REQUIREMENTS.md`):**
   - Toàn bộ cụm Icon `Bảng nhiệm vụ` và cụm 2 thanh góc trái dưới **TỰ ĐỘNG ẨN** khi mở bất kỳ Modal / Cutscene / Pause / Bảng câu đố / Kết thúc / Dialogue nào (`UI-12`).
   - `PromptPill` (`[E] ...`) giữ ở đáy giữa màn hình (hoàn toàn thoáng sạch).
   - Giữ nguyên khung đố bán trong suốt `0.42` của `TASK-008`, viền đỏ `HeartbeatVignette` 4 mép trên bảng đố, khe nan tủ `locker_slats`, không thêm chữ cấm («Đang bị nhìn thấy»).

---

## 2. File Whitelist & Forbidden Scope

- **File Whitelist (ĐƯỢC PHÉP SỬA / TẠO — Độc quyền Phiên `FRONT-END`):**
  - `godot/scenes/ui/GameHUD.tscn`, `godot/scripts/ui/GameHUD.gd`
  - `godot/scenes/ui/NightUI.tscn`, `godot/scripts/ui/NightUI.gd`
  - `godot/tests/TestDayScenes.gd`, `godot/tests/TestNightAndAI.gd` *(cập nhật test đường dẫn HUD mới & thêm test cho Icon nhiệm vụ mép trái + 2 thanh mảnh góc trái dưới; cấm xóa/làm yếu test gameplay/câu đố/kết thúc)*
  - `.agents/pm/reports/REPORT-009-minimal-hud.md`
- **Forbidden Scope (CẤM ĐỤNG):**
  - Không xuất `.exe`, không `git commit` / `git push` *(phần đó tách sang `TASK-010` cho Phiên `WORKER`)*.
  - `godot/scripts/audio/*`, `godot/assets/audio/*`, `godot/default_bus_layout.tres`, `godot/tests/TestAudioSystem.gd`
  - `godot/scripts/core/*`, `godot/scripts/ai/*`, `godot/scripts/maps/*`, `godot/scenes/Map*.tscn`, `godot/scenes/TitleMenu.tscn`, `godot/scripts/ui/TitleMenu.gd`, `SettingsModal.*`, `godot/project.godot`
  - `public/*`, `src/*`, `tests/*`, `config/*`, bộ sổ quản lý PM, và `%APPDATA%\RED-DRESS-2005\`.

---

## 3. Tiêu chí Hoàn thành & Lệnh Kiểm chứng Bắt buộc

1. **SHA-256 `%APPDATA%\RED-DRESS-2005\save_slot.json`, `endings_history.json`, `settings.json`** bất biến 100%.
2. **Chạy đủ 5/5 bộ test Godot (`Godot_v4.7.2-stable_win64_console.exe --headless`)** — **100% PASS (`>= 265` asserts), `EXIT=0`**.
3. **Chạy `npm run typecheck`, `npm test` (21/21), `npm run sim` (560/560)** — 100% PASS.
4. **Chụp 3 ảnh OpenGL thật (`user://screenshots/t09_*.png`)** chứng minh khớp 100% bản vẽ chủ dự án:
   - `t09_01_day_minimal_hud.png`: Màn Ban ngày trống sạch 2 góc trên, chỉ còn Icon vuông nhỏ `Bảng nhiệm vụ` sát mép trái.
   - `t09_02_night_minimal_hud.png`: Màn Đêm Ngày 3 chỉ có Icon vuông nhỏ `Bảng nhiệm vụ` mép trái + 2 thanh mảnh đỏ (Tinh thần) & vàng (Sức chạy) xếp sát nhau ở góc trái dưới (không bọc hộp to).
   - `t09_03_mission_drawer_open.png`: Trạng thái bấm vào Icon `Bảng nhiệm vụ` xổ ngang gọn danh sách mục tiêu ngay cạnh icon.
5. **Ghi toàn bộ bằng chứng chạy thật vào:**
   `.agents/pm/reports/REPORT-009-minimal-hud.md`.

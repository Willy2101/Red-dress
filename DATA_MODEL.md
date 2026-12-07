# DATA_MODEL — Mô hình Dữ liệu Cục bộ & Hợp đồng Bản đồ Tiled

> Đây là **nguồn chính thức duy nhất** cho định dạng lưu cục bộ trên Windows 11, quy tắc tách biệt dữ liệu (ô lưu thật vs lịch sử kết thúc vs cài đặt vs nhảy chặng nội bộ), hợp đồng đối tượng Tiled và bảng thông số cân bằng. Luật sử dụng xem tại [REQUIREMENTS.md](./REQUIREMENTS.md); kiến trúc xem tại [ARCHITECTURE.md](./ARCHITECTURE.md).

---

## 1. Chính sách Lưu trữ Cục bộ trên Windows 11

Toàn bộ dữ liệu người chơi được lưu tại **thư mục dữ liệu ứng dụng của Windows** (ví dụ `%APPDATA%\RED-DRESS-2005\`), tách hoàn toàn khỏi thư mục cài đặt chương trình để **cập nhật tự động hoặc cài đè bộ cài ổn định không bao giờ làm mất tiến độ**.

| Tệp dữ liệu | Mục đích | Ghi đè khi Chơi mới? | Ghi đè khi Cập nhật? | Đụng tới khi Nhảy 5 chặng nội bộ? |
| :--- | :--- | :---: | :---: | :---: |
| `save_slot.json` | **1 ô lưu thật duy nhất** (tiến độ chặng, câu đố, vật phẩm, vị trí lưu). | Chỉ khi người chơi **lưu lượt mới và xác nhận ghi đè**. | **KHÔNG** | **KHÔNG** |
| `endings_history.json` | Danh sách tên các kết thúc đã mở & danh sách cắt cảnh đã xem (để cho bỏ qua). | **KHÔNG** | **KHÔNG** | **KHÔNG** |
| `settings.json` | Chế độ màn hình (toàn màn hình/cửa sổ) và 3 thanh âm lượng (Chung, Nhạc, Hiệu ứng). | **KHÔNG** | **KHÔNG** | **KHÔNG** |
| `updater_state.json` | Trạng thái kiểm tra cập nhật & cờ khóa dính (`stickyRequiredVersion`) khi đã biết có bản bắt buộc. | **KHÔNG** | Cập nhật khi lên bản mới thành công | **KHÔNG** |
| `qa_temp_slot.json` | **Ngăn dữ liệu tạm riêng** cho Menu nhảy 5 chặng (chỉ tồn tại ở bản kiểm thử nội bộ). | Tự làm mới mỗi lần nhảy chặng | Không ảnh hưởng bản phát hành | **CÓ (chỉ dùng tệp này)** |

---

## 2. Cấu trúc Dữ liệu Chi tiết (JSON Schema Khái niệm)

### A. Ô lưu thật (`save_slot.json`)
```json
{
  "schemaVersion": 1,
  "savedAtIso": "2026-12-03T22:00:00Z",
  "checkpointId": "night3_safe_room",
  "chapter": "map3_night3",
  "savePointId": "checklist_manager_room",
  "dayProgress": {
    "day1CheckedStorage": true,
    "day1CheckedSewing": true,
    "day2MetChuBay": true,
    "day2Eavesdropped": true,
    "day3PreOutageChecked": true,
    "tutorialChaseCompleted": true
  },
  "inventory": {
    "memoryFragmentsCollected": ["frag_1", "frag_2", "frag_3"],
    "fragmentBoardSlots": ["frag_1", "frag_2", "frag_3"],
    "fragmentsAssembled": true,
    "hasDestinyNotebook": false,
    "hasSideGateKey": false
  },
  "puzzles": {
    "comboLockDigits": [1, 1, 2],
    "comboLockSolved": true,
    "breakerStepsDone": ["III", "V", "VIII"],
    "breakerSolved": true,
    "powerEnabled": true,
    "safeSolved": false
  },
  "doors": {
    "mainDoorUnlocked": true,
    "sideGateUnlocked": false
  },
  "notebookEntries": ["chu_bay_handover_power", "chu_bay_warning_light"]
}
```
> *Ghi chú khôi phục giữa đêm:* Khi tải `save_slot.json` ở điểm lưu Phòng Quản lý, `sanity` và `stamina` luôn khởi tạo đầy `100%`, còn Ma áo đỏ đặt lại ở điểm bắt đầu tuyến tuần ngoài khu an toàn đủ xa cửa Phòng Quản lý.

### B. Lịch sử kết thúc & Cắt cảnh (`endings_history.json`)
```json
{
  "schemaVersion": 1,
  "unlockedEndings": ["thoat_than_trong_dem", "ho_so_dang_do"],
  "seenCutscenes": ["map1_call", "map2_bus", "day2_chu_bay_flashback", "night3_window_break"]
}
```
- Danh sách ngoài Menu chính chỉ hiển thị tên các mục có trong `unlockedEndings`, **không hiển thị tổng số hay số nhánh còn thiếu**.

### C. Cài đặt (`settings.json`)
```json
{
  "schemaVersion": 1,
  "displayMode": "fullscreen",
  "volume": {
    "master": 0.8,
    "music": 0.7,
    "sfx": 0.85
  }
}
```

### D. Trạng thái Cập nhật (`updater_state.json`)
```json
{
  "schemaVersion": 1,
  "installedVersion": "1.0.0",
  "stickyRequiredVersion": null,
  "lastSuccessfulManifestAt": "2026-12-03T22:00:00Z"
}
```

---

## 3. Hợp đồng Lớp Đối tượng Bản đồ Tiled (Map Contract)

Để chủ dự án sửa bản đồ thoải mái trong Tiled mà game vẫn chạy chuẩn, mọi tệp bản đồ (`map1_ptit.tmx`, `map2_gate.tmx`, `map3_factory.tmx`) tuân thủ quy ước lớp sau:

| Tên lớp trong Tiled | Loại lớp | Ý nghĩa bắt buộc |
| :--- | :--- | :--- |
| `floor` | Tile Layer | Nền sàn, đường đi, gạch bông, khoảng sân tối. |
| `walls` | Tile Layer | Tường bao, vách ngăn, vật cản cứng (tự sinh va chạm & chắn tầm nhìn Ma áo đỏ). |
| `props_low` / `props_high` | Tile Layer | Đồ nội thất (máy may, kệ vải, bàn cắt, biển tên phòng) sắp lớp theo chiều cao. |
| `zones` | Object Layer | Vùng khu vực (`zone_safe_manager`, `zone_powered_light`, `zone_rain_audio`, `zone_eavesdrop_day2`, `zone_tutorial_window_break`). |
| `interactables` | Object Layer | Điểm tương tác đặt tên cố định: `save_checklist_manager`, `puzzle_combo_lock`, `puzzle_breaker`, `puzzle_safe`, `door_main`, `door_side_gate`, `clue_frag_1`, `clue_frag_2`, `clue_frag_3`, `clue_destiny_notebook`, `clue_note_power_code`, `clue_note_breaker_order`. |
| `hiding_spots` | Object Layer | Các tủ/gầm bàn nấp (`hide_tutorial_locker`, `hide_sewing_table`, `hide_storage_cabinet`, `hide_office_cabinet`, `hide_restroom_stall`). |
| `patrol_routes` | Object Layer | Các điểm tọa độ tuần tra (`patrol_route_1`, `patrol_route_2`, `patrol_route_3`) và điểm sinh ma xa khu an toàn (`ghost_safe_reload_spawn`). |

---

## 4. Bảng Thông số Cân bằng & Mật mã Tạm (`balance.json`)

Toàn bộ con số nhạy cảm được đặt tập trung vào một tệp cấu hình riêng để dễ chỉnh qua chơi thử (không phải tìm sửa sâu trong mã):
- **Mật mã tạm v1:** `comboLock: "112"`, `breakerOrder: ["III", "V", "VIII"]`, `safeCode: "112358"`, `safeHintText: "1 ? ? 3 5 ?"`.
- **Thông số sinh tồn (khởi điểm tạm — đo và chỉnh bằng chơi thử thật ở Chặng 3–4):** tốc độ đi bộ/chạy của Sang, tốc độ đi tuần/rượt của Ma áo đỏ, thời gian khựng trước khi rượt, tầm nhìn tối vs khi bật đèn pin/đứng dưới ánh điện, bán kính nghe tiếng chạy, tốc độ hao/hồi sức chạy, tốc độ giảm/hồi tinh thần, khoảng cách kích hoạt nhịp tim và viền đỏ.

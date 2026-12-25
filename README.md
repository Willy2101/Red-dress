# RED-DRESS (2005) — LONG AN — NĂM 2005

> **Thể loại:** Game PC Windows 11 chơi một người, 2D pixel art nhìn từ trên chéo 3/4 — Kinh dị sinh tồn kết hợp giải đố thời gian thực, pha chất hài miền Tây trong lời ăn tiếng nói ban ngày.
> **Engine chính:** **Godot 4.7.2** (`godot/`, xuất trực tiếp `godot/build/RED-DRESS-2005.exe`) — theo `ADR-012`.
> **Kho GitHub:** https://github.com/Willy2101/Red-dress (nhánh chính `main`, CI GitHub Actions tại `.github/workflows/ci.yml`).
> **Trạng thái hiện tại:** Đã hoàn thiện nền tảng Godot 4.7.2 (đủ 3 Map Ban ngày + Đêm Ngày 3 + 5 Kết thúc, lớp kiểm tra cập nhật & xuất bản Windows Desktop) song song lớp đối chiếu/kiểm chuẩn TypeScript tại `src/` và `tests/` (bao gồm `tests/asset-sync.test.ts`). Đang dọn nền móng kho GitHub (`F1`–`F4`) theo quy trình PM ↔ Worker (`ADR-013`).

---

## Bản đồ nguồn chính thức (Single Source of Truth)

Mỗi chủ đề chỉ duy trì nội dung chính thức tại **một tệp duy nhất**; các tệp khác liên kết về đây để tránh lệch thông tin:

| Tài liệu | Vai trò chính thức |
| :--- | :--- |
| [HUONG_DAN_CHO_TOI.md](./HUONG_DAN_CHO_TOI.md) | Sổ tay tiếng Việt đời thường dành riêng cho chủ dự án, hiển thị mốc **«BẠN ĐANG Ở ĐÂY»** và câu lệnh bước tiếp theo. |
| [REQUIREMENTS.md](./REQUIREMENTS.md) | Toàn bộ kịch bản 3 map, nhân vật, luật sinh tồn, điều khiển, câu đố, 5 kết thúc, lưu game, cập nhật và tiêu chí nghiệm thu v1. |
| [DESIGN.md](./DESIGN.md) | Mỹ thuật pixel 2D, bảng màu, chữ tiếng Việt, âm thanh tĩnh lặng, bản vẽ 3 map (kèm Map 3 dạng nhánh nối hành lang), HUD, 5 trạng thái giao diện và quy trình dùng Figma cho UI. |
| [ARCHITECTURE.md](./ARCHITECTURE.md) | Kiến trúc phần mềm chơi một người cục bộ trên Windows 11 (Godot 4.7.2 + lớp đối chiếu TypeScript/Vitest), tách lớp lõi – bản đồ Tiled – giao diện – nền tảng. |
| [DATA_MODEL.md](./DATA_MODEL.md) | Cấu trúc dữ liệu cục bộ (ô lưu thật, lịch sử kết thúc, cài đặt, ngăn tạm nhảy chặng, trạng thái cập nhật, hợp đồng đối tượng Tiled và bảng cân bằng). |
| [TESTING.md](./TESTING.md) | Chiến lược kiểm thử 4 tầng (luật riêng → hàng trăm lượt giả lập không kẹt → kiểm kết hợp → bấm thử Windows 11 & beta). |
| [DECISIONS.md](./DECISIONS.md) | Nhật ký toàn bộ quyết định sản phẩm/kỹ thuật đã chốt (`ADR-012` Godot 4.7.2, `ADR-013` quy trình PM ↔ Worker) và danh sách các quy tắc cũ đã hết hiệu lực. |
| [DEPLOYMENT.md](./DEPLOYMENT.md) | Quy trình phát hành beta 0 đồng qua GitHub, cập nhật bắt buộc 1 bấm, rút bản lỗi trong 1 phút và đường cứu người đã cài bản lỗi. |
| [TASKS.md](./TASKS.md) | Lộ trình 5 chặng, danh sách đầu việc kiểm chứng được, mốc **«BẠN ĐANG Ở ĐÂY»** và bàn giao kỹ thuật. |
| [PROJECT_MEMORY.md](./PROJECT_MEMORY.md) | Bộ nhớ sống gọn nhẹ của dự án (đồng bộ 100% với [.agents/PROJECT_MEMORY.md](./.agents/PROJECT_MEMORY.md)). |
| [AGENTS.md](./AGENTS.md) | Quy tắc bắt buộc cho mọi AI Agent làm việc trong kho này, gồm **4 Luật Vàng** và ranh giới bảo vệ tệp. |

---

## Vai trò các thư mục chính & Quy trình PM ↔ Worker (`ADR-013`)

- **`godot/`:** Dự án chính **Godot 4.7.2** (chạy và đóng gói `godot/build/RED-DRESS-2005.exe`). Chứa scene, script GDScript, kiểm thử Godot (`godot/tests/`), bản sao tài nguyên bản đồ/cấu hình đã đồng bộ và âm thanh.
- **`src/` + `tests/`:** Lớp đối chiếu logic thuần TypeScript và kiểm chuẩn tự động (Vitest + Phaser 3), chạy bộ mô phỏng không kẹt đường (`npm run sim`) và kiểm khớp SHA-256/TMX↔TMJ (`tests/asset-sync.test.ts`).
- **Quy trình PM ↔ Worker (`ADR-013`):** PM (Orchestrator) giữ quyền **Single Writer** đối với các sổ quản lý (`TASKS.md`, `TESTING.md`, `DECISIONS.md`, `HUONG_DAN_CHO_TOI.md`, `PROJECT_MEMORY.md`, `.agents/PROJECT_MEMORY.md`, `.agents/pm/BOARD.md`, `.agents/pm/tasks/*`). Worker nhận phiếu giao việc trong `.agents/pm/tasks/`, chỉ sửa đúng File Whitelist, chạy kiểm chứng thật và ghi báo cáo vào `.agents/pm/reports/`.

---

## Tài nguyên hiện có đã kiểm chứng

- **Bản đồ Tiled (`public/assets/maps/` & bản đồng bộ `godot/assets/maps/`):** Đầy đủ 3 map `.tmx`/`.tmj` (`map1_ptit`, `map2_gate`, `map3_factory` kích thước `60 × 45` ô `16 × 16`), tileset `red_dress_tileset.png`/`.tsx`/`.tres`, tệp dự án Tiled (`red-dress.tiled-project`, `red-dress.tiled-session`) cùng các ảnh thử nghiệm nền trường PTIT.
- **Âm thanh (`godot/assets/audio/`):** 16 tệp âm thanh `.wav` (nhạc menu, sting ngày/đêm, bước chân, mưa, nhịp tim, thở gấp, cửa, cầu dao, kính vỡ, chuông điện thoại, nhặt đồ, thoại, jumpscare) kèm hồ sơ nguồn gốc `godot/assets/audio/PROVENANCE.md`.
- **Lưu ý bảo vệ tệp:** `public/assets/maps/ĐỀ TRIẾT.doc` là tài liệu cá nhân ngoài game — tuyệt đối không tính là tài nguyên game, không đưa vào Git và không chỉnh sửa/xóa.

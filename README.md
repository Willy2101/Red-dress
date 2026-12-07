# RED-DRESS (2005) — LONG AN — NĂM 2005

> **Thể loại:** Game PC Windows 11 chơi một người, 2D pixel art nhìn từ trên chéo 3/4 — Kinh dị sinh tồn kết hợp giải đố thời gian thực, pha chất hài miền Tây trong lời ăn tiếng nói ban ngày.
> **Trạng thái hiện tại:** Đã chốt phạm vi v1, bản vẽ 3 map (Map 3 dạng nhánh nối bằng hành lang) và hoàn thiện bộ 12 tài liệu chuẩn. **Chưa bắt đầu viết mã nguồn game** — chờ chủ dự án cho phép bước sang Chặng 1.

---

## Bản đồ nguồn chính thức (Single Source of Truth)

Mỗi chủ đề chỉ duy trì nội dung chính thức tại **một tệp duy nhất**; các tệp khác liên kết về đây để tránh lệch thông tin:

| Tài liệu | Vai trò chính thức |
| :--- | :--- |
| [HUONG_DAN_CHO_TOI.md](./HUONG_DAN_CHO_TOI.md) | Sổ tay tiếng Việt đời thường dành riêng cho chủ dự án, hiển thị mốc **«BẠN ĐANG Ở ĐÂY»** và câu lệnh bước tiếp theo. |
| [REQUIREMENTS.md](./REQUIREMENTS.md) | Toàn bộ kịch bản 3 map, nhân vật, luật sinh tồn, điều khiển, câu đố, 5 kết thúc, lưu game, cập nhật và tiêu chí nghiệm thu v1. |
| [DESIGN.md](./DESIGN.md) | Mỹ thuật pixel 2D, bảng màu, chữ tiếng Việt, âm thanh tĩnh lặng, bản vẽ 3 map (kèm Map 3 dạng nhánh nối hành lang), HUD, 5 trạng thái giao diện và quy trình dùng Figma cho UI. |
| [ARCHITECTURE.md](./ARCHITECTURE.md) | Kiến trúc phần mềm chơi một người cục bộ trên Windows 11, tách lớp lõi – bản đồ Tiled – giao diện – nền tảng. |
| [DATA_MODEL.md](./DATA_MODEL.md) | Cấu trúc dữ liệu cục bộ (ô lưu thật, lịch sử kết thúc, cài đặt, ngăn tạm nhảy chặng, trạng thái cập nhật, hợp đồng đối tượng Tiled và bảng cân bằng). |
| [TESTING.md](./TESTING.md) | Chiến lược kiểm thử 4 tầng (luật riêng → hàng trăm lượt giả lập không kẹt → kiểm kết hợp → bấm thử Windows 11 & beta). |
| [DECISIONS.md](./DECISIONS.md) | Nhật ký toàn bộ quyết định sản phẩm/kỹ thuật đã chốt và danh sách các quy tắc cũ đã hết hiệu lực. |
| [DEPLOYMENT.md](./DEPLOYMENT.md) | Quy trình phát hành beta 0 đồng qua GitHub, cập nhật bắt buộc 1 bấm, rút bản lỗi trong 1 phút và đường cứu người đã cài bản lỗi. |
| [TASKS.md](./TASKS.md) | Lộ trình 5 chặng, danh sách đầu việc kiểm chứng được, mốc **«BẠN ĐANG Ở ĐÂY»** và bàn giao kỹ thuật. |
| [PROJECT_MEMORY.md](./PROJECT_MEMORY.md) | Bộ nhớ sống gọn nhẹ của dự án (đồng bộ 100% với [.agents/PROJECT_MEMORY.md](./.agents/PROJECT_MEMORY.md)). |
| [AGENTS.md](./AGENTS.md) | Quy tắc bắt buộc cho mọi AI Agent làm việc trong kho này, gồm **4 Luật Vàng** và ranh giới bảo vệ tệp. |

---

## Tài nguyên hiện có đã kiểm chứng (03/12/2026)

- [public/assets/maps/](./public/assets/maps/): chứa khung trống `factory_map.tmx` (`40 × 30` ô `16 × 16`), các bản thử nền trường PTIT (`map1_ptit_bg_layer1*.png`), ảnh tham chiếu `images.jpg`, tệp dự án/phiên Tiled (`red-dress.tiled-project`, `red-dress.tiled-session`).
- **Lưu ý bảo vệ tệp:** `public/assets/maps/ĐỀ TRIẾT.doc` là tài liệu cá nhân ngoài game — tuyệt đối không tính là tài nguyên game và không chỉnh sửa/xóa.
- Thư mục hiện chưa khởi tạo kho Git (sẽ khởi tạo ở bước lập trình đầu tiên khi chủ dự án cho phép).

# DECISIONS — Nhật ký Quyết định Dự án (ADRs) RED-DRESS (2005)

> Đây là **nguồn chính thức duy nhất** ghi lại các quyết định sản phẩm và kỹ thuật đã được chủ dự án phê duyệt, cùng danh sách những chi tiết cũ đã hết hiệu lực để tránh AI hoặc người làm sau khôi phục nhầm.

---

## 1. Các quyết định cốt lõi đã chốt (Đang có hiệu lực)

| Mã | Ngày chốt | Hạng mục | Quyết định đã chốt | Lý do / Đánh đổi chính |
| :--- | :--- | :--- | :--- | :--- |
| **ADR-001** | 03/12/2026 | Phạm vi nền tảng & người chơi | Game PC **Windows 11**, chơi một người cục bộ, không tài khoản/máy chủ game; chỉ dùng Internet khi mở game để kiểm tra cập nhật GitHub. | Phù hợp ngân sách vận hành 0 đồng và kinh nghiệm dự án đầu tay. |
| **ADR-002** | 03/12/2026 | Chân tướng 1 (có sổ) vs Chân tướng 2 | Cửa chính (có sổ) chỉ chiếu Sang đọc sổ và quyết định ở lại; **giữ riêng cảnh hồi tưởng năm 2002 từ góc nhìn nhân chứng cho Cổng phụ (Chân tướng 2)**. | Tạo phần thưởng hình ảnh rõ rệt cho người chơi giải thêm két mở cổng phụ; chấp nhận nhánh cửa chính có sổ ít chi tiết thị giác hơn. |
| **ADR-003** | 03/12/2026 | Màn chữ hậu truyện | Hiện màn chữ **`to be continue...`** (vài giây, cho bấm về sớm rồi về menu RED-DRESS) ở **cả 4 nhánh thoát thân**. *Kết thúc xấu* giữ màn kết riêng 2 nút «Trở về menu chính» và «Quay lại trước đó». | Giữ khuôn khép màn thống nhất cho mọi nhánh thoát thân và giữ nhịp thử lại nhanh khi thua. |
| **ADR-004** | 03/12/2026 | Tên kết thúc 1–2 mảnh | **Giữ nguyên tên «Hồ sơ dang dở»** dù tên 3 vật phẩm đã đổi thành «Mảnh ký ức». | Khớp diễn biến công an nhận ra dấu bộ hồ sơ cũ năm 2002 nhưng thiếu mảnh. |
| **ADR-005** | 03/12/2026 | Vai trò «sợi chỉ đỏ» (Cô Ba) | Giữ làm **chi tiết tạo không khí và gợi liên tưởng ban ngày**, không phải manh mối bắt buộc. | Tránh rối túi đồ và bảo toàn luật thoại tùy chọn ban ngày không chặn đường thoát ban đêm. |
| **ADR-006** | 03/12/2026 | Phím cảm ứng ảo | **Không hiện phím cảm ứng ảo trên bản Windows v1**; giữ đường chờ bên trong lớp điều khiển để tự hiện phím ảo khi cập nhật nền tảng điện thoại về sau. | Giữ khung pixel 480×270 sạch sẽ trên PC và giảm khối lượng kiểm thử v1. |
| **ADR-007** | 03/12/2026 | Cách ly Menu nhảy 5 chặng (nội bộ) | Menu nhảy 5 chặng chỉ có ở bản kiểm thử nội bộ và chạy trên **ngăn dữ liệu tạm riêng**, tuyệt đối không đụng ô lưu thật hay danh sách kết thúc thật. | Chống mất ô lưu thật khi test và tách sạch kết quả nhảy chặng khỏi kết quả beta. |
| **ADR-008** | 03/12/2026 | Đường khắc phục bản cập nhật lỗi | Rút bản lỗi trong **1 phút** trên GitHub để chặn người mới + **đăng lại bản ổn định dưới số phiên bản mới hơn** để người đã lỡ cài tự cập nhật 1 bấm; lỗi nặng hỏng màn khởi động thì gửi link bộ cài ổn định cài đè (vẫn giữ nguyên file lưu ở thư mục dữ liệu người dùng). | An toàn và ít lỗi hơn cơ chế tự hạ ngược phiên bản trên Windows; giữ ngân sách 0 đồng. |
| **ADR-009** | 03/12/2026 | Bố cục Map 3 (Xưởng may) | Dùng **sơ đồ dạng nhánh tách cánh nối bằng hành lang** (có khoảng sân tối bên ngoài và hành lang nối vòng chống kẹt), không dùng khối hộp kín. Chủ dự án sẽ chỉnh sửa trực tiếp bản đồ Tiled về sau. | Tăng cảm giác xưởng rộng ban ngày và căng thẳng hành lang tối ban đêm; dễ chỉnh sửa bằng Tiled. |
| **ADR-010** | 03/12/2026 | Công cụ thiết kế & dựng game (giai đoạn đầu) | Dùng **Figma** để thiết kế/đồng bộ lớp giao diện UI và 16 model 2D; giai đoạn Chặng 1–3 dùng **Tiled + Phaser 3 (TypeScript)** để dựng nguyên mẫu và bộ giả lập kiểm chứng. *(Đã mở rộng engine chính sang Godot 4.7.2 tại **ADR-012**.)* | Dùng đúng thế mạnh từng công cụ: Figma làm UI/mẫu nhân vật sắc nét, Tiled + bộ giả lập xác minh không kẹt đường. |
| **ADR-011** | 03/12/2026 | Quyền viết mã theo từng chặng | Hoàn thiện bộ 12 tài liệu chuẩn trước; **chờ chủ dự án xác nhận lại mới bắt đầu tạo bản đồ Tiled và viết mã nguồn game**. | Giữ kiểm soát phạm vi chặt chẽ, chủ dự án nắm rõ từng bước dù không biết lập trình. |
| **ADR-012** | 07/12/2026 *(ghi sổ 24/12/2026)* | Chuyển engine phát triển & đóng gói chính sang **Godot 4.7.2** | Chuyển bản game chính thức và đóng gói Windows 11 `.exe` sang **Godot 4.7.2** tại `godot/` (xuất trực tiếp `godot/build/RED-DRESS-2005.exe` không cần Tauri/Electron). Giữ nguyên **Tiled (`.tmx`/`.tmj`)**, bộ **Figma** và bản **Phaser 3 + bộ giả lập 560 lượt** tại `src/` làm kho đối chiếu kiểm chuẩn. | Đóng gói `.exe` Windows 11 gọn và ổn định hơn, dễ chỉnh trực quan Scene/Lighting/Audio trong Godot mà vẫn bảo toàn 100% quy tắc, bản đồ Tiled và bộ kiểm thử không kẹt đường. |
| **ADR-013** | 24/12/2026 | Xóa thư mục vỏ rỗng `rr-project/` & áp dụng mô hình PM ↔ Worker | Xóa sạch thư mục vỏ Godot rỗng `rr-project/` (tạo ngày 07/12, không chứa dữ liệu game); điều phối công việc qua bảng `.agents/pm/BOARD.md` và phiếu `TASK-XXX` với Quản lý Dự án là Single Writer cho bộ sổ nhớ. | Tránh Worker mở nhầm dự án rỗng và ngăn 2 Agent sửa đè nhau hoặc làm lệch 4 tệp nhớ. |
| **ADR-014** | 26/12/2026 | Mở rộng mặt bằng Map 3 từ `60×45` lên **`80×60` ô (`1280×960` px)** & tự nhận kích thước BFS | Mở rộng bản đồ xưởng may `map3_factory.{tmx,tmj}` và `Map3Day/Night.tscn` lên `80×60` ô (giữ nguyên cấu trúc 7 phòng + hành lang nhánh nối, 3 tuyến tuần, 5 điểm nấp và 5 kết thúc); chuyển `RedDressGhostAI.gd:build_walk_grid_from_layers` sang tự đọc `floor_layer.get_used_rect()`. | Hành lang & phòng xưởng rộng rãi hơn (3 dãy máy may, 3 dãy kệ vải chạy vòng, không dính NPC/vật phẩm) và Ma áo đỏ tự tìm đường chuẩn mọi kích thước map mà không cần sửa cứng code. |

---

## 2. Các quy tắc cũ đã hết hiệu lực (Chỉ tra lịch sử — TUYỆT ĐỐI KHÔNG khôi phục)

| Mục cũ trong hồ sơ trước | Trạng thái mới đang áp dụng |
| :--- | :--- |
| Khóa số `7-0-5` và Cầu dao `II → III → I` | Hết hiệu lực. Phương án tạm hiện tại là Khóa `112`, Cầu dao `III → V → VIII`, Két `112358` (gợi ý `1 ? ? 3 5 ?`) — lưu trong cấu hình dễ đổi. |
| 3 kết thúc cũ (Bad / Normal / True) | Đã mở rộng thành **5 kết thúc** (Kết thúc xấu, Thoát thân trong đêm, Hồ sơ dang dở, Chân tướng 1, Chân tướng 2). |
| Tên vật phẩm «hồ sơ mật» và «cuốn sổ nhân chứng» | Đã đổi thành **«Mảnh ký ức»** và **«Cuốn sổ định mệnh»**. |
| Chọn phòng ngẫu nhiên cho sổ và ghi nhớ sau khi tải lại | Hết hiệu lực. Cuốn sổ định mệnh có **vị trí cố định** và chỉ lấy được sau khi ghép đúng cả 3 Mảnh ký ức. |
| Cảnh chọn món ăn cho Chú Bảy ở Ngày 2 | Đã bỏ; thay bằng cắt cảnh ngắn Sang mua và giao đồ ăn. |
| Dòng chữ «Đang bị nhìn thấy», «Đã khuất tầm nhìn» và chữ cảnh báo lúc ma khựng | Đã bỏ; thay bằng nhịp tim và viền màn hình chớp đỏ theo khoảng cách. |
| Tiêu chí bắt buộc «4/5 người chơi hiểu trong 5 phút» | Đã bỏ khỏi tiêu chí bắt buộc; ưu tiên để người mới tự khám phá theo nhịp riêng. |

# HƯỚNG DẪN CHO TÔI — Sổ tay Điều hành Dự án RED-DRESS (2005)

> Cuốn sổ này viết bằng **tiếng Việt đời thường** dành riêng cho bạn (chủ dự án). Mỗi lần mở lại dự án hoặc mở phiên chat mới, bạn chỉ cần liếc qua mục **«BẠN ĐANG Ở ĐÂY»** là biết ngay mình đang làm tới đâu và bước tiếp theo cần nhắn gì cho AI.

---

## 👉 BẠN ĐANG Ở ĐÂY

- **Vừa hoàn thành & nghiệm thu gộp đạt 100% (Chặng G7.4c — `TASK-012` + `TASK-012b` Phiên `WORKER`, ngày 26/12/2026):**
  - Đã sửa trọn bộ 6 lỗi hitbox/vị trí `M1–M6` từ `REPORT-011` (hết tường tàng hình ghế trái Map 1, hết xuyên NPC Map 2, Sen Lei/Su Ân đứng đúng sàn, `frag_3` & két Phòng Chủ xưởng sạch gọn, đồng nhất điểm lưu & tủ nấp).
  - Đã nâng cấp tileset & mở rộng toàn bộ Map 3 lên **`80×60` ô (`1280×960` px)** đồng bộ đủ 5 tệp, kèm vá lưới tìm đường Ma áo đỏ tự nhận mọi kích thước bản đồ (`ADR-014`).
  - Bằng chứng: **`279/279`** bài test Godot + **`21/21`** Vitest (`6/6` tệp xanh 100%) + **`560/560`** giả lập không kẹt; ô lưu thật bất biến 100%.
- **Bước kế tiếp (Chặng G7.5 — Bạn chọn thứ tự):**
  - **Khuyến nghị làm nhanh trước:** Cho **Phiên `WORKER`** chạy **`TASK-010`** xuất lại `RED-DRESS-2005.exe` & đẩy commit mốc an toàn lên GitHub (vì hiện đang có rất nhiều nâng cấp `TASK-006/008/009/012` chưa đẩy lên GitHub!).
  - **Sau đó:** Chốt Phương án A/B/C & Phòng #1 để bắt đầu chuỗi dựng mỹ thuật từng phòng rời (`TASK-013a..g`) trong khu thử nghiệm riêng mà không làm ảnh hưởng bản game đang chạy.

---

## 4 Luật Vàng bảo vệ dự án của bạn

1. **Bạn nắm toàn quyền cho phép từng bước:** AI không được tự ý viết mã hay tự thêm/bớt tính năng lớn khi bạn chưa đồng ý. Trước mỗi bước lớn, AI phải trình bày bằng tiếng Việt dễ hiểu để bạn duyệt.
2. **Chỉ tính là «xong» khi có bằng chứng chạy thật:** AI không được nói suông là «đã xong» hay đoán đại con số; mọi chức năng phải qua kiểm tra 4 lớp (luật riêng → giả lập hàng trăm lượt không kẹt → kiểm tra lưu/mạng/cập nhật → bấm thử trên Windows 11).
3. **Không bao giờ quên việc qua các phiên chat:** Sau mỗi chặng làm xong, AI bắt buộc cập nhật đồng bộ 4 cuốn sổ theo dõi (`TASKS.md`, cuốn sổ này và 2 bản `PROJECT_MEMORY.md`) rồi dời mũi tên **«BẠN ĐANG Ở ĐÂY»** xuống bước mới.
4. **An toàn dữ liệu & tự do sửa bản đồ:**
   - File lưu tiến độ chơi thật của bạn và người chơi beta luôn nằm riêng biệt, không bị mất khi cập nhật game hay khi bạn dùng chế độ thử nhảy 5 chặng.
   - Bản đồ được tách riêng thành tệp phần mềm **Tiled** để sau này bạn mở Tiled kéo thả sửa phòng, dời tủ, dời đồ thoải mái mà game tự nhận theo.
   - Các tệp cá nhân không thuộc game (như `ĐỀ TRIẾT.doc`) được giữ nguyên vẹn, không ai được đụng vào.

---

## Giải thích nhanh 12 tài liệu trong thư mục `C:\Red-dress`

- **Cần đọc khi bạn muốn theo dõi tiến độ:**
  - `HUONG_DAN_CHO_TOI.md` *(tệp này)*: Tóm tắt ngắn gọn nhất cho bạn.
  - `TASKS.md`: Bảng đánh dấu từng chặng từ 0 đến 4.
  - `PROJECT_MEMORY.md`: Bản ghi nhớ ngắn gọn mọi thứ dự án đang có.
- **Cần mở khi muốn xem lại kịch bản, hình ảnh, quyết định:**
  - `REQUIREMENTS.md`: Toàn bộ cốt truyện 3 map, luật ma rượt, câu đố, 5 kết thúc.
  - `DESIGN.md`: Hình vẽ 3 map (có Map 3 dạng nhánh nối hành lang), màu sắc, chữ, âm thanh và vai trò của Figma.
  - `DECISIONS.md`: Sổ ghi tất cả những điều bạn đã chốt và các ý cũ đã bỏ.
- **Phần kỹ thuật cho AI đọc khi lập trình và phát hành:**
  - `README.md`, `ARCHITECTURE.md`, `DATA_MODEL.md`, `TESTING.md`, `DEPLOYMENT.md`, `AGENTS.md`.

---

## Cách bạn sẽ tự chỉnh sửa Map và khôi phục bản lỗi sau này

- **Tự sửa 3 Map trên phần mềm Tiled (sau Chặng 2):** Bạn chỉ cần mở tệp `map3_factory.tmx` (hoặc `map1`, `map2`) bằng phần mềm Tiled, kéo thả đổi hình dáng hành lang, dời vị trí tủ nấp hoặc Mảnh ký ức rồi bấm Lưu (`Ctrl+S`). Khi mở lại game, hệ thống sẽ tự kiểm tra xem có lỡ bịt kín đường nào không rồi chạy thẳng bản đồ mới của bạn.
- **Cách dùng Figma:** Figma sẽ dùng để bạn xem và chỉnh đẹp giao diện (Menu chính, khung thoại, sổ Danh sách hàng hóa, bảng mật mã), còn phần điều khiển nhân vật đi lại, đèn pin và Ma áo đỏ sẽ chạy trên bộ máy game riêng.
- **Khôi phục bản lỗi trong 1 phút (sau Chặng 4):** Nếu lỡ phát hành bản beta bị lỗi, bạn chỉ cần lên trang GitHub sửa đúng 1 tệp `release-manifest.json` trỏ về lại bản ổn định cũ rồi bấm Lưu (chưa tới 1 phút) để chặn người mới tải nhầm; sau đó đăng lại bản ổn định dưới số phiên bản mới hơn để máy người đã lỡ cài tự bấm 1 nút cập nhật là khỏi, vẫn giữ nguyên file lưu.

---

## Cách phối hợp Quản lý Dự án ↔ Worker (quy trình chuẩn hiện tại)

1. **Quản lý Dự án** lập phiếu việc tại `.agents/pm/tasks/TASK-XXX-*.md` và đưa bạn 1 câu lệnh ngắn.
2. Bạn mở một phiên AI Agent mới, dán đúng câu lệnh đó để **Worker** làm và ghi bằng chứng chạy thật vào `.agents/pm/reports/REPORT-XXX-*.md`.
3. Worker làm xong, bạn quay lại phiên **Quản lý Dự án** nhắn: **«Worker đã xong `TASK-XXX`, hãy nghiệm thu báo cáo.»** để Quản lý tự kiểm chứng và đồng bộ lại 4 cuốn sổ.

*(Gợi ý ngay bây giờ: Cho Phiên `WORKER` chạy **`TASK-010`** khóa mốc an toàn lên GitHub & xuất `.exe` mới nhất trước, rồi chốt Phương án A/B/C dựng từng phòng rời `TASK-013a..g`!)*

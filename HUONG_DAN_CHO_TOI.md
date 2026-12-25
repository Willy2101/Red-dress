# HƯỚNG DẪN CHO TÔI — Sổ tay Điều hành Dự án RED-DRESS (2005)

> Cuốn sổ này viết bằng **tiếng Việt đời thường** dành riêng cho bạn (chủ dự án). Mỗi lần mở lại dự án hoặc mở phiên chat mới, bạn chỉ cần liếc qua mục **«BẠN ĐANG Ở ĐÂY»** là biết ngay mình đang làm tới đâu và bước tiếp theo cần nhắn gì cho AI.

---

## 👉 BẠN ĐANG Ở ĐÂY

- **Vừa hoàn thành & nghiệm thu đạt (Chặng G7.2b — Phiếu `TASK-007` Hitbox 3 Map, Dấu `!`, Chuyển cảnh Điện ảnh & 2 Tranh 2005, ngày 25/12/2026):**
  - Sang đã bị chặn chuẩn mép ghế ở Map 1 & tường rào ở Map 2; biển sơ đồ cầu dao Khu Máy may & điểm lưu Phòng Quản lý đã căn chuẩn khớp 100% cả 3 bản map Tiled; ẩn Chú Bảy Chiều Ngày 3 & ẩn Sang khi nấp tủ.
  - Ô vuông vàng Map 1 đã thành biểu tượng dấu **`!`** sắc nét; toàn bộ chuyển Map & chuyển Ngày có **Thẻ Chương điện ảnh + Camera lướt nhẹ + viền Letterbox** kèm **2 tranh cắt cảnh 2005** (`cutscene_bus_2005.png` & `cutscene_blackout_2005.png`) rất đẹp.
  - Bằng chứng: **`243/243`** bài test Godot + **`21/21`** Vitest (`asset-sync` 3/3) + **`560/560`** giả lập không kẹt + **6/6 ảnh OpenGL** kiểm chứng thật; ô lưu thật bất biến 100%.
- **Bước kế tiếp (Chặng G7.3 — Bạn chọn thứ tự):**
  - Nên **commit mốc an toàn lên GitHub** ngay cho đợt nâng cấp lớn vừa xong (`TASK-002` + `TASK-005` + `TASK-007`), rồi chạy tiếp **`TASK-006`** (Âm thanh `AUD-01..08`) và **`TASK-008`** (3 đòn cắt cảnh tại chỗ, bảng đố lộ hành lang & thoại miền Tây 3 ngày).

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

*(Gợi ý ngay bây giờ: Commit mốc an toàn lên GitHub trước, sau đó duyệt chạy song song **`TASK-006`** (Âm thanh) + **`TASK-008`** (3 đòn cắt cảnh/thoại 3 ngày) — rồi xuất `.exe` bản mới nhất để chơi thử!)*

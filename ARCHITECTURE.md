# ARCHITECTURE — Kiến trúc Hệ thống RED-DRESS (2005)

> Đây là **nguồn chính thức duy nhất** cho kiến trúc kỹ thuật bản v1 (Windows 11, chơi một người cục bộ). Dữ liệu cục bộ xem tại [DATA_MODEL.md](./DATA_MODEL.md); kiểm thử xem tại [TESTING.md](./TESTING.md); đóng gói và cập nhật GitHub xem tại [DEPLOYMENT.md](./DEPLOYMENT.md).

---

## 1. Phạm vi Hệ thống (Chơi một người cục bộ — Không máy chủ game)

- **Mô hình vận hành:** Ứng dụng máy tính Windows 11 chạy hoàn toàn cục bộ (`single-player`).
- **Các thành phần mạng KHÔNG nằm trong phạm vi v1 (ghi rõ thay cho mục mẫu):**
  - *Máy chủ trò chơi (Game Server):* Không có.
  - *Hệ thống tài khoản / Đăng nhập / Cơ sở dữ liệu đám mây:* Không có.
  - *Phòng đấu nhiều người / Matchmaking / Đồng bộ trạng thái qua mạng:* Không có.
  - *Kết nối Internet duy nhất:* Chỉ đọc tệp mô tả phiên bản (`manifest`) và tải gói cập nhật từ **GitHub Releases** lúc mở game (chi tiết tại [DEPLOYMENT.md](./DEPLOYMENT.md)). Sau khi đã vào lượt chơi, mất mạng vẫn chơi bình thường.

---

## 2. Ngăn xếp Công nghệ đề xuất (Kiểm chứng trước khi khóa ở Chặng 1 & Chặng 4)

| Lớp | Công nghệ đề xuất | Lý do chọn |
| :--- | :--- | :--- |
| **Ngôn ngữ & Build** | **TypeScript + Vite** | Kiểm tra kiểu dữ liệu nghiêm ngặt (cấm `any`), chạy nhanh, tách logic lõi sạch để kiểm thử tự động không cần mở giao diện. |
| **Engine 2D & Map** | **Phaser 3** + **Tiled (`.tmx` / `.tmj`)** | Hỗ trợ bản đồ ô vuông `16×16`, va chạm Arcade, Y-Sorting, ánh sáng/che khuất đèn pin 2D, pixel art `480×270` sắc nét. |
| **Lớp chữ & UI** | **HTML/CSS Overlay (`#ui-layer`)** (có thể thiết kế trước bằng **Figma**) | Chữ tiếng Việt đầy đủ dấu sắc nét 100%, không bị nhòe pixel, dễ đảm bảo chống tràn khung (`min-h-0`, `min-w-0`). |
| **Kiểm thử tự động** | **Vitest** (+ giả lập headless cho luật chơi & đồ thị phòng) | Chạy hàng trăm lượt mô phỏng trong vài giây trước khi ghép đồ họa. |
| **Đóng gói Windows 11** | **Tauri** hoặc **Electron** *(kiểm chứng thực tế ở Chặng 4 để chọn bản ổn định nhất cho cập nhật 1 bấm trên Windows 11)* | Cho phép đóng gói ứng dụng desktop Windows, lưu tệp cục bộ bền vững ngoài thư mục cài và hỗ trợ tự cập nhật từ GitHub. |

---

## 3. Phân tầng 4 Mô-đun Độc lập (Tách lõi khỏi giao diện & bản đồ)

```text
c:\Red-dress\
├── public/assets/
│   ├── maps/            # Bản đồ Tiled (.tmx/.tmj) chủ dự án mở sửa trực tiếp
│   ├── sprites/         # Nhân vật 24×48, Ma áo đỏ, đạo cụ VN 2005
│   └── audio/           # Nhạc menu, intro sting, Foley, nhịp tim, mưa
├── src/
│   ├── core/            # TẦNG 1: Luật chơi thuần TypeScript (0 phụ thuộc Phaser/DOM)
│   │   ├── state/       # Máy trạng thái ngày/đêm, 5 kết thúc, tinh thần, sức chạy
│   │   ├── puzzles/     # Ghép 3 mảnh, Khóa số, Cầu dao, Két điện tử
│   │   ├── ai/          # Ma áo đỏ (đi tuần, khựng, rượt, tìm kiếm, dẫn hướng ngầm)
│   │   └── sim/         # Bộ giả lập hàng trăm lượt kiểm tra không kẹt đường
│   ├── maps/            # TẦNG 2: Trình đọc & Kiểm chuẩn bản đồ Tiled
│   │   ├── loader.ts    # Đọc phòng, cửa, chỗ nấp, điểm lưu, vật phẩm, tuyến tuần
│   │   └── validator.ts # Báo lỗi rõ nếu bản đồ tự sửa bị thiếu đồ hoặc chặn lối
│   ├── engine/          # TẦNG 3: Phaser 3 Scenes + HTML/CSS UI + InputManager
│   │   ├── scenes/      # BootUpdater, Title, Map1, Map2, Map3Day, Map3Night, Endings
│   │   ├── input/       # InputManager (PC-first v1; chừa cổng cắm phím cảm ứng mobile sau)
│   │   └── ui/          # Overlay tiếng Việt (HUD, Thoại, Tab, Ghép mảnh, Câu đố, Cài đặt)
│   └── platform/        # TẦNG 4: Lưu cục bộ, Cách ly nhảy chặng, Cập nhật GitHub
│       ├── storage.ts   # Quản lý 4 tệp tách biệt (save, endings, settings, qa_temp)
│       └── updater.ts   # Kiểm tra mạng, cập nhật 1 bấm, khóa dính (sticky block)
└── tests/               # Kiểm thử 4 tầng (chi tiết tại TESTING.md)
```

---

## 4. Hợp đồng «Sửa Bản Đồ An Toàn» cho Chủ Dự Án (Tiled-First)

Vì chủ dự án sẽ mở phần mềm **Tiled** để tự chỉnh sửa hình dáng hành lang, vị trí phòng và đặt lại đồ vật sau khi dựng game:
1. **Không viết cứng tọa độ trong mã nguồn:** Mã game không lưu số tọa độ `(x, y)` cố định của Mảnh ký ức, Sổ định mệnh, Két, Chỗ nấp, Điểm lưu hay Tuyến tuần. Mọi vị trí đều đọc tự động từ lớp đối tượng (Object Layer) trong tệp Tiled (quy ước tên tại [DATA_MODEL.md](./DATA_MODEL.md)).
2. **Trình kiểm chuẩn tự động (`validator.ts`):** Mỗi lần mở bản kiểm thử hoặc chạy lệnh kiểm tra, hệ thống tự quét bản đồ Tiled để báo ngay nếu vô tình xóa nhầm 1 Mảnh ký ức, lỡ bịt kín cửa ra Phòng Điện, hoặc đặt điểm xuất hiện Ma áo đỏ quá sát cửa Phòng Quản lý.
3. **Đường chờ mở rộng Mobile (`InputManager`):** Toàn bộ lối chơi chỉ lắng nghe lệnh trừu tượng (`moveX`, `moveY`, `sprint`, `interact`, `flashlight`, `openTab`, `backPause`), không đọc trực tiếp phím vật lý rải rác — giúp giữ bản Windows 100% bàn phím sạch gọn ở v1 và gắn phím cảm ứng ảo dễ dàng khi phát hành di động về sau.

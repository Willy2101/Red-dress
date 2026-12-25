# ARCHITECTURE — Kiến trúc Hệ thống RED-DRESS (2005)

> Đây là **nguồn chính thức duy nhất** cho kiến trúc kỹ thuật bản v1 (Windows 11, chơi một người cục bộ). Dữ liệu cục bộ xem tại [DATA_MODEL.md](./DATA_MODEL.md); kiểm thử xem tại [TESTING.md](./TESTING.md); đóng gói và cập nhật GitHub xem tại [DEPLOYMENT.md](./DEPLOYMENT.md); quyết định chọn Godot 4.7.2 xem tại [DECISIONS.md](./DECISIONS.md) (`ADR-012`).

---

## 1. Phạm vi Hệ thống (Chơi một người cục bộ — Không máy chủ game)

- **Mô hình vận hành:** Ứng dụng máy tính Windows 11 chạy hoàn toàn cục bộ (`single-player`).
- **Các thành phần mạng KHÔNG nằm trong phạm vi v1 (ghi rõ thay cho mục mẫu):**
  - *Máy chủ trò chơi (Game Server):* Không có.
  - *Hệ thống tài khoản / Đăng nhập / Cơ sở dữ liệu đám mây:* Không có.
  - *Phòng đấu nhiều người / Matchmaking / Đồng bộ trạng thái qua mạng:* Không có.
  - *Kết nối Internet duy nhất:* Chỉ đọc tệp mô tả phiên bản (`release-manifest.json`) và tải gói cập nhật từ **GitHub Releases** (`https://github.com/Willy2101/Red-dress`) lúc mở game (chi tiết tại [DEPLOYMENT.md](./DEPLOYMENT.md)). Sau khi đã vào lượt chơi, mất mạng vẫn chơi bình thường.

---

## 2. Ngăn xếp Công nghệ Hiện tại (`ADR-012`)

| Lớp | Công nghệ chính thức | Vai trò & Lý do chọn |
| :--- | :--- | :--- |
| **Engine chính & Đóng gói Windows 11** | **Godot 4.7.2** (`godot/`) | Chạy trực tiếp 2D pixel art, âm thanh, giao diện tiếng Việt, ánh sáng/che khuất và xuất thẳng `godot/build/RED-DRESS-2005.exe` (không qua lớp vỏ phụ). |
| **Lớp đối chiếu & Kiểm chuẩn** | **TypeScript + Vite + Vitest + Phaser 3** (`src/`, `tests/`) | Tách luật chơi thuần để chạy hàng trăm lượt giả lập không kẹt đường (`npm run sim`) và kiểm khớp tự động SHA-256 + `TMX ↔ TMJ` qua `tests/asset-sync.test.ts`. |
| **Bản đồ & Sửa trực quan** | **Tiled (`.tmx` / `.tmj`)** | Chủ dự án mở chỉnh sửa trực tiếp bản đồ ô vuông `16×16` mà không chạm mã nguồn; cả Godot và lớp đối chiếu đọc chung hợp đồng đối tượng. |
| **Tự động hóa kiểm tra (CI)** | **GitHub Actions** (`.github/workflows/ci.yml`) | Chạy miễn phí 0 đồng trên mỗi `push` và `pull_request` vào `main` (`npm run typecheck`, `npm test`, `npm run sim`). |

---

## 3. Cây Thư mục & Phân tầng 4 Mô-đun Độc lập

```text
c:\Red-dress\
├── .github/workflows/ci.yml     # CI miễn phí chạy typecheck, vitest (gồm asset-sync) và sim
├── config/balance.json          # Nguồn chính thức thông số cân bằng (đồng bộ SHA-256 sang godot/)
├── release-manifest.json        # Manifest kiểm tra phiên bản từ GitHub Releases
├── public/assets/
│   └── maps/                    # Bản đồ Tiled gốc (.tmx/.tmj) chủ dự án mở sửa trực tiếp
│                                # (KHÔNG đụng/đưa vào Git: ĐỀ TRIẾT.doc)
├── godot/                       # ENGINE CHÍNH: Godot 4.7.2 (xuất Windows 11 trực tiếp)
│   ├── project.godot
│   ├── export_presets.cfg       # Preset xuất Windows Desktop -> build/RED-DRESS-2005.exe
│   ├── build/                   # Đầu ra gói cài Windows Desktop (RED-DRESS-2005.exe)
│   ├── assets/
│   │   ├── config/balance.json  # Bản đồng bộ SHA-256 với config/balance.json
│   │   ├── maps/                # Bản đồng bộ .tmj + tileset .tres/.png + art nền
│   │   └── audio/               # 16 tệp WAV + PROVENANCE.md
│   ├── scenes/                  # Boot, TitleMenu, Map1, Map2, Map3Day, Map3Night, Endings
│   ├── scripts/
│   │   ├── core/                # TẦNG 1: Luật chơi, máy trạng thái, cân bằng
│   │   ├── ai/                  # Ma áo đỏ (đi tuần, khựng, rượt, tìm kiếm)
│   │   ├── maps/                # TẦNG 2: Trình đọc bản đồ Tiled .tmj
│   │   ├── ui/                  # TẦNG 3: HUD tiếng Việt, thoại, Tab, câu đố, cài đặt
│   │   ├── audio/               # Phát SFX/nhạc nền theo trạng thái ngày/đêm
│   │   └── platform/            # TẦNG 4: SaveManager (4 tệp tách biệt) & UpdaterClient
│   └── tests/                   # Kiểm thử headless Godot (vd: TestPlatformAndUpdater.gd)
├── src/                         # LỚP ĐỐI CHIẾU: TypeScript + Phaser 3 (không phải bản xuất)
│   ├── core/                    # Luật chơi thuần TypeScript + bộ giả lập reachability (sim)
│   ├── maps/                    # Trình đọc .tmj & kiểm chuẩn hợp đồng bản đồ (validator.ts)
│   ├── engine/                  # Phaser 3 Scenes + InputManager đối chiếu
│   └── platform/                # Đối chiếu logic lưu trữ 4 tệp & cập nhật bắt buộc
└── tests/                       # Vitest: luật riêng, giả lập, lưu/cập nhật, asset-sync.test.ts
```

---

## 4. Hợp đồng «Sửa Bản Đồ An Toàn» cho Chủ Dự Án (Tiled-First) & Tách 4 Tệp Lưu

1. **Không viết cứng tọa độ trong mã nguồn:** Mã game không lưu số tọa độ `(x, y)` cố định của Mảnh ký ức, Sổ định mệnh, Két, Chỗ nấp, Điểm lưu hay Tuyến tuần. Mọi vị trí đều đọc tự động từ lớp đối tượng (Object Layer) trong tệp Tiled (quy ước tên tại [DATA_MODEL.md](./DATA_MODEL.md)).
2. **Kiểm chuẩn & đồng bộ tự động (`validator.ts` + `tests/asset-sync.test.ts`):** Mỗi lần chạy `npm test` (hoặc CI trên GitHub), hệ thống tự quét bản đồ Tiled để báo lỗi nếu thiếu Mảnh ký ức/bịt lối, đồng thời kiểm khớp **SHA-256** giữa `config/balance.json` ↔ `godot/assets/config/balance.json`, 3 tệp `.tmj` giữa `public/assets/maps/` ↔ `godot/assets/maps/`, và cấu trúc `map3_factory.tmx` ↔ `map3_factory.tmj`.
3. **Tách sạch 4 tệp lưu cục bộ:** `save_slot.json`, `endings_history.json`, `settings.json`, `qa_temp_slot.json` lưu trong `OS.get_user_data_dir()` (`RED-DRESS-2005`) ngoài thư mục cài game, bảo đảm cập nhật hay dùng Menu nhảy chặng không bao giờ làm mất ô lưu thật.
4. **Đường chờ mở rộng Mobile (`InputManager`):** Toàn bộ lối chơi chỉ lắng nghe lệnh trừu tượng (`moveX`, `moveY`, `sprint`, `interact`, `flashlight`, `openTab`, `backPause`), không đọc trực tiếp phím vật lý rải rác — giúp giữ bản Windows 100% bàn phím sạch gọn ở v1 và gắn phím cảm ứng ảo dễ dàng khi phát hành di động về sau.

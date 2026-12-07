# DESIGN — Thiết kế Mỹ thuật, Bản đồ, Âm thanh & Giao diện RED-DRESS (2005)

> Đây là **nguồn chính thức duy nhất** cho phong cách hình ảnh, bảng màu, chữ tiếng Việt, âm thanh tĩnh lặng, bản vẽ 3 map (kèm Map 3 dạng nhánh nối hành lang), HUD và ma trận 5 trạng thái giao diện. Luật chơi chi tiết xem tại [REQUIREMENTS.md](./REQUIREMENTS.md); hợp đồng đối tượng Tiled xem tại [DATA_MODEL.md](./DATA_MODEL.md).

---

## 1. Phong cách Hình ảnh & Kiến trúc Hiển thị Hybrid

- **Độ phân giải gốc Canvas pixel art:** `480 × 270` (tỉ lệ `16:9`), phóng nguyên tỷ lệ sắc nét (`pixelArt: true`, không làm nhòe cạnh pixel).
- **Lớp chữ & giao diện HTML/CSS Overlay (`#ui-layer`):** Nằm phía trên canvas game để chữ tiếng Việt có dấu hiển thị sắc nét 100%, không bị vỡ hạt.
- **Nhân vật & Không gian:** Tỉ lệ nhân vật `24 × 48` px, di chuyển 4 hướng, sắp lớp độ sâu theo trục dọc (Y-Sorting), camera zoom cận cảnh bám sát Sang (tham chiếu zoom `1.38` — điều chỉnh lại khi chơi thử thực tế) để giữ cảm giác chật hẹp, bất an về đêm.
- **Chiến lược bản đồ (Hybrid Tileset):** Kết hợp 1 bộ tileset nội/ngoại thất 3/4 gọn gàng cho khung nền (sàn gạch, tường, đường nhựa, cây cỏ) + ~10–15 đạo cụ đặc trưng Việt Nam năm 2005 (phông lễ PTIT, xe khách Bến Lức, cổng sắt xưởng may, lịch bloc 2005, bàn máy may công nghiệp, bàn cắt vải, tủ sắt cũ, gạch bông).
- **Cắt cảnh:** Cùng phong cách pixel 2D (tận dụng ảnh nền + khung hình tĩnh/chuyển nhẹ), không dùng 3D/WebGL nặng.

---

## 2. Bảng màu & Ngôn ngữ Thị giác (Ngày vs Đêm)

| Thành phần | Ban ngày (2005 Long An) | Ban đêm (Kinh dị sinh tồn) |
| :--- | :--- | :--- |
| **Ánh sáng tổng thể** | Nắng vàng ấm, gạch bông cũ, màu tường vôi ngả kem/xanh nhạt thập niên 2000. | Tối sâu (`#07090E`), vẫn đủ nhìn mờ vật cản sát chân Sang khi tắt đèn pin. |
| **Ánh sáng đèn pin & điện** | Không dùng đèn pin. | Tia đèn pin vàng ấm nhạt chiếu theo hướng mặt + vầng sáng mờ gần chân. Khu có điện sáng đèn huỳnh quang lạnh hơi ngả lục/vàng cũ. |
| **Điểm nhấn nguy hiểm / Ma áo đỏ** | Chi tiết nhỏ gợi mở (sợi chỉ đỏ của Cô Ba). | Màu đỏ sẫm máu khô (`#B91C1C` / `#DC2626`) trên áo Ma áo đỏ và viền màn hình chớp đỏ theo nhịp tim. |
| **Khung UI & Độ tương phản** | Khung chữ tối mờ chữ trắng/kem rõ nét (đạt tối thiểu chuẩn đọc WCAG AA ≥ `4.5:1`). | Giữ tương phản cao cho chữ và nút chính **ngay cả khi viền đỏ chớp mạnh**. |

### Kiểu chữ tiếng Việt (Typography)
- Ưu tiên cặp font hỗ trợ đầy đủ dấu tiếng Việt: `'Be Vietnam Pro'` / `'JetBrains Mono'` (hoặc `'Pixelify Sans'` có dự phòng dấu tiếng Việt rõ nét — **bắt buộc kiểm thử hiển thị đủ bộ dấu nặng/hỏi/ngã/ă/â/ơ/ư/đ trên Windows 11**).
- **Hai lớp thoại:**
  1. *Bong bóng cảm thán:* Nền trắng viền tối hiện gọn phía trên đầu nhân vật (ví dụ câu «XƯỞNG GÌ MÀ RỘNG DỮ THẰNNN!!??»).
  2. *Khung thoại chính:* Ghim cố định ở đáy màn hình, có tên nhân vật, hiệu ứng hiện chữ kèm tiếng «tích» nhẹ (không thu giọng), bấm `E` chuyển câu.

---

## 3. Hướng Âm thanh Tĩnh lặng (Silent Horror Audio)

- **Menu chính / Mở đầu:** Một bản nhạc nền lặp ngắn mang không khí u ám; nhỏ dần (`fade-out` ~1000ms) khi vào chơi.
- **Trong màn chơi:** **Không dùng nhạc nền lặp liên tục**; chỉ phát đoạn âm mở cảnh ngắn (`3–6` giây) khi bước sang chặng mới.
- **Hiệu ứng thực tế (Foley SFX):** Tiếng bước chân đi bộ vs chạy `Shift`, tiếng thở gấp khi sức chạy gần cạn, tiếng chuông điện thoại ngắt ngay khi bấm `E`, tiếng «tích» thoại, tiếng nhặt đồ, tiếng mở cửa/gạt cầu dao (âm thanh cảnh).
- **Âm thanh không gian đêm:** Tiếng mưa gió lớn và rõ gần cửa kính vỡ ở Hành lang Kính, nhỏ dần khi đi sâu vào các cánh khác của xưởng; tiếng nhịp tim đập tăng tốc theo khoảng cách Ma áo đỏ.
- **Cảnh hù (Jumpscare):** Dùng chung một mức hiệu ứng âm lượng hợp lý (chỉnh được qua thanh *Hiệu ứng* trong Cài đặt).

---

## 4. Bản vẽ 3 Map đã duyệt (Tối ưu tự chỉnh sửa trên Tiled)

> **Nguyên tắc Tiled:** Cả 3 bản đồ sẽ được tạo bằng định dạng `.tmx`/`.tmj` với các lớp đối tượng có tên cố định (chi tiết ở [DATA_MODEL.md](./DATA_MODEL.md)) để chủ dự án mở phần mềm **Tiled** kéo thả sửa tường, dời tủ, dời mảnh ký ức hay tuyến tuần mà game tự nhận theo.

### Map 1 — Sân lễ tốt nghiệp PTIT (2005)
```text
┌──────────────────────────────────────────────────────────┐
│            [PHÔNG BẠT: LỄ TỐT NGHIỆP PTIT 2005]          │
│         [Bục sân khấu]          [Cờ / Hoa trang trí]     │
│                                                          │
│   (Bạn học)     (Bạn học)           (Gia đình/Khách)     │
│                                                          │
│                     [ SANG ]  ◄── Đứng giữa sân,         │
│                  "[E] Nghe máy"   điện thoại phím reo    │
│                                   (Nghe xong sang Map 2) │
│   [Hàng ghế]                      [Hàng ghế]             │
└──────────────────────────────────────────────────────────┘
```

### Map 2 — Bến xe & Cổng xưởng may Bến Lức
```text
 [Phần 1: Cắt cảnh ngắn Sang lên xe khách về Bến Lức]
                         ▼
┌──────────────────────────────────────────────────────────┐
│  [Tường rào xưởng]   [CỔNG SẮT XƯỞNG MAY]   [Tường rào]  │
│                          [CHỦ XƯỞNG]                     │
│                     "[E] Chào chủ xưởng"                 │
│                                                          │
│                        [TIẾN] ◄── Đứng đợi, gọi Sang     │
│                          ▲                               │
│                  (Đường vào cổng)                        │
│                          ▲                               │
│                      [ SANG ]                            │
│         "WASD hoặc phím mũi tên để đi"                   │
│         (Ẩn ngay khi Sang bắt đầu bước)                  │
└──────────────────────────────────────────────────────────┘
```

### Map 3 — Xưởng may Bến Lức *(Dạng nhánh tách cánh nối bằng hành lang — Đã duyệt 03/12/2026)*
Các khoảng trống giữa các cánh là **khoảng sân tối / tường rào ngoài trời** để hành lang có cửa sổ thật. Hành lang rộng `3–4` ô (`16 × 16` px/ô) giúp chạy lách mượt; kích thước đề xuất `~60 × 45` ô, có biển tên phòng ở từng ngã rẽ:

```text
                           ┌───────────────────┐         [CỔNG PHỤ]
                           │  PHÒNG CHỦ XƯỞNG  │      (Chìa + Sổ + 3 Mảnh)
                           │ • Két (112358)    │              ║
   ┌────────────────┐      │ • Mảnh ký ức #3   │      ┌───────┴─────────┐
   │   PHÒNG ĐIỆN   │      │ • Tủ hồ sơ [Nấp]  │      │ KHU VỆ SINH &   │
   │ • Khóa (112)   ├──(Hành lang phụ Bắc)─────┤      │ ĐỒ CŨ (Đông Bắc)│
   │ • Cầu dao      │      └────────┬──────────┘      │ • Tủ Cô Ba (Sổ) │
   │   III→V→VIII   │               │                 │ • Buồng [Nấp]   │
   │ • Tắt/bật điện │        (Hành lang Bắc)          └───────┬─────────┘
   └───────┬────────┘               │                         │
           │                        │              (Hành lang Đông Bắc)
   (Hành lang Kính)                 │                         │
   [!] Kính vỡ, Ma        ┌─────────┴───────────┐             │
       nhảy vào!          │    KHU MÁY MAY      │             │
           │              │ • Kiểm kê #1 (Ng.1) │             │
   (Ngã rẽ)┼───►[Tủ]      │ • Mảnh ký ức #1     ├──(Hành lang)┤
     tập   │  Nấp tập ────┤ • Sơ đồ Cầu dao     │     Đông    │
           │              │ • Gầm bàn [Nấp]     │             ▼
           │              └─────────┬───────────┘     ┌─────────────────┐
           │                        │                 │ KHO VẢI & HÀNG  │
           │                 (Hành lang giữa)         │ • Kiểm kê #2(N1)│
           │                        │                 │ • Kiểm chiều N3 │
           │                        │    [Nghe lỏm]   │ • Mảnh ký ức #2 │
           │                        │     (Ngày 2)    │ • Tủ sắt [Nấp]  │
   ┌───────┴────────┐    ┌──────────┴────────┴────────┤  (Lối vòng kệ)  │
   │ PHÒNG QUẢN LÝ  ├────┤   SẢNH VÀO & CHỐT BẢO VỆ   └─────────────────┘
   │ (KHU AN TOÀN)  │    │ • Chốt Chú Bảy
   │ • Lưu Đêm      │    │ • Tờ hướng dẫn khóa điện
   │ • Ký sổ Ng.2   │    └──────────║───────────┘
   └────────────────┘          [CỬA CHÍNH]
                       (Mở chốt điện sau khi cấp điện)
```

#### Quy ước ánh sáng, chỗ nấp & tuyến tuần trên Map 3
- **Phân vùng sáng khi cấp điện ở Phòng Điện:** Sáng ở *Sảnh vào, Hành lang giữa/Bắc, Phòng Chủ xưởng (cấp điện Két điện tử), phần giữa Khu Máy may*. Giữ tối ở *Kho vải, Khu Vệ sinh & Đồ cũ, Hành lang Kính*.
- **5 điểm nấp phân bổ đều:** Tủ nhân viên (Ngã rẽ rượt tập), Gầm bàn cắt vải (Khu Máy may), Tủ sắt (Kho vải), Tủ hồ sơ (Phòng Chủ xưởng), Buồng trống (Khu Vệ sinh).
- **3 tuyến tuần luân phiên của Ma áo đỏ:**
  1. *Tuyến 1:* Hành lang Bắc ↔ Khu Máy may ↔ Hành lang giữa.
  2. *Tuyến 2:* Hành lang Kính ↔ Hành lang phụ Bắc ↔ Phòng Chủ xưởng ↔ Hành lang Bắc.
  3. *Tuyến 3:* Khu Máy may ↔ Hành lang Đông ↔ Kho Vải ↔ Sảnh vào (chừa đủ xa cửa Phòng Quản lý khi tải lại bản lưu giữa đêm).
- **Đoạn rượt tập:** Khoảng cách từ vị trí vỡ kính ở Hành lang Kính tới Tủ nhân viên ở Ngã rẽ tập ngắn hơn ngưỡng cạn sức chạy tối đa, đảm bảo người chạy đúng hướng bằng `Shift` tới kịp khúc cua.

---

## 5. Bố cục HUD, Ma trận 5 Trạng thái UI & Chuẩn Anti-Overflow

### Khung màn hình Ca đêm (HUD tinh gọn)
```text
┌──────────────────────────────────────────────────────────┐
│ [Tinh thần: ████████░░]              [Mục tiêu hiện tại] │
│ (Nhỏ, sáng rõ lúc giảm)               • Tìm đường thoát  │
│                                                          │
│                  (Khung cảnh pixel 2D                    │
│                   ánh đèn pin rọi theo                   │
│                   hướng Sang quay mặt)                   │
│                                                          │
│                     [Sức chạy: ██████]  (Chỉ hiện khi    │
│                                          dùng hoặc hồi)  │
│  (Viền đỏ chớp theo nhịp tim khi ma đến gần)             │
├──────────────────────────────────────────────────────────┤
│  [Khung thoại / Tên vật nhặt thoáng qua / Nhắc phím E]   │
└──────────────────────────────────────────────────────────┘
```

### Quy tắc UI bắt buộc (Chống tràn khung & UX rõ ràng)
- Mọi vùng cuộn trong Tab (Sổ tay Sang, Danh sách hàng hóa, trang Cuốn sổ định mệnh, Bảng tra phím) áp dụng `min-h-0`, `min-w-0` và **ghim cố định thanh nút bấm** (`Đóng [Esc]`, `Xem gợi ý`, `Xác nhận`) — tuyệt đối không để nút trôi khuất ngoài màn hình.
- Mọi nút dùng nhãn cụ thể (*«Lưu vào Danh sách»*, *«Rời đi không lưu»*, *«Thử cập nhật lại»*) — không dùng nhãn mơ hồ.
- Chuyển động giao diện dưới `250ms`, phản hồi tức thì khi bấm phím.

### Ma trận 5 trạng thái giao diện
| Trạng thái | Áp dụng thực tế trong RED-DRESS |
| :--- | :--- |
| **Empty / Initial** | Màn kiểm tra cập nhật khởi động; Menu chính chưa có ô lưu (ẩn/mờ «Tiếp tục»); Danh sách kết thúc rỗng (không lộ số nhánh thiếu); bảng Khóa số/Két ở số mặc định. |
| **Loading / Pending** | Thanh tiến độ tải cập nhật GitHub; chuyển cảnh kèm intro sting âm thanh. |
| **Partial / In-Progress** | Danh sách hàng hóa Ngày 1 đánh dấu 1/2 mục; màn ghép 3 mảnh giữ mảnh xếp dở; Khóa số/Cầu dao giữ tiến độ khi thoát `Esc`; ca đêm khóa `Tab` khi đang bị rượt kèm lời nhắc ngắn. |
| **Error** | Mất mạng lúc mở (`Kiểm tra lại` / `Thoát game`); GitHub lỗi chưa biết bản bắt buộc (`Chơi bản hiện tại` / `Thử kiểm tra lại`); lỗi tải cập nhật bắt buộc hoặc khóa dính (`Thử cập nhật lại` / `Thoát game`); gạt cầu dao sai bước (báo rõ bước sai, giữ bước đúng); hộp hỏi rời lượt chưa lưu (`Tiếp tục chơi` / `Rời đi không lưu`). |
| **Completed / Success** | Đủ kiểm kê Ngày 1 / xong nghe chuyện Ngày 2; ghép đúng 3 mảnh lộ mặt sau; cấp điện sáng khu quy định; bấm `Rời xưởng` kích hoạt cắt cảnh + `to be continue...`. |

---

## 6. Vai trò của Figma trong quy trình dựng game

- **Figma dùng để làm gì:** Thiết kế và chốt nhanh bố cục **giao diện lớp HTML/CSS (`#ui-layer`)**: màn hình Menu chính RED-DRESS, khung thoại tiếng Việt, sổ Danh sách hàng hóa, bảng ghép 3 Mảnh ký ức, giao diện Khóa số / Cầu dao / Két điện tử, màn Cài đặt và hộp thoại Cập nhật — rồi xuất thẳng chuẩn màu sắc/kích thước sang mã giao diện web (HTML/CSS).
- **Phần game chạy thực tế:** Không chạy bằng Figma; toàn bộ bản đồ, va chạm, đèn pin, AI Ma áo đỏ và đóng gói Windows 11 chạy bằng **Tiled + Phaser 3 (TypeScript)** (chi tiết tại [ARCHITECTURE.md](./ARCHITECTURE.md)).

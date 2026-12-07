# DEPLOYMENT — Phát hành Beta 0 đồng qua GitHub & Quy trình Khôi phục 1 phút

> Đây là **nguồn chính thức duy nhất** cho quy trình đóng gói Windows 11, kiểm tra cập nhật bắt buộc khi mở game, rút bản lỗi trong 1 phút và khắc phục cho người đã lỡ cài bản lỗi. Các quy tắc dữ liệu xem tại [DATA_MODEL.md](./DATA_MODEL.md).

---

## 1. Phạm vi Phát hành & Ngân sách

- **Nền tảng phát hành đầu tiên:** Windows 11 (bản cài đặt độc lập hoặc bản chạy trực tiếp có trình cập nhật tích hợp).
- **Ngân sách vận hành:** **0 đồng** — tận dụng **GitHub Releases** (kho phát hành công khai hoặc phát hành liên kết tải trực tiếp) để lưu bộ cài và tệp mô tả phiên bản (`release-manifest.json`).
- **Phạm vi Beta:** Gửi link tải cho nhóm nhỏ do chủ dự án mời (ai nhận được đường link chuyển tiếp cũng tải được, không cần tài khoản đăng nhập). Bản Beta **không bao gồm** Menu nhảy 5 chặng (chỉ bản kiểm thử nội bộ mới có).
- **Ghi chú kiểm chứng:** Trước khi cam kết phát hành rộng rãi ở Chặng 4, toàn bộ cơ chế tải gói, xác thực tệp tải và giới hạn băng thông miễn phí của GitHub phải được chạy thử thực tế trên máy Windows 11 thật.

---

## 2. Máy trạng thái Kiểm tra Cập nhật lúc Mở Game

Mỗi khi người chơi mở RED-DRESS trên Windows 11:

| Tình huống lúc mở game | Hành vi bắt buộc của ứng dụng | Các nút hiển thị cho người chơi |
| :--- | :--- | :--- |
| **1. Máy chưa có Internet** | Chặn vào game. | **`Kiểm tra lại`** · **`Thoát game`** |
| **2. Có Internet, nhưng GitHub/nơi kiểm tra lỗi** *(và máy CHƯA biết có bản cập nhật bắt buộc)* | Cho phép lựa chọn chơi tiếp bản hiện tại hoặc thử lại. | **`Chơi bản hiện tại`** · **`Thử kiểm tra lại`** |
| **3. Xác nhận có bản mới hơn được phép** | Ghi nhận `stickyRequiredVersion` vào `updater_state.json`, yêu cầu cập nhật 1 bấm trước khi vào chơi. | **`Cập nhật ngay`** · **`Thoát game`** |
| **4. Quá trình tải/cài bản mới bị lỗi** | Giữ nguyên bản đang cài và toàn bộ file lưu (`%APPDATA%\RED-DRESS-2005\`); **giữ nguyên trạng thái chặn**. | **`Thử cập nhật lại`** · **`Thoát game`** |
| **5. Mở lại game sau khi đã biết có bản bắt buộc, nhưng lần kiểm tra mới bị lỗi** | **Vẫn chặn vào game** (nhờ cờ khóa dính `stickyRequiredVersion`) để không lọt qua bản bắt buộc. | **`Thử cập nhật lại`** · **`Thoát game`** |
| **6. Lần kiểm tra mới thành công và xác nhận bản lỗi đã rút, bản đang cài vẫn nằm trong danh sách cho phép** | Xóa cờ `stickyRequiredVersion`, gỡ chặn và mở Menu chính RED-DRESS. | Vào thẳng Menu chính |
| **7. Mất mạng SAU KHI đã vào lượt chơi** | Không gián đoạn gameplay; người chơi tiếp tục chơi, lưu cục bộ và xem kết thúc bình thường. | Không hiện hộp chặn |

---

## 3. Cấu trúc Tệp Điều phối Phiên bản (`release-manifest.json` trên GitHub)

Chủ dự án chỉ cần chỉnh đúng **1 tệp nhỏ** trên GitHub để điều phối việc phát hành hoặc rút bản lỗi trong vòng 1 phút:

```json
{
  "latestVersion": "1.0.0",
  "allowedVersions": ["1.0.0"],
  "recalledVersions": [],
  "downloadUrl": "https://github.com/<owner>/<repo>/releases/download/v1.0.0/RED-DRESS-1.0.0-win64.exe",
  "sha256": "<ma-kiem-tra-toan-ven-tep>",
  "releaseNotesVi": "Bản beta đầu tiên RED-DRESS (2005) cho Windows 11."
}
```

---

## 4. Quy trình Khôi phục Bản lỗi trong ≤ 1 Phút & Cứu Người Đã Lỡ Cài

Giả sử bản ổn định là `1.0.0`, rồi bạn phát hành nhầm bản `1.0.1` bị lỗi.

### Bước A — Chặn lây lan trong ≤ 1 phút *(Tính từ lúc bắt đầu tới lúc bấm lưu trên GitHub)*
1. Mở tệp `release-manifest.json` trực tiếp trên giao diện web GitHub (nút hình cây bút *Edit*).
2. Đổi `latestVersion` về lại `"1.0.0"`, giữ `"1.0.0"` trong `allowedVersions`, thêm `"1.0.1"` vào `recalledVersions`, trỏ `downloadUrl` & `sha256` về lại bản `1.0.0`.
3. Bấm **Commit changes** để lưu quyết định.
- **Kết quả ngay lập tức:** Toàn bộ người chơi đang ở bản `1.0.0` ở lần mở game kiểm tra thành công tiếp theo sẽ thấy bản `1.0.0` được phép → tự gỡ chặn (nếu trước đó đang bị nhắc cập nhật lên `1.0.1`) và không tải bản lỗi.

### Bước B — Đưa những người ĐÃ LỠ CÀI bản lỗi `1.0.1` về bản ổn định *(Chốt tại ADR-008)*
1. **Đường tự động 1 bấm (áp dụng khi bản lỗi vẫn mở được màn khởi động):**
   - Đóng gói lại đúng mã nguồn bản ổn định `1.0.0` dưới số phiên bản mới hơn là **`1.0.2`** và đăng lên GitHub Releases.
   - Cập nhật `release-manifest.json` với `latestVersion: "1.0.2"`.
   - Máy người đang dính `1.0.1` tự thấy có bản mới `1.0.2` → bấm **`Cập nhật ngay`** 1 lần là quay về trạng thái ổn định mà không cần tự hạ ngược phiên bản phức tạp.
2. **Đường dự phòng cài đè (áp dụng nếu bản lỗi hỏng nặng đến mức không chạy được màn cập nhật):**
   - Chủ dự án gửi trực tiếp đường link tải bộ cài ổn định (`1.0.0` hoặc `1.0.2`) trên GitHub Releases cho nhóm beta để bấm cài đè.
   - Do toàn bộ `save_slot.json`, `endings_history.json` và `settings.json` nằm ở thư mục dữ liệu người dùng riêng trên Windows, việc cài đè **giữ nguyên 100% dữ liệu người chơi**.

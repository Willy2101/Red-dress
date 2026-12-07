# AGENTS — Quy tắc Bắt buộc cho AI Agent tại RED-DRESS (2005)

> Mọi AI Agent tiếp quản hoặc thực thi công việc trong `C:\Red-dress` **bắt buộc đọc tệp này cùng [PROJECT_MEMORY.md](./PROJECT_MEMORY.md)** trước khi hành động.

---

## 4 Luật Vàng (Golden Rules)

1. **Không tự ý viết mã hay đổi phạm vi khi chưa được chủ dự án cho phép rõ ràng:** Chủ dự án mới làm game và không biết lập trình. Mọi đề xuất thay đổi lớn phải trình theo mẫu 2 lớp (Phần 1 tiếng Việt đời thường cho chủ dự án ở trên, Phần 2 kỹ thuật thu gọn trong `<details>` ở dưới) và chỉ thực thi từng chặng sau khi được duyệt.
2. **Chỉ đánh dấu hoàn thành `[x]` sau khi kiểm chứng bằng kết quả thật:** Không báo «xong» hay ghi số liệu ước lượng chưa chạy. Mọi tính năng phải qua chiến lược kiểm thử 4 tầng tại [TESTING.md](./TESTING.md) (luật riêng → hàng trăm lượt giả lập không kẹt → kiểm kết hợp lưu/mạng/cập nhật → bấm thử Windows 11) và ghi bằng chứng thật.
3. **Một nguồn chính thức & đồng bộ sổ nhớ sau mỗi chặng:** Mỗi quyết định chỉ viết chi tiết tại một tệp chính thức (tra danh mục ở [README.md](./README.md)) và liên kết sang đó. Sau khi hoàn tất bất kỳ bước nào trong [TASKS.md](./TASKS.md), bắt buộc cập nhật đồng bộ 4 tệp: `TASKS.md`, [HUONG_DAN_CHO_TOI.md](./HUONG_DAN_CHO_TOI.md), [PROJECT_MEMORY.md](./PROJECT_MEMORY.md) và [.agents/PROJECT_MEMORY.md](./.agents/PROJECT_MEMORY.md), dời mốc **`👉 BẠN ĐANG Ở ĐÂY`** và cập nhật mục Bàn giao kỹ thuật.
4. **Bảo vệ dữ liệu người chơi và ranh giới tài nguyên dự án:**
   - Tách biệt 100% 4 tệp dữ liệu (`save_slot.json`, `endings_history.json`, `settings.json`, `qa_temp_slot.json`) — không bao giờ làm mất ô lưu thật khi cập nhật, cài đè hay dùng Menu nhảy 5 chặng nội bộ.
   - Không viết cứng tọa độ bản đồ trong mã nguồn; mọi vị trí vật phẩm/tủ nấp/cửa/tuyến tuần đọc từ lớp đối tượng Tiled để chủ dự án tự sửa map không vỡ game.
   - **Tuyệt đối không động chạm, xóa, đổi tên hay đưa vào Git tệp ngoài game** `public/assets/maps/ĐỀ TRIẾT.doc`.

---

## Quy tắc Làm việc Bổ sung

- **Giao tiếp:** Dùng tiếng Việt đời thường, giải thích thuật ngữ chuyên môn trong 1 câu khi cần. Phỏng vấn từng câu, đặt phương án khuyến nghị lên đầu kèm lợi ích và đánh đổi rõ ràng.
- **Không khôi phục quy tắc cũ đã hết hiệu lực:** Luôn đối chiếu [DECISIONS.md](./DECISIONS.md) (mục 2) — tuyệt đối không khôi phục `705`, `II → III → I`, cơ chế chọn phòng ngẫu nhiên cho sổ hay 3 kết thúc cũ.
- **Báo cáo kết thúc chặng:** Luôn gồm 6 phần: (1) Việc đã xong, (2) Bằng chứng thực tế, (3) Tồn đọng/Mở, (4) Câu lệnh cho bước tiếp theo, (5) Phản biện rủi ro thẳng thắn, (6) Gợi ý dùng 1 Agent hay chia việc *(chỉ gợi ý, không tự mở chat hay giao việc cho Agent khác)*.
- **Cài đặt skill/plugin mới:** Chỉ đề xuất ứng viên đã kiểm tra rõ nguồn; chỉ cài khi chủ dự án yêu cầu rõ tên ứng viên đó.

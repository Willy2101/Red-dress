# REQUIREMENTS — Đặc tả Yêu cầu Sản phẩm RED-DRESS (2005) v1

> Đây là **nguồn chính thức duy nhất** cho bối cảnh, nhân vật, diễn biến 3 map, luật sinh tồn, câu đố, 5 kết thúc, lưu/cài đặt và tiêu chí nghiệm thu bản v1. Chi tiết hình ảnh và bản vẽ xem tại [DESIGN.md](./DESIGN.md); dữ liệu cục bộ xem tại [DATA_MODEL.md](./DATA_MODEL.md); kiểm thử xem tại [TESTING.md](./TESTING.md); phát hành và cập nhật xem tại [DEPLOYMENT.md](./DEPLOYMENT.md).

---

## 1. Bối cảnh, Phạm vi & Định vị sản phẩm

- **Tên game:** `RED-DRESS (2005)` — phụ đề màn hình chính: **«LONG AN — NĂM 2005»**. Địa điểm câu chuyện: **Bến Lức, Long An**.
- **Nền tảng v1:** Máy tính **Windows 11**, **chơi một người (single-player)**, không tài khoản, không máy chủ trò chơi, không phòng đấu hay đồng bộ mạng (mạng Internet chỉ dùng cho kiểm tra cập nhật lúc mở game).
- **Phong cách:** 2D pixel art nhìn từ trên chéo 3/4; kinh dị sinh tồn kết hợp giải đố thời gian thực.
- **Nhịp cảm xúc:** Chất hài miền Tây nằm chủ yếu trong lời ăn tiếng nói ban ngày và **dừng hẳn khi cuộc rượt đuổi thật bắt đầu**.
- **Nhịp thời lượng tham khảo:** Khoảng **30–45 phút** cho lượt thoát đầu tiên (dùng để định nhịp và đo khi có bản chơi thật, không ép thành rào cản cứng).
- **Trải nghiệm người mới:** Người chơi tự học thao tác và khám phá theo nhịp riêng qua từng cảnh (không áp tiêu chí 4/5 người trong 5 phút).

---

## 2. Dàn nhân vật & Tạo hình tham chiếu

| Nhân vật | Vai trò trong truyện | Ghi chú tạo hình & diễn biến |
| :--- | :--- | :--- |
| **Sang** | Nhân vật chính, tân cử nhân Quản trị Nhân sự vừa tốt nghiệp Học viện PTIT. Nhận việc vì gần quê, tiện thăm ba mẹ và lương khá. | Mặc lễ phục ở PTIT; mặc sơ mi trắng, quần tối màu và đeo thẻ tại xưởng. |
| **Tiến** | Bạn thân của Sang, giới thiệu việc tại xưởng may của chú mình. | Mặc đồ xanh. Dẫn Sang tới cổng xưởng rồi về thành phố. |
| **Chủ xưởng** | Chú của Tiến, mua lại xưởng sau năm 2002 (không biết sự thật vụ 2002). Thuê Sang quản lý nhân công kiêm kiểm kê kho, máy móc, hứa thưởng nếu làm tốt. | Tóc muối tiêu, đeo kính. |
| **Chú Bảy** | Bảo vệ xưởng. Biết xưởng từng có «tai nạn», không biết sự thật 2002. Nghi ánh đèn dễ làm lộ người. | Đồng phục kaki; **Ngày 1 khỏe mạnh**, **Ngày 2 tái nhợt, thâm quầng** sau khi gặp Ma áo đỏ. |
| **Chị Tư** | Tổ trưởng tổ may. | Mặc áo xanh ngọc, tóc búi. Hội thoại tùy chọn ban ngày. |
| **Cô Ba** | Nhân viên vệ sinh xưởng. Để ý thấy **sợi chỉ đỏ** — giữ làm chi tiết tạo không khí và gợi liên tưởng ban ngày, **không phải manh mối bắt buộc**. | Mặc áo bà ba màu mận. |
| **Sen Lei & Su Ân** | Vợ chồng công nhân người Hoa làm lâu năm tại xưởng. *(Không tự đồng nhất với nhóm công nhân mới trong lời đồn Ngày 2.)* | Su Ân cài trâm. |
| **Nhóm công nhân mới** | Xuất hiện trong cảnh nghe lỏm Ngày 2, kể lời đồn buổi tối (chưa biết vụ ẩu đả năm 2002). | Đứng tụ tập dọc đường nối gần Kho Vải. |
| **Ma áo đỏ** | Thực thể kinh dị ban đêm (người chơi tự nối với nữ công nhân năm 2002 bị đâm chí mạng nhuộm đỏ áo). | Tóc đen dài, mặt khó nhận nét người trong bóng tối, vệt đỏ trên áo. |

---

## 3. Diễn biến cốt truyện 3 Map

### Map 1 — Lễ tốt nghiệp Học viện PTIT (2005) *(Tập nghe máy)*
- Sang vừa tốt nghiệp, đang lo việc làm.
- Điện thoại phím bấm reo, hiện nhắc **`[E] Nghe máy`** ngay cạnh điện thoại.
- Người chơi tự bấm `E` nghe máy → tiếng chuông ngắt ngay và lời nhắc biến mất.
- Cuộc gọi của Tiến giới thiệu việc tại xưởng may ở Bến Lức → chuyển sang Map 2.

### Map 2 — Bến xe & Cổng xưởng may Bến Lức *(Tập đi & thoại)*
- **Bến xe:** Cắt cảnh ngắn Sang lên xe khách về Bến Lức.
- **Cổng xưởng:** Trả điều khiển cho người chơi tập đi. Hiện nhắc **`WASD hoặc phím mũi tên để đi`**, ẩn ngay khi Sang bắt đầu di chuyển.
- Tiến đứng ở vị trí dễ thấy và thỉnh thoảng gọi nếu Sang chưa theo kịp.
- Đến gần Chủ xưởng, hiện **`[E] Chào chủ xưởng`**. Hội thoại trực tiếp bấm `E` để sang từng câu, Sang đáp theo kịch bản đã viết. Tiến giới thiệu xong rồi về thành phố → chuyển sang Map 3.

### Map 3 — Xưởng may Bến Lức *(Dùng chung mặt bằng Ban ngày & Ban đêm)*

#### Ngày 1 — Làm quen & Kiểm kê
- **Danh sách hàng hóa** hiện sẵn 2 hạng mục bắt buộc từ đầu: **Khu máy may** và **Kho vải**. Người chơi tự tìm đến và bấm **«Kiểm kê»** theo thứ tự tùy ý. Danh sách đánh dấu hạng mục đã xong và chỉ rõ mục còn thiếu.
- Đủ cả 2 mục → game giới thiệu cách lưu qua Danh sách hàng hóa.
- Sang tự ra cổng, chào chú Bảy, bấm **«Tan ca»**.
- Trò chuyện với đồng nghiệp (Chị Tư, Cô Ba, Sen Lei, Su Ân) là **tùy chọn** để hiểu xưởng hoặc nghe thêm chi tiết/không khí; có thể bấm `E` hỏi lại khi họ còn ở đó. Sổ tay **không tự chép** gợi ý tùy chọn; mọi manh mối bắt buộc đều có đường tiếp cận qua bàn giao của Chú Bảy và đồ vật cố định trong xưởng.

#### Ngày 2 — Điềm báo & Nghe lỏm
- Chiếu ngắn cảnh Sang ký sổ đầu ca tại **Phòng Quản lý**, rồi cho tự đi gặp **Chú Bảy** theo mục tiêu rõ ràng.
- Khi đi khám phá, Sang có thể bật câu cảm thán **`«XƯỞNG GÌ MÀ RỘNG DỮ THẰNNN!!??»`** mà không cần ghé đủ mọi khu.
- **Chú Bảy kể chuyện:** Ngay sau khi Sang tan ca Ngày 1 có một bà áo đỏ tới xin việc; chú thấy bất an nên bảo xưởng tuyển đủ; bà để lộ mặt làm chú ngất. Chiếu hồi tưởng ngắn theo góc nhìn chú Bảy (máy quay tiến sát chú rồi khuôn mặt Ma áo đỏ hiện lên như một cú hù), sau đó quay lại Ngày 2.
- Tự chiếu cắt cảnh ngắn Sang mua và giao đồ ăn cho chú Bảy *(đã bỏ phần chọn món)*. Sang để chú nghỉ, trả điều khiển để người chơi tự đưa Sang về chỗ làm.
- Đi ngang **nhóm công nhân** → cảnh nghe lỏm tự bắt đầu, Sang dừng lại, người chơi bấm `E` sang từng câu: một công nhân về muộn thấy bà áo đỏ cúi như đang ăn gì đó, mặt dính thứ giống máu, bên cạnh có vật dáng người nằm dưới đất trong ánh sáng yếu *(lần gặp khác với chú Bảy)*. Sang tự nhủ họ nhìn nhầm trong tối dù vẫn bất an.
- Nghe hết chuyện → Danh sách báo xong Ngày 2, cho chọn **`Lưu game`** hoặc **`Sang Ngày 3`**.

#### Ngày 3 (Chiều) — Bàn giao & Cúp điện
- Chú Bảy xin nghỉ để ổn định tinh thần, nhờ Sang canh ca đêm; bàn giao vị trí **Phòng Điện**, nơi tìm hướng dẫn vận hành điện và nhắc ánh đèn dễ làm lộ người. Nội dung bàn giao được lưu trong **Sổ tay Sang** để xem lại.
- Chuyển cảnh sang chiều cùng ngày: người chơi tự đi kiểm một điểm hàng tại **Kho vải**.
- Kiểm xong → game yêu cầu **lưu bắt buộc** qua **Danh sách hàng hóa** (tại Phòng Quản lý) trước khi trời tối hẳn.
- Trời tối, **cúp điện** → Sang thấy bình thường vì đã nghe mọi người nhắc, bật đèn pin đi kiểm tra **Phòng Điện** dọc **Hành lang Kính**. Trên đường có tiếng gõ cửa, gió lớn, cành cây đập kính, sấm chớp soi bóng người.
- Trước khi vào Phòng Điện: mưa lớn, **cửa kính vỡ**, **Ma áo đỏ** nhảy vào hành lang và thét chói tai.

#### Đêm Ngày 3 — Rượt tập, Sinh tồn, Giải đố & Thoát thân
- **Đoạn rượt tập kiêm hướng dẫn nấp:** Trả điều khiển ngay sau tiếng thét, lộ rõ khúc cua ngắn và nhắc **`Chạy!`** kèm phím `Shift`. Tới ngã rẽ có **Tủ nhân viên**, hiện hướng dẫn nấp. Đoạn tập dùng luật sức chạy thật, giữ nguyên tinh thần và **bảo vệ Sang khỏi bị bắt**. Khi nấp, nghe ma đi qua rồi tự chọn lúc ra; nếu ra sớm sẽ nhắc nấp lại và tiếp tục bảo vệ tới khi hoàn thành đoạn tập.
- **Chơi tự do sinh tồn:** Sang bắt đầu tìm đường thoát. Hai lối dễ nhận ra (**Cửa chính** bị khóa chốt điện mà Sang chưa biết lý do, **Cổng phụ** cần chìa khóa).

---

## 4. Luật sinh tồn, AI Ma áo đỏ, Hiển thị & Điều khiển

### Mặt bằng, Ánh sáng & Đèn pin
- Ban ngày và ban đêm **dùng chung mặt bằng**, các đường nối giữ nguyên; chỉ đổi trạng thái khóa cửa thoát và ánh sáng.
- **Không có bản đồ nhỏ (minimap)** ở bản v1; người chơi nhớ đường qua biển phòng và điểm đặc trưng.
- Tắt đèn vẫn nhìn mờ được đường đi và vật cản gần Sang. Đèn pin chiếu theo hướng Sang quay mặt + vùng sáng mờ gần chân, **không hết pin**, bật/tắt bằng phím `F`. Đèn tự tắt khi nấp; khi ra khỏi chỗ nấp, người chơi tự quyết định bật lại.

### AI Ma áo đỏ & Ẩn nấp
- Luân phiên nhiều tuyến đi tuần (chi tiết tuyến ở [DESIGN.md](./DESIGN.md)).
- **Thị giác:** Vùng nhìn chỉ ở phía trước, bị tường/vật cản che chắn. Bật đèn pin hoặc đứng dưới ánh điện khiến Sang dễ bị phát hiện từ xa hơn khi nằm trong vùng nhìn. Khi phát hiện Sang, ma **khựng một nhịp** trước khi rượt.
- **Thính giác:** Chỉ **tiếng chạy ở gần** khiến ma tới kiểm tra. Tiếng mở cửa/gạt cầu dao chỉ là âm thanh cảnh (vẫn có thể bị ma nhìn thấy nếu đang thao tác trong tầm nhìn).
- **Mất dấu & Ẩn nấp:** Khi mất dấu, ma đi tới vị trí nhìn thấy Sang lần cuối rồi tìm quanh trước khi quay lại đi tuần. Nếu Sang khuất tầm nhìn rồi mới nấp đúng, ma **không** lục tủ hay nhìn gầm bàn. Nếu ma thấy Sang chui vào chỗ nấp, ma chạy tới bắt (Sang vẫn có thể chui ra trước khi ma tới để chạy tiếp). Ngoài đoạn tập, **chạm ma là bị bắt**.
- **Dẫn hướng ngầm trong rượt thật:** Khi có đường áp sát phù hợp, ma chủ động dồn Sang về phía **Mảnh ký ức chưa nhặt**. Khi đã đủ 3 mảnh nhưng chưa ghép → rượt bình thường. Khi đã ghép xong nhưng chưa lấy sổ → dồn về phía **Cuốn sổ định mệnh**. Khi đã lấy sổ → rượt bình thường. Sang vẫn có thể chạy hướng khác và vẫn bị bắt theo luật. **Không giải thích trực tiếp hành vi này trong đoạn kết** để người chơi tự cảm nhận.

### Tinh thần, Sức chạy & Phản hồi cảnh báo
- **Cảnh báo khoảng cách:** Nhịp tim đập và viền màn hình chớp đỏ báo ma ở gần (kể cả khi đi tuần, ở bên kia tường hoặc Sang đang nấp), dịu dần khi ma đi xa. **Không hiển thị** các dòng chữ «Đang bị nhìn thấy», «Đã khuất tầm nhìn» hay chữ cảnh báo khi ma khựng.
- **Tinh thần (Sanity):** Thanh nhỏ luôn hiện trong ca đêm, nổi bật rõ khi đang giảm. Giảm khi ở trạng thái bị rượt, ngừng giảm khi ma chuyển sang tìm kiếm và hồi từ từ sau cuộc rượt. Tinh thần về `0` → **Kết thúc xấu**.
- **Sức chạy (Stamina):** Chỉ giới hạn trong ca đêm. Giữ `Shift` để chạy; đi bộ và đứng yên hồi sức. Cạn sức → tự chuyển đi bộ + có tiếng thở gấp gần cạn; sau khi hồi đủ, người chơi phải **thả rồi bấm `Shift` lại** để chạy tiếp. Thanh sức chạy chỉ hiện khi đang dùng hoặc đang hồi.

### Điều khiển & Tương tác
- **Chơi 100% bằng bàn phím** (chuột tùy ý ở menu). Bản Windows v1 **không hiện phím cảm ứng ảo** (chỉ giữ lớp điều khiển sạch bên trong để tự hiện phím ảo khi cập nhật lên điện thoại về sau).
- Phím cố định ở bản v1 (có **Bảng tra phím**): `WASD` / phím mũi tên (đi), giữ `Shift` (chạy), `E` (tương tác / sang câu thoại / nhặt đồ ngay cả lúc bị rượt), `F` (bật/tắt đèn pin), `Tab` (mở Danh sách & Tài liệu), `Esc` (đóng bảng đố trước, bấm tiếp mới mở menu Tạm dừng).
- **Tạm dừng:** Tạm dừng được ngay cả lúc bị rượt. `Alt+Tab` **không** tự tạm dừng.
- **Khóa `Tab` lúc bị rượt:** Khi đang bị rượt, `Tab` bị khóa kèm lời nhắc ngắn (vẫn thấy mục tiêu thoát thân). Khi mở `Tab` lúc không bị rượt để đọc Sổ tay Sang, Mảnh ký ức, Cuốn sổ định mệnh hoặc ghép mảnh → **ma tạm dừng**.
- **Nhặt vật phẩm:** Bấm `E` nhặt được ngay cả khi bị rượt; vật biến mất, phát tiếng nhặt và hiện tên thoáng qua. **Giữ kín tổng số mảnh** trong lúc chơi.
- **Nút «Xem gợi ý»:** Gợi ý từng bước theo việc hiện tại dựa trên thông tin Sang đã thấy/nghe; tuyệt đối không lộ đồ bí mật hay đáp án.

---

## 5. Mảnh ký ức, Cuốn sổ định mệnh, Câu đố & 2 Lối thoát

### 3 Mảnh ký ức & Cuốn sổ định mệnh
- **3 Mảnh ký ức:** Là 3 mẩu giấy thật xé từ cùng một bộ hồ sơ cũ về vụ việc năm 2002. Bất kỳ 1 mẩu nào cũng có dấu chung để công an nhận ra bộ hồ sơ liên quan. Đủ 3 mảnh cho biết xưởng từng có «tai nạn», chủ cũ đóng cửa rồi bán lại cho chủ hiện tại.
- **Ghép mảnh:** Khi có đủ 3 mảnh, mở màn ghép trong `Tab` lúc không bị rượt (ma tạm dừng). Điều khiển bằng bàn phím dựa trên vết rách và họa tiết (các mảnh đã đúng chiều). Đặt sai vẫn nằm ở ô đã chọn và đổi chỗ được; đóng mở lại trong lượt giữ nguyên phần xếp dở; tải bản lưu lấy trạng thái đã ghi.
- **Mặt sau 3 mảnh → Cuốn sổ định mệnh:** Chỉ khi ghép đúng cả 3 mảnh mới hiện chỉ dẫn mặt sau dẫn tới **vị trí cố định** của Cuốn sổ định mệnh (Tủ đồ cũ của Cô Ba tại Khu Vệ sinh Đông Bắc — chỉ lấy được sau khi ghép xong).
- **Nội dung vụ việc năm 2002 trong sổ:** Năm 2002 dưới thời chủ cũ, một nữ công nhân may lâu năm (từng hay vá áo giúp người mới, giấu tên thật) lao vào can ngăn ẩu đả và bị đâm chí mạng, máu nhuộm đỏ áo lao động. Không ai gọi cấp cứu hay đưa đi viện. Công an kết luận «tai nạn do xô xát», người liên quan tạm giam rồi được thả. Chủ cũ đóng xưởng, chú của Tiến mua lại sau đó và không biết sự thật. Người viết trực tiếp chứng kiến, sợ liên lụy nên ghi lại để người sau tìm thấy *(lời kể tách rõ phần nhân chứng tận mắt thấy với phần họ biết về sau)*. Lý do bà quay lại và cuộc điều tra về sau để mở.

### Câu đố & Bộ mật mã tạm v1
- **Phòng Điện (Khóa số & Cầu dao):** Ma **vẫn di chuyển** trong lúc giải. Có thể bấm `Esc` thoát bảng, giữ nguyên số đã xoay và các bước gạt đúng khi quay lại; gạt sai báo bước sai nhưng không xóa phần đã gạt đúng. Cấp điện thành công chỉ bật sáng một số khu quy định (xem [DESIGN.md](./DESIGN.md)), cho phép bật/tắt lại ở Phòng Điện (tắt điện không xóa tiến độ cầu dao).
- **Bộ mật mã tạm v1** *(dễ chỉnh trong cấu hình/bản đồ khi chủ dự án cập nhật)*:
  - Khóa số tủ điện: **`112`** (gợi ý trên tờ vận hành điện tại Phòng Quản lý / Chốt Chú Bảy).
  - Cầu dao: **`III → V → VIII`** (gợi ý trên biển sơ đồ điện tại Khu Máy may).
  - Két điện tử tại Phòng Chủ xưởng: **`112358`**, gợi ý nhòe **`1 ? ? 3 5 ?`** ở trang cuối Cuốn sổ định mệnh + ghi chú quy luật số tại bàn Chủ xưởng.
- Khi thấy két lần đầu (chưa mở được), Sang nói: **`«Có vẻ mình cần mật mã gì đó!»`**.

### Hai lối thoát
- **Cửa chính (Nam):** Dùng được với **0–3 Mảnh ký ức**. Bị khóa chốt điện từ khi cúp điện; mở được sau khi hoàn thành Khóa số + Cầu dao cấp điện ở Phòng Điện.
- **Cổng phụ (Đông Bắc):** Cần **Chìa khóa trong Két điện tử** (đòi hỏi đã có Cuốn sổ định mệnh + đã hoàn thành Khóa số và Cầu dao cấp điện cho Két + nhập đúng mã két), kèm đủ 3 Mảnh ký ức. Nếu thấy Cổng phụ trước, Sang nhận ra cần chìa khóa.
- **Quy tắc kết thúc lượt tại cửa:** Mở khóa cửa **chưa kết thúc game ngay**. Sang phải bấm **`Rời xưởng`** tại cửa (bấm được ngay cả khi đang bị rượt, hoặc quay lại tìm thêm đồ trước khi bấm).

---

## 6. Năm kết thúc & Màn hậu truyện

| # | Tên kết thúc | Điều kiện đạt được | Diễn biến chính | Màn cuối |
| :-: | :--- | :--- | :--- | :--- |
| 1 | **Kết thúc xấu** | Sau đoạn tập: chạm Ma áo đỏ hoặc Tinh thần về `0`. | Bị bắt: ma áp sát + cú hù. Cạn tinh thần: Sang suy sụp + cú hù. | Màn kết riêng với đúng 2 nút: **`Trở về menu chính`** và **`Quay lại trước đó`** (tải bản lưu gần nhất). |
| 2 | **Thoát thân trong đêm** | Cửa chính · `0` Mảnh ký ức. | Sang báo công an, hiện trường trống, chỉ có lời kể → xin nghỉ lý do «cá nhân» về thành phố. | Hiện **`to be continue...`** vài giây (cho bấm về sớm) → về menu RED-DRESS. |
| 3 | **Hồ sơ dang dở** | Cửa chính · `1–2` Mảnh ký ức. | Công an nhận ra dấu hồ sơ cũ vụ 2002; Sang chưa hiểu chuyện → xin nghỉ về thành phố. | Hiện **`to be continue...`** vài giây (cho bấm về sớm) → về menu RED-DRESS. |
| 4 | **Chân tướng 1** | Cửa chính · đủ `3` Mảnh ký ức (có thể chưa ghép, chưa lấy sổ, hoặc đã lấy sổ). | Hiện trường trống; đối chiếu giấy tờ biết từng có «tai nạn», xưởng đóng rồi đổi chủ. **Không có sổ:** Sang xin nghỉ về thành phố. **Có sổ:** Sang giữ sổ, chỉ chiếu Sang đọc sổ và quyết định ở lại tìm hiểu thêm *(không chiếu hồi tưởng 2002)*. | Hiện **`to be continue...`** vài giây (cho bấm về sớm) → về menu RED-DRESS. |
| 5 | **Chân tướng 2** | Cổng phụ · đủ `3` Mảnh ký ức + đã ghép + có Cuốn sổ định mệnh + Chìa từ két. | Dùng trang sổ và vài khung hình pixel 2D **hồi tưởng năm 2002 từ góc nhìn nhân chứng** (dành riêng nhánh cổng phụ). Sang giữ riêng sổ, ở lại xưởng tự tìm hiểu thêm *(sổ chỉ là lời kể, không thêm vật chứng chỉ có ở cổng phụ)*. | Hiện **`to be continue...`** vài giây (cho bấm về sớm) → về menu RED-DRESS. |

- **Danh sách kết thúc ở Menu chính:** Chỉ hiển thị tên các kết thúc **đã xem**, không đếm số nhánh còn thiếu, không phát lại cắt cảnh tại menu, lưu tách biệt với ô lưu.
- **Bỏ qua cắt cảnh:** Chỉ cho phép bỏ qua những cắt cảnh **đã từng xem**. Nếu bỏ qua cảnh vỡ kính ở Đêm Ngày 3 mà lượt đó chưa qua đoạn tập, game vẫn đưa vào đúng đoạn rượt tập & nấp tập.

---

## 7. Lưu game, Cài đặt, Nội bộ & Cập nhật

- **Lưu game:** 1 ô lưu cục bộ duy nhất, chủ động lưu và xác nhận ghi đè. Lưu qua **Danh sách hàng hóa** cố định: Ngày 1 (sau kiểm kê đủ 2 khu), Ngày 2 (sau nghe chuyện), Ngày 3 (bắt buộc sau kiểm hàng trước cúp điện), và 1 **Khu an toàn giữa đêm (Phòng Quản lý)**.
- **Khu an toàn giữa đêm:** Bước vào Phòng Quản lý tự cắt cuộc rượt; ma rời cửa đi tuần (vẫn có thể đi ngang sau đó). Khi tải bản lưu giữa đêm: ma bắt đầu lại tuyến tuần ngoài khu an toàn đủ xa cửa; tinh thần và sức chạy hồi đầy; tiến độ câu đố và vật phẩm giữ theo bản lưu.
- **Bảo vệ tiến độ:** «Chơi mới» giữ ô lưu cũ cho tới khi người chơi chủ động lưu lượt mới và xác nhận ghi đè. Rời lượt đang có tiến độ chưa lưu phải hỏi **`Tiếp tục chơi`** hoặc **`Rời đi không lưu`**.
- **Cài đặt:** Mở lần đầu toàn màn hình, đổi được sang cửa sổ. 3 thanh âm lượng (Chung, Nhạc, Hiệu ứng), chỉnh được ở Menu chính và Menu Tạm dừng (giữa lượt vẫn tạm dừng trong lúc mở Cài đặt). Tách biệt hoàn toàn khỏi ô lưu qua chơi mới và cập nhật.
- **Menu nhảy 5 chặng (Chỉ ở bản kiểm thử nội bộ):** Nhảy tới *PTIT*, *Bến xe & nhận việc*, *Xưởng Ngày 1*, *Xưởng Ngày 2*, *Đêm Ngày 3*. Chạy trong **ngăn dữ liệu tạm riêng**, tuyệt đối không ghi đè ô lưu thật và không ghi vào danh sách kết thúc thật.
- **Cập nhật & Mạng (chi tiết tại [DEPLOYMENT.md](./DEPLOYMENT.md)):** Mở game cần Internet kiểm tra cập nhật GitHub; tuân thủ chặt trạng thái mất mạng / máy chủ lỗi / cập nhật bắt buộc 1 bấm / khóa dính (sticky block) / rút bản lỗi 1 phút / cứu người đã lỡ cài bản lỗi; mất mạng sau khi đã vào lượt vẫn chơi tiếp bình thường.

---

## 8. Tiêu chí nghiệm thu bản v1

1. Cả 5 kết thúc đều có đường đạt được không kẹt (kể cả khi bỏ qua mọi thoại tùy chọn ban ngày), được chứng minh bằng hàng trăm lượt giả lập tự động trước khi ghép giao diện và kiểm chứng tay trên Windows 11.
2. Toàn bộ câu chữ tiếng Việt đủ dấu, sắc nét, không tràn khung, không che đường chạy; nút bấm luôn nằm trong màn hình.
3. Ô lưu thật, lịch sử kết thúc, cài đặt và ngăn tạm nhảy chặng hoạt động tách biệt và giữ nguyên qua quá trình cập nhật/cài đè trên Windows 11.
4. Chủ dự án mở được cả 3 tệp bản đồ trên phần mềm Tiled, chỉnh sửa và thấy thay đổi chạy thẳng trong game mà không hỏng luật.
5. Quy trình kiểm tra mạng, cập nhật bắt buộc 1 bấm và rút bản lỗi trong 1 phút qua GitHub được diễn tập và ghi lại bằng chứng thật trên Windows 11.

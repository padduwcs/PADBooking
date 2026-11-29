# Nhật ký sử dụng AI Agent

PADBooking sử dụng OpenAI Codex để hỗ trợ đọc đề, lập trình Flutter, kiểm thử và chuẩn bị tài liệu. Nhật ký này ghi rõ phần việc của Agent, các lỗi được phát hiện và cách kết quả được xác minh.

## Quá trình phát triển

- **Công cụ và phạm vi.** OpenAI Codex đọc đề thi, triển khai bản Aurora, viết phần dữ liệu, điều khiển camera, Canvas, luồng chọn vé cùng các bài kiểm thử và tài liệu. Bản 1.1 thêm tìm ghế liền nhau, lối tắt khán đài và góc nhìn mô phỏng.
- **Nâng cấp Trống Đồng.** Sau khi đối chiếu video tham khảo với đề, Codex thay các khối ghế chữ nhật bằng vành khán đài cong. Agent cập nhật hit-testing, bố cục dọc/ngang, nhận diện, bảng vé, chi tiết và góc nhìn ngay trong chi tiết. Mã vị trí và dữ liệu đặt vé được giữ ổn định.
- **Đối chiếu công trình.** Bản 2.1 dùng phối cảnh để chỉnh vành mái, dùng ảnh flycam để tổ chức bốn khán đài. Sau khi tính khoảng cách giữa các tâm ghế, Codex giảm tỷ lệ mặt sân và bố trí hàng so le để vùng chạm của hai ghế không chồng nhau. Unit test kiểm tra khoảng cách của toàn bộ 200 vị trí.
- **Nhận diện PADBooking.** Ở bản 2.2, Codex tách biểu tượng và chữ từ SVG do chủ dự án cung cấp, tạo biến thể biểu tượng Android và áp dụng bảng màu nhận diện cho các màn hình đã có.
- **Trống Đồng dưới đèn.** Trong bản 2.3, Codex phân tích video tham khảo do chủ dự án cung cấp, chỉnh lớp vẽ sơ đồ và nâng cấp góc nhìn ghế thành khung cảnh kéo ngang được. Kiểm thử bố cục phát hiện sơ đồ có thể biến mất trên màn ngang hẹp và phép giới hạn dịch chuyển có thể gặp sai số làm tròn khi căn vừa khít. Agent sửa bố cục dọc/ngang, chiều cao bảng vé theo cỡ chữ, giới hạn camera và phản hồi khi định vị vé ngoài bộ lọc. Các ca kiểm thử ở 568 × 320 và chữ 200% được bổ sung.
- **Trống Đồng ngày và đêm.** Trong bản 2.4, Codex dùng chung banner GitHub cho đầu ứng dụng, thêm giao diện sáng/tối và chế độ vuốt xoay sơ đồ. Hình chiếu cũ có những mảng méo khi xoay góc nhìn về gần camera. Agent bổ sung phép cắt đa giác theo mặt phẳng gần và dựng lại hàng ghế, lan can, mái và khung thành. Kiểm tra thêm phép đổi tọa độ sau khi xoay, chọn ghế trên Canvas đã xoay và giữ lựa chọn khi đổi chế độ sáng/tối.
- **Vuốt trực tiếp và phối cảnh đủ vòng.** Trong bản 2.5, Codex thay công tắc xoay bằng cử chỉ theo vòng cung ở toàn cảnh và xoay hai ngón khi phóng gần. Phối cảnh từng dùng một phần cung khán đài, nên khi nhìn sang bên có thể lộ vùng trống. Agent thay bằng hình học quanh cả sân, cắt theo khung nhìn và sắp xếp các mặt theo độ sâu. Kiểm tra lại một vòng xoay liên tục, chọn ghế sau khi xoay và ảnh chụp ở các hướng từ tầng trên, tầng dưới.
- **Nhận diện và bố cục.** Trong bản 2.6, Codex căn giữa cụm logo từ thiết kế do chủ dự án cung cấp, bổ sung dòng tên đầy đủ bằng tiếng Anh và đổi màu logo theo giao diện. Nút sáng/tối chuyển xuống cạnh chú thích. Tiêu đề dùng tên đầy đủ của sân và bảng vé giảm bớt viền, nhãn phụ. Kiểm thử thêm vị trí điều khiển, màu logo và bố cục với chữ lớn.
- **Hai tông màu logo.** Bản 2.6.1 tách riêng tông vàng và đồng cho biến thể dùng trên nền sáng. Nút sáng/tối chuyển sang mép phải của hàng bộ lọc. Kiểm thử kiểm tra cả hai biến thể logo và vị trí nút.
- **Bộ lọc và danh sách vé.** Bản 2.7 căn giữa chú thích trong khung, gom hai tiêu chí vào bảng Bộ lọc, chuyển nút sáng/tối lên hàng công cụ và dùng màu gốc của logo. Codex thêm vùng cuộn và thanh cuộn cho bảng vé. Kiểm thử bao gồm đổi hướng khi đang chọn bộ lọc và cuộn đến vé cuối trong danh sách dài.
- **Bố cục sơ đồ và góc nhìn.** Bản 2.8 tách hàng trạng thái và bảng vé ra khỏi khung sơ đồ, căn giữa tên sân và ba nút điều khiển, đồng thời rút gọn thẻ góc nhìn.
- **Lỗi và cách điều chỉnh.** Khi lọc Còn trống, ghế được chọn từng rời khỏi vùng tương tác của bộ lọc. Bản nâng cấp dùng cùng điều kiện hiển thị cho Canvas và hit-testing để ghế đã chọn trong loại khu hiện hành vẫn chạm bỏ chọn được. Bài tích hợp trên emulator phát hiện nút xác nhận bị cắt trong chế độ ngang. Phần đầu màn hình ngang đã được rút gọn để dành chỗ cố định cho nút khi đủ chiều cao.
- **Xác minh.** Chạy phân tích tĩnh, unit/widget test, thử pan và pinch trên emulator bằng hai con trỏ, xoay màn hình thật qua Android, đo profile, kiểm tra ảnh và chạy APK release. Số liệu và phạm vi kiểm tra ở báo cáo.

## Bản 2.9.0

- **Nhiệm vụ và mã nguồn.** Codex đối chiếu bản hiện tại với đề giữa kỳ, kiểm tra dữ liệu 240 vị trí và bổ sung chú thích màu VIP, Standard, Standing theo bảng màu Canvas. Agent cập nhật bài tích hợp để đi qua màn giới thiệu và quay luồng kiểm thử Android. Các phần liên quan gồm `lib/stadium/presentation/stadium_filters.dart`, `test/widget_test.dart` và `integration_test/stadium_flow_test.dart`.
- **Vấn đề phát hiện khi rà bài.** README còn mô tả cả 200 và 240 vị trí, APK trên GitHub thuộc bản 200 vị trí và video minh họa thuộc bản 2.2.0. Codex cập nhật các tham chiếu về cùng một bản và chuẩn bị APK, video, báo cáo kiểm thử và checksum cho bản 2.9.0.
- **Kiểm tra và giới hạn.** Codex đối chiếu từng yêu cầu với luồng tích hợp, kiểm tra chú thích ở chế độ dọc/ngang và kiểm tra APK release trên Android giả lập. Bài tích hợp phát cử chỉ qua Flutter, gồm hai con trỏ độc lập cho pinch và chuyển hướng màn hình qua Android. Kết quả đo profile áp dụng cho thiết bị giả lập. [Báo cáo kiểm thử](TEST_REPORT.md).
- **Quyết định của chủ dự án.** Chủ dự án cung cấp thiết kế nhận diện và các ảnh tham khảo, chốt bản 240 vị trí để nộp và chọn cấu trúc README tóm tắt, nhật ký chi tiết trong `docs/`. Việc tự chạy thử để bảo vệ và xác nhận quyền truy cập của giảng viên do chủ dự án thực hiện.

## Bản 2.9.1

Theo phản hồi của chủ dự án, Codex khôi phục bố cục chú thích hai hàng như trước, với bốn trạng thái ghế. Agent bổ sung kiểm tra số mục trong chú thích và cập nhật README bằng ảnh cùng sơ đồ ở cả chế độ sáng và tối, chụp từ APK release.

## Hồ sơ nộp bài

Chủ dự án rà lại README và video, rồi yêu cầu giới thiệu PADBooking đầy đủ, trình bày cả hai giao diện và giúp người xem theo dõi cử chỉ trong video. Codex dùng nhận diện và ảnh chụp từ APK 2.9.1 để trình bày trải nghiệm. Phần kỹ thuật giải thích dữ liệu, camera, hit-testing, trạng thái và cách giảm chi phí vẽ.

Video trước cho thấy kết quả thao tác nhưng khó thấy điểm chạm. Codex quay lại màn hình với nhịp chậm hơn, đồng bộ vòng tròn với các sự kiện chạm Android và đối chiếu trên các đoạn kéo, chạm ghế và pinch hai ngón trước khi đăng.

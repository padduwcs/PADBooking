# Báo cáo kiểm thử PADBooking

## Bản 2.2.0

- Đã kiểm tra phân tích tĩnh, 23 bài unit/widget test và bài tích hợp Android trên Pixel 7 giả lập. Bài tích hợp đi qua pan, pinch, đồng bộ bảng vé, lọc, chọn hai tầng khán đài và xoay dọc → ngang → dọc.
- APK release đã cài và mở thành công, với nhãn Android **PADBooking**, phiên bản **2.2.0** và hỗ trợ ARM, ARM64, x86-64.
- Đã xem trên emulator phần khởi động, logo và chữ trên đầu màn hình, sơ đồ chính, màn phóng vào khán đài và bảng vé đang mở ở cả hai hướng. Nút xác nhận hiện trọn vẹn trong ảnh màn ngang.
- [Bản phát hành 2.2.0](https://github.com/padduwcs/PADBooking/releases/tag/v2.2.0) · [APK](https://github.com/padduwcs/PADBooking/releases/download/v2.2.0/PADBooking-2.2.0.apk) · [SHA-256](https://github.com/padduwcs/PADBooking/releases/download/v2.2.0/PADBooking-2.2.0.sha256) · [Video trình diễn](https://github.com/padduwcs/PADBooking/releases/download/v2.2.0/PADBooking-demo-2.2.0.mp4) · [Ảnh màn ngang](https://github.com/padduwcs/PADBooking/releases/download/v2.2.0/PADBooking-landscape-2.2.0.png).

## Bản 2.1.0

## Môi trường và kết quả

- Windows 11, Android Studio 2026.1.4, Flutter stable 3.50.1 và Dart 3.14.0.
- AVD Pixel 7, Android 17/API 37, x86-64, 1080 × 2400, 420 dpi.
- `dart format --output=none --set-exit-if-changed lib test integration_test` và `flutter analyze` đạt.
- `flutter test` đạt **13 unit test và 10 widget test**. Hai kích thước nhỏ 320 × 568 và 640 × 320 được kiểm tra với bảng vé mở.
- Bài tích hợp Android đạt. Bài kiểm tra dùng hai con trỏ độc lập cho pinch, thử kéo, kiểm tra phép chọn sau biến đổi camera và gọi Android chuyển hướng màn hình thực.
- Bài đo profile thu được dữ liệu khung hình. APK release hỗ trợ ARM, ARM64 và x86-64. Phiên bản 2.1.0 được cài qua ADB và kiểm tra khởi động nguội.

## Đối chiếu yêu cầu đề thi

| Hạng mục | Đã kiểm tra |
|---|---|
| Canvas, bố cục và hiệu năng · 25% | Một CustomPainter vẽ 200 vị trí, bốn khán đài A–D, hai tầng mỗi khán đài, lối đi, vành mái và bốn trạng thái. Kiểm tra 200 ghế nằm trong đúng đường bao, các vùng chạm không chồng nhau và lớp tĩnh được lưu dưới dạng Picture. |
| Tương tác và tọa độ · 25% | Kiểm tra phép đổi tọa độ hai chiều, neo zoom lệch tâm, mức phóng theo tỷ lệ chụm, giới hạn pan và chạm sát mép ghế. Khi chạm chữ A, cả 50 vị trí của hai tầng nằm trong viewport Android. Kiểm tra độc lập lối đi xuyên tâm và hành lang giữa các tầng. |
| Chức năng và trải nghiệm · 20% | Chú thích, lọc theo loại khu và trạng thái, phản hồi rỗng, Reset View, chọn/bỏ chọn trên Canvas, bảng vé hai chiều, tìm ghế liền nhau và xác nhận giả lập. |
| Kiến trúc và trạng thái · 15% | Kiểm tra Flutter Restoration, dữ liệu 200 vị trí tái lập và Android dọc → ngang → dọc với bảng vé đang mở. Bảng ngang hiển thị mục đã chọn và nút xác nhận trọn vẹn. |
| Chất lượng và độ ổn định · 10% | Phân tích tĩnh đạt. Kiểm tra cuộn và xóa trong danh sách 45 vị trí, tính toàn vẹn khi chọn nhóm, ghế khóa/đã đặt, đường dẫn chọn tầng và mở góc nhìn mô phỏng. |
| Hồ sơ nộp bài · 5% | README, nhật ký AI, lịch sử Git và video Android khoảng 1 phút 53 giây. APK, video và ảnh giao diện được công bố cùng bản phát hành. |

## Hiệu năng

Bài profile làm nóng ứng dụng, phóng to hai bước rồi phát 100 nhịp cập nhật hai điểm chạm. `FrameTiming` báo riêng thời gian UI và raster.

| Bản đo | Mẫu | UI p95 | Raster p95 | Vượt 16,67 ms ở UI hoặc raster |
|---|---:|---:|---:|---:|
| Trống Đồng 2.0 | 210 | 1,541 ms | 19,272 ms | 46 |
| Trống Đồng 2.1 | 209 | 2,395 ms | 20,194 ms | 52 |

Raster p95 trên emulator vượt ngân sách 60 Hz. Cử chỉ đa điểm trong bài tích hợp do Flutter test phát. Hiệu năng trên điện thoại thật còn cần xác minh. [Dữ liệu đo JSON](https://github.com/padduwcs/PADBooking/releases/download/v2.1.0/PADBooking-profile-2.1.0.json).

## Hiện vật kiểm chứng

- [APK release](https://github.com/padduwcs/PADBooking/releases/download/v2.1.0/PADBooking-2.1.0.apk) và [SHA-256](https://github.com/padduwcs/PADBooking/releases/download/v2.1.0/PADBooking-2.1.0.sha256).
- [Video trình diễn](https://github.com/padduwcs/PADBooking/releases/download/v2.1.0/PADBooking-demo-2.1.0.mp4).
- [Toàn cảnh](https://github.com/padduwcs/PADBooking/releases/download/v2.1.0/PADBooking-overview-2.1.0.png), [hai tầng của khán đài A](https://github.com/padduwcs/PADBooking/releases/download/v2.1.0/PADBooking-stands-2.1.0.png), [góc nhìn từ ghế](https://github.com/padduwcs/PADBooking/releases/download/v2.1.0/PADBooking-sightline-2.1.0.png) và [màn ngang](https://github.com/padduwcs/PADBooking/releases/download/v2.1.0/PADBooking-landscape-2.1.0.png).

Các hiện vật được lưu cục bộ trong `artifacts/` và gắn vào bản phát hành GitHub. Quyền truy cập bản phát hành theo quyền của repo.

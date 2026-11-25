# Báo cáo kiểm thử Trống Đồng 2.0

## Môi trường và kết quả

- Windows 11, Android Studio 2026.1.4, Flutter stable 3.50.1 và Dart 3.14.0.
- AVD Pixel 7, Android 17/API 37, x86-64, 1080 × 2400, 420 dpi.
- `dart format --output=none --set-exit-if-changed lib test integration_test` và `flutter analyze` đạt.
- `flutter test` đạt **13 unit test và 10 widget test**. Hai kích thước nhỏ 320 × 568 và 640 × 320 được kiểm tra với bảng vé mở.
- Bài tích hợp Android đạt. Bài kiểm tra dùng hai con trỏ độc lập cho pinch, thử pan, đối chiếu ghế nhận chạm và gọi Android chuyển hướng màn hình thực.
- Bài đo trong profile mode đạt và xuất được dữ liệu khung hình. APK release khoảng 43,8 MB, hỗ trợ ARM, ARM64 và x86-64. Đã cài qua ADB, kiểm tra khởi động nguội phiên bản 2.0.0, phóng tới khán đài, chọn ghế, mở bảng vé và xoay ngang.

## Đối chiếu yêu cầu đề thi

| Hạng mục | Đã kiểm tra |
|---|---|
| Canvas, bố cục và hiệu năng · 25% | Một CustomPainter vẽ 200 vị trí trong 8 khán đài cong, có lối đi xuyên tâm, mã khu ngang và 4 trạng thái có ký hiệu phân biệt. Kiểm tra ghế nằm trong đúng đường bao và hình tĩnh được cache. |
| Tương tác và tọa độ · 25% | Kiểm tra phép đổi tọa độ hai chiều, neo zoom lệch tâm, giới hạn pan ở hai hướng, chạm gần mép ghế và khoảng trống giữa hai ghế. Kiểm tra đường bao và nhãn khán đài, kể cả lối đi ngoài vùng chạm. |
| Chức năng và trải nghiệm · 20% | Chú thích, lọc khu và trạng thái, phản hồi rỗng, Reset View, chọn/bỏ chọn từ Canvas, bảng vé hai chiều và xác nhận giả lập. Kiểm tra thao tác bỏ chọn khi bộ lọc Còn trống vẫn bật. |
| Kiến trúc và trạng thái · 15% | Kiểm tra Flutter Restoration và Android dọc → ngang → dọc với bảng vé đang mở. Bảng ngang hiển thị được mục đã chọn và nút xác nhận trọn vẹn. |
| Chất lượng và độ ổn định · 10% | Phân tích tĩnh đạt. Kiểm tra cuộn và xóa trong danh sách 45 vị trí, yêu cầu chọn nhóm liền nhau, trạng thái bị khóa/đã đặt, chi tiết và góc nhìn mô phỏng. |
| Hồ sơ nộp bài · 5% | README, nhật ký AI, các mốc Git cục bộ và video trình diễn dài 1 phút 53 giây. Repo GitHub và đường dẫn video chia sẻ cần được xác nhận khi nộp. |

## Hiệu năng

Bài profile làm nóng ứng dụng, phóng to hai bước, rồi phát 100 nhịp cập nhật hai điểm chạm. `FrameTiming` báo riêng thời gian UI và raster.

| Bản đo | Mẫu | UI p95 | Raster p95 | Vượt 16,67 ms ở UI hoặc raster |
|---|---:|---:|---:|---:|
| Aurora 1.1 | 214 | 1,744 ms | 18,337 ms | 46 |
| Trống Đồng 2.0 | 210 | 1,541 ms | 19,272 ms | 46 |

Profile này đo trên emulator. Raster p95 vượt ngân sách khung hình 60 Hz. Cử chỉ đa điểm trong bài tích hợp do Flutter test phát, và hiệu năng trên điện thoại thật còn cần xác minh. [Dữ liệu đo JSON](artifacts/trong-dong-profile-timings.json).

## Hiện vật kiểm chứng

- [APK release](artifacts/trong-dong-2.0.apk) và [SHA-256](artifacts/trong-dong-2.0.sha256).
- [Video trình diễn Android](artifacts/trong-dong-demo.mp4).
- [Toàn cảnh](artifacts/trong-dong-portrait.png), [khán đài](artifacts/trong-dong-section.png), [bảng vé ở màn dọc](artifacts/trong-dong-booking.png) và [bảng vé ở màn ngang](artifacts/trong-dong-landscape.png).
- [Góc nhìn ngay trong chi tiết](artifacts/trong-dong-seat-view.png) và [gợi ý vị trí liền nhau](artifacts/trong-dong-adjacent.png).

Các hiện vật trong `artifacts/` lưu cục bộ trên máy phát triển.

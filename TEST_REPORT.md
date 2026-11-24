# Báo cáo kiểm thử Stadium Booking

## Môi trường và kết quả

- Windows 11, Android Studio 2026.1.4, Flutter stable 3.50.1, Dart 3.14.0.
- AVD Pixel 7, Android 17/API 37, x86-64, 1080 × 2400, mật độ 420 dpi.
- `dart format --output=none --set-exit-if-changed lib test integration_test` đạt. `flutter analyze` không báo lỗi hoặc cảnh báo.
- `flutter test` đạt **13 unit test và 9 widget test**.
- `flutter test integration_test/stadium_flow_test.dart -d emulator-5554` đạt **1 kịch bản tích hợp Android**. Test phát hai sự kiện con trỏ độc lập trong Flutter trên emulator và dùng Android đổi hướng màn hình thực qua `SystemChrome`.
- `flutter drive --profile` đạt bài lấy mẫu thời gian khung hình trên cùng emulator. Chi tiết ở phần hiệu năng.
- `flutter build apk --release` tạo APK 43,9 MB cho ARM, ARM64 và x86-64. Đã cài bản 1.1.0 qua ADB, kiểm tra cold start, mở gợi ý, chọn hai vị trí liền nhau và mở mô phỏng góc nhìn trên Pixel 7.

Lần đầu thử build release ngay sau integration test với `--no-pub`, Flutter dùng lại plugin registrant của bản test và Gradle báo thiếu `IntegrationTestPlugin`. Chạy lệnh build release thông thường đã tái tạo registrant phù hợp. Tệp sinh tự động được Git bỏ qua.

## Đối chiếu yêu cầu đề thi

| Hạng mục | Bằng chứng đã kiểm tra |
|---|---|
| Canvas, bố cục và hiệu năng · 25% | Một CustomPainter cho sơ đồ chính. Unit test xác nhận 200 vị trí ổn định, 8 phân khu, đúng tỷ lệ loại vé và ID duy nhất. Chú thích, lối đi, nhãn và toàn cảnh đã được kiểm tra trên ảnh emulator. Có số liệu profile bên dưới. |
| Tương tác và tọa độ · 25% | Unit test đổi tọa độ hai chiều, neo zoom lệch tâm, giới hạn scale và pan ở hai hướng màn hình, chạm sát biên, khoảng trống giữa ghế và khu xoay. Integration test dùng hai con trỏ để xác nhận neo zoom, kéo một ngón, chọn sau zoom và sau pan. |
| Chức năng và trải nghiệm · 20% | Widget và integration test kiểm tra bốn trạng thái, chọn/bỏ chọn, lọc khu và trạng thái, kết quả rỗng, reset bằng animation, xóa và focus từ bảng vé, tính tiền và xác nhận vé. Bản 1.1 bổ sung kiểm thử lối tắt khán đài và gợi ý nhóm liền nhau. Unit test kiểm tra tính liên tiếp, lọc đúng khu và từ chối giao dịch nhóm có ghế bị khóa. |
| Kiến trúc và trạng thái · 15% | Kiểm thử Flutter Restoration, đổi kích thước viewport hẹp, xoay Android dọc → ngang → dọc. Bảng vé đang mở và mục đã chọn được giữ khi xoay. |
| Chất lượng và độ ổn định · 10% | Phân tích tĩnh đạt. Test xác nhận ghế đã đặt và bị khóa không thể chọn, khoảng giữa ghế không nhận chạm, danh sách 45 lựa chọn cuộn và xóa được, một ghế đổi trạng thái không ảnh hưởng ghế khác. |
| Hồ sơ nộp bài · 5% | Các mốc phát triển có commit cục bộ với ngày giờ thực. Có README, nhật ký AI và video emulator dài 1 phút 47 giây. Liên kết video cục bộ có trong README. |

## Đo hiệu năng

Bài profile làm nóng ứng dụng và phóng to hai bước, sau đó phát 100 nhịp cập nhật hai điểm chạm trong lúc tâm pinch thay đổi. Số liệu `FrameTiming` phản ánh từng công đoạn UI và raster theo báo cáo của Flutter.

| Lần đo | Mẫu | UI p95 | Raster p95 | Vượt 16,67 ms ở UI hoặc raster |
|---|---:|---:|---:|---:|
| Trước khi bỏ qua ghế ngoài viewport | 210 | 1,371 ms | 18,528 ms | 39 |
| Sau khi bỏ qua ghế ngoài viewport | 208 | 1,120 ms | 17,818 ms | 51 |
| Giao diện Aurora 1.1 | 214 | 1,744 ms | 18,337 ms | 46 |

Các lượt đo trên emulator có biến động. Một phần khung hình vượt ngân sách 60 Hz trong bài kiểm thử này. [Số liệu profile của bản 1.1](artifacts/profile-timings.json).

## Hiện vật kiểm chứng

- [APK release](artifacts/stadium-booking-release.apk) và [SHA-256](artifacts/stadium-booking-release.sha256).
- [Bản quay màn hình emulator](artifacts/stadium-booking-demo.mp4).
- [Toàn cảnh dọc từ APK release](artifacts/stadium-portrait.png), [bảng vé đang mở khi xoay ngang trong integration test](artifacts/stadium-landscape.png) và [góc nhìn mô phỏng từ APK release](artifacts/stadium-seat-view.png).
- [Gợi ý vị trí liền nhau](artifacts/stadium-adjacent-seats.png).

Các hiện vật trong `artifacts/` được lưu cục bộ. Bài tích hợp chưa chạy trên điện thoại thật, và cử chỉ đa điểm được phát bởi test thay vì thao tác thủ công trên màn hình cảm ứng. Kết quả hiệu năng áp dụng cho AVD và cấu hình ghi ở trên.

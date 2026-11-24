# Stadium Booking

Stadium Booking là ứng dụng Flutter cho Android để khám phá sơ đồ chỗ ngồi của sân vận động Aurora và đặt vé giả lập. Bản 1.1 thêm lối tắt tới khán đài, tìm vị trí liền nhau và giao diện Aurora mới. Đây là bài thi giữa kỳ học phần **Phát triển phần mềm cho thiết bị di động**, chủ đề **Interactive Spatial Map**.

Người dùng có thể chạm vào khán đài để phóng to, kéo và chụm hai ngón để khám phá, chọn ghế, xem chi tiết hoặc góc nhìn mô phỏng, rồi xác nhận danh sách vé. Ứng dụng chạy ngoại tuyến và dữ liệu đặt vé thuộc phiên mô phỏng.

## Cài đặt và chạy

Yêu cầu Flutter stable tương thích với phiên bản Dart khai báo trong `pubspec.yaml`, Android SDK và một emulator hoặc thiết bị Android. Dự án đã được kiểm tra với Flutter **3.50.1**, Dart **3.14.0**, Android Studio **2026.1.4** và AVD **Pixel 7, Android 17/API 37**.

```sh
flutter doctor -v
flutter pub get
flutter devices
flutter run -d emulator-5554
```

Thay `emulator-5554` bằng ID thiết bị nếu cần. Trong Android Studio, mở thư mục gốc, chọn thiết bị Android và chạy `lib/main.dart`. Trên máy kiểm thử, Flutter nằm tại `C:\src\flutter`. Nếu Flutter chưa có trong PATH, dùng `& C:/src/flutter/bin/flutter.bat` trong PowerShell.

Để tạo APK có thể cài thử, chạy `flutter build apk --release`. APK ở `build/app/outputs/flutter-apk/app-release.apk`. Dự án dùng cấu hình ký debug của mẫu Flutter để cài thử, kể cả khi biên dịch release. [Bản APK đã kiểm thử](artifacts/stadium-booking-release.apk).

## Tính năng

- Sơ đồ trên một **CustomPainter** với mặt sân, khán đài, lối đi, nhãn và 200 vị trí tương tác. Standard, VIP và Standing có màu nền phân khu riêng.
- Pan một ngón, pinch-to-zoom quanh tâm cử chỉ, nút phóng to/thu nhỏ và đặt lại góc nhìn có animation. Có thể chạm vùng trống hoặc nhãn khán đài để phóng vào.
- Nút **Khán đài** cho phép xem số vị trí trống của mỗi khu và đưa camera thẳng tới khu đó. Nút **Tìm ghế** gợi ý từ một đến năm vị trí còn trống liền nhau trên cùng một hàng, kèm mã và tổng giá trước khi chọn cả nhóm. Khi chưa lọc khu, gợi ý ưu tiên khu có giá thấp nhất.
- Chú thích giải thích bốn trạng thái Còn trống, Đang chọn, Đã đặt và Bị khóa. Bộ lọc theo loại phân khu và trạng thái có thể dùng cùng lúc.
- Bảng vé thu gọn hoặc mở rộng, hiển thị số vị trí, tổng tiền, danh sách cuộn và nút xóa từng vé. Chạm một mục để định vị và làm nổi vị trí trên bản đồ.
- Chi tiết vị trí có mã, phân khu, hàng, số, giá, trạng thái và thao tác chọn hoặc bỏ chọn khi hợp lệ. Góc nhìn phối cảnh được tính từ vị trí và loại phân khu trong sân Aurora giả lập.
- Xác nhận chuyển tất cả vé hợp lệ sang Đã đặt. Giao diện và bảng vé giữ trạng thái khi xoay màn hình.
- Minh họa Aurora được vẽ bằng Flutter. Khán đài và mặt sân có nhiều lớp màu và bóng. Ghế được chọn có vòng sáng, bộ đếm vé chuyển động ngắn và thiết bị có thể rung nhẹ khi chọn.

## Cấu trúc mã nguồn

| Đường dẫn | Trách nhiệm |
|---|---|
| `lib/main.dart` | Điểm khởi chạy, theme Material và restoration scope |
| `lib/stadium/domain/` | Kiểu phân khu, trạng thái và mô hình bất biến |
| `lib/stadium/data/` | Bộ dữ liệu cố định, bố trí tám khán đài |
| `lib/stadium/state/` | Lựa chọn, lọc, xác nhận vé, focus và phép biến đổi camera |
| `lib/stadium/rendering/` | Hình học, hit-testing, bảng màu và CustomPainter |
| `lib/stadium/presentation/` | Màn hình, cử chỉ, chú thích, bảng vé, chi tiết và mô phỏng góc nhìn |
| `test/`, `integration_test/` | Unit, widget, tích hợp Android và đo thời gian khung hình |

## Dữ liệu mô phỏng

| Loại phân khu | Mã | Vị trí | Giá mỗi vị trí |
|---|---|---:|---:|
| VIP | V1, V2 | 50 | 1.200.000 đ |
| Standard | S1, S2, S3, S4 | 100 | 600.000 đ |
| Standing | T1, T2 | 50 | 300.000 đ |
| **Tổng** | **8 phân khu** | **200** | |

Mỗi phân khu có 5 hàng A–E và 5 vị trí trên mỗi hàng. Mã như `V1-A01` được tạo từ mã phân khu, hàng và số ghế. Mỗi vị trí có tâm cục bộ, tâm world được tính theo góc xoay phân khu, bán kính dùng chung và trạng thái gốc. Trạng thái mock có thể tái lập giữa các lần khởi tạo.

## Canvas và camera

`StadiumPainter` vẽ sơ đồ chính trong một lần `paint()` lên cùng Canvas. Phần hình học cố định dùng world bounds 720 × 660. Camera tịnh tiến rồi scale Canvas, và cung cấp phép biến đổi nghịch đảo cho hit-testing.

```text
screen = world × scale + offset
world  = (screen - offset) / scale

worldAnchor = (oldFocal - oldOffset) / oldScale
newScale    = fitScale × clamp(oldZoom × incrementalFactor, 1.0, 5.5)
newOffset   = newFocal - worldAnchor × newScale
```

`screen` và các focal point đều tính theo tọa độ cục bộ của viewport. `fitScale` giữ sân vừa vùng vẽ với khoảng đệm. Kéo một ngón dùng hệ số zoom 1. Khi pinch, tỉ lệ do Flutter báo tính từ đầu cử chỉ được chia cho giá trị ở lần cập nhật trước để lấy hệ số theo từng nhịp. Tâm cử chỉ được giữ cho tới khi chạm giới hạn pan. Trục còn rộng hơn sân sẽ căn giữa. Trục mà sân vượt viewport được giới hạn theo world bounds đã scale và khoảng đệm.

Khi viewport đổi do xoay màn hình hoặc mở bảng vé, camera tính lại `fitScale` và giữ mức zoom tương đối cùng tâm world trong giới hạn mới. Animation 410 ms dùng chung cho reset, focus ghế và zoom vào khu vực. Cử chỉ mới có thể ngắt animation. Camera và vòng sáng ghế tôn trọng tùy chọn giảm chuyển động của hệ thống.

### Hit-testing

`SeatHitTester` chuyển điểm chạm về world và đo bình phương khoảng cách đến tâm từng vị trí đang khớp bộ lọc. Hình tròn dùng bán kính gốc 7,6 đơn vị world, mở rộng tối đa bằng `min(2.4, 3 / scale)` để hỗ trợ chạm gần viền. Hai hàng gần nhau nhất trong một phân khu cách nhau 21 đơn vị, nên giữa hai vùng chạm vẫn có khoảng trống. Chạm trúng ghế được ưu tiên trước khi xét khán đài. Với khán đài xoay, điểm world được đưa về tọa độ cục bộ để kiểm tra đúng hình chữ nhật bo góc đã vẽ.

### Trạng thái và bảng vé

`StadiumController` quản lý một tập ID đang chọn và một tập ID vừa đặt trong phiên. Canvas và bảng vé lấy trạng thái hiển thị từ hai tập này cùng trạng thái gốc. Tổng tiền là tổng giá các vị trí trong tập đang chọn. Khi xác nhận, bộ điều khiển kiểm tra lại tất cả vị trí, chuyển sang Đã đặt rồi cập nhật giao diện.

Bộ lọc làm mờ các vị trí ngoài điều kiện và giữ lựa chọn. Khi bấm một mục trong bảng vé, vị trí đó có thể được làm nổi tạm thời dù đang nằm ngoài bộ lọc. Phần tóm tắt và chi tiết của bảng vé dùng cùng bộ điều khiển. Trên màn hình hẹp, bảng vé nằm dưới Canvas. Khi xoay ngang, bảng vé nằm cạnh Canvas để hai vùng đều sử dụng được. Flutter Restoration lưu lựa chọn, vé đã đặt trong phiên, bộ lọc và trạng thái mở bảng vé. Camera giữ góc nhìn khi đổi kích thước viewport và bắt đầu ở toàn cảnh khi tạo phiên mới.

### Hiệu năng

Painter ghi mặt sân, khán đài và nhãn tĩnh vào các `Picture` tái sử dụng. Đối tượng `Paint`, hình học ghế và text layout số ghế được cache. Painter bỏ qua ghế nằm ngoài viewport và chỉ hiện số ghế ở mức zoom đủ gần. `RepaintBoundary` cô lập vùng vẽ. Camera báo repaint trực tiếp cho painter và các thay đổi pan/zoom tránh rebuild bảng vé hoặc bộ lọc.

## Kiểm thử

```sh
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
flutter test integration_test/stadium_flow_test.dart -d emulator-5554
flutter drive --profile -d emulator-5554 --driver=integration_test/driver.dart --target=integration_test/performance_test.dart
```

Xem [báo cáo kiểm thử](TEST_REPORT.md) để biết phạm vi đã kiểm tra, kết quả build, số liệu profile và giới hạn xác minh.

## Video trình diễn

[Bản quay cục bộ trên emulator](artifacts/stadium-booking-demo.mp4). Video và APK được đặt trong `artifacts/` trên máy phát triển. Thư mục này được Git bỏ qua.

### Kịch bản trình diễn trong 1–2 phút

1. Mở toàn cảnh. Chỉ ba loại phân khu, lối đi và chú thích bốn trạng thái.
2. Chạm nhãn VIP để phóng vào. Chụm và mở hai ngón lệch tâm, kéo một ngón rồi chọn và bỏ chọn ghế.
3. Chọn hai vị trí, mở bảng vé, kiểm tra tổng tiền, xóa một mục rồi chạm mục còn lại để định vị.
4. Lọc Standing với trạng thái Đang chọn để thấy kết quả rỗng. Đặt lại góc nhìn và kiểm tra ghế vẫn nằm trong bảng vé.
5. Xoay ngang rồi quay về dọc khi bảng vé đang mở.
6. Xác nhận vé, xóa lọc rồi chạm lại ghế vừa đặt để kiểm tra trạng thái Đã đặt.
7. Mở **Khán đài** để đi thẳng đến V2, sau đó dùng **Tìm ghế** để xem và chọn một cặp vị trí liền nhau.

## Nhật ký sử dụng AI Agent

- **AI Agent sử dụng** — OpenAI Codex. Được giao đọc đề thi PDF, triển khai ứng dụng trên dự án Flutter đã có, phát triển dữ liệu và camera, viết giao diện, chạy kiểm thử Android, đo profile và chuẩn bị tài liệu.
- **Phạm vi mã do AI tạo hoặc chỉnh sửa** — Các lớp trong `lib/stadium/`, điểm khởi chạy, cấu hình dependencies và tên/biểu tượng Android, unit/widget/integration tests, README và báo cáo kiểm thử.
- **Lỗi phát hiện và cách sửa** — Widget test phát hiện `ListTile` thiếu Material trực tiếp và vùng vẽ quá thấp trên màn hình dọc nhỏ khi bảng vé mở. Agent sửa container của danh sách, giảm chiều cao bảng vé trên viewport thấp và chạy lại test. Ảnh emulator cho thấy một số nhãn xoay đè lên hàng ghế, nên nhãn được vẽ theo hướng khán đài. Agent đo lại profile sau khi bỏ qua ghế ngoài viewport và xác thực build release sau khi sửa lỗi plugin registrant sinh từ bản test.
- **Cách kiểm tra kết quả** — Agent dùng `flutter analyze`, test tự động, xoay màn hình Android do test gọi qua `SystemChrome`, đo thời gian khung hình trong profile mode, kiểm tra ảnh emulator và thử cài APK. Xem báo cáo để phân biệt các phép thử đã thực hiện và những phần chưa thử.
- **Phần sinh viên cần tự kiểm tra và giải thích** — Chạy APK trên thiết bị dùng khi bảo vệ, tự thao tác pinch và xoay màn hình, giải thích phép đổi tọa độ và dung sai chạm, trình bày vì sao lọc và reset không xóa vé, và xác nhận quyền truy cập các liên kết nộp bài.
- **Lịch sử Git** — Các commit triển khai được tạo tại từng mốc trong phiên làm việc thực tế, dùng thời điểm hệ thống. Kiểm tra bằng `git log --oneline`.
- **Bản 1.1** — Codex bổ sung bộ tìm vị trí liền nhau, lối tắt khán đài, minh họa và hiệu ứng phản hồi. Khi công cụ tạo ảnh trả lỗi, bìa Aurora được vẽ bằng Flutter. Kiểm tra ảnh emulator cho thấy nút xác nhận bị khuất một phần ở chế độ ngang, nên vị trí nút được cố định khi panel đủ chỗ và được kiểm tra trong integration test.

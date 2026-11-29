# Báo cáo kiểm thử PADBooking

## Bản 2.9.1 · Khôi phục bố cục chú thích

- Khôi phục hai hàng trạng thái ghế dưới sơ đồ. Màu phân khu được giải thích trong bộ lọc **Loại khu**. Widget test kiểm tra chú thích có đúng bốn trạng thái.
- Phân tích tĩnh, 33 bài unit/widget test và luồng tích hợp Android đều đạt. APK release 2.9.1 được build từ thư mục sạch, cài và khởi động nguội trên Pixel 7 giả lập.
- Kiểm tra cùng một sơ đồ ở chế độ sáng và tối trên APK release. Hai ảnh được đặt cạnh nhau trong README.
- Video nộp bài dài 2 phút 44 giây, quay một lượt trên APK release chạy trên Android giả lập. Vòng tròn trong video theo tọa độ và thời điểm của các thao tác chạm, kéo và pinch. Đã đối chiếu điểm chạm ở các đoạn xoay mô hình, chọn ghế và thu phóng hai ngón.
- Video đi từ màn giới thiệu 3D đến xác nhận đặt vé, gồm điều hướng khán đài, pan, pinch, lọc, bảng vé, Reset View, giữ vé khi xoay thiết bị, tìm ghế liền nhau, xem góc nhìn ghế và đổi sáng/tối.

[APK release](https://github.com/padduwcs/PADBooking/releases/download/v2.9.1/PADBooking-2.9.1.apk) · [SHA-256](https://github.com/padduwcs/PADBooking/releases/download/v2.9.1/PADBooking-2.9.1.sha256) · [Video minh họa](https://github.com/padduwcs/PADBooking/releases/download/v2.9.1/PADBooking-demo-2.9.1.mp4).

## Bản 2.9.0 · Bản nộp giữa kỳ

Kiểm thử trên Windows 11, Flutter 3.50.1 và Android AVD Pixel 7, API 37. `dart format --output=none --set-exit-if-changed lib test integration_test`, `flutter analyze` và 33 bài unit/widget test đều đạt.

| Hạng mục | Đã kiểm tra |
|---|---|
| Canvas và dữ liệu | Một `CustomPainter` vẽ 240 vị trí thuộc 4 khán đài, 8 khu, có lối đi và nhãn. Unit test kiểm tra đủ vị trí, ID và trạng thái dữ liệu. Widget test kiểm tra chú thích bốn trạng thái và ba loại khu. |
| Tọa độ và thao tác | Kiểm tra phép đổi hai chiều, giới hạn zoom và pan, hit-testing sát mép và sau biến đổi. Bài tích hợp dùng hai con trỏ để xác minh zoom neo theo tâm, kéo một ngón khi phóng gần và chạm ghế sau biến đổi. |
| Bộ lọc và bảng vé | Kiểm tra chọn/bỏ chọn, lọc theo hai tiêu chí, kết quả rỗng, định vị ghế ngoài bộ lọc, cập nhật hai chiều, cuộn danh sách và xác nhận đặt vé giả lập. |
| Reset và xoay màn hình | Reset đưa camera về toàn cảnh, giữ vé và bộ lọc. Tích hợp Android chuyển dọc → ngang → dọc khi bảng vé đang mở. Widget test bổ sung màn ngang hẹp, chữ 200% và khôi phục Flutter Restoration. |

### Đo hiệu năng ở chế độ profile

| Cử chỉ | Mẫu khung hình | UI p95 | Raster p95 | Vượt 16,67 ms ở UI hoặc raster |
|---|---:|---:|---:|---:|
| Pan và pinch | 176 | 5,868 ms | 36,236 ms | 134 |
| Vuốt xoay sơ đồ | 172 | 6,330 ms | 36,251 ms | 149 |
| Xoay góc nhìn từ ghế | 232 | 8,716 ms | 38,339 ms | 203 |

Phép đo dùng Impeller/OpenGLES trên emulator. Raster p95 vượt ngân sách khung hình 60 Hz trong cả ba phép thử. Hiệu năng trên điện thoại thật chưa được đo. [Dữ liệu đo JSON](https://github.com/padduwcs/PADBooking/releases/download/v2.9.0/PADBooking-profile-2.9.0.json).

### Hiện vật bản nộp

Bài tích hợp Android đạt. Video dài khoảng 2 phút 45 giây, quay luồng tích hợp và có phụ đề. APK release được build từ mã đã commit trong thư mục sạch, cài và khởi động nguội trên emulator. Sau khi mở sơ đồ, hai vị trí được chọn và hiển thị cùng nút xác nhận trong bảng vé. Ảnh trong README lấy từ APK release.

[APK release](https://github.com/padduwcs/PADBooking/releases/download/v2.9.0/PADBooking-2.9.0.apk) · [SHA-256](https://github.com/padduwcs/PADBooking/releases/download/v2.9.0/PADBooking-2.9.0.sha256) · [Video minh họa](https://github.com/padduwcs/PADBooking/releases/download/v2.9.0/PADBooking-demo-2.9.0.mp4) · [Nhật ký AI](AI_LOG.md).

## Bản 2.8.0 · Sơ đồ và góc nhìn từ ghế

- `flutter analyze`, 30 bài unit/widget test và bài tích hợp Android đạt. Widget test kiểm tra tiêu đề và các điều khiển căn giữa, hàng trạng thái tách riêng, thẻ góc nhìn của ghế bị khóa và bố cục với chữ 200%.
- APK release đã cài và khởi động nguội trên Pixel 7 giả lập. Đã đối chiếu ảnh chụp sơ đồ sáng/tối và xác nhận kéo ngang trên phối cảnh làm thay đổi hướng nhìn.

## Bản 2.7.0 · Bộ lọc và danh sách vé

- `flutter analyze`, 30 bài unit/widget test và bài tích hợp Android đạt. Các ca kiểm tra vị trí chú thích trong khung, màu gốc của logo, bộ lọc đang mở qua đổi hướng và bố cục với chữ 200%.
- Widget test cuộn danh sách 45 vé và xóa mục cuối. Trên Pixel 7 giả lập, bài tích hợp vuốt qua danh sách 15 vé đến mục cuối, đồng thời kiểm tra nút xác nhận vẫn bấm được.
- APK release đã cài và khởi động nguội trên Pixel 7 giả lập. Vuốt trực tiếp trong danh sách 8 vé trên APK cho thấy các mục ở cuối danh sách và thanh cuộn.

## Bản 2.6.1 · Màu logo và nút sáng/tối

- `flutter analyze`, 29 bài unit/widget test và bài tích hợp Android đạt.
- APK release chạy trên Pixel 7 giả lập. Ảnh chụp từ APK xác minh hai tông vàng và đồng trong chữ PADBooking ở cả hai chế độ, cùng vị trí nút đổi chế độ ở mép phải của hàng bộ lọc.

## Bản 2.6.0 · Nhận diện và bố cục

- `flutter analyze`, 29 bài unit/widget test và bài tích hợp Android đạt. Ca kiểm thử mới xác nhận cụm logo nằm giữa, nút sáng/tối nằm dưới Canvas, tiêu đề hiện tên sân đầy đủ và màu của cả hai phần logo đổi theo giao diện. Bố cục nhỏ với chữ 200% cũng đã qua kiểm thử.
- APK release đã cài và khởi động nguội trên Pixel 7 giả lập. Ảnh chụp trực tiếp từ APK xác minh giao diện sáng, tối và bảng vé đang mở.

## Bản 2.5.0 · Vuốt xoay trực tiếp

- `flutter analyze` và 28 bài unit/widget test đạt. Bài kiểm thử kéo liên tục qua mốc 360° kiểm tra độ lớn mỗi bước xoay và xác nhận tâm sân giữ nguyên. Bài kiểm thử khác xoay bằng hai ngón khi đang phóng gần.
- Bài tích hợp Pixel 7 giả lập kiểm tra pan, pinch, chọn ghế, bộ lọc, bảng vé, đổi sáng/tối, quay trọn vòng ở toàn cảnh, chạm chọn sau khi xoay và giữ trạng thái khi xoay thiết bị.
- APK release đã cài và khởi động nguội. Ảnh chụp trên APK xác minh góc chính diện, trái, phải và phía sau ở tầng dưới, cùng góc chính diện và dọc khán đài ở tầng trên. Video demo dài khoảng 2 phút 24 giây.

| Cử chỉ ở chế độ profile | Mẫu khung hình | UI p95 | Raster p95 | Vượt 16,67 ms ở UI hoặc raster |
|---|---:|---:|---:|---:|
| Pan và pinch | 209 | 2,010 ms | 23,008 ms | 84 |
| Vuốt vòng quanh sân | 209 | 1,808 ms | 20,734 ms | 72 |
| Xoay góc nhìn từ ghế | 266 | 4,475 ms | 23,486 ms | 109 |

Mẫu đo trên Pixel 7 giả lập vượt ngân sách 60 Hz ở raster p95. Hiệu năng trên điện thoại thật chưa được đo.

## Bản 2.4.0 · Trống Đồng ngày và đêm

- `flutter analyze` và 26 bài unit/widget test đạt. Các ca kiểm thử mới xác minh chạm đúng ghế sau xoay, neo pinch khi sơ đồ đã xoay, giữ lựa chọn khi đổi sáng/tối, giữ góc xoay khi đổi kích thước và khôi phục lựa chọn giao diện.
- Bài tích hợp Pixel 7 giả lập chạy qua luồng đặt vé cũ, sau đó thử đổi sáng/tối, vuốt xoay sơ đồ, chạm ghế ở góc mới, xoay thiết bị và đặt lại góc nhìn. APK release đã cài và khởi động nguội. Video cục bộ dài khoảng 2 phút 23 giây.

| Cử chỉ ở chế độ profile | Mẫu khung hình | UI p95 | Raster p95 | Vượt 16,67 ms ở UI hoặc raster |
|---|---:|---:|---:|---:|
| Pan và pinch | 216 | 1,879 ms | 17,832 ms | 47 |
| Vuốt xoay sơ đồ | 214 | 2,068 ms | 18,513 ms | 35 |

Mẫu đo lấy từ Pixel 7 giả lập chạy API 37. Hiệu năng trên điện thoại thật chưa được đo.

## Bản 2.3.0 · Trống Đồng dưới đèn

- `flutter analyze` và 24 bài unit/widget test đạt. Các ca kiểm thử bao gồm Canvas ở màn ngang 568 × 320, bảng vé với cỡ chữ 200%, định vị vé nằm ngoài bộ lọc và giữ lựa chọn khi xoay.
- Bài tích hợp trên Pixel 7 giả lập kiểm tra chạm nhãn khán đài, pinch hai ngón, pan, chọn/bỏ chọn, định vị/xóa từ bảng vé, lọc, Reset View, xoay dọc → ngang → dọc và xác nhận vé giả lập. Cuối luồng, bài kiểm thử mở góc nhìn từ ghế và kéo ngang để đổi hướng.
- APK release 2.3.0 đã cài và khởi động nguội thành công. Trên chính APK này, thao tác kéo ngang đã đổi góc nhìn thấy được trong ảnh chụp trước và sau. Video demo cục bộ dài khoảng 1 phút 59 giây.
- Mẫu đo ở chế độ profile có 215 khung hình, UI p95 **1,543 ms** và raster p95 **17,696 ms**. Có 32 khung vượt 16,67 ms ở UI hoặc raster. Kết quả được đo trên emulator Pixel 7, API 37, và chưa được đo trên điện thoại thật.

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

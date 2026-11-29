# PADBooking

Ứng dụng Flutter cho Android mô phỏng chọn chỗ tại sân vận động Trống Đồng. Khám phá mô hình 3D, xem góc nhìn từ ghế và đặt vé giả lập trên sơ đồ **240 vị trí, 4 khán đài, 8 khu**.

**Bài giữa kỳ · Phát triển phần mềm cho thiết bị di động · Interactive Spatial Map**

[**Xem video demo**](https://github.com/padduwcs/PADBooking/releases/download/v2.9.1/PADBooking-demo-2.9.1.mp4) · [**Tải APK 2.9.1**](https://github.com/padduwcs/PADBooking/releases/download/v2.9.1/PADBooking-2.9.1.apk)

<a href="https://github.com/padduwcs/PADBooking/releases/download/v2.9.1/PADBooking-demo-2.9.1.mp4"><img src=".github/media/padbooking-2.9.1-dark.webp" width="280" alt="Sơ đồ chỗ ngồi sân Trống Đồng trong PADBooking"></a>

## Trải nghiệm

- Xoay hoặc nghiêng mô hình 3D, rồi nhấn **Chọn chỗ ngồi** để chuyển sang sơ đồ.
- Chạm khán đài A–D để phóng gần. Dùng hai ngón để thu phóng hoặc xoay. Khi đã phóng gần, kéo một ngón để di chuyển sơ đồ.
- Chạm ghế để chọn hoặc bỏ chọn, xem góc nhìn từ ghế, tìm chỗ liền nhau hoặc lọc theo loại khu và trạng thái.
- Mở **Vé của bạn** để xem tổng giá, định vị hoặc xóa từng vé, rồi xác nhận đặt vé. Reset View đặt lại góc nhìn. Bộ lọc và vé vẫn được giữ khi đặt lại và xoay màn hình.

## Chạy ứng dụng

Cài APK từ liên kết trên hoặc chạy mã nguồn với Flutter 3.50.1 (Dart 3.14) hoặc bản tương thích, Android SDK và một thiết bị Android hoặc emulator.

```sh
git clone https://github.com/padduwcs/PADBooking.git
cd PADBooking
flutter pub get
flutter run
```

## Dữ liệu và kiến trúc

Dữ liệu giả lập gồm 60 vị trí VIP, 120 Standard và 60 Standing. Mỗi khu có 5 hàng × 6 vị trí. Mã như `V1-A01` xác định khu, hàng và số ghế. Bốn trạng thái là còn trống, đang chọn, đã đặt và bị khóa.

| Thư mục trong `lib/stadium/` | Trách nhiệm |
| --- | --- |
| `domain/`, `data/` | Mô hình, hình học sân và dữ liệu giả lập |
| `state/` | Camera, lựa chọn, lọc và đặt vé |
| `rendering/` | Vẽ sơ đồ bằng một `CustomPainter`, bảng màu và hit-testing |
| `presentation/` | Cử chỉ, bộ lọc, chi tiết ghế và bảng vé dọc/ngang |

## Canvas và tương tác

```text
screen = R(angle) × world × scale + offset
world  = R(-angle) × (screen - offset) / scale
```

`R(angle)` là phép quay 2D. Khi pinch, camera giữ điểm world dưới tâm hai ngón, giới hạn zoom từ 1 đến 5,5 lần và giới hạn pan theo đường bao sân. Hit-testing đổi điểm chạm từ screen về world rồi tìm ghế hiển thị gần nhất trong bán kính ghế cộng dung sai sát mép.

Canvas, bộ lọc và bảng vé dùng chung `StadiumController`. Tập ID ghế đang chọn lưu riêng với bộ lọc. Flutter Restoration khôi phục lựa chọn, bộ lọc, vé giả lập trong phiên và trạng thái giao diện.

Painter lưu hình học tĩnh dưới dạng `Picture`, dùng thêm ảnh cache ở toàn cảnh, tái sử dụng `Paint` và `TextPainter`, bỏ qua ghế ngoài khung nhìn. Camera kích hoạt vẽ lại trong `RepaintBoundary`.

## Kiểm thử và nhật ký AI

Chạy `flutter analyze` và `flutter test`. Bài tích hợp Android kiểm tra pinch, pan, chọn ghế sau biến đổi, đồng bộ bảng vé và xoay màn hình. [Báo cáo kiểm thử](docs/TEST_REPORT.md)

OpenAI Codex hỗ trợ phân tích đề, sinh và chỉnh sửa mã cho dữ liệu giả lập, Canvas, camera, hit-testing, bộ lọc và bảng vé. Kiểm thử phát hiện ghế vừa chọn bị ẩn dưới bộ lọc Còn trống và nút xác nhận bị cắt ở màn ngang thấp. Mã được sửa để dùng chung điều kiện hiển thị và giữ nút trong vùng nhìn. Hai luồng được xác minh lại bằng bài kiểm thử hồi quy. [Nhật ký sử dụng AI Agent](docs/AI_LOG.md) · [Nguồn tham khảo thiết kế](docs/DESIGN.md)

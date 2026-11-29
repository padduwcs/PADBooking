<h1 align="center">
  <img src=".github/media/padbooking-cover.webp" alt="PADBooking · Position Allocation &amp; Digital Booking" width="768">
</h1>

<p align="center">Khám phá sân vận động Trống Đồng, xem sân từ từng vị trí và đặt vé giả lập trên sơ đồ tương tác.</p>

<p align="center">
  <a href="https://github.com/padduwcs/PADBooking/releases/download/v2.9.1/PADBooking-demo-2.9.1.mp4"><strong>Xem video demo</strong></a>
  ·
  <a href="https://github.com/padduwcs/PADBooking/releases/download/v2.9.1/PADBooking-2.9.1.apk"><strong>Tải APK Android</strong></a>
  ·
  <a href="#chạy-ứng-dụng">Hướng dẫn chạy</a>
</p>

PADBooking là ứng dụng Flutter với **240 vị trí, 4 khán đài và 8 khu**. Dự án thực hiện đề tài **Interactive Spatial Map** của học phần Phát triển phần mềm cho thiết bị di động.

## Trải nghiệm

| Mô hình 3D | Góc nhìn từ ghế | Vé của bạn |
| :---: | :---: | :---: |
| <img src=".github/media/padbooking-intro.webp" width="212" alt="Mô hình 3D sân Trống Đồng trên màn giới thiệu"> | <img src=".github/media/padbooking-seat-view.webp" width="212" alt="Góc nhìn mô phỏng từ vị trí T2-C04"> | <img src=".github/media/padbooking-booking.webp" width="212" alt="Sơ đồ cùng bảng vé mở rộng với hai vị trí đã chọn"> |

1. **Khám phá sân.** Kéo ngang để xoay mô hình 3D, kéo dọc để đổi độ nghiêng. Khi nhấn **Chọn chỗ ngồi**, camera chuyển từ góc đang xem sang sơ đồ nhìn từ trên xuống.
2. **Tìm vị trí.** Chạm A–D hoặc mở danh sách khán đài để đi tới một khu. Ở toàn cảnh, vuốt quanh tâm sân để xoay sơ đồ. Khi phóng gần, kéo một ngón để di chuyển. Dùng hai ngón để thu phóng hoặc xoay.
3. **Chọn ghế.** Lọc theo loại khu và trạng thái, tìm từ một đến năm vị trí liền nhau hoặc chạm biểu tượng con mắt để xem góc nhìn từ ghế. Có thể đổi hướng quan sát trong thẻ góc nhìn.
4. **Quản lý vé.** Bảng **Vé của bạn** tóm tắt số lượng và tổng tiền. Mở bảng để cuộn danh sách, định vị, bỏ từng vé hoặc xác nhận đặt vé giả lập. Khi xoay ngang, bảng nằm cạnh sơ đồ. Nút **Đặt lại góc nhìn** đưa camera về toàn cảnh và giữ bộ lọc cùng các vé đang chọn.

### Giao diện sáng và tối

| Chế độ sáng | Chế độ tối |
| :---: | :---: |
| <img src=".github/media/padbooking-2.9.1-light.webp" width="246" alt="Sơ đồ toàn cảnh sân Trống Đồng ở chế độ sáng"> | <img src=".github/media/padbooking-2.9.1-dark.webp" width="246" alt="Cùng sơ đồ ở chế độ tối"> |

Nút mặt trời hoặc mặt trăng trên thanh công cụ đổi giao diện, sơ đồ và góc nhìn từ ghế sang cùng chế độ.

## Chạy ứng dụng

**Cài thử.** Tải APK ở đầu trang và mở trên thiết bị Android từ API 24. [Bản phát hành 2.9.1 và mã SHA-256](https://github.com/padduwcs/PADBooking/releases/tag/v2.9.1)

**Chạy mã nguồn.** Dự án dùng Flutter 3.50.1 và Dart 3.14. Cần Android SDK và một thiết bị Android hoặc máy giả lập đang chạy.

```sh
git clone https://github.com/padduwcs/PADBooking.git
cd PADBooking
flutter pub get
flutter devices
flutter run
```

Có thể mở dự án trong Android Studio và chạy `lib/main.dart`. Nếu có nhiều thiết bị, dùng `flutter run -d <device-id>`. Lệnh `flutter build apk --release` tạo APK ở `build/app/outputs/flutter-apk/app-release.apk`.

## Sân vận động và dữ liệu

Sơ đồ giả lập có bốn khán đài, mỗi khán đài gồm hai tầng. Mỗi tầng có 5 hàng A–E, mỗi hàng 6 vị trí. Mã `V1-A01` thuộc khu V1, hàng A, vị trí 01.

| Khán đài | Tầng dưới | Tầng trên |
| :---: | --- | --- |
| A | V1 · VIP | S1 · Standard |
| B | T2 · Standing | S2 · Standard |
| C | V2 · VIP | S3 · Standard |
| D | T1 · Standing | S4 · Standard |

Toàn sân có 60 vị trí VIP, 120 Standard và 60 Standing. Các ghế nằm trên mặt bằng 720 × 720, có lối đi xuyên tâm giữa các khán đài và hành lang giữa hai tầng. Chú thích dưới sơ đồ nhận diện bốn trạng thái **Còn trống**, **Đang chọn**, **Đã đặt** và **Bị khóa**. Màu phân khu xuất hiện trong bộ lọc **Loại khu**.

## Kiến trúc

| Mã nguồn | Vai trò |
| --- | --- |
| [`domain/`](lib/stadium/domain) và [`data/`](lib/stadium/data) | Mô hình sân, hình học và dữ liệu giả lập có mã ghế ổn định |
| [`state/`](lib/stadium/state) | Camera, bộ lọc, lựa chọn và đặt vé |
| [`rendering/`](lib/stadium/rendering) | Canvas, bảng màu, hit-testing và phối cảnh |
| [`presentation/`](lib/stadium/presentation) | Giao diện dọc/ngang, cử chỉ, công cụ, chi tiết ghế và bảng vé |

### Canvas, camera và hit-testing

Các khán đài, lối đi, nhãn và toàn bộ 240 vị trí được vẽ trên một Canvas bằng `CustomPainter`. Camera chuyển giữa tọa độ mặt bằng (`world`) và tọa độ trong khung nhìn (`screen`).

```text
screen = R(angle) × world × scale + offset
world  = R(-angle) × (screen - offset) / scale
```

`R(angle)` là phép quay 2D. Khi pinch, camera lấy tọa độ mặt bằng dưới tâm hai ngón trước lúc thay đổi. Sau khi tính tỷ lệ và góc mới, camera dịch sơ đồ để điểm đó đi theo tâm hai ngón.

```text
anchor    = R(-oldAngle) × (oldFocal - oldOffset) / oldScale
newScale  = fitScale × clamp(oldZoom × factor, 1, 5.5)
newAngle  = oldAngle + rotation
newOffset = newFocal - R(newAngle) × anchor × newScale
```

`fitScale` là tỷ lệ vừa khung hình. Camera giới hạn độ dịch theo đường bao sân ở góc hiện tại. Khi đổi kích thước khung nhìn, camera tính lại `fitScale` và giữ tâm, mức zoom tương đối cùng góc trong giới hạn mới.

Hit-testing đổi điểm chạm về mặt bằng, rồi tìm ghế hiển thị gần nhất bằng khoảng cách bình phương. Bán kính 6 đơn vị được mở rộng thêm tối đa `min(1.4, 3 / scale)` để nhận thao tác chạm sát mép. Canvas và hit-testing dùng cùng điều kiện hiển thị ghế, giúp vị trí được vẽ và vùng có thể chạm nhất quán khi lọc.

### Trạng thái và hiệu năng

- **Một nguồn trạng thái.** Sơ đồ, bộ lọc, chi tiết ghế và bảng vé cùng đọc `StadiumController`. Hai tập ID ghi nhận chỗ đang chọn và đã đặt trong phiên giả lập. Bảng vé lấy số lượng và tổng giá từ danh sách ghế đó. Bộ lọc thay đổi cách hiển thị, còn danh sách vé được giữ để người dùng vẫn định vị hoặc xóa từng vị trí.
- **Giữ trạng thái khi đổi bố cục.** Bảng vé chuyển giữa dưới và bên cạnh Canvas theo hướng màn hình. Flutter Restoration hỗ trợ khôi phục lựa chọn, bộ lọc, chế độ sáng/tối và trạng thái mở của bảng vé.
- **Giảm chi phí vẽ.** Painter lưu hình học tĩnh dưới dạng `Picture` và lưu thêm ảnh ở toàn cảnh. Khi phóng gần, sơ đồ dùng lại hình học vector. Painter tái sử dụng `Paint` và `TextPainter`, bỏ qua ghế ngoài khung nhìn, chỉ vẽ số khi đủ lớn để đọc. Camera báo vẽ lại trực tiếp bên trong `RepaintBoundary`.

## Kiểm thử

```sh
flutter analyze
flutter test
flutter test integration_test/stadium_flow_test.dart -d <device-id>
```

Các bài unit và widget test kiểm tra dữ liệu 240 vị trí, phép đổi tọa độ, vùng chạm sát mép, tính nhất quán của bộ lọc và bảng vé. Bài tích hợp đi qua pan, pinch, chọn sau khi biến đổi sơ đồ, Reset View và xoay màn hình. [Báo cáo kiểm thử và số liệu profile](docs/TEST_REPORT.md)

## Thiết kế và nhật ký AI

Nhận diện PADBooking dùng biểu tượng trống đồng do chủ dự án thiết kế. Hình dáng sân lấy cảm hứng từ các phối cảnh sân Trống Đồng. [Logo gốc, tham chiếu thiết kế và giấy phép phông chữ](docs/DESIGN.md)

OpenAI Codex hỗ trợ phân tích đề, sinh và chỉnh sửa dữ liệu giả lập, Canvas, camera, hit-testing, bộ lọc và bảng vé. Kiểm thử phát hiện ghế vừa chọn có thể bị ẩn dưới bộ lọc Còn trống và nút xác nhận có thể bị cắt ở màn ngang thấp. Mã được điều chỉnh để dùng chung điều kiện hiển thị và giữ nút trong vùng nhìn. Hai luồng được kiểm tra lại bằng bài kiểm thử hồi quy. [Nhật ký sử dụng AI Agent](docs/AI_LOG.md)

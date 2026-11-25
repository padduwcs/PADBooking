# ![PADBooking · Position Allocation & Digital Booking](.github/media/padbooking-cover.webp)

**PADBooking** là ứng dụng Flutter cho Android mô phỏng sơ đồ chỗ ngồi tại sân vận động Trống Đồng ở Hà Nội. Người dùng có thể khám phá **4 khán đài, 8 khu và 200 vị trí**, xem góc nhìn ra sân từ ghế, chọn chỗ và xác nhận đặt vé giả lập.

[**Tải APK 2.2.0**](https://github.com/padduwcs/PADBooking/releases/download/v2.2.0/PADBooking-2.2.0.apk) · [Video trình diễn](https://github.com/padduwcs/PADBooking/releases/download/v2.2.0/PADBooking-demo-2.2.0.mp4) · [Ghi chú phát hành](https://github.com/padduwcs/PADBooking/releases/tag/v2.2.0) · [Báo cáo kiểm thử](TEST_REPORT.md)

## Giao diện

![Toàn cảnh sân Trống Đồng, hai tầng của khán đài A và bảng vé đang mở trong PADBooking 2.2.0](.github/media/padbooking-screens.webp)

Ảnh gốc trên Pixel 7 giả lập · [Toàn cảnh](https://github.com/padduwcs/PADBooking/releases/download/v2.2.0/PADBooking-overview-2.2.0.png) · [Khán đài A](https://github.com/padduwcs/PADBooking/releases/download/v2.2.0/PADBooking-stand-2.2.0.png) · [Bảng vé](https://github.com/padduwcs/PADBooking/releases/download/v2.2.0/PADBooking-booking-2.2.0.png) · [Màn ngang](https://github.com/padduwcs/PADBooking/releases/download/v2.2.0/PADBooking-landscape-2.2.0.png) · [Màn khởi động](https://github.com/padduwcs/PADBooking/releases/download/v2.2.0/PADBooking-splash-2.2.0.png).

Tông nâu espresso, vàng đồng và nền kem lấy màu từ nhận diện do chủ dự án thiết kế. Biểu tượng trống đồng và chữ PADBooking xuất hiện trên màn khởi động, thanh đầu ứng dụng và trang repo. [Logo SVG gốc](assets/branding/PADBooking.svg).

## Đề tài và mô hình sân

PADBooking thực hiện đề tài **Interactive Spatial Map** của bài giữa kỳ học phần **Phát triển phần mềm cho thiết bị di động**. Vành mái gần tròn và bốn khán đài lấy cảm hứng từ phối cảnh công khai và ảnh công trường sân vận động VinFast – Trống Đồng. Các tầng, mã khu và vị trí đặt vé là dữ liệu giả lập của bài thi. [Tham chiếu kiến trúc Vingroup](https://www.vingroup.net/tin-tuc-su-kien/bai-viet/10106/vingroup-va-legends-global-cong-bo-quan-he-doi-tac-chien-luoc-ve-san-van-dong-vinfast-trong-dong) · [Phối cảnh](https://nqs.1cdn.vn/2026/08/14/1850_anh-man-hinh-2026-08-14-luc-08.10.33.png) · [Ảnh flycam ngày 19/11/2026](https://1thegioi.vn/dai-cong-truong-san-van-dong-vinfast-trong-dong-truoc-gio-g-nang-mai-vom-hon-40-000-tan-261819.html).

## Chạy ứng dụng

Để chạy từ mã nguồn, cần Flutter stable tương thích với `pubspec.yaml`, Android SDK và thiết bị Android hoặc emulator. Môi trường kiểm tra dùng Flutter 3.50.1, Dart 3.14.0 và AVD Pixel 7 chạy Android 17/API 37.

```sh
git clone https://github.com/padduwcs/PADBooking.git
cd PADBooking
flutter doctor -v
flutter pub get
flutter devices
flutter run -d emulator-5554
```

Thay `emulator-5554` bằng ID thiết bị từ `flutter devices`. Có thể mở thư mục dự án trong Android Studio và chạy `lib/main.dart`.

```sh
flutter build apk --release
```

APK đa kiến trúc nằm ở `build/app/outputs/flutter-apk/app-release.apk` và dùng chữ ký debug để cài thử. [Mã kiểm tra SHA-256 của bản phát hành](https://github.com/padduwcs/PADBooking/releases/download/v2.2.0/PADBooking-2.2.0.sha256).

## Luồng sử dụng

- Chạm chữ **A–D** trên vành mái để xem hai tầng của một khán đài, hoặc chạm khoảng trống của một tầng để phóng gần hơn. Kéo một ngón để di chuyển, chụm hai ngón để thu phóng. Dùng các nút thu nhỏ, phóng to và đặt lại góc nhìn khi cần.
- Chạm ghế để chọn hoặc bỏ chọn. Thanh dưới sơ đồ hiển thị mã, giá và trạng thái của vị trí đang xem. Mở chi tiết để xem góc nhìn mô phỏng từ chính vị trí đó.
- Dùng **Khán đài** để xem số chỗ trống và đi thẳng tới từng tầng. **Tìm ghế** đề xuất từ một đến năm vị trí còn trống liền nhau trên cùng một hàng, ưu tiên giá thấp hơn khi chưa chọn loại khu.
- Lọc theo loại khu hoặc trạng thái, xem phản hồi khi tập kết quả rỗng và xóa lọc từ thanh sơ đồ. Ghế đã chọn trong khu đang xem vẫn thao tác được khi lọc trạng thái. Đặt lại góc nhìn giữ bộ lọc và vé đã chọn.
- Mở bảng **Vé của bạn** để xem tổng tiền, cuộn danh sách, định vị hoặc xóa từng mục. Bảng nằm dưới sơ đồ khi cầm dọc và chuyển sang bên cạnh khi xoay ngang. Xác nhận chuyển các ghế đã chọn sang **Đã đặt** trong phiên giả lập.

## Dữ liệu và kiến trúc

| Loại khu | Mã | Vị trí | Giá mỗi vị trí |
|---|---|---:|---:|
| VIP | V1, V2 | 50 | 1.200.000 đ |
| Standard | S1, S2, S3, S4 | 100 | 600.000 đ |
| Standing | T1, T2 | 50 | 300.000 đ |
| **Tổng** | **8 khu** | **200** | |

Mỗi khán đài có 50 vị trí, chia thành hai tầng, mỗi tầng gồm 5 hàng A–E và 5 vị trí mỗi hàng. Mã như `V1-A01` ổn định giữa các bản. Trên mặt bằng 720 × 720, điểm theo từng góc được nội suy từ đường cong ôm mặt sân tới vành tròn ngoài. Lối đi xuyên tâm chia các khán đài và một vòng hành lang tách hai tầng. Các hàng ghế so le để dành đủ khoảng chạm giữa các vị trí. Góc nhìn ghế dùng lại hình học này cùng cao độ của tầng và hàng.

| Khán đài | Tầng dưới | Tầng trên |
|---|---|---|
| A | V1 · VIP | S1 · Standard |
| B | T2 · Standing | S2 · Standard |
| C | V2 · VIP | S3 · Standard |
| D | T1 · Standing | S4 · Standard |

| Thư mục | Trách nhiệm |
|---|---|
| `lib/stadium/domain/` | Mô hình bất biến, tọa độ mặt bằng, hình học khán đài |
| `lib/stadium/data/` | Sinh dữ liệu giả lập tái lập được và giữ mã ghế ổn định |
| `lib/stadium/state/` | Nguồn trạng thái chọn, lọc và đặt vé, phép biến đổi camera |
| `lib/stadium/rendering/` | Bảng màu, CustomPainter, ký hiệu và hit-testing |
| `lib/stadium/presentation/` | Bố cục dọc/ngang, công cụ, cử chỉ, bảng vé và chi tiết ghế |
| `test/`, `integration_test/` | Kiểm tra logic, widget, tương tác Android và hiệu năng |

### Canvas và tọa độ

Sơ đồ với 200 ghế được vẽ bằng một `CustomPainter`. Khán đài, nhãn, lối đi và ghế dùng cùng tọa độ world. Camera đặt khoảng đệm khi căn toàn cảnh, giới hạn pan và giới hạn zoom tương đối từ 1 đến 5,5 lần.

```text
screen = world × scale + offset
world = (screen - offset) / scale
worldAnchor = (oldFocal - oldOffset) / oldScale
newScale = fitScale × clamp(oldZoom × incrementalFactor, 1, 5.5)
newOffset = newFocal - worldAnchor × newScale
```

Tọa độ screen và điểm giữa cử chỉ tính trong viewport. Mỗi nhịp pinch chia tỷ lệ Flutter hiện tại cho tỷ lệ ở nhịp trước. Công thức giữ điểm world dưới hai ngón tay trong giới hạn pan. Khi đổi kích thước viewport, camera tính lại tỷ lệ vừa màn hình và giữ mức zoom tương đối cùng tâm world trong giới hạn mới. Khi chọn khán đài hoặc tầng, camera dùng khung bao các ghế để bố trí chúng vừa vùng nhìn. Đi tới khu, định vị ghế và đặt lại góc nhìn dùng animation 410 ms, có xét tùy chọn giảm chuyển động.

Hit-testing đổi điểm chạm về world rồi kiểm tra khoảng cách bình phương tới ghế gần nhất. Bán kính ghế 6 đơn vị được cộng tối đa `min(1.4, 3 / scale)` để đón chạm gần viền. Nhãn A–D có vùng chạm trên vành mái. Đường bao tầng dùng chung cho tô nổi và hit-testing để lối đi và hành lang nằm ngoài vùng chạm của tầng.

### Trạng thái và hiệu năng

Canvas, bộ lọc, chi tiết và bảng vé cùng đọc `StadiumController`. Trạng thái gốc, tập ID đang chọn và tập ID đã đặt trong phiên xác định màu, số lượng và tổng giá. Bộ lọc lưu tiêu chí riêng với danh sách lựa chọn. Flutter Restoration khôi phục bộ lọc, lựa chọn, vé giả lập trong phiên và trạng thái mở bảng vé.

Painter ghi hình học tĩnh và chữ hàng vào các `Picture` tái sử dụng. Các `Path`, `Paint` và số ghế được tính hoặc bố trí trước khi vẽ. Ghế ngoài viewport được bỏ qua khi pan hoặc zoom. Số ghế xuất hiện khi đủ lớn để đọc. Camera báo repaint trực tiếp trong một `RepaintBoundary`, nhờ đó bảng vé và bộ lọc không cần dựng lại theo từng khung hình.

Ứng dụng dùng chữ Be Vietnam Pro, phát hành theo SIL Open Font License 1.1. [Bản giấy phép đi kèm](assets/fonts/OFL.txt) · [Google Fonts](https://fonts.google.com/specimen/Be+Vietnam+Pro).

## Kiểm tra và video

```sh
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
flutter test integration_test/stadium_flow_test.dart -d emulator-5554
flutter drive --profile -d emulator-5554 --driver=integration_test/driver.dart --target=integration_test/performance_test.dart
```

Video đi qua toàn cảnh, phóng vào khán đài, chụm để thu phóng, kéo sơ đồ, chọn và bỏ chọn, đồng bộ bảng vé, lọc, đặt lại góc nhìn, xoay màn hình và xác nhận vé. Bản phát hành, video và ảnh gốc đọc được bằng tài khoản có quyền truy cập repo. [Video 2.2.0](https://github.com/padduwcs/PADBooking/releases/download/v2.2.0/PADBooking-demo-2.2.0.mp4) · [Báo cáo kiểm thử](TEST_REPORT.md).

## Nhật ký sử dụng AI Agent

- **Công cụ và phạm vi.** OpenAI Codex đọc đề thi, triển khai bản Aurora, viết phần dữ liệu, điều khiển camera, Canvas, luồng chọn vé cùng các bài kiểm thử và tài liệu. Bản 1.1 thêm tìm ghế liền nhau, lối tắt khán đài và góc nhìn mô phỏng.
- **Nâng cấp Trống Đồng.** Sau khi đối chiếu video tham khảo với đề, Codex thay các khối ghế chữ nhật bằng vành khán đài cong. Agent cập nhật hit-testing, bố cục dọc/ngang, nhận diện, bảng vé, chi tiết và góc nhìn ngay trong chi tiết. Mã vị trí và dữ liệu đặt vé được giữ ổn định.
- **Đối chiếu công trình.** Bản 2.1 dùng phối cảnh để chỉnh vành mái, dùng ảnh flycam để tổ chức bốn khán đài. Sau khi tính khoảng cách giữa các tâm ghế, Codex giảm tỷ lệ mặt sân và bố trí hàng so le để vùng chạm của hai ghế không chồng nhau. Unit test kiểm tra khoảng cách của toàn bộ 200 vị trí.
- **Nhận diện PADBooking.** Ở bản 2.2, Codex tách biểu tượng và chữ từ SVG do chủ dự án cung cấp, tạo biến thể biểu tượng Android và áp dụng bảng màu nhận diện cho các màn hình đã có.
- **Lỗi và cách điều chỉnh.** Khi lọc Còn trống, ghế được chọn từng rời khỏi vùng tương tác của bộ lọc. Bản nâng cấp dùng cùng điều kiện hiển thị cho Canvas và hit-testing để ghế đã chọn trong loại khu hiện hành vẫn chạm bỏ chọn được. Bài tích hợp trên emulator phát hiện nút xác nhận bị cắt trong chế độ ngang. Phần đầu màn hình ngang đã được rút gọn để dành chỗ cố định cho nút khi đủ chiều cao.
- **Xác minh.** Chạy phân tích tĩnh, unit/widget test, thử pan và pinch trên emulator bằng hai con trỏ, xoay màn hình thật qua Android, đo profile, kiểm tra ảnh và chạy APK release. Số liệu và phạm vi kiểm tra ở báo cáo.
- **Phần sinh viên cần nắm.** Giải thích phép đổi tọa độ, dung sai chạm, cách vẽ đường bao khán đài, đồng bộ bộ lọc và bảng vé. Tự thao tác trên thiết bị dùng khi bảo vệ và kiểm tra quyền truy cập các liên kết nộp bài.

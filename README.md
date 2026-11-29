# ![PADBooking · Position Allocation & Digital Booking](.github/media/padbooking-cover.webp)

**PADBooking** là ứng dụng Flutter cho Android mô phỏng sơ đồ chỗ ngồi tại sân vận động Trống Đồng ở Hà Nội. Người dùng có thể khám phá **4 khán đài, 8 khu và 240 vị trí**, xem góc nhìn ra sân từ ghế, chọn chỗ và xác nhận đặt vé giả lập.

[**Tải APK 2.9.1**](https://github.com/padduwcs/PADBooking/releases/download/v2.9.1/PADBooking-2.9.1.apk) · [**Video minh họa**](https://github.com/padduwcs/PADBooking/releases/download/v2.9.1/PADBooking-demo-2.9.1.mp4) · [Ghi chú phát hành](https://github.com/padduwcs/PADBooking/releases/tag/v2.9.1) · [Báo cáo kiểm thử](TEST_REPORT.md)

## Sân vận động Trống Đồng · 2.9.1

| Chế độ sáng | Chế độ tối |
|:---:|:---:|
| ![Sơ đồ Trống Đồng ở chế độ sáng](.github/media/padbooking-2.9.1-light.webp) | ![Sơ đồ Trống Đồng ở chế độ tối](.github/media/padbooking-2.9.1-dark.webp) |

Nút mặt trời hoặc mặt trăng ở cuối hàng công cụ đổi chế độ sáng/tối của giao diện, sơ đồ và góc nhìn ghế. Từ toàn cảnh, vuốt một ngón theo vòng quanh sân để xoay trực tiếp. Ở mọi mức zoom, xoay hai ngón để đổi góc, chụm để thu phóng. Khi phóng gần, kéo một ngón để dịch bản đồ.

Một `CustomPainter` vẽ toàn bộ 240 vị trí. Chú thích dưới sơ đồ giải thích bốn trạng thái ghế. Xem màu VIP, Standard và Standing trong bộ lọc **Loại khu**. Thẻ góc nhìn đặt các nút đổi hướng trên phối cảnh và giữ giá cùng nút chọn ở chân thẻ.

Biểu tượng trống đồng và chữ PADBooking dùng màu từ nhận diện do chủ dự án thiết kế. [Logo SVG gốc](assets/branding/PADBooking.svg).

## Đề tài và mô hình sân

PADBooking thực hiện đề tài **Interactive Spatial Map** của bài giữa kỳ học phần **Phát triển phần mềm cho thiết bị di động**. Vành mái gần tròn và bốn khán đài lấy cảm hứng từ phối cảnh công khai và ảnh công trường sân vận động VinFast – Trống Đồng. Các tầng, mã khu và vị trí đặt vé là dữ liệu giả lập của bài thi. [Tham chiếu kiến trúc Vingroup](https://www.vingroup.net/tin-tuc-su-kien/bai-viet/10106/vingroup-va-legends-global-cong-bo-quan-he-doi-tac-chien-luoc-ve-san-van-dong-vinfast-trong-dong) · [Phối cảnh](https://nqs.1cdn.vn/2026/08/14/1850_anh-man-hinh-2026-08-14-luc-08.10.33.png) · [Ảnh flycam ngày 19/11/2026](https://1thegioi.vn/dai-cong-truong-san-van-dong-vinfast-trong-dong-truoc-gio-g-nang-mai-vom-hon-40-000-tan-261819.html).

PADBooking mở ở màn giới thiệu mỗi lần khởi động. Mô hình 3D dựng mặt đứng dáng trống đồng, vành mái xòe, chân đế trang trí và khán đài từ phối cảnh của Trung tâm Triển lãm Việt Nam (VEC). Kéo ngang để xoay mô hình và kéo dọc để đổi độ nghiêng. Khi chọn chỗ, camera chuyển từ góc đang xem lên góc nhìn thẳng xuống, khớp mặt sân và khán đài với sơ đồ đặt vé. [Phối cảnh tham khảo VEC](https://vec.global/exhibitors/vinfast-trong-dong-stadium).

Các vòng khắc trên nền giới thiệu lấy từ bản chụp mặt trống Ngọc Lũ do Paris 16 đưa lên Wikimedia Commons, được cắt và chuyển thành lớp trong suốt. Ba họa tiết chim ở màn giới thiệu, giàn đèn và dải trang trí cuối màn đặt chỗ lấy trực tiếp từ ảnh thiết kế do chủ dự án cung cấp. [Bản chụp mặt trống Ngọc Lũ](https://commons.wikimedia.org/wiki/File:NgocLu.gif) · [Hiện vật tại Bảo tàng Lịch sử Quốc gia](https://baotanglichsu.vn/vi/Articles/1001/73637/bao-vat-quoc-gia-trong-ngoc-lu.html).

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

APK đa kiến trúc nằm ở `build/app/outputs/flutter-apk/app-release.apk` và dùng chữ ký debug để cài thử. [Mã kiểm tra SHA-256 của bản phát hành](https://github.com/padduwcs/PADBooking/releases/download/v2.9.1/PADBooking-2.9.1.sha256).

## Luồng sử dụng

- Ở lần mở đầu, nhấn **Chọn chỗ ngồi** để chuyển từ phối cảnh 3D sang sơ đồ. Chạm logo PADBooking để mở lại phần giới thiệu trong chế độ sáng hoặc tối đang dùng.
- Chạm chữ **A–D** trên vành mái để xem hai tầng của một khán đài hoặc chạm khoảng trống của tầng để phóng gần hơn. Ở toàn cảnh, kéo quanh tâm sân để xoay. Khi phóng gần, kéo để di chuyển. Dùng hai ngón để xoay hoặc thu phóng quanh điểm giữa hai ngón.
- Nút đặt lại đưa sân về góc ban đầu, giữ bộ lọc và vé đã chọn.
- Chạm ghế để chọn hoặc bỏ chọn. Thanh dưới sơ đồ hiển thị mã, giá và trạng thái của vị trí đang xem. Chạm biểu tượng con mắt để mở góc nhìn mô phỏng từ vị trí đó.
- Dùng **Khán đài** để xem số chỗ trống và đi thẳng tới từng tầng. **Tìm ghế liền nhau** đề xuất từ một đến năm vị trí còn trống trên cùng một hàng, ưu tiên giá thấp hơn khi chưa chọn loại khu.
- Mở **Lọc**, chọn **Loại khu**, **Trạng thái** hoặc cả hai, rồi bấm **Áp dụng**. Xem kết quả hoặc xóa bộ lọc ở trên sơ đồ khi cầm dọc, hoặc trên bảng vé khi xoay ngang. Khi định vị một vé nằm ngoài bộ lọc, app hiển thị mã vé cùng thông báo **Vị trí ngoài bộ lọc**. Đặt lại góc nhìn giữ bộ lọc và vé đã chọn.
- Mở bảng **Vé của bạn** để xem tổng tiền, cuộn danh sách, định vị hoặc xóa từng mục. Thanh cuộn hiển thị khi còn mục ngoài vùng nhìn. Bảng nằm dưới sơ đồ khi cầm dọc và chuyển sang bên cạnh khi xoay ngang. Xác nhận chuyển các ghế đã chọn sang **Đã đặt** trong phiên giả lập.

## Dữ liệu và kiến trúc

| Loại khu | Mã | Vị trí | Giá mỗi vị trí |
|---|---|---:|---:|
| VIP | V1, V2 | 60 | 1.200.000 đ |
| Standard | S1, S2, S3, S4 | 120 | 600.000 đ |
| Standing | T1, T2 | 60 | 300.000 đ |
| **Tổng** | **8 khu** | **240** | |

Mỗi khán đài có 60 vị trí, chia thành hai tầng, mỗi tầng gồm 5 hàng A–E và 6 vị trí mỗi hàng. Mã như `V1-A01` ổn định giữa các bản. Trên mặt bằng 720 × 720, điểm theo từng góc được nội suy từ đường cong ôm mặt sân tới vành tròn ngoài. Lối đi xuyên tâm chia các khán đài và một vòng hành lang tách hai tầng. Các hàng ghế so le để dành đủ khoảng chạm giữa các vị trí. Góc nhìn ghế dùng lại hình học này cùng cao độ của tầng và hàng.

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

Sơ đồ với 240 vị trí được vẽ bằng một `CustomPainter`. Khán đài, nhãn, lối đi và ghế dùng cùng tọa độ world. Camera đặt khoảng đệm khi căn toàn cảnh, giới hạn pan và giới hạn zoom tương đối từ 1 đến 5,5 lần.

```text
screen = R(angle) × world × scale + offset
world = R(-angle) × (screen - offset) / scale
worldAnchor = R(-angle) × (oldFocal - oldOffset) / oldScale
newScale = fitScale × clamp(oldZoom × incrementalFactor, 1, 5.5)
newAngle = oldAngle + twist
newOffset = newFocal - R(newAngle) × worldAnchor × newScale
```

`R(angle)` là phép quay 2D. Tọa độ screen và điểm giữa cử chỉ tính trong viewport. Mỗi nhịp pinch chia tỷ lệ Flutter hiện tại cho tỷ lệ ở nhịp trước. Công thức giữ điểm world dưới hai ngón tay trong giới hạn pan. Camera giới hạn dịch chuyển theo đường bao đã xoay của vành sân. Khi đổi kích thước viewport, camera tính lại tỷ lệ vừa màn hình và giữ góc xoay, mức zoom tương đối cùng tâm world trong giới hạn mới. Khi chọn khán đài hoặc tầng, camera dùng khung bao các ghế ở góc hiện tại. Đi tới khu, định vị ghế và đặt lại góc nhìn dùng animation 410 ms, có xét tùy chọn giảm chuyển động.

Hit-testing đổi điểm chạm về world rồi kiểm tra khoảng cách bình phương tới ghế gần nhất. Bán kính ghế 6 đơn vị được cộng tối đa `min(1.4, 3 / scale)` để đón chạm gần viền. Nhãn A–D có vùng chạm trên vành mái. Đường bao tầng dùng chung cho tô nổi và hit-testing để lối đi và hành lang nằm ngoài vùng chạm của tầng.

### Trạng thái và hiệu năng

Canvas, bộ lọc, chi tiết và bảng vé cùng đọc `StadiumController`. Trạng thái gốc, tập ID đang chọn và tập ID đã đặt trong phiên xác định màu, số lượng và tổng giá. Bộ lọc lưu tiêu chí riêng với danh sách lựa chọn. Flutter Restoration khôi phục giao diện sáng/tối, bộ lọc, lựa chọn, vé giả lập trong phiên và trạng thái mở bảng vé.

Painter lưu hình học tĩnh dưới dạng `Picture` và tái sử dụng các `TextPainter` cho nhãn, số ghế. Ở toàn cảnh, lớp hình học tĩnh được lưu thêm dưới dạng ảnh để xoay nhanh. Khi phóng gần, lớp này dùng lại hình vẽ vector. Ghế ngoài viewport được bỏ qua, số ghế xuất hiện khi đủ lớn để đọc. Camera báo repaint trực tiếp trong một `RepaintBoundary`.

Be Vietnam Pro, Lora và Cormorant Garamond được phát hành theo SIL Open Font License 1.1. [Giấy phép Be Vietnam Pro](assets/fonts/OFL.txt) · [Giấy phép Lora](assets/fonts/Lora-OFL.txt) · [Giấy phép Cormorant Garamond](assets/fonts/CormorantGaramond-OFL.txt).

## Kiểm tra và video

```sh
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
flutter test integration_test/stadium_flow_test.dart -d emulator-5554
flutter drive --profile -d emulator-5554 --driver=integration_test/driver.dart --target=integration_test/performance_test.dart
```

Video 2.9.1 ghi lại luồng kiểm thử trên Android giả lập, gồm pan, pinch, chọn và bỏ chọn sau khi biến đổi sơ đồ, lọc, đồng bộ bảng vé hai chiều, Reset View, giữ lựa chọn khi xoay thiết bị và chuyển chế độ sáng/tối. Bản phát hành và video mở được bằng tài khoản có quyền truy cập repo. [Video 2.9.1](https://github.com/padduwcs/PADBooking/releases/download/v2.9.1/PADBooking-demo-2.9.1.mp4) · [Báo cáo kiểm thử](TEST_REPORT.md).

## Nhật ký sử dụng AI Agent

OpenAI Codex hỗ trợ phân tích đề và triển khai dữ liệu giả lập, hình học Canvas, camera và hit-testing, bộ lọc, bảng vé, kiểm thử và tài liệu. Chủ dự án cung cấp thiết kế và tham chiếu, rồi chốt bản 240 vị trí để nộp.

Kiểm thử do Codex thực hiện phát hiện ghế vừa chọn có thể bị ẩn dưới bộ lọc Còn trống và nút xác nhận có thể bị cắt trong màn ngang thấp. Mã đã dùng chung điều kiện hiển thị cho Canvas và hit-testing, đồng thời điều chỉnh bố cục bảng vé. Các ca kiểm thử xác minh thao tác bỏ chọn khi đang lọc, đồng bộ bảng vé, xoay màn hình và chạy APK release. [Nhật ký chi tiết](docs/AI_LOG.md) · [Kết quả kiểm thử](TEST_REPORT.md).

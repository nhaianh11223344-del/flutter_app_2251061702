# baiktra_app (Flutter + Firestore)

Bài theo đề **Flutter Firebase (Cloud Firestore)**.

## Yêu cầu môi trường
- Cài Flutter SDK (Windows): https://docs.flutter.dev/get-started/install/windows
- Chạy `flutter doctor` để đảm bảo OK.

## Firebase setup
1. Tạo Firebase project, thêm app Android (và/hoặc iOS/Web nếu cần).
2. Bật **Cloud Firestore**.
3. Lấy cấu hình Firebase (khuyến nghị dùng FlutterFire CLI):
   - `dart pub global activate flutterfire_cli`
   - `flutterfire configure`
4. Copy/replace nội dung file sau bằng file sinh ra bởi FlutterFire:
   - `lib/firebase/firebase_options.dart`

## Chạy app
```bash
cd baiktra_app
flutter pub get
flutter run
```

## Seed dữ liệu sản phẩm (đổ sẵn hàng hóa)
Chạy lệnh sau để tạo/cập nhật 10 sản phẩm mẫu trong collection `products`:
```bash
cd baiktra_app
flutter run -d chrome -t tool/seed_products.dart
```
Sau khi hiện "Seed xong", bạn đóng tab seed và mở lại app chính.

## Firestore collections (theo đề)
- `customers`
- `products`
- `orders`

Ghi chú: app lưu phiên đăng nhập bằng `SharedPreferences` (không dùng FirebaseAuth theo giới hạn package).

## Lưu ý Firestore Rules (QUAN TRỌNG)
Vì app **không dùng FirebaseAuth**, nếu Firestore Rules đang yêu cầu `request.auth != null` thì bạn sẽ **không đăng ký/đăng nhập được** và sẽ thấy lỗi `permission-denied`.

Để demo/test nhanh, bạn có thể tạm thời để Rules (chỉ dùng cho bài/đồ án, không dùng production):
```
rules_version = '2';
service cloud.firestore {
   match /databases/{database}/documents {
      match /{document=**} {
         allow read, write: if true;
      }
   }
}
```

## Mật khẩu
Theo đề gốc không bắt buộc mật khẩu, nhưng mình đã thêm field `password` để bạn đăng nhập bằng email + mật khẩu.
Lưu ý: mật khẩu hiện được lưu dạng plain text trong Firestore (phục vụ bài tập). Nếu bạn muốn mình đổi sang hash thì cần thêm package (vd `crypto`).

# Thiết lập môi trường

## Yêu cầu

- Flutter stable và Dart null-safety.
- Android SDK có API 30 trở lên.
- Wear OS 3+ emulator hoặc thiết bị thật.

## Chạy

Tạo file `.env` ở thư mục gốc (có mẫu tại `.env.example`):

```text
API_BASE_URL=http://10.0.2.2:5080
```

Không dùng `localhost` khi chạy trên Wear OS emulator: `localhost` là chính
emulator. Dùng `10.0.2.2` để trỏ tới máy host. Nếu chạy trên đồng hồ thật,
dùng địa chỉ IP LAN của máy đang chạy backend, ví dụ `http://192.168.1.10:5080`,
và bảo đảm backend lắng nghe trên địa chỉ mạng (không chỉ `127.0.0.1`).

Sau đó chạy:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

Trong VS Code, chọn các cấu hình `RaceDay SOS (Dev)`, `RaceDay SOS (Mock)` hoặc
`RaceDay SOS (Prod)` trong `.vscode/launch.json`.

Emulator Wear OS truy cập server chạy trên máy host qua `10.0.2.2`. Cleartext
HTTP chỉ được bật trong bản debug. `.env` chỉ chứa URL môi trường, không đặt
token hoặc secret; token được lưu trong secure storage.

## Vị trí và quyền

Khi feature vị trí được triển khai, cấp quyền vị trí lúc mở app. Có thể giả lập
tọa độ bằng **Extended Controls > Location** của Android Emulator. Bản scaffold
đã khai báo các quyền mạng, vị trí foreground, foreground service location,
wakelock và rung cho Wear OS.

## Kiểm tra hình dạng đồng hồ

Kiểm thử tối thiểu trên emulator Small Round, Large Round và Square. Nội dung
quan trọng phải nằm trong vùng an toàn; widget `watch_scaffold.dart` sẽ là nơi
đóng gói quy tắc này ở milestone UI.

# Kiến trúc RaceDay SOS

## Phụ thuộc

```text
presentation -> domain <- data
core <- app, features, shared
shared -> core
```

`domain` là Dart thuần và chỉ chứa entity, repository contract và use case cần
thiết. `presentation` không gọi trực tiếp network hoặc storage. `data` hiện là
placeholder cho các adapter ở milestone sau.

## Cấu trúc

- `app/`: entry app, routing và lifecycle.
- `core/`: cấu hình, network, storage, platform, theme, chuỗi và tiện ích dùng chung.
- `shared/`: widget dùng ở từ hai feature trở lên.
- `features/auth/`: device authorization flow.
- `features/sos/`: SOS, offline queue và tracking vị trí.
- `test/`: test theo cùng cấu trúc với `lib/`.

## Đặt code mới ở đâu

| Nhu cầu | Vị trí |
| --- | --- |
| Endpoint API | `core/network/api_endpoints.dart` và datasource feature |
| Màn hình | `features/<feature>/presentation/screens/` |
| Widget dùng chung | `shared/widgets/` |
| Chuỗi hiển thị | `core/l10n/strings.dart` |
| Màu, cỡ chữ, spacing | `core/theme/` |
| Logic nhiều bước | `features/<feature>/domain/usecases/` |
| Timer, queue, tác vụ nền | `features/<feature>/services/` |
| Tính năng mới | feature mới với `data`, `domain`, `presentation` |

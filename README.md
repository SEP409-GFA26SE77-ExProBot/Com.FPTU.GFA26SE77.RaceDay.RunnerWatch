# RaceDay SOS

Ứng dụng Flutter cho Wear OS độc lập, phục vụ liên kết đồng hồ và gửi SOS
trong ngày diễn ra giải chạy. Hiện đã có luồng liên kết QR với API thật, lưu
token bảo mật, giao diện nút SOS chống bấm nhầm, đếm ngược 5 giây, lấy GPS và
gửi `POST /api/v1/device/sos`.

Xem [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) để hiểu cách đặt code mới và
[docs/SETUP.md](docs/SETUP.md) để chạy trên emulator Wear OS.

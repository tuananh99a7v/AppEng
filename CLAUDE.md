# Hướng dẫn cho Claude — AppEng (app Flutter)

## Làm việc với chủ dự án

- Giao tiếp **bằng tiếng Việt**, ngắn gọn. Chủ dự án đóng vai product owner / lead và giao vai **senior mobile developer**.
- Chủ dự án thường giao việc lớn rồi review tổng thể ("cứ triển khai hết đi"): làm trọn vẹn, tự kiểm chứng
  (analyze, test, chạy thật trên emulator, E2E backend), rồi báo cáo kết quả kèm hạn chế còn lại một cách trung thực.
- Quyết định sản phẩm (phạm vi, nhà cung cấp trả phí, chi phí) thì hỏi; chi tiết kỹ thuật có mặc định hợp lý thì tự chọn và nêu trong báo cáo.
- Chỉ commit / push khi được yêu cầu. Không commit bí mật (mật khẩu DB, signing key, API key, user-secrets).

## Đọc trước khi làm

1. [docs/project-notes.md](docs/project-notes.md) — quyết định đã chốt, lịch sử, bẫy môi trường, việc còn lại.
2. [README.md](README.md) — tính năng, kiến trúc, cách chạy.
3. Backend ở repo riêng `AppEngApi` (thường clone cạnh repo này, ví dụ `D:\AppEngApi`) — đọc `README.md`, `AGENTS.md`, `docs/project-notes.md` bên đó.

## Quy ước code

- Clean Architecture theo feature (`domain` / `data` / `presentation`) + Cubit/Bloc; repository trả `Result<T>`, bọc lời gọi API bằng `guard()`.
- Không dùng codegen; đăng ký DI tay trong `core/di/injection.dart`; route trong `core/router/`.
- Chuỗi giao diện thêm vào cả `lib/l10n/arb/app_vi.arb` và `app_en.arb`.
- Màu đúng / sai / cảnh báo dùng `context.semantic`, không hard-code `Colors.*` (phải đọc được ở cả chế độ tối).
- Permission trong `lib/features/auth/domain/entities/permissions.dart` phải khớp backend.
- Trước khi báo xong: `flutter analyze` sạch, `flutter test` pass; tính năng có giao diện thì chạy thử trên emulator (mẹo ở project-notes mục 5).

## Ghi nhớ

Khi có quyết định mới của chủ dự án hoặc gặp bẫy môi trường mới, cập nhật `docs/project-notes.md` (và commit cùng thay đổi liên quan)
để máy khác / phiên khác đều biết.

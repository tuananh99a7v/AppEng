# AppEng — App học từ vựng tiếng Anh (Flutter)

App mobile giúp học từ vựng tiếng Anh hằng ngày theo phương pháp lặp lại ngắt quãng (kiểu Anki/Quizlet):
mỗi người tự xây kho từ của mình, app nhắc ôn đúng lúc sắp quên, kèm tra từ điển, kiểm tra ngữ pháp và bài tập thực hành.

- Backend: [AppEngApi](https://github.com/tuananh99a7v/AppEngApi) (.NET 10 + PostgreSQL) — xem README bên đó cho API, cấu hình và deploy.
- Đối tượng: vài người dùng được mời (đăng ký bằng mã mời), không public.
- Ngôn ngữ giao diện: tiếng Việt / English. Giao diện sáng / tối / theo hệ thống.

> Quyết định đã chốt, lịch sử, cài môi trường trên máy mới và các bẫy đã gặp: [docs/project-notes.md](docs/project-notes.md).

## Tính năng

| Tab | Nội dung |
|---|---|
| **Trang chủ** | Số từ cần ôn / từ mới / đã ôn hôm nay, streak, nút bắt đầu ôn theo 4 kiểu |
| **Từ vựng** | Danh sách từ (tìm không dấu, lọc theo tag / mức độ nhớ / ngày thêm, cuộn vô hạn); thêm / sửa / xoá từ với nghĩa, IPA, loại từ, nhiều câu ví dụ, tag, ghi chú; nút **tự điền từ từ điển**; học lại từ đầu |
| **Luyện tập** | **Tra từ** (IPA, phát âm, nghĩa tiếng Việt gợi ý, định nghĩa Anh–Anh kèm bản dịch, từ đồng nghĩa, lưu nhanh vào kho); **kiểm tra ngữ pháp** (tô lỗi theo loại, chạm gợi ý để sửa, dịch lời giải thích); bài tập **điền từ**, **đặt câu**, **dịch Việt → Anh** tạo từ kho từ của chính người học |
| **Thống kê** | Streak hiện tại / kỷ lục, số từ theo trạng thái, biểu đồ lượt ôn và từ mới 30 ngày |
| **Cài đặt** | Số từ mới / lượt ôn tối đa mỗi ngày, giờ bắt đầu ngày học (lưu trên server), giao diện, ngôn ngữ, đăng xuất |

**Ôn tập** (thuật toán SM-2 chạy ở backend): lật thẻ, trắc nghiệm, gõ lại từ, nghe rồi viết (TTS trên máy).
Mỗi nút chấm hiện luôn khoảng ôn kế tiếp; thẻ "Quên" quay lại trong phiên; mất mạng giữa phiên vẫn ôn tiếp,
kết quả gửi lại với cùng `clientReviewId` nên không bị chấm hai lần.

**Chấm bài tập**: điền từ chấm trên máy (đúng 100, sai 1 ký tự 70, đúng từ gốc sai dạng 50); đặt câu / dịch chấm ở server
(có dùng đúng từ không + lỗi ngữ pháp; bài dịch so độ trùng từ với câu gốc — không đánh giá nghĩa). App ghi chú rõ các giới hạn này cho người dùng.
Ô trả lời tắt tự sửa / gợi ý của bàn phím để bàn phím không "làm bài hộ".

## Tech stack

- **Flutter** 3.38 / Dart 3.10
- **State**: `flutter_bloc` (Bloc/Cubit), `bloc_concurrency`, `equatable`
- **Network**: `dio` + `AuthInterceptor` (Bearer JWT, tự refresh khi 401 — nhiều request lỗi cùng lúc chỉ refresh một lần)
- **DI**: `get_it` · **Routing**: `go_router` (redirect theo trạng thái đăng nhập, `StatefulShellRoute` 5 tab)
- **Storage**: `flutter_secure_storage` (token), `shared_preferences` (giao diện, ngôn ngữ)
- **Khác**: `flutter_tts` (phát âm), `fl_chart` (biểu đồ), `uuid` (id idempotent cho lượt ôn)
- **i18n**: ARB vi/en (`lib/l10n/arb`) · **Test**: `bloc_test`, `mocktail`

## Kiến trúc

Clean Architecture tổ chức theo feature:

```
lib/
├── main_dev.dart / main_staging.dart / main_prod.dart   # entrypoint theo môi trường
├── bootstrap.dart              # init, xử lý lỗi toàn cục, BlocObserver, DI → runApp
├── app/app.dart                # MaterialApp.router, theme sáng/tối, locale
├── l10n/arb/                   # app_vi.arb, app_en.arb (sinh code vào l10n/gen/)
├── core/
│   ├── config/env.dart         # baseUrl theo môi trường
│   ├── di/injection.dart       # đăng ký dependency
│   ├── error/                  # Exception (data) & Failure (domain)
│   ├── extensions/             # context.l10n, context.colors, context.semantic, failure.localizedMessage
│   ├── network/                # DioClient, AuthInterceptor, guard(), ApiEndpoints
│   ├── router/                 # GoRouter, AppRoutes, MainShell (5 tab)
│   ├── storage/                # TokenStorage, LocalStorage
│   ├── theme/                  # AppTheme, AppSemanticColors (màu đúng/sai/streak cho sáng & tối)
│   ├── tts/                    # TtsService
│   └── utils/ widgets/         # Result<T>, PagedList, logger, view loading/lỗi/rỗng
└── features/
    ├── auth/        # đăng nhập, đăng ký (mã mời), phiên, quyền (Permissions, PermissionGate)
    ├── home/        # trang chủ
    ├── words/       # kho từ
    ├── review/      # phiên ôn tập + AnswerGrader
    ├── practice/    # tra từ, ngữ pháp, bài tập
    ├── stats/       # thống kê
    └── settings/    # cài đặt app + cài đặt học tập
```

Mỗi feature: `domain` (entity, repository interface, use case — Dart thuần) → `data` (gọi API, map JSON) → `presentation` (Cubit/Bloc, page, widget).

```
UI ─▶ Cubit/Bloc ─▶ Repository (interface) ─▶ RepositoryImpl ─▶ Dio ─▶ AppEngApi
 ◀── State ◀── Result<T> (Ok | Err(Failure)) ◀── guard(): DioException → Failure
```

- Repository luôn trả `Result<T>`, không ném exception lên UI. Lỗi backend dạng ProblemDetails được hiển thị nguyên thông điệp.
- Refresh token thất bại → `SessionEvents.onExpired` → `AuthBloc` về `unauthenticated` → router chuyển về `/login`.
- Phân quyền theo permission do backend trả trong `/api/Auth/me`; Administrator thấy mọi chức năng.

## Chạy project

Yêu cầu: Flutter 3.38+, Android SDK / Xcode, backend AppEngApi đang chạy (mặc định cổng 5190).
Máy Windows mới: xem lưu ý JDK 21 và đường dẫn Android SDK trong [docs/project-notes.md](docs/project-notes.md#4-cài-môi-trường-trên-máy-mới-windows).

```bash
flutter pub get

# dev: tự trỏ tới backend trên máy (Android emulator: http://10.0.2.2:5190, iOS simulator: http://localhost:5190)
flutter run -t lib/main_dev.dart

# điện thoại thật cùng mạng LAN với máy chạy backend
flutter run -t lib/main_dev.dart --dart-define=API_BASE_URL=http://192.168.1.10:5190

# staging / prod: bắt buộc truyền địa chỉ API (HTTPS)
flutter build apk -t lib/main_prod.dart --release --dart-define=API_BASE_URL=https://api.example.com

flutter analyze
flutter test
```

Tài khoản dev (backend seed sẵn ở môi trường Development): `administrator@localhost` / `Administrator1!`.
Đăng ký tài khoản mới cần mã mời (`Registration:InviteCode` cấu hình ở backend).

HTTP không mã hoá (cleartext) chỉ được bật cho bản debug Android; iOS chỉ cho phép mạng nội bộ (`NSAllowsLocalNetworking`).

## Kiểm thử

- `flutter analyze` sạch, **65** test: AnswerGrader, ReviewSessionCubit (Quên quay lại phiên, retry cùng `clientReviewId`),
  WordsListCubit (bỏ kết quả tìm kiếm cũ), AuthInterceptor, AuthRepository, SettingsCubit (lưu/khôi phục giao diện),
  độ tương phản màu (WCAG ≥ 3:1), PracticeSessionCubit, LookupCubit (bỏ kết quả tra cũ), parse dữ liệu tra từ / bài tập.
- Đã chạy thật trên emulator Android (Pixel 8, API 36) toàn bộ các luồng chính.

## Thêm một feature mới

1. Tạo `lib/features/<feature>/{data,domain,presentation}`.
2. **domain**: entity → repository interface (→ use case nếu có logic).
3. **data**: `RepositoryImpl` gọi API, bọc bằng `guard(() async => ...)`; thêm endpoint vào `core/network/api_endpoints.dart`.
4. **presentation**: Cubit/Bloc + page; lấy cubit từ `getIt` trong `BlocProvider(create: ...)`.
5. Đăng ký trong `core/di/injection.dart`, thêm route vào `core/router/app_routes.dart` + `app_router.dart`.
6. Thêm chuỗi vào cả `app_vi.arb` và `app_en.arb`.
7. Viết test trong `test/features/<feature>/`.

## Việc còn mở

- Nhắc ôn hằng ngày (local notification), xuất / nhập CSV, học offline, thẻ chiều Việt → Anh, thuật toán FSRS.
- Phát file audio phát âm từ từ điển (hiện dùng TTS của máy).
- Đổi tên hiển thị app (đang là "App Core") và application id.

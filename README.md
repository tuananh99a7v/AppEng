# App Core – Flutter Clean Architecture + BLoC

Core project dùng làm nền cho các app mobile. Kiến trúc tham khảo từ các repo nhiều sao trên GitHub:

| Repo | Áp dụng |
|---|---|
| [felangel/bloc](https://github.com/felangel/bloc) | State management, `bloc_test`, `bloc_concurrency`, pattern infinite list |
| [VeryGoodOpenSource/very_good_cli](https://github.com/VeryGoodOpenSource/very_good_cli) (template very_good_core) | Flavors dev/staging/prod, `bootstrap()`, `BlocObserver`, xử lý lỗi toàn cục |
| [ResoCoder/flutter-tdd-clean-architecture-course](https://github.com/ResoCoder/flutter-tdd-clean-architecture-course) | Tách `data / domain / presentation`, `UseCase`, `Failure` |
| [guilherme-v/flutter-clean-architecture-example](https://github.com/guilherme-v/flutter-clean-architecture-example) | Tổ chức theo feature (feature-first) |

## Tech stack

- **State**: `flutter_bloc`, `bloc_concurrency`, `equatable`
- **Network**: `dio` + `AuthInterceptor` (gắn token, tự refresh khi 401), `pretty_dio_logger`
- **DI**: `get_it`
- **Routing**: `go_router` (auth redirect, `StatefulShellRoute` cho bottom nav)
- **Storage**: `flutter_secure_storage` (token), `shared_preferences` (settings)
- **i18n**: `flutter_localizations` + ARB (vi, en)
- **Test**: `bloc_test`, `mocktail`

## Cấu trúc thư mục

```
lib/
├── main.dart / main_dev.dart / main_staging.dart / main_prod.dart   # entrypoint theo flavor
├── bootstrap.dart              # init binding, error handler, BlocObserver, DI → runApp
├── app/app.dart                # MaterialApp.router, theme, locale
├── l10n/arb/                   # app_en.arb, app_vi.arb (gen ra l10n/gen/)
├── core/
│   ├── bloc/                   # AppBlocObserver
│   ├── config/env.dart         # cấu hình theo môi trường (baseUrl, log...)
│   ├── di/injection.dart       # đăng ký dependency
│   ├── error/                  # Exception (data) & Failure (domain)
│   ├── extensions/             # context.l10n, context.colors, failure.localizedMessage
│   ├── network/                # DioClient, AuthInterceptor, guard(), endpoints
│   ├── router/                 # GoRouter, routes, MainShell
│   ├── storage/                # TokenStorage, LocalStorage
│   ├── theme/                  # AppTheme, AppColors, AppSpacing
│   ├── usecase/                # UseCase<T, Params>
│   ├── utils/                  # Result<T> (Ok/Err), Paginated<T>, AppLogger
│   └── widgets/                # Loading / Error / Empty view
└── features/
    ├── auth/                   # login, splash, AuthBloc (phiên đăng nhập)
    │   ├── data/               # datasources, models, repositories (impl)
    │   ├── domain/             # entities, repositories (interface), usecases
    │   └── presentation/       # bloc/cubit, pages, widgets
    ├── home/                   # màn hình chính (placeholder)
    └── settings/               # theme, ngôn ngữ, logout
```

### Luồng dữ liệu

```
UI ──event──▶ Bloc/Cubit ──▶ UseCase ──▶ Repository (interface, domain)
                                              │
                                   RepositoryImpl (data) ──▶ RemoteDataSource ──▶ Dio
                                              │
             ◀── State ◀── Result<T> (Ok | Err(Failure)) ◀── guard() map Exception → Failure
```

- Tầng **domain** thuần Dart, không import Flutter/Dio.
- Repository luôn trả về `Result<T>`, không ném exception lên UI.
- `guard()` (`core/network/network_guard.dart`) map `DioException` → `NetworkFailure`, `UnauthorizedFailure`, `ServerFailure`...
- Khi refresh token thất bại, `AuthInterceptor` phát `SessionEvents.onExpired` → `AuthBloc` chuyển `unauthenticated` → router tự redirect về `/login`.

## Chạy project

```bash
flutter pub get
flutter gen-l10n            # (tự chạy khi build vì đã bật `generate: true`)

flutter run                               # dev (mặc định)
flutter run -t lib/main_staging.dart      # staging
flutter run -t lib/main_prod.dart --release

flutter analyze
flutter test
```

Demo dùng API công khai [dummyjson.com](https://dummyjson.com) — tài khoản test: `emilys` / `emilyspass` (đã điền sẵn ở màn login).

## Thêm một feature mới

1. Tạo `lib/features/<feature>/{data,domain,presentation}`.
2. **domain**: entity → repository interface → use case (implement `UseCase<T, Params>`).
3. **data**: model (`fromJson`, `toEntity()`) → remote data source → `RepositoryImpl` bọc lời gọi bằng `guard(() async => ...)`.
4. **presentation**: Bloc/Cubit + page. Bloc màn hình lấy từ `getIt` qua `BlocProvider(create: ...)`.
5. Đăng ký vào `core/di/injection.dart` (hàm `_register<Feature>()`).
6. Thêm route vào `core/router/app_routes.dart` & `app_router.dart`.
7. Thêm chuỗi vào `app_en.arb` & `app_vi.arb`.
8. Viết test bloc với `bloc_test` + `mocktail` trong `test/features/<feature>/`.

> Feature đơn giản chỉ đọc/ghi local (như `settings`) có thể bỏ qua tầng domain/data.

## Hướng mở rộng

- Native flavors (Android `productFlavors`, iOS schemes) để có bundle id/app icon riêng cho từng môi trường.
- `freezed` + `json_serializable` nếu model nhiều, `injectable` nếu DI lớn.
- Crashlytics/Sentry trong `bootstrap.dart` (đã có chỗ `TODO`).
- Cache offline (Hive/Isar/Drift) qua một `LocalDataSource` trong từng feature.
- CI: `flutter analyze` + `flutter test --coverage` trên GitHub Actions.

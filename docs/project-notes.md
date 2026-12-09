# Ghi chú dự án AppEng — quyết định, lịch sử, môi trường

Tài liệu "trí nhớ" của dự án: những gì đã chốt với chủ dự án, vì sao, các bẫy môi trường đã gặp và việc còn lại.
README mô tả *hệ thống là gì*; file này ghi *vì sao nó như vậy*. Phía backend có file tương ứng:
[AppEngApi/docs/project-notes.md](https://github.com/tuananh99a7v/AppEngApi/blob/main/docs/project-notes.md).

## 1. Sản phẩm — các quyết định của chủ dự án

| Chủ đề | Quyết định | Ngày |
|---|---|---|
| Mục đích | App **học tiếng Anh**, trọng tâm từ vựng học hằng ngày (kiểu Anki/Quizlet). Bỏ toàn bộ demo bán hàng (products) ban đầu — không gợi ý lại tính năng kiểu shop | 2026-12-09 |
| Người dùng | Vài người được mời, không public ⇒ đăng ký bằng **mã mời** | 2026-12-09 |
| Kho từ | **Mỗi người tự thêm từ riêng**, không có kho dùng chung; admin cũng chỉ thấy từ của mình | 2026-12-09 |
| Hạ tầng | Dev chạy local; production trên **VPS Windows Server có sẵn** (IIS + PostgreSQL native, không Docker) | 2026-12-09 |
| Nhịp làm | 1–2 giờ/ngày, MVP 4 tuần | 2026-12-09 |
| Ôn tập | Mặc định được chọn khi chủ dự án nói "triển khai hết đi": **SM-2** (biến thể Anki, chưa FSRS), chỉ chiều Anh → Việt, ngày học bắt đầu **04:00** giờ Việt Nam | 2026-12-09 |
| Backend | .NET 10 + PostgreSQL, template Clean Architecture của Jason Taylor ("project mẫu ngon, đảm bảo Clean Architecture"); **chỉ dùng thư viện miễn phí** ⇒ Mediator + Mapperly thay MediatR/AutoMapper (đã chuyển license thương mại) | 2026-12-09 |
| Auth | JWT **Bearer**; phân quyền **Role → Permission**; **Administrator là quyền cao nhất, vượt qua mọi role/permission** | 2026-12-09 |
| Giao diện | Sáng / tối / theo hệ thống (có từ bản core; 2026-12-10 sửa màu cho chế độ tối) | 2026-12-10 |
| Tra từ / dịch / ngữ pháp | **"Free + Google"**: Free Dictionary + LanguageTool (miễn phí) + Google Cloud Translation. Yêu cầu bắt buộc: **thay được nhà cung cấp sau này mà không ảnh hưởng chức năng** ⇒ interface ở backend, chọn qua cấu hình. Không chọn AI vì chi phí | 2026-12-10 |
| Bài tập | Làm cả 4: tra từ + lưu nhanh, kiểm tra ngữ pháp, bài tập từ kho từ (điền từ, đặt câu), dịch Việt → Anh | 2026-12-10 |
| Repo | 2 repo GitHub: `tuananh99a7v/AppEng` (app), `tuananh99a7v/AppEngApi` (backend, private) | 2026-12-10 |

**Hạn chế đã báo và chủ dự án chấp nhận:** LanguageTool (theo luật) bỏ sót lỗi chia động từ theo danh từ chủ ngữ
("My mother are...") và thiếu mạo từ; bài dịch chấm theo độ trùng từ với câu gốc, không theo nghĩa. App có dòng ghi chú cho người dùng.
Hướng nâng cấp: thêm bộ chấm dùng AI ở backend (không phải sửa app).

## 2. Quyết định kỹ thuật phía app

- Clean Architecture theo feature + BLoC/Cubit; tham khảo felangel/bloc, very_good_core, ResoCoder TDD clean architecture.
- **Không dùng codegen** (không freezed / json_serializable / injectable): `Result<T>` tự viết (`Ok`/`Err`), `get_it` đăng ký tay.
- Flavor chỉ ở tầng Dart (`main_dev/staging/prod.dart`), chưa có native flavor. Application id `vn.pmr.app_core`, tên hiển thị vẫn "App Core" (chưa đổi).
- Permission phía app (`lib/features/auth/domain/entities/permissions.dart`) **phải khớp** `Domain/Constants/Permissions.cs` ở backend.
- `AuthInterceptor` là `QueuedInterceptor`: nhiều request 401 cùng lúc chỉ refresh một lần; lỗi mạng khi refresh thì giữ phiên (không đăng xuất).
- Ôn tập idempotent: mỗi lượt có `clientReviewId` (uuid), gửi lại không bị chấm hai lần.
- Màu ngữ nghĩa (đúng/sai/cảnh báo/streak) lấy từ `context.semantic` (ThemeExtension có bộ riêng cho sáng & tối) — không dùng `Colors.green.shade700`... cứng.
- Ô trả lời bài tập / ôn gõ từ: `autocorrect: false`, `enableSuggestions: false` (bài điền từ dùng `visiblePassword`) — bàn phím Android từng tự sửa "resilent" → "resilient", tức là làm bài hộ.
- Chuỗi giao diện luôn thêm vào cả `app_vi.arb` và `app_en.arb`.

## 3. Lịch sử

| Ngày | Việc |
|---|---|
| 2026-11-30 | Tạo core Flutter Clean Architecture + BLoC (demo dummyjson) |
| 2026-12-09 | Xoá demo products; tạo backend AppEngApi; JWT + RBAC; nối app với backend; lập plan và làm **MVP học từ vựng** (kho từ, ôn 4 kiểu, thống kê, cài đặt, đăng ký bằng mã mời, script deploy Windows) |
| 2026-12-10 | Sửa màu chế độ tối; thêm **tab Luyện tập** (tra từ, ngữ pháp, 3 kiểu bài tập, tự điền khi thêm từ); review code, sửa 8 lỗi; viết lại README; đẩy 2 repo lên GitHub |

## 4. Cài môi trường trên máy mới (Windows)

1. **Flutter 3.38+**, Android Studio (để lấy SDK manager / emulator), VS Code + extension Dart/Flutter.
2. **Android SDK đặt ở đường dẫn không có dấu cách**, ví dụ `C:\Android\Sdk` (set `ANDROID_HOME`, thêm `platform-tools` và `emulator` vào PATH).
   Tên user Windows có dấu cách (ví dụ `C:\Users\Tuan Anh`) làm `flutter doctor` / NDK từ chối SDK nằm trong `%LOCALAPPDATA%`.
3. **JDK 21** cho Flutter: `flutter config --jdk-dir "C:\Program Files\Microsoft\jdk-21.x.x-hotspot"`.
   JDK 25 đi kèm Android Studio mới **không chạy** với Gradle 8.14 của project (cần Gradle ≥ 9.1 mới bỏ được JDK 21).
4. Đổi vị trí SDK / JDK xong mà build lỗi `package android.content does not exist`: chạy `android\gradlew --stop`, tắt Kotlin daemon, rồi `flutter clean`.
5. Emulator đã dùng: AVD `Pixel_8_API_36` (Android 36, google_apis x86_64).
6. Visual Studio thiếu workload C++ ⇒ `flutter doctor` báo [!] cho Windows desktop — bỏ qua được (chỉ build Android/iOS).
7. Backend: làm theo README của AppEngApi (cần .NET 10, PostgreSQL 18, user-secrets). Dữ liệu dev không nằm trong Git —
   chuyển máy thì dùng `deploy/windows/backup-db.ps1` / `restore-db.ps1` của backend.

## 5. Kiểm thử thủ công trên emulator — mẹo

- Chạy backend trước (`dotnet run --launch-profile http` trong `AppEngApi/src/Web`), rồi `flutter build apk --debug -t lib/main_dev.dart` + `adb install -r`.
- `uiautomator dump` bị treo với app Flutter ⇒ chụp màn hình bằng `adb exec-out screencap -p > file.png`
  (trong Git Bash chạy qua `cmd //c "..."` để không hỏng file PNG), thao tác bằng `adb shell input tap x y` theo toạ độ ảnh 1080×2400.
- `adb shell input text "a%sb"` (`%s` = dấu cách); không gõ được tiếng Việt có dấu qua adb.
- Đổi chế độ tối của máy: `adb shell cmd uimode night yes|no`.
- Cẩn thận phím Back: khi bàn phím đã ẩn, Back sẽ thoát app và các lệnh `tap` tiếp theo rơi vào app khác.

## 6. Việc còn lại / gợi ý tiếp theo

- **Chủ dự án tự làm:** tạo Google Cloud Translation API key (giới hạn theo API + IP VPS) và deploy lên VPS theo `AppEngApi/deploy/windows/README.md`.
- Nhắc ôn hằng ngày (local notification), xuất / nhập CSV, học offline, thẻ chiều Việt → Anh, FSRS.
- Phát audio phát âm từ từ điển (hiện dùng TTS của máy; `audioUrl` đã lưu). TTS chưa nghe thử trên máy thật.
- Đổi tên app / application id, native flavors, CI (analyze + test), Crashlytics/Sentry.
- Bộ chấm ngữ pháp / bài dịch bằng AI nếu chủ dự án chấp nhận chi phí.

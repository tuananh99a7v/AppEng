// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'App Core';

  @override
  String get login => 'Đăng nhập';

  @override
  String get logout => 'Đăng xuất';

  @override
  String get email => 'Email';

  @override
  String get invalidEmail => 'Email không hợp lệ';

  @override
  String get password => 'Mật khẩu';

  @override
  String get fieldRequired => 'Không được để trống';

  @override
  String get home => 'Trang chủ';

  @override
  String get settings => 'Cài đặt';

  @override
  String get theme => 'Giao diện';

  @override
  String get themeSystem => 'Hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get retry => 'Thử lại';

  @override
  String get empty => 'Không có dữ liệu';

  @override
  String get errorNetwork => 'Không có kết nối mạng';

  @override
  String get errorUnknown => 'Đã có lỗi xảy ra';

  @override
  String get errorUnauthorized => 'Phiên đăng nhập hết hạn, vui lòng đăng nhập lại';

  @override
  String get errorInvalidCredentials => 'Sai email hoặc mật khẩu';

  @override
  String get errorForbidden => 'Bạn không có quyền thực hiện thao tác này';

  @override
  String hello(String name) {
    return 'Xin chào, $name';
  }

  @override
  String get words => 'Từ vựng';

  @override
  String get stats => 'Thống kê';

  @override
  String get all => 'Tất cả';

  @override
  String get tags => 'Tag';

  @override
  String get allTags => 'Tất cả tag';

  @override
  String get addWord => 'Thêm từ';

  @override
  String get editWord => 'Sửa từ';

  @override
  String get term => 'Từ (tiếng Anh)';

  @override
  String get meaning => 'Nghĩa tiếng Việt';

  @override
  String get ipa => 'Phiên âm (IPA)';

  @override
  String get partOfSpeech => 'Loại từ';

  @override
  String get notSpecified => 'Không rõ';

  @override
  String get examples => 'Câu ví dụ';

  @override
  String get exampleSentence => 'Câu ví dụ (tiếng Anh)';

  @override
  String get exampleTranslation => 'Dịch nghĩa';

  @override
  String get addExample => 'Thêm câu ví dụ';

  @override
  String get note => 'Ghi chú';

  @override
  String get addTagHint => 'Gõ tag rồi nhấn Enter';

  @override
  String get pronounce => 'Phát âm';

  @override
  String get save => 'Lưu';

  @override
  String get delete => 'Xoá';

  @override
  String get cancel => 'Huỷ';

  @override
  String deleteWordConfirm(String term) {
    return 'Xoá từ \"$term\"? Lịch sử ôn của từ này cũng bị xoá.';
  }

  @override
  String get resetProgress => 'Học lại từ đầu';

  @override
  String get wordSaved => 'Đã lưu';

  @override
  String get wordDeleted => 'Đã xoá';

  @override
  String nextReviewOn(String date) {
    return 'Ôn lần tới: $date';
  }

  @override
  String get searchWords => 'Tìm từ hoặc nghĩa (không cần dấu)';

  @override
  String get statusNew => 'Mới';

  @override
  String get statusLearning => 'Đang học';

  @override
  String get statusReview => 'Đang ôn';

  @override
  String get statusMature => 'Đã thuộc';

  @override
  String get noWords => 'Chưa có từ nào. Nhấn + để thêm từ đầu tiên.';

  @override
  String get noResults => 'Không tìm thấy từ phù hợp.';

  @override
  String get modeFlashcard => 'Lật thẻ';

  @override
  String get modeChoice => 'Trắc nghiệm';

  @override
  String get modeTyping => 'Gõ lại từ';

  @override
  String get modeDictation => 'Nghe rồi viết';

  @override
  String get showAnswer => 'Hiện đáp án';

  @override
  String get rateAgain => 'Quên';

  @override
  String get rateHard => 'Khó';

  @override
  String get rateGood => 'Được';

  @override
  String get rateEasy => 'Dễ';

  @override
  String get continueLabel => 'Tiếp tục';

  @override
  String get chooseMeaning => 'Chọn nghĩa đúng';

  @override
  String get typeTheWord => 'Gõ từ tiếng Anh có nghĩa';

  @override
  String get listenAndType => 'Nghe rồi gõ lại từ';

  @override
  String get listenSlowly => 'Nghe chậm';

  @override
  String get yourAnswer => 'Câu trả lời của bạn';

  @override
  String get check => 'Kiểm tra';

  @override
  String get answerCorrect => 'Chính xác!';

  @override
  String get answerAlmost => 'Gần đúng — xem lại chính tả';

  @override
  String get answerWrong => 'Chưa đúng';

  @override
  String sessionProgress(int done, int left) {
    return 'Đã ôn $done · Còn $left';
  }

  @override
  String unsavedReviews(int count) {
    return '$count kết quả chưa lưu được (mất mạng)';
  }

  @override
  String get sessionDone => 'Hoàn thành phiên ôn';

  @override
  String get allDoneToday => 'Hôm nay bạn đã ôn xong!';

  @override
  String reviewedCards(int count) {
    return 'Đã ôn $count thẻ';
  }

  @override
  String accuracy(int percent) {
    return 'Tỉ lệ nhớ $percent%';
  }

  @override
  String get backHome => 'Quay lại';

  @override
  String intervalMinutes(int n) {
    return '$n phút';
  }

  @override
  String intervalHours(int n) {
    return '$n giờ';
  }

  @override
  String intervalDays(int n) {
    return '$n ngày';
  }

  @override
  String intervalMonths(String n) {
    return '$n tháng';
  }

  @override
  String intervalYears(String n) {
    return '$n năm';
  }

  @override
  String get today => 'Hôm nay';

  @override
  String get dueToday => 'Cần ôn';

  @override
  String get newToday => 'Từ mới';

  @override
  String get reviewedToday => 'Đã ôn';

  @override
  String get startReview => 'Bắt đầu ôn';

  @override
  String get noWordsYet => 'Thêm vài từ để bắt đầu học nhé.';

  @override
  String streakDays(int count) {
    return '$count ngày liên tiếp';
  }

  @override
  String get studiedTodayKeepGoing => 'Hôm nay bạn đã học — tiếp tục nhé!';

  @override
  String get notStudiedToday => 'Ôn hôm nay để giữ chuỗi ngày học';

  @override
  String get longestStreak => 'Kỷ lục';

  @override
  String get totalWords => 'Tổng số từ';

  @override
  String get reviewsPerDay => 'Lượt ôn mỗi ngày (30 ngày)';

  @override
  String get wordsAddedPerDay => 'Từ mới thêm mỗi ngày';

  @override
  String totalLabel(int count) {
    return 'Tổng $count';
  }

  @override
  String get learning => 'Học tập';

  @override
  String get newCardsPerDay => 'Từ mới mỗi ngày';

  @override
  String get maxReviewsPerDay => 'Lượt ôn tối đa mỗi ngày';

  @override
  String get dayStartHour => 'Ngày học bắt đầu lúc';

  @override
  String get dayStartHourHint => 'Ôn trước giờ này vẫn tính cho hôm trước';

  @override
  String get register => 'Đăng ký';

  @override
  String get noAccount => 'Chưa có tài khoản? Đăng ký';

  @override
  String get haveAccount => 'Đã có tài khoản? Đăng nhập';

  @override
  String get confirmPassword => 'Nhập lại mật khẩu';

  @override
  String get passwordMismatch => 'Mật khẩu không khớp';

  @override
  String get passwordTooShort => 'Tối thiểu 8 ký tự';

  @override
  String get inviteCode => 'Mã mời';

  @override
  String get practice => 'Luyện tập';

  @override
  String get toolsSection => 'Công cụ';

  @override
  String get exercises => 'Bài tập';

  @override
  String get lookupTitle => 'Tra từ';

  @override
  String get lookupDesc => 'Nghĩa, phiên âm, ví dụ — lưu nhanh vào kho';

  @override
  String get lookupHint => 'Nhập từ hoặc cụm từ tiếng Anh';

  @override
  String get lookupNotFound => 'Không có trong từ điển — nghĩa bên dưới là dịch máy.';

  @override
  String get lookupNoTranslation => 'Tạm thời chưa dịch được nghĩa tiếng Việt.';

  @override
  String get suggestedMeaning => 'Nghĩa gợi ý';

  @override
  String get definitions => 'Định nghĩa';

  @override
  String get synonyms => 'Từ đồng nghĩa';

  @override
  String get saveToWords => 'Lưu vào kho từ';

  @override
  String get alreadyInWords => 'Đã có trong kho từ';

  @override
  String get openWord => 'Mở';

  @override
  String get autofill => 'Tự điền từ từ điển';

  @override
  String get autofillDone => 'Đã điền từ từ điển — xem lại trước khi lưu';

  @override
  String get grammarTitle => 'Kiểm tra ngữ pháp';

  @override
  String get grammarDesc => 'Tìm lỗi và gợi ý cách sửa';

  @override
  String get grammarHint => 'Nhập câu hoặc đoạn văn tiếng Anh';

  @override
  String get noIssues => 'Không phát hiện lỗi nào';

  @override
  String issuesFound(int count) {
    return 'Phát hiện $count lỗi';
  }

  @override
  String get issueGrammar => 'Ngữ pháp';

  @override
  String get issueSpelling => 'Chính tả';

  @override
  String get issuePunctuation => 'Dấu câu';

  @override
  String get issueStyle => 'Văn phong';

  @override
  String get tapToApply => 'Chạm vào gợi ý để sửa';

  @override
  String get translateMessage => 'Dịch';

  @override
  String get exerciseCloze => 'Điền từ';

  @override
  String get exerciseClozeDesc => 'Điền từ còn thiếu vào câu ví dụ';

  @override
  String get exerciseSentence => 'Đặt câu';

  @override
  String get exerciseSentenceDesc => 'Đặt câu với từ đã học, có kiểm tra ngữ pháp';

  @override
  String get exerciseTranslation => 'Dịch Việt → Anh';

  @override
  String get exerciseTranslationDesc => 'Dịch câu tiếng Việt, so với câu gốc';

  @override
  String get practiceEmptyCloze =>
      'Chưa có câu ví dụ nào chứa từ để tạo bài điền từ. Hãy thêm câu ví dụ cho các từ trong kho.';

  @override
  String get practiceEmptySentence => 'Kho từ đang trống. Thêm từ để luyện tập nhé.';

  @override
  String get practiceEmptyTranslation =>
      'Chưa có câu ví dụ (từ 3 từ trở lên) để tạo bài dịch. Hãy thêm câu ví dụ cho các từ trong kho.';

  @override
  String get typeMissingWord => 'Gõ từ còn thiếu';

  @override
  String writeSentenceWith(String term) {
    return 'Đặt một câu tiếng Anh có dùng “$term”';
  }

  @override
  String get translateToEnglish => 'Dịch sang tiếng Anh';

  @override
  String hintMeaning(String meaning) {
    return 'Gợi ý: $meaning';
  }

  @override
  String useWordHint(String term) {
    return 'Nên dùng từ: $term';
  }

  @override
  String get skip => 'Bỏ qua';

  @override
  String get next => 'Tiếp';

  @override
  String get seeResults => 'Xem kết quả';

  @override
  String scorePoints(int score) {
    return '$score điểm';
  }

  @override
  String missingWord(String term) {
    return 'Câu chưa dùng từ “$term”';
  }

  @override
  String usedForm(String form) {
    return 'Đã dùng: $form';
  }

  @override
  String get correctAnswer => 'Đáp án';

  @override
  String get originalSentence => 'Câu gốc';

  @override
  String get exampleFromWords => 'Câu ví dụ trong kho';

  @override
  String get grammarNotChecked => 'Tạm thời chưa kiểm tra được ngữ pháp.';

  @override
  String get similarityNote =>
      'Điểm dựa trên mức trùng từ với câu gốc — câu diễn đạt khác nhưng đúng vẫn có thể bị điểm thấp.';

  @override
  String averageScore(int score) {
    return 'Điểm trung bình: $score';
  }

  @override
  String exercisesCount(int count) {
    return '$count bài';
  }

  @override
  String get newRound => 'Làm lượt mới';

  @override
  String get errorTooManyRequests => 'Bạn thao tác hơi nhanh, thử lại sau ít phút nhé.';

  @override
  String get practiceDone => 'Hoàn thành lượt luyện tập!';

  @override
  String get close => 'Đóng';

  @override
  String get grammarLimitNote =>
      'Kiểm tra tự động có thể bỏ sót lỗi — nhất là chia động từ theo danh từ chủ ngữ và thiếu mạo từ (a/an/the).';
}

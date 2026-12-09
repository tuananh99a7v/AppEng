import '../entities/review.dart';

/// Kết quả chấm câu trả lời gõ tay.
enum AnswerMatch { exact, typo, wrong }

/// Tự chấm mức nhớ cho các kiểu ôn không phải flashcard.
abstract final class AnswerGrader {
  static const quickChoice = Duration(seconds: 8);

  /// Gõ đúng hoàn toàn (bỏ qua hoa thường, khoảng trắng, dấu câu cuối) ⇒ exact;
  /// sai đúng 1 ký tự với từ dài ≥ 4 ⇒ typo; còn lại ⇒ wrong.
  static AnswerMatch matchTyped(String expected, String answer) {
    final a = _normalize(expected);
    final b = _normalize(answer);
    if (b.isEmpty) return AnswerMatch.wrong;
    if (a == b) return AnswerMatch.exact;
    if (a.length >= 4 && _levenshtein(a, b) <= 1) return AnswerMatch.typo;
    return AnswerMatch.wrong;
  }

  static ReviewRating rateTyped(AnswerMatch match) => switch (match) {
    AnswerMatch.exact => ReviewRating.good,
    AnswerMatch.typo => ReviewRating.hard,
    AnswerMatch.wrong => ReviewRating.again,
  };

  /// Trắc nghiệm: sai ⇒ Quên; đúng trong 8 giây ⇒ Được; đúng nhưng chậm ⇒ Khó.
  static ReviewRating rateChoice({required bool correct, required Duration elapsed}) {
    if (!correct) return ReviewRating.again;
    return elapsed <= quickChoice ? ReviewRating.good : ReviewRating.hard;
  }

  static String _normalize(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'[.!?,;:]+$'), '')
      .replaceAll('’', "'");

  static int _levenshtein(String a, String b) {
    var previous = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final current = List<int>.filled(b.length + 1, 0)..[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        current[j] = [
          previous[j] + 1,
          current[j - 1] + 1,
          previous[j - 1] + cost,
        ].reduce((x, y) => x < y ? x : y);
      }
      previous = current;
    }
    return previous[b.length];
  }
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'App Core';

  @override
  String get login => 'Login';

  @override
  String get logout => 'Logout';

  @override
  String get email => 'Email';

  @override
  String get invalidEmail => 'Invalid email address';

  @override
  String get password => 'Password';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get home => 'Home';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get retry => 'Retry';

  @override
  String get empty => 'No data';

  @override
  String get errorNetwork => 'No internet connection';

  @override
  String get errorUnknown => 'Something went wrong';

  @override
  String get errorUnauthorized => 'Session expired, please login again';

  @override
  String get errorInvalidCredentials => 'Incorrect email or password';

  @override
  String get errorForbidden => 'You do not have permission to do this';

  @override
  String hello(String name) {
    return 'Hello, $name';
  }

  @override
  String get words => 'Words';

  @override
  String get stats => 'Stats';

  @override
  String get all => 'All';

  @override
  String get tags => 'Tags';

  @override
  String get allTags => 'All tags';

  @override
  String get addWord => 'Add word';

  @override
  String get editWord => 'Edit word';

  @override
  String get term => 'Word (English)';

  @override
  String get meaning => 'Vietnamese meaning';

  @override
  String get ipa => 'IPA';

  @override
  String get partOfSpeech => 'Part of speech';

  @override
  String get notSpecified => 'Not specified';

  @override
  String get examples => 'Example sentences';

  @override
  String get exampleSentence => 'Example (English)';

  @override
  String get exampleTranslation => 'Translation';

  @override
  String get addExample => 'Add example';

  @override
  String get note => 'Note';

  @override
  String get addTagHint => 'Type a tag and press Enter';

  @override
  String get pronounce => 'Pronounce';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String deleteWordConfirm(String term) {
    return 'Delete \"$term\"? Its review history will be deleted too.';
  }

  @override
  String get resetProgress => 'Learn again from scratch';

  @override
  String get wordSaved => 'Saved';

  @override
  String get wordDeleted => 'Deleted';

  @override
  String nextReviewOn(String date) {
    return 'Next review: $date';
  }

  @override
  String get searchWords => 'Search words or meanings';

  @override
  String get statusNew => 'New';

  @override
  String get statusLearning => 'Learning';

  @override
  String get statusReview => 'Reviewing';

  @override
  String get statusMature => 'Mastered';

  @override
  String get noWords => 'No words yet. Tap + to add your first word.';

  @override
  String get noResults => 'No matching words.';

  @override
  String get modeFlashcard => 'Flashcards';

  @override
  String get modeChoice => 'Multiple choice';

  @override
  String get modeTyping => 'Type the word';

  @override
  String get modeDictation => 'Dictation';

  @override
  String get showAnswer => 'Show answer';

  @override
  String get rateAgain => 'Again';

  @override
  String get rateHard => 'Hard';

  @override
  String get rateGood => 'Good';

  @override
  String get rateEasy => 'Easy';

  @override
  String get continueLabel => 'Continue';

  @override
  String get chooseMeaning => 'Choose the right meaning';

  @override
  String get typeTheWord => 'Type the English word for';

  @override
  String get listenAndType => 'Listen and type the word';

  @override
  String get listenSlowly => 'Listen slowly';

  @override
  String get yourAnswer => 'Your answer';

  @override
  String get check => 'Check';

  @override
  String get answerCorrect => 'Correct!';

  @override
  String get answerAlmost => 'Almost — check the spelling';

  @override
  String get answerWrong => 'Not quite';

  @override
  String sessionProgress(int done, int left) {
    return '$done done · $left left';
  }

  @override
  String unsavedReviews(int count) {
    return '$count results not saved yet (offline)';
  }

  @override
  String get sessionDone => 'Session complete';

  @override
  String get allDoneToday => 'All done for today!';

  @override
  String reviewedCards(int count) {
    return 'Reviewed $count cards';
  }

  @override
  String accuracy(int percent) {
    return 'Accuracy $percent%';
  }

  @override
  String get backHome => 'Back';

  @override
  String intervalMinutes(int n) {
    return '$n min';
  }

  @override
  String intervalHours(int n) {
    return '$n h';
  }

  @override
  String intervalDays(int n) {
    return '$n d';
  }

  @override
  String intervalMonths(String n) {
    return '$n mo';
  }

  @override
  String intervalYears(String n) {
    return '$n y';
  }

  @override
  String get today => 'Today';

  @override
  String get dueToday => 'To review';

  @override
  String get newToday => 'New words';

  @override
  String get reviewedToday => 'Reviewed';

  @override
  String get startReview => 'Start review';

  @override
  String get noWordsYet => 'Add some words to start learning.';

  @override
  String streakDays(int count) {
    return '$count-day streak';
  }

  @override
  String get studiedTodayKeepGoing => 'You studied today — keep it up!';

  @override
  String get notStudiedToday => 'Review today to keep your streak';

  @override
  String get longestStreak => 'Best';

  @override
  String get totalWords => 'Total';

  @override
  String get reviewsPerDay => 'Reviews per day (30 days)';

  @override
  String get wordsAddedPerDay => 'Words added per day';

  @override
  String totalLabel(int count) {
    return 'Total $count';
  }

  @override
  String get learning => 'Learning';

  @override
  String get newCardsPerDay => 'New words per day';

  @override
  String get maxReviewsPerDay => 'Max reviews per day';

  @override
  String get dayStartHour => 'New day starts at';

  @override
  String get dayStartHourHint => 'Reviews before this hour count for the previous day';

  @override
  String get register => 'Sign up';

  @override
  String get noAccount => 'No account? Sign up';

  @override
  String get haveAccount => 'Already have an account? Log in';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get passwordTooShort => 'At least 8 characters';

  @override
  String get inviteCode => 'Invite code';
}

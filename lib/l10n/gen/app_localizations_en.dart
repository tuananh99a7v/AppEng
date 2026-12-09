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

  @override
  String get practice => 'Practice';

  @override
  String get toolsSection => 'Tools';

  @override
  String get exercises => 'Exercises';

  @override
  String get lookupTitle => 'Dictionary';

  @override
  String get lookupDesc => 'Meaning, IPA, examples — save in one tap';

  @override
  String get lookupHint => 'Enter an English word or phrase';

  @override
  String get lookupNotFound =>
      'Not found in the dictionary — the meaning below is a machine translation.';

  @override
  String get lookupNoTranslation => 'Vietnamese meaning is unavailable right now.';

  @override
  String get suggestedMeaning => 'Suggested meaning';

  @override
  String get definitions => 'Definitions';

  @override
  String get synonyms => 'Synonyms';

  @override
  String get saveToWords => 'Save to my words';

  @override
  String get alreadyInWords => 'Already in your words';

  @override
  String get openWord => 'Open';

  @override
  String get autofill => 'Fill from dictionary';

  @override
  String get autofillDone => 'Filled from the dictionary — please review before saving';

  @override
  String get grammarTitle => 'Grammar check';

  @override
  String get grammarDesc => 'Find mistakes and get suggestions';

  @override
  String get grammarHint => 'Type an English sentence or paragraph';

  @override
  String get noIssues => 'No issues found';

  @override
  String issuesFound(int count) {
    return '$count issue(s) found';
  }

  @override
  String get issueGrammar => 'Grammar';

  @override
  String get issueSpelling => 'Spelling';

  @override
  String get issuePunctuation => 'Punctuation';

  @override
  String get issueStyle => 'Style';

  @override
  String get tapToApply => 'Tap a suggestion to apply it';

  @override
  String get translateMessage => 'Translate';

  @override
  String get exerciseCloze => 'Fill in the blank';

  @override
  String get exerciseClozeDesc => 'Complete your example sentences';

  @override
  String get exerciseSentence => 'Make a sentence';

  @override
  String get exerciseSentenceDesc => 'Use a word in your own sentence, grammar-checked';

  @override
  String get exerciseTranslation => 'Translate VI → EN';

  @override
  String get exerciseTranslationDesc =>
      'Translate Vietnamese sentences, compared with the original';

  @override
  String get practiceEmptyCloze =>
      'No example sentence contains its word yet. Add examples to your words to get fill-in-the-blank exercises.';

  @override
  String get practiceEmptySentence => 'Your word list is empty. Add some words to practise.';

  @override
  String get practiceEmptyTranslation =>
      'No example sentences (3+ words) to translate yet. Add examples to your words.';

  @override
  String get typeMissingWord => 'Type the missing word';

  @override
  String writeSentenceWith(String term) {
    return 'Write an English sentence using “$term”';
  }

  @override
  String get translateToEnglish => 'Translate into English';

  @override
  String hintMeaning(String meaning) {
    return 'Hint: $meaning';
  }

  @override
  String useWordHint(String term) {
    return 'Try to use: $term';
  }

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get seeResults => 'See results';

  @override
  String scorePoints(int score) {
    return '$score points';
  }

  @override
  String missingWord(String term) {
    return 'Your sentence doesn\'t use “$term”';
  }

  @override
  String usedForm(String form) {
    return 'Used: $form';
  }

  @override
  String get correctAnswer => 'Answer';

  @override
  String get originalSentence => 'Original sentence';

  @override
  String get exampleFromWords => 'Example from your words';

  @override
  String get grammarNotChecked => 'Grammar couldn\'t be checked right now.';

  @override
  String get similarityNote =>
      'Scored by word overlap with the original — a correct paraphrase may score lower.';

  @override
  String averageScore(int score) {
    return 'Average score: $score';
  }

  @override
  String exercisesCount(int count) {
    return '$count exercises';
  }

  @override
  String get newRound => 'New round';

  @override
  String get errorTooManyRequests => 'Too many requests — please try again in a minute.';

  @override
  String get practiceDone => 'Round complete!';

  @override
  String get close => 'Close';

  @override
  String get grammarLimitNote =>
      'Automatic checking can miss mistakes — especially subject–verb agreement with nouns and missing articles (a/an/the).';
}

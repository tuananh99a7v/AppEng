import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('vi')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'App Core'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get invalidEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get empty;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errorNetwork;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorUnknown;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Session expired, please login again'**
  String get errorUnauthorized;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password'**
  String get errorInvalidCredentials;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do this'**
  String get errorForbidden;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String hello(String name);

  /// No description provided for @words.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get words;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @allTags.
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get allTags;

  /// No description provided for @addWord.
  ///
  /// In en, this message translates to:
  /// **'Add word'**
  String get addWord;

  /// No description provided for @editWord.
  ///
  /// In en, this message translates to:
  /// **'Edit word'**
  String get editWord;

  /// No description provided for @term.
  ///
  /// In en, this message translates to:
  /// **'Word (English)'**
  String get term;

  /// No description provided for @meaning.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese meaning'**
  String get meaning;

  /// No description provided for @ipa.
  ///
  /// In en, this message translates to:
  /// **'IPA'**
  String get ipa;

  /// No description provided for @partOfSpeech.
  ///
  /// In en, this message translates to:
  /// **'Part of speech'**
  String get partOfSpeech;

  /// No description provided for @notSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get notSpecified;

  /// No description provided for @examples.
  ///
  /// In en, this message translates to:
  /// **'Example sentences'**
  String get examples;

  /// No description provided for @exampleSentence.
  ///
  /// In en, this message translates to:
  /// **'Example (English)'**
  String get exampleSentence;

  /// No description provided for @exampleTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get exampleTranslation;

  /// No description provided for @addExample.
  ///
  /// In en, this message translates to:
  /// **'Add example'**
  String get addExample;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @addTagHint.
  ///
  /// In en, this message translates to:
  /// **'Type a tag and press Enter'**
  String get addTagHint;

  /// No description provided for @pronounce.
  ///
  /// In en, this message translates to:
  /// **'Pronounce'**
  String get pronounce;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @deleteWordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{term}\"? Its review history will be deleted too.'**
  String deleteWordConfirm(String term);

  /// No description provided for @resetProgress.
  ///
  /// In en, this message translates to:
  /// **'Learn again from scratch'**
  String get resetProgress;

  /// No description provided for @wordSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get wordSaved;

  /// No description provided for @wordDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get wordDeleted;

  /// No description provided for @nextReviewOn.
  ///
  /// In en, this message translates to:
  /// **'Next review: {date}'**
  String nextReviewOn(String date);

  /// No description provided for @searchWords.
  ///
  /// In en, this message translates to:
  /// **'Search words or meanings'**
  String get searchWords;

  /// No description provided for @statusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get statusNew;

  /// No description provided for @statusLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get statusLearning;

  /// No description provided for @statusReview.
  ///
  /// In en, this message translates to:
  /// **'Reviewing'**
  String get statusReview;

  /// No description provided for @statusMature.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get statusMature;

  /// No description provided for @noWords.
  ///
  /// In en, this message translates to:
  /// **'No words yet. Tap + to add your first word.'**
  String get noWords;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No matching words.'**
  String get noResults;

  /// No description provided for @modeFlashcard.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get modeFlashcard;

  /// No description provided for @modeChoice.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice'**
  String get modeChoice;

  /// No description provided for @modeTyping.
  ///
  /// In en, this message translates to:
  /// **'Type the word'**
  String get modeTyping;

  /// No description provided for @modeDictation.
  ///
  /// In en, this message translates to:
  /// **'Dictation'**
  String get modeDictation;

  /// No description provided for @showAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get showAnswer;

  /// No description provided for @rateAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get rateAgain;

  /// No description provided for @rateHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get rateHard;

  /// No description provided for @rateGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get rateGood;

  /// No description provided for @rateEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get rateEasy;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @chooseMeaning.
  ///
  /// In en, this message translates to:
  /// **'Choose the right meaning'**
  String get chooseMeaning;

  /// No description provided for @typeTheWord.
  ///
  /// In en, this message translates to:
  /// **'Type the English word for'**
  String get typeTheWord;

  /// No description provided for @listenAndType.
  ///
  /// In en, this message translates to:
  /// **'Listen and type the word'**
  String get listenAndType;

  /// No description provided for @listenSlowly.
  ///
  /// In en, this message translates to:
  /// **'Listen slowly'**
  String get listenSlowly;

  /// No description provided for @yourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get yourAnswer;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @answerCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get answerCorrect;

  /// No description provided for @answerAlmost.
  ///
  /// In en, this message translates to:
  /// **'Almost — check the spelling'**
  String get answerAlmost;

  /// No description provided for @answerWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get answerWrong;

  /// No description provided for @sessionProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} done · {left} left'**
  String sessionProgress(int done, int left);

  /// No description provided for @unsavedReviews.
  ///
  /// In en, this message translates to:
  /// **'{count} results not saved yet (offline)'**
  String unsavedReviews(int count);

  /// No description provided for @sessionDone.
  ///
  /// In en, this message translates to:
  /// **'Session complete'**
  String get sessionDone;

  /// No description provided for @allDoneToday.
  ///
  /// In en, this message translates to:
  /// **'All done for today!'**
  String get allDoneToday;

  /// No description provided for @reviewedCards.
  ///
  /// In en, this message translates to:
  /// **'Reviewed {count} cards'**
  String reviewedCards(int count);

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy {percent}%'**
  String accuracy(int percent);

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backHome;

  /// No description provided for @intervalMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String intervalMinutes(int n);

  /// No description provided for @intervalHours.
  ///
  /// In en, this message translates to:
  /// **'{n} h'**
  String intervalHours(int n);

  /// No description provided for @intervalDays.
  ///
  /// In en, this message translates to:
  /// **'{n} d'**
  String intervalDays(int n);

  /// No description provided for @intervalMonths.
  ///
  /// In en, this message translates to:
  /// **'{n} mo'**
  String intervalMonths(String n);

  /// No description provided for @intervalYears.
  ///
  /// In en, this message translates to:
  /// **'{n} y'**
  String intervalYears(String n);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'To review'**
  String get dueToday;

  /// No description provided for @newToday.
  ///
  /// In en, this message translates to:
  /// **'New words'**
  String get newToday;

  /// No description provided for @reviewedToday.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get reviewedToday;

  /// No description provided for @startReview.
  ///
  /// In en, this message translates to:
  /// **'Start review'**
  String get startReview;

  /// No description provided for @noWordsYet.
  ///
  /// In en, this message translates to:
  /// **'Add some words to start learning.'**
  String get noWordsYet;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count}-day streak'**
  String streakDays(int count);

  /// No description provided for @studiedTodayKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'You studied today — keep it up!'**
  String get studiedTodayKeepGoing;

  /// No description provided for @notStudiedToday.
  ///
  /// In en, this message translates to:
  /// **'Review today to keep your streak'**
  String get notStudiedToday;

  /// No description provided for @longestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get longestStreak;

  /// No description provided for @totalWords.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalWords;

  /// No description provided for @reviewsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Reviews per day (30 days)'**
  String get reviewsPerDay;

  /// No description provided for @wordsAddedPerDay.
  ///
  /// In en, this message translates to:
  /// **'Words added per day'**
  String get wordsAddedPerDay;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total {count}'**
  String totalLabel(int count);

  /// No description provided for @learning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get learning;

  /// No description provided for @newCardsPerDay.
  ///
  /// In en, this message translates to:
  /// **'New words per day'**
  String get newCardsPerDay;

  /// No description provided for @maxReviewsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Max reviews per day'**
  String get maxReviewsPerDay;

  /// No description provided for @dayStartHour.
  ///
  /// In en, this message translates to:
  /// **'New day starts at'**
  String get dayStartHour;

  /// No description provided for @dayStartHourHint.
  ///
  /// In en, this message translates to:
  /// **'Reviews before this hour count for the previous day'**
  String get dayStartHourHint;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get register;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'No account? Sign up'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get haveAccount;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordMismatch;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCode;

  /// No description provided for @practice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practice;

  /// No description provided for @toolsSection.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolsSection;

  /// No description provided for @exercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get exercises;

  /// No description provided for @lookupTitle.
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get lookupTitle;

  /// No description provided for @lookupDesc.
  ///
  /// In en, this message translates to:
  /// **'Meaning, IPA, examples — save in one tap'**
  String get lookupDesc;

  /// No description provided for @lookupHint.
  ///
  /// In en, this message translates to:
  /// **'Enter an English word or phrase'**
  String get lookupHint;

  /// No description provided for @lookupNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found in the dictionary — the meaning below is a machine translation.'**
  String get lookupNotFound;

  /// No description provided for @lookupNoTranslation.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese meaning is unavailable right now.'**
  String get lookupNoTranslation;

  /// No description provided for @suggestedMeaning.
  ///
  /// In en, this message translates to:
  /// **'Suggested meaning'**
  String get suggestedMeaning;

  /// No description provided for @definitions.
  ///
  /// In en, this message translates to:
  /// **'Definitions'**
  String get definitions;

  /// No description provided for @synonyms.
  ///
  /// In en, this message translates to:
  /// **'Synonyms'**
  String get synonyms;

  /// No description provided for @saveToWords.
  ///
  /// In en, this message translates to:
  /// **'Save to my words'**
  String get saveToWords;

  /// No description provided for @alreadyInWords.
  ///
  /// In en, this message translates to:
  /// **'Already in your words'**
  String get alreadyInWords;

  /// No description provided for @openWord.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openWord;

  /// No description provided for @autofill.
  ///
  /// In en, this message translates to:
  /// **'Fill from dictionary'**
  String get autofill;

  /// No description provided for @autofillDone.
  ///
  /// In en, this message translates to:
  /// **'Filled from the dictionary — please review before saving'**
  String get autofillDone;

  /// No description provided for @grammarTitle.
  ///
  /// In en, this message translates to:
  /// **'Grammar check'**
  String get grammarTitle;

  /// No description provided for @grammarDesc.
  ///
  /// In en, this message translates to:
  /// **'Find mistakes and get suggestions'**
  String get grammarDesc;

  /// No description provided for @grammarHint.
  ///
  /// In en, this message translates to:
  /// **'Type an English sentence or paragraph'**
  String get grammarHint;

  /// No description provided for @noIssues.
  ///
  /// In en, this message translates to:
  /// **'No issues found'**
  String get noIssues;

  /// No description provided for @issuesFound.
  ///
  /// In en, this message translates to:
  /// **'{count} issue(s) found'**
  String issuesFound(int count);

  /// No description provided for @issueGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get issueGrammar;

  /// No description provided for @issueSpelling.
  ///
  /// In en, this message translates to:
  /// **'Spelling'**
  String get issueSpelling;

  /// No description provided for @issuePunctuation.
  ///
  /// In en, this message translates to:
  /// **'Punctuation'**
  String get issuePunctuation;

  /// No description provided for @issueStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get issueStyle;

  /// No description provided for @tapToApply.
  ///
  /// In en, this message translates to:
  /// **'Tap a suggestion to apply it'**
  String get tapToApply;

  /// No description provided for @translateMessage.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translateMessage;

  /// No description provided for @exerciseCloze.
  ///
  /// In en, this message translates to:
  /// **'Fill in the blank'**
  String get exerciseCloze;

  /// No description provided for @exerciseClozeDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete your example sentences'**
  String get exerciseClozeDesc;

  /// No description provided for @exerciseSentence.
  ///
  /// In en, this message translates to:
  /// **'Make a sentence'**
  String get exerciseSentence;

  /// No description provided for @exerciseSentenceDesc.
  ///
  /// In en, this message translates to:
  /// **'Use a word in your own sentence, grammar-checked'**
  String get exerciseSentenceDesc;

  /// No description provided for @exerciseTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translate VI → EN'**
  String get exerciseTranslation;

  /// No description provided for @exerciseTranslationDesc.
  ///
  /// In en, this message translates to:
  /// **'Translate Vietnamese sentences, compared with the original'**
  String get exerciseTranslationDesc;

  /// No description provided for @practiceEmptyCloze.
  ///
  /// In en, this message translates to:
  /// **'No example sentence contains its word yet. Add examples to your words to get fill-in-the-blank exercises.'**
  String get practiceEmptyCloze;

  /// No description provided for @practiceEmptySentence.
  ///
  /// In en, this message translates to:
  /// **'Your word list is empty. Add some words to practise.'**
  String get practiceEmptySentence;

  /// No description provided for @practiceEmptyTranslation.
  ///
  /// In en, this message translates to:
  /// **'No example sentences (3+ words) to translate yet. Add examples to your words.'**
  String get practiceEmptyTranslation;

  /// No description provided for @typeMissingWord.
  ///
  /// In en, this message translates to:
  /// **'Type the missing word'**
  String get typeMissingWord;

  /// No description provided for @writeSentenceWith.
  ///
  /// In en, this message translates to:
  /// **'Write an English sentence using “{term}”'**
  String writeSentenceWith(String term);

  /// No description provided for @translateToEnglish.
  ///
  /// In en, this message translates to:
  /// **'Translate into English'**
  String get translateToEnglish;

  /// No description provided for @hintMeaning.
  ///
  /// In en, this message translates to:
  /// **'Hint: {meaning}'**
  String hintMeaning(String meaning);

  /// No description provided for @useWordHint.
  ///
  /// In en, this message translates to:
  /// **'Try to use: {term}'**
  String useWordHint(String term);

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @seeResults.
  ///
  /// In en, this message translates to:
  /// **'See results'**
  String get seeResults;

  /// No description provided for @scorePoints.
  ///
  /// In en, this message translates to:
  /// **'{score} points'**
  String scorePoints(int score);

  /// No description provided for @missingWord.
  ///
  /// In en, this message translates to:
  /// **'Your sentence doesn\'t use “{term}”'**
  String missingWord(String term);

  /// No description provided for @usedForm.
  ///
  /// In en, this message translates to:
  /// **'Used: {form}'**
  String usedForm(String form);

  /// No description provided for @correctAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get correctAnswer;

  /// No description provided for @originalSentence.
  ///
  /// In en, this message translates to:
  /// **'Original sentence'**
  String get originalSentence;

  /// No description provided for @exampleFromWords.
  ///
  /// In en, this message translates to:
  /// **'Example from your words'**
  String get exampleFromWords;

  /// No description provided for @grammarNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Grammar couldn\'t be checked right now.'**
  String get grammarNotChecked;

  /// No description provided for @similarityNote.
  ///
  /// In en, this message translates to:
  /// **'Scored by word overlap with the original — a correct paraphrase may score lower.'**
  String get similarityNote;

  /// No description provided for @averageScore.
  ///
  /// In en, this message translates to:
  /// **'Average score: {score}'**
  String averageScore(int score);

  /// No description provided for @exercisesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} exercises'**
  String exercisesCount(int count);

  /// No description provided for @newRound.
  ///
  /// In en, this message translates to:
  /// **'New round'**
  String get newRound;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests — please try again in a minute.'**
  String get errorTooManyRequests;

  /// No description provided for @practiceDone.
  ///
  /// In en, this message translates to:
  /// **'Round complete!'**
  String get practiceDone;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @grammarLimitNote.
  ///
  /// In en, this message translates to:
  /// **'Automatic checking can miss mistakes — especially subject–verb agreement with nouns and missing articles (a/an/the).'**
  String get grammarLimitNote;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

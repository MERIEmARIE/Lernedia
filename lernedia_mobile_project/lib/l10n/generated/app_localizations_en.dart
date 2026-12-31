// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Lernedia';

  @override
  String get welcome => 'Welcome to Lernedia';

  @override
  String get welcomeSubtitle => 'Learn something new every day.';

  @override
  String get login => 'Log in';

  @override
  String get register => 'Create account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full name';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get home => 'Home';

  @override
  String get library => 'Library';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Select your language';

  @override
  String get english => 'English';

  @override
  String get french => 'French';

  @override
  String get arabic => 'Arabic';

  @override
  String get logout => 'Log out';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get search => 'Search';

  @override
  String get articles => 'Articles';

  @override
  String get savedArticles => 'Saved articles';

  @override
  String get readingHistory => 'Reading history';

  @override
  String get topics => 'Topics';

  @override
  String get learningGoal => 'Learning goal';

  @override
  String get occupation => 'Occupation';

  @override
  String get age => 'Age';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get updateProfile => 'Update profile';

  @override
  String get noSavedArticles => 'No saved articles yet.';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Something went wrong.';

  @override
  String get logoutConfirmation => 'Are you sure you want to log out?';

  @override
  String get languageChanged => 'Language updated successfully.';

  @override
  String get personalInformation => 'PERSONAL INFORMATION';

  @override
  String get emailAddress => 'Email address';

  @override
  String get mainLearningGoal => 'Main learning goal';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get dailyLearningReminder => 'DAILY LEARNING REMINDER';

  @override
  String get dailyReminder => 'Daily reminder';

  @override
  String get reminderDescription =>
      'Receive a notification to continue learning.';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get chooseDailyLearningTime => 'Choose your daily learning time';

  @override
  String get account => 'ACCOUNT';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountDescription =>
      'Permanently deletes your account, saved articles and learning progress.';

  @override
  String get deleteAccountConfirmation =>
      'This permanently deletes your account, saved articles, and learning progress.';

  @override
  String get delete => 'Delete';

  @override
  String get reminderSaved => 'Reminder settings saved successfully.';

  @override
  String reminderSaveError(Object error) {
    return 'Could not save reminder settings: $error';
  }

  @override
  String reminderSyncError(Object error) {
    return 'Could not sync reminder settings: $error';
  }

  @override
  String get username => 'Username';

  @override
  String get welcomeEyebrow => 'FOLLOW YOUR CURIOSITY';

  @override
  String get welcomeHeadline => 'A little learning.\nA bigger world.';

  @override
  String get welcomeDescription =>
      'Discover a new idea, make it your own, and\ncarry it into your day.';

  @override
  String get termsIntro => 'By continuing, you agree to our ';

  @override
  String get termsPrivacy => 'Terms & Privacy Policy.';

  @override
  String get loginWelcomeTitle => 'Welcome back';

  @override
  String get loginHeaderTitle => 'Your curiosity\nwas missed.';

  @override
  String get loginHeaderSubtitle => 'Log in to pick up where you left off.';

  @override
  String get loginSavedReads =>
      'Your saved reads and learning streak are waiting.';

  @override
  String get createAccountTitle => 'Create your account';

  @override
  String get registerHeaderTitle => 'Make room for\nnew ideas.';

  @override
  String get registerHeaderSubtitle => 'Your next chapter starts here.';

  @override
  String get enterEmail => 'Enter your email';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get enterFullName => 'Enter full name';

  @override
  String get enterEmailAddress => 'Enter email address';

  @override
  String get enterNewPassword => 'Enter a password';

  @override
  String get enterPhoneNumber => 'Enter phone number';

  @override
  String get phoneSecurityHelper => 'Only used to help secure your account.';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get alreadyLearner => 'Already a learner? ';

  @override
  String get welcomeBackMessage => 'Welcome back!';

  @override
  String get loginFailed => 'Login failed';

  @override
  String get registrationFailed => 'Registration failed';

  @override
  String get strongPassword => 'Strong password';

  @override
  String get weakPassword => 'Weak password';

  @override
  String passwordCharacterCount(int count, String strength) {
    return '$count characters · $strength';
  }

  @override
  String get emailRequired => 'Email is required';

  @override
  String get validEmailRequired => 'Enter a valid email address';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String passwordMinLength(int count) {
    return 'Password must be at least $count characters';
  }

  @override
  String get passwordLowercase => 'Must include a lowercase letter';

  @override
  String get passwordUppercase => 'Must include an uppercase letter';

  @override
  String get passwordDigit => 'Must include a digit';

  @override
  String get passwordSpecial => 'Must include a special character';

  @override
  String get confirmPasswordRequired => 'Please confirm your password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get fullNameRequired => 'Full name is required';

  @override
  String nameMinLength(int count) {
    return 'Name must be at least $count characters';
  }

  @override
  String get nameNoNumbers => 'Name cannot contain numbers';

  @override
  String get nameMustContainLetters => 'Name must contain letters';

  @override
  String get phoneRequired => 'Phone number is required';

  @override
  String get phoneFormatInvalid =>
      'Phone must start with + or 0 and contain only digits';

  @override
  String get phoneInvalid => 'Enter a valid phone number';

  @override
  String phoneDigitLength(int min, int max) {
    return 'Phone must be $min–$max digits';
  }

  @override
  String get yourLearningProfile => 'Your learning profile';

  @override
  String get onboardingStepOne => 'STEP 1 OF 3';

  @override
  String aboutYou(String firstName) {
    return 'A little about you,\n$firstName.';
  }

  @override
  String get friend => 'friend';

  @override
  String get profileIntro =>
      'We\'ll shape your daily discoveries around your life and what you want to learn.';

  @override
  String get selectOccupation => 'Select occupation';

  @override
  String get enterYourAge => 'Enter your age';

  @override
  String get validAgeRequired => 'Please enter an age between 1 and 120.';

  @override
  String get selectGoal => 'Select goal';

  @override
  String get onboardingInfoTitle => 'Small steps. A wider perspective.';

  @override
  String get onboardingInfoBody =>
      'A few thoughtful minutes can open up a whole new way of seeing.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get profileDetailsEditable =>
      'You can change these details in your profile.';

  @override
  String get invalidAge => 'Please enter a valid age.';

  @override
  String get profileSaveError => 'Could not save your profile.';

  @override
  String get occupationProductDesigner => 'Product designer';

  @override
  String get occupationSoftwareEngineer => 'Software Engineer';

  @override
  String get occupationStudent => 'Student';

  @override
  String get occupationTeacher => 'Teacher';

  @override
  String get occupationHealthcare => 'Healthcare';

  @override
  String get occupationOther => 'Other';

  @override
  String get goalBroadenPerspective => 'Broaden my perspective';

  @override
  String get goalAdvanceCareer => 'Advance my career';

  @override
  String get goalNewSkill => 'Learn a new skill';

  @override
  String get goalForFun => 'Just for fun';

  @override
  String get editInterests => 'Edit your interests';

  @override
  String get yourInterests => 'Your interests';

  @override
  String get onboardingStepTwo => 'STEP 2 OF 3';

  @override
  String get topicsHeadline => 'What draws\nyou in?';

  @override
  String get topicsDescription =>
      'Choose the topics you\'re curious about. We\'ll leave a little room for serendipity.';

  @override
  String get topicSelectedSingular => '1 topic selected';

  @override
  String topicSelectedPlural(int count) {
    return '$count topics selected';
  }

  @override
  String get topicLimitReached => 'You can only choose up to 3 topics.';

  @override
  String get topicsLoadError =>
      'Could not load your saved interests. Please check your connection.';

  @override
  String topicsSaveError(String error) {
    return 'Could not save your interests: $error';
  }

  @override
  String get saveTopics => 'Save topics';

  @override
  String continueWithTopics(int count) {
    return 'Continue with $count topics';
  }

  @override
  String get continueWithOneTopic => 'Continue with 1 topic';

  @override
  String get interestsEditable =>
      'Your interests can evolve. Edit them anytime.';

  @override
  String get topicAI => 'AI';

  @override
  String get topicScience => 'Science';

  @override
  String get topicPsychology => 'Psychology';

  @override
  String get topicHealth => 'Health';

  @override
  String get topicHistory => 'History';

  @override
  String get topicBusiness => 'Business';

  @override
  String get topicPhilosophy => 'Philosophy';

  @override
  String get featureComingSoon => 'This feature will be available soon.';

  @override
  String get categoryGeneral => 'General';

  @override
  String get welcomeGreeting => 'Welcome.';

  @override
  String welcomeGreetingNamed(String firstName) {
    return 'Welcome, $firstName.';
  }

  @override
  String get homeSubtitle => 'A new idea is a good place to start.';

  @override
  String get discoverRandomArticle => 'Discover a Random Article';

  @override
  String get editTopics => 'Edit topics';

  @override
  String get discoveringSomethingNew => 'Discovering something new...';

  @override
  String get findingInterestingIdea => 'Finding an interesting idea for you.';

  @override
  String get noDiscoveriesThisTime => 'No discoveries this time!';

  @override
  String get articleLoadErrorMessage =>
      'We couldn\'t find an article right now.\nLet\'s try another discovery!';

  @override
  String get tryAgain => 'Try again';

  @override
  String get momentOfDiscovery => 'A moment of discovery';

  @override
  String get couldNotLoadFullArticle => 'Could not load the full article.';

  @override
  String get couldNotUpdateBookmark => 'Could not update bookmark.';

  @override
  String get notEnoughContentForQuiz =>
      'There is not enough article content to generate a quiz.';

  @override
  String topicQuizTitle(String topic) {
    return '$topic Quiz';
  }

  @override
  String get takeAQuiz => 'Take a Quiz';

  @override
  String get preparingYourReading => 'Preparing your reading...';

  @override
  String get gatheringKnowledge => 'Gathering knowledge, one page at a time.';

  @override
  String get yourLibrary => 'Your Library';

  @override
  String get yourLibraryHeading => 'Your library.';

  @override
  String get librarySubtitle => 'All your saved discoveries, in one place.';

  @override
  String get searchSavedArticlesHint => 'Search your saved articles...';

  @override
  String get noArticlesFound => 'No articles found.';

  @override
  String get categoryAll => 'All';

  @override
  String get categoryTechnology => 'Technology';

  @override
  String get categorySaved => 'Saved';

  @override
  String get profileLoadError =>
      'Unable to load your profile. Check your connection and try again.';

  @override
  String get notProvided => 'Not provided';

  @override
  String get defaultUser => 'User';

  @override
  String yearsOld(String age) {
    return '$age years';
  }

  @override
  String get phone => 'Phone';

  @override
  String get aboutYouLabel => 'About you';

  @override
  String get updateSettings => 'Update settings';

  @override
  String get yourProfile => 'Your profile';

  @override
  String get goToLogin => 'Go to login';

  @override
  String get historyEntryDeleted => 'History entry deleted.';

  @override
  String get historyDeleteError => 'Could not delete this entry.';

  @override
  String durationSeconds(int seconds) {
    return '$seconds sec';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get readingHistoryLoadError => 'Could not load your reading history.';

  @override
  String get noReadingHistory => 'No reading history yet.';

  @override
  String get articlesOpenedAppearHere => 'Articles you open will appear here.';

  @override
  String percentCompleted(int progress) {
    return '$progress% completed';
  }

  @override
  String get profileUpdated => 'Profile updated successfully.';

  @override
  String get deleteAccountError => 'Could not delete your account.';

  @override
  String get emailCannotBeChanged => 'Email address cannot be changed here.';

  @override
  String get savingQuizResults => 'Saving your quiz results...';

  @override
  String get noQuestionsAvailable => 'No questions available.';

  @override
  String get couldNotSaveResults => 'Could not save your results.';

  @override
  String get retrySavingResults => 'Retry saving results';

  @override
  String questionProgress(int current, int total) {
    return 'QUESTION $current OF $total';
  }

  @override
  String get correctAnswer => 'Correct';

  @override
  String get incorrectAnswer => 'Incorrect';

  @override
  String get chooseAnswerHint => 'Choose your answer, then check';

  @override
  String get seeResults => 'See results';

  @override
  String get nextQuestion => 'Next question';

  @override
  String get checkAnswer => 'Check answer';

  @override
  String get quizSummary => 'Quiz Summary';

  @override
  String get quizComplete => 'QUIZ COMPLETE';

  @override
  String get quizResult => 'Result';

  @override
  String percentCorrect(int percent) {
    return '($percent% correct)';
  }

  @override
  String get backToHome => 'Back to Home';
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Lernedia'**
  String get appName;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Lernedia'**
  String get welcome;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn something new every day.'**
  String get welcomeSubtitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get register;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select your language'**
  String get selectLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get french;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @articles.
  ///
  /// In en, this message translates to:
  /// **'Articles'**
  String get articles;

  /// No description provided for @savedArticles.
  ///
  /// In en, this message translates to:
  /// **'Saved articles'**
  String get savedArticles;

  /// No description provided for @readingHistory.
  ///
  /// In en, this message translates to:
  /// **'Reading history'**
  String get readingHistory;

  /// No description provided for @topics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get topics;

  /// No description provided for @learningGoal.
  ///
  /// In en, this message translates to:
  /// **'Learning goal'**
  String get learningGoal;

  /// No description provided for @occupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get occupation;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @updateProfile.
  ///
  /// In en, this message translates to:
  /// **'Update profile'**
  String get updateProfile;

  /// No description provided for @noSavedArticles.
  ///
  /// In en, this message translates to:
  /// **'No saved articles yet.'**
  String get noSavedArticles;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get error;

  /// No description provided for @logoutConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutConfirmation;

  /// No description provided for @languageChanged.
  ///
  /// In en, this message translates to:
  /// **'Language updated successfully.'**
  String get languageChanged;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'PERSONAL INFORMATION'**
  String get personalInformation;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @mainLearningGoal.
  ///
  /// In en, this message translates to:
  /// **'Main learning goal'**
  String get mainLearningGoal;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @dailyLearningReminder.
  ///
  /// In en, this message translates to:
  /// **'DAILY LEARNING REMINDER'**
  String get dailyLearningReminder;

  /// No description provided for @dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get dailyReminder;

  /// No description provided for @reminderDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive a notification to continue learning.'**
  String get reminderDescription;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @chooseDailyLearningTime.
  ///
  /// In en, this message translates to:
  /// **'Choose your daily learning time'**
  String get chooseDailyLearningTime;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get account;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountDescription.
  ///
  /// In en, this message translates to:
  /// **'Permanently deletes your account, saved articles and learning progress.'**
  String get deleteAccountDescription;

  /// No description provided for @deleteAccountConfirmation.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account, saved articles, and learning progress.'**
  String get deleteAccountConfirmation;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @reminderSaved.
  ///
  /// In en, this message translates to:
  /// **'Reminder settings saved successfully.'**
  String get reminderSaved;

  /// No description provided for @reminderSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save reminder settings: {error}'**
  String reminderSaveError(Object error);

  /// No description provided for @reminderSyncError.
  ///
  /// In en, this message translates to:
  /// **'Could not sync reminder settings: {error}'**
  String reminderSyncError(Object error);

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @welcomeEyebrow.
  ///
  /// In en, this message translates to:
  /// **'FOLLOW YOUR CURIOSITY'**
  String get welcomeEyebrow;

  /// No description provided for @welcomeHeadline.
  ///
  /// In en, this message translates to:
  /// **'A little learning.\nA bigger world.'**
  String get welcomeHeadline;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Discover a new idea, make it your own, and\ncarry it into your day.'**
  String get welcomeDescription;

  /// No description provided for @termsIntro.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our '**
  String get termsIntro;

  /// No description provided for @termsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Terms & Privacy Policy.'**
  String get termsPrivacy;

  /// No description provided for @loginWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcomeTitle;

  /// No description provided for @loginHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Your curiosity\nwas missed.'**
  String get loginHeaderTitle;

  /// No description provided for @loginHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to pick up where you left off.'**
  String get loginHeaderSubtitle;

  /// No description provided for @loginSavedReads.
  ///
  /// In en, this message translates to:
  /// **'Your saved reads and learning streak are waiting.'**
  String get loginSavedReads;

  /// No description provided for @createAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createAccountTitle;

  /// No description provided for @registerHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Make room for\nnew ideas.'**
  String get registerHeaderTitle;

  /// No description provided for @registerHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your next chapter starts here.'**
  String get registerHeaderSubtitle;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterEmail;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter full name'**
  String get enterFullName;

  /// No description provided for @enterEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter email address'**
  String get enterEmailAddress;

  /// No description provided for @enterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter a password'**
  String get enterNewPassword;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get enterPhoneNumber;

  /// No description provided for @phoneSecurityHelper.
  ///
  /// In en, this message translates to:
  /// **'Only used to help secure your account.'**
  String get phoneSecurityHelper;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @alreadyLearner.
  ///
  /// In en, this message translates to:
  /// **'Already a learner? '**
  String get alreadyLearner;

  /// No description provided for @welcomeBackMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get welcomeBackMessage;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get loginFailed;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed'**
  String get registrationFailed;

  /// No description provided for @strongPassword.
  ///
  /// In en, this message translates to:
  /// **'Strong password'**
  String get strongPassword;

  /// No description provided for @weakPassword.
  ///
  /// In en, this message translates to:
  /// **'Weak password'**
  String get weakPassword;

  /// No description provided for @passwordCharacterCount.
  ///
  /// In en, this message translates to:
  /// **'{count} characters · {strength}'**
  String passwordCharacterCount(int count, String strength);

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// No description provided for @validEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get validEmailRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least {count} characters'**
  String passwordMinLength(int count);

  /// No description provided for @passwordLowercase.
  ///
  /// In en, this message translates to:
  /// **'Must include a lowercase letter'**
  String get passwordLowercase;

  /// No description provided for @passwordUppercase.
  ///
  /// In en, this message translates to:
  /// **'Must include an uppercase letter'**
  String get passwordUppercase;

  /// No description provided for @passwordDigit.
  ///
  /// In en, this message translates to:
  /// **'Must include a digit'**
  String get passwordDigit;

  /// No description provided for @passwordSpecial.
  ///
  /// In en, this message translates to:
  /// **'Must include a special character'**
  String get passwordSpecial;

  /// No description provided for @confirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get confirmPasswordRequired;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required'**
  String get fullNameRequired;

  /// No description provided for @nameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least {count} characters'**
  String nameMinLength(int count);

  /// No description provided for @nameNoNumbers.
  ///
  /// In en, this message translates to:
  /// **'Name cannot contain numbers'**
  String get nameNoNumbers;

  /// No description provided for @nameMustContainLetters.
  ///
  /// In en, this message translates to:
  /// **'Name must contain letters'**
  String get nameMustContainLetters;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get phoneRequired;

  /// No description provided for @phoneFormatInvalid.
  ///
  /// In en, this message translates to:
  /// **'Phone must start with + or 0 and contain only digits'**
  String get phoneFormatInvalid;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get phoneInvalid;

  /// No description provided for @phoneDigitLength.
  ///
  /// In en, this message translates to:
  /// **'Phone must be {min}–{max} digits'**
  String phoneDigitLength(int min, int max);

  /// No description provided for @yourLearningProfile.
  ///
  /// In en, this message translates to:
  /// **'Your learning profile'**
  String get yourLearningProfile;

  /// No description provided for @onboardingStepOne.
  ///
  /// In en, this message translates to:
  /// **'STEP 1 OF 3'**
  String get onboardingStepOne;

  /// No description provided for @aboutYou.
  ///
  /// In en, this message translates to:
  /// **'A little about you,\n{firstName}.'**
  String aboutYou(String firstName);

  /// No description provided for @friend.
  ///
  /// In en, this message translates to:
  /// **'friend'**
  String get friend;

  /// No description provided for @profileIntro.
  ///
  /// In en, this message translates to:
  /// **'We\'ll shape your daily discoveries around your life and what you want to learn.'**
  String get profileIntro;

  /// No description provided for @selectOccupation.
  ///
  /// In en, this message translates to:
  /// **'Select occupation'**
  String get selectOccupation;

  /// No description provided for @enterYourAge.
  ///
  /// In en, this message translates to:
  /// **'Enter your age'**
  String get enterYourAge;

  /// No description provided for @validAgeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter an age between 1 and 120.'**
  String get validAgeRequired;

  /// No description provided for @selectGoal.
  ///
  /// In en, this message translates to:
  /// **'Select goal'**
  String get selectGoal;

  /// No description provided for @onboardingInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Small steps. A wider perspective.'**
  String get onboardingInfoTitle;

  /// No description provided for @onboardingInfoBody.
  ///
  /// In en, this message translates to:
  /// **'A few thoughtful minutes can open up a whole new way of seeing.'**
  String get onboardingInfoBody;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @profileDetailsEditable.
  ///
  /// In en, this message translates to:
  /// **'You can change these details in your profile.'**
  String get profileDetailsEditable;

  /// No description provided for @invalidAge.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid age.'**
  String get invalidAge;

  /// No description provided for @profileSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save your profile.'**
  String get profileSaveError;

  /// No description provided for @occupationProductDesigner.
  ///
  /// In en, this message translates to:
  /// **'Product designer'**
  String get occupationProductDesigner;

  /// No description provided for @occupationSoftwareEngineer.
  ///
  /// In en, this message translates to:
  /// **'Software Engineer'**
  String get occupationSoftwareEngineer;

  /// No description provided for @occupationStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get occupationStudent;

  /// No description provided for @occupationTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get occupationTeacher;

  /// No description provided for @occupationHealthcare.
  ///
  /// In en, this message translates to:
  /// **'Healthcare'**
  String get occupationHealthcare;

  /// No description provided for @occupationOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get occupationOther;

  /// No description provided for @goalBroadenPerspective.
  ///
  /// In en, this message translates to:
  /// **'Broaden my perspective'**
  String get goalBroadenPerspective;

  /// No description provided for @goalAdvanceCareer.
  ///
  /// In en, this message translates to:
  /// **'Advance my career'**
  String get goalAdvanceCareer;

  /// No description provided for @goalNewSkill.
  ///
  /// In en, this message translates to:
  /// **'Learn a new skill'**
  String get goalNewSkill;

  /// No description provided for @goalForFun.
  ///
  /// In en, this message translates to:
  /// **'Just for fun'**
  String get goalForFun;

  /// No description provided for @editInterests.
  ///
  /// In en, this message translates to:
  /// **'Edit your interests'**
  String get editInterests;

  /// No description provided for @yourInterests.
  ///
  /// In en, this message translates to:
  /// **'Your interests'**
  String get yourInterests;

  /// No description provided for @onboardingStepTwo.
  ///
  /// In en, this message translates to:
  /// **'STEP 2 OF 3'**
  String get onboardingStepTwo;

  /// No description provided for @topicsHeadline.
  ///
  /// In en, this message translates to:
  /// **'What draws\nyou in?'**
  String get topicsHeadline;

  /// No description provided for @topicsDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the topics you\'re curious about. We\'ll leave a little room for serendipity.'**
  String get topicsDescription;

  /// No description provided for @topicSelectedSingular.
  ///
  /// In en, this message translates to:
  /// **'1 topic selected'**
  String get topicSelectedSingular;

  /// No description provided for @topicSelectedPlural.
  ///
  /// In en, this message translates to:
  /// **'{count} topics selected'**
  String topicSelectedPlural(int count);

  /// No description provided for @topicLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You can only choose up to 3 topics.'**
  String get topicLimitReached;

  /// No description provided for @topicsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your saved interests. Please check your connection.'**
  String get topicsLoadError;

  /// No description provided for @topicsSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save your interests: {error}'**
  String topicsSaveError(String error);

  /// No description provided for @saveTopics.
  ///
  /// In en, this message translates to:
  /// **'Save topics'**
  String get saveTopics;

  /// No description provided for @continueWithTopics.
  ///
  /// In en, this message translates to:
  /// **'Continue with {count} topics'**
  String continueWithTopics(int count);

  /// No description provided for @continueWithOneTopic.
  ///
  /// In en, this message translates to:
  /// **'Continue with 1 topic'**
  String get continueWithOneTopic;

  /// No description provided for @interestsEditable.
  ///
  /// In en, this message translates to:
  /// **'Your interests can evolve. Edit them anytime.'**
  String get interestsEditable;

  /// No description provided for @topicAI.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get topicAI;

  /// No description provided for @topicScience.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get topicScience;

  /// No description provided for @topicPsychology.
  ///
  /// In en, this message translates to:
  /// **'Psychology'**
  String get topicPsychology;

  /// No description provided for @topicHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get topicHealth;

  /// No description provided for @topicHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get topicHistory;

  /// No description provided for @topicBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get topicBusiness;

  /// No description provided for @topicPhilosophy.
  ///
  /// In en, this message translates to:
  /// **'Philosophy'**
  String get topicPhilosophy;

  /// No description provided for @featureComingSoon.
  ///
  /// In en, this message translates to:
  /// **'This feature will be available soon.'**
  String get featureComingSoon;

  /// No description provided for @categoryGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get categoryGeneral;

  /// No description provided for @welcomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome.'**
  String get welcomeGreeting;

  /// No description provided for @welcomeGreetingNamed.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {firstName}.'**
  String welcomeGreetingNamed(String firstName);

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A new idea is a good place to start.'**
  String get homeSubtitle;

  /// No description provided for @discoverRandomArticle.
  ///
  /// In en, this message translates to:
  /// **'Discover a Random Article'**
  String get discoverRandomArticle;

  /// No description provided for @editTopics.
  ///
  /// In en, this message translates to:
  /// **'Edit topics'**
  String get editTopics;

  /// No description provided for @discoveringSomethingNew.
  ///
  /// In en, this message translates to:
  /// **'Discovering something new...'**
  String get discoveringSomethingNew;

  /// No description provided for @findingInterestingIdea.
  ///
  /// In en, this message translates to:
  /// **'Finding an interesting idea for you.'**
  String get findingInterestingIdea;

  /// No description provided for @noDiscoveriesThisTime.
  ///
  /// In en, this message translates to:
  /// **'No discoveries this time!'**
  String get noDiscoveriesThisTime;

  /// No description provided for @articleLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find an article right now.\nLet\'s try another discovery!'**
  String get articleLoadErrorMessage;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @momentOfDiscovery.
  ///
  /// In en, this message translates to:
  /// **'A moment of discovery'**
  String get momentOfDiscovery;

  /// No description provided for @couldNotLoadFullArticle.
  ///
  /// In en, this message translates to:
  /// **'Could not load the full article.'**
  String get couldNotLoadFullArticle;

  /// No description provided for @couldNotUpdateBookmark.
  ///
  /// In en, this message translates to:
  /// **'Could not update bookmark.'**
  String get couldNotUpdateBookmark;

  /// No description provided for @notEnoughContentForQuiz.
  ///
  /// In en, this message translates to:
  /// **'There is not enough article content to generate a quiz.'**
  String get notEnoughContentForQuiz;

  /// No description provided for @topicQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'{topic} Quiz'**
  String topicQuizTitle(String topic);

  /// No description provided for @takeAQuiz.
  ///
  /// In en, this message translates to:
  /// **'Take a Quiz'**
  String get takeAQuiz;

  /// No description provided for @preparingYourReading.
  ///
  /// In en, this message translates to:
  /// **'Preparing your reading...'**
  String get preparingYourReading;

  /// No description provided for @gatheringKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Gathering knowledge, one page at a time.'**
  String get gatheringKnowledge;

  /// No description provided for @yourLibrary.
  ///
  /// In en, this message translates to:
  /// **'Your Library'**
  String get yourLibrary;

  /// No description provided for @yourLibraryHeading.
  ///
  /// In en, this message translates to:
  /// **'Your library.'**
  String get yourLibraryHeading;

  /// No description provided for @librarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'All your saved discoveries, in one place.'**
  String get librarySubtitle;

  /// No description provided for @searchSavedArticlesHint.
  ///
  /// In en, this message translates to:
  /// **'Search your saved articles...'**
  String get searchSavedArticlesHint;

  /// No description provided for @noArticlesFound.
  ///
  /// In en, this message translates to:
  /// **'No articles found.'**
  String get noArticlesFound;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// No description provided for @categoryTechnology.
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get categoryTechnology;

  /// No description provided for @categorySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get categorySaved;

  /// No description provided for @profileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your profile. Check your connection and try again.'**
  String get profileLoadError;

  /// No description provided for @notProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided;

  /// No description provided for @defaultUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get defaultUser;

  /// No description provided for @yearsOld.
  ///
  /// In en, this message translates to:
  /// **'{age} years'**
  String yearsOld(String age);

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @aboutYouLabel.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get aboutYouLabel;

  /// No description provided for @updateSettings.
  ///
  /// In en, this message translates to:
  /// **'Update settings'**
  String get updateSettings;

  /// No description provided for @yourProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get yourProfile;

  /// No description provided for @goToLogin.
  ///
  /// In en, this message translates to:
  /// **'Go to login'**
  String get goToLogin;

  /// No description provided for @historyEntryDeleted.
  ///
  /// In en, this message translates to:
  /// **'History entry deleted.'**
  String get historyEntryDeleted;

  /// No description provided for @historyDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete this entry.'**
  String get historyDeleteError;

  /// No description provided for @durationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} sec'**
  String durationSeconds(int seconds);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @readingHistoryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your reading history.'**
  String get readingHistoryLoadError;

  /// No description provided for @noReadingHistory.
  ///
  /// In en, this message translates to:
  /// **'No reading history yet.'**
  String get noReadingHistory;

  /// No description provided for @articlesOpenedAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Articles you open will appear here.'**
  String get articlesOpenedAppearHere;

  /// No description provided for @percentCompleted.
  ///
  /// In en, this message translates to:
  /// **'{progress}% completed'**
  String percentCompleted(int progress);

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get profileUpdated;

  /// No description provided for @deleteAccountError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete your account.'**
  String get deleteAccountError;

  /// No description provided for @emailCannotBeChanged.
  ///
  /// In en, this message translates to:
  /// **'Email address cannot be changed here.'**
  String get emailCannotBeChanged;

  /// No description provided for @savingQuizResults.
  ///
  /// In en, this message translates to:
  /// **'Saving your quiz results...'**
  String get savingQuizResults;

  /// No description provided for @noQuestionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No questions available.'**
  String get noQuestionsAvailable;

  /// No description provided for @couldNotSaveResults.
  ///
  /// In en, this message translates to:
  /// **'Could not save your results.'**
  String get couldNotSaveResults;

  /// No description provided for @retrySavingResults.
  ///
  /// In en, this message translates to:
  /// **'Retry saving results'**
  String get retrySavingResults;

  /// No description provided for @questionProgress.
  ///
  /// In en, this message translates to:
  /// **'QUESTION {current} OF {total}'**
  String questionProgress(int current, int total);

  /// No description provided for @correctAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correctAnswer;

  /// No description provided for @incorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get incorrectAnswer;

  /// No description provided for @chooseAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your answer, then check'**
  String get chooseAnswerHint;

  /// No description provided for @seeResults.
  ///
  /// In en, this message translates to:
  /// **'See results'**
  String get seeResults;

  /// No description provided for @nextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get nextQuestion;

  /// No description provided for @checkAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get checkAnswer;

  /// No description provided for @quizSummary.
  ///
  /// In en, this message translates to:
  /// **'Quiz Summary'**
  String get quizSummary;

  /// No description provided for @quizComplete.
  ///
  /// In en, this message translates to:
  /// **'QUIZ COMPLETE'**
  String get quizComplete;

  /// No description provided for @quizResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get quizResult;

  /// No description provided for @percentCorrect.
  ///
  /// In en, this message translates to:
  /// **'({percent}% correct)'**
  String percentCorrect(int percent);

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

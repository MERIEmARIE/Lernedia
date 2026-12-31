// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Lernedia';

  @override
  String get welcome => 'Bienvenue sur Lernedia';

  @override
  String get welcomeSubtitle =>
      'Apprenez quelque chose de nouveau chaque jour.';

  @override
  String get login => 'Se connecter';

  @override
  String get register => 'Créer un compte';

  @override
  String get email => 'Adresse e-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get fullName => 'Nom complet';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get home => 'Accueil';

  @override
  String get library => 'Bibliothèque';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Paramètres';

  @override
  String get language => 'Langue';

  @override
  String get selectLanguage => 'Choisissez votre langue';

  @override
  String get english => 'Anglais';

  @override
  String get french => 'Français';

  @override
  String get arabic => 'Arabe';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get edit => 'Modifier';

  @override
  String get search => 'Rechercher';

  @override
  String get articles => 'Articles';

  @override
  String get savedArticles => 'Articles enregistrés';

  @override
  String get readingHistory => 'Historique de lecture';

  @override
  String get topics => 'Thèmes';

  @override
  String get learningGoal => 'Objectif d\'apprentissage';

  @override
  String get occupation => 'Profession';

  @override
  String get age => 'Âge';

  @override
  String get phoneNumber => 'Numéro de téléphone';

  @override
  String get updateProfile => 'Mettre à jour le profil';

  @override
  String get noSavedArticles => 'Aucun article enregistré pour le moment.';

  @override
  String get loading => 'Chargement...';

  @override
  String get error => 'Une erreur s\'est produite.';

  @override
  String get logoutConfirmation => 'Voulez-vous vraiment vous déconnecter ?';

  @override
  String get languageChanged => 'Langue mise à jour avec succès.';

  @override
  String get personalInformation => 'INFORMATIONS PERSONNELLES';

  @override
  String get emailAddress => 'Adresse e-mail';

  @override
  String get mainLearningGoal => 'Objectif principal d’apprentissage';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get dailyLearningReminder => 'RAPPEL D’APPRENTISSAGE QUOTIDIEN';

  @override
  String get dailyReminder => 'Rappel quotidien';

  @override
  String get reminderDescription =>
      'Recevez une notification pour continuer à apprendre.';

  @override
  String get reminderTime => 'Heure du rappel';

  @override
  String get chooseDailyLearningTime =>
      'Choisissez votre heure quotidienne d’apprentissage';

  @override
  String get account => 'COMPTE';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountDescription =>
      'Supprime définitivement votre compte, vos articles enregistrés et votre progression.';

  @override
  String get deleteAccountConfirmation =>
      'Cette action supprimera définitivement votre compte, vos articles enregistrés et votre progression.';

  @override
  String get delete => 'Supprimer';

  @override
  String get reminderSaved => 'Paramètres du rappel enregistrés avec succès.';

  @override
  String reminderSaveError(Object error) {
    return 'Impossible d’enregistrer les paramètres du rappel : $error';
  }

  @override
  String reminderSyncError(Object error) {
    return 'Impossible de synchroniser les paramètres du rappel : $error';
  }

  @override
  String get username => 'Nom d’utilisateur';

  @override
  String get welcomeEyebrow => 'SUIVEZ VOTRE CURIOSITÉ';

  @override
  String get welcomeHeadline => 'Un peu d’apprentissage.\nUn monde plus vaste.';

  @override
  String get welcomeDescription =>
      'Découvrez une nouvelle idée, appropriez-vous-la et\nintégrez-la à votre quotidien.';

  @override
  String get termsIntro => 'En continuant, vous acceptez nos ';

  @override
  String get termsPrivacy => 'Conditions et politique de confidentialité.';

  @override
  String get loginWelcomeTitle => 'Bon retour';

  @override
  String get loginHeaderTitle => 'Votre curiosité\nnous a manqué.';

  @override
  String get loginHeaderSubtitle =>
      'Connectez-vous pour reprendre là où vous en étiez.';

  @override
  String get loginSavedReads =>
      'Vos lectures enregistrées et votre progression vous attendent.';

  @override
  String get createAccountTitle => 'Créer votre compte';

  @override
  String get registerHeaderTitle => 'Faites place aux\nnouvelles idées.';

  @override
  String get registerHeaderSubtitle => 'Votre prochain chapitre commence ici.';

  @override
  String get enterEmail => 'Saisissez votre e-mail';

  @override
  String get enterPassword => 'Saisissez votre mot de passe';

  @override
  String get enterFullName => 'Saisissez votre nom complet';

  @override
  String get enterEmailAddress => 'Saisissez votre adresse e-mail';

  @override
  String get enterNewPassword => 'Saisissez un mot de passe';

  @override
  String get enterPhoneNumber => 'Saisissez votre numéro de téléphone';

  @override
  String get phoneSecurityHelper =>
      'Utilisé uniquement pour sécuriser votre compte.';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get alreadyLearner => 'Vous apprenez déjà avec nous ? ';

  @override
  String get welcomeBackMessage => 'Bon retour !';

  @override
  String get loginFailed => 'Échec de la connexion';

  @override
  String get registrationFailed => 'Échec de l’inscription';

  @override
  String get strongPassword => 'Mot de passe fort';

  @override
  String get weakPassword => 'Mot de passe faible';

  @override
  String passwordCharacterCount(int count, String strength) {
    return '$count caractères · $strength';
  }

  @override
  String get emailRequired => 'L’adresse e-mail est obligatoire';

  @override
  String get validEmailRequired => 'Saisissez une adresse e-mail valide';

  @override
  String get passwordRequired => 'Le mot de passe est obligatoire';

  @override
  String passwordMinLength(int count) {
    return 'Le mot de passe doit contenir au moins $count caractères';
  }

  @override
  String get passwordLowercase => 'Ajoutez une lettre minuscule';

  @override
  String get passwordUppercase => 'Ajoutez une lettre majuscule';

  @override
  String get passwordDigit => 'Ajoutez un chiffre';

  @override
  String get passwordSpecial => 'Ajoutez un caractère spécial';

  @override
  String get confirmPasswordRequired => 'Veuillez confirmer votre mot de passe';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get fullNameRequired => 'Le nom complet est obligatoire';

  @override
  String nameMinLength(int count) {
    return 'Le nom doit contenir au moins $count caractères';
  }

  @override
  String get nameNoNumbers => 'Le nom ne peut pas contenir de chiffres';

  @override
  String get nameMustContainLetters => 'Le nom doit contenir des lettres';

  @override
  String get phoneRequired => 'Le numéro de téléphone est obligatoire';

  @override
  String get phoneFormatInvalid =>
      'Le numéro doit commencer par + ou 0 et ne contenir que des chiffres';

  @override
  String get phoneInvalid => 'Saisissez un numéro de téléphone valide';

  @override
  String phoneDigitLength(int min, int max) {
    return 'Le numéro doit contenir entre $min et $max chiffres';
  }

  @override
  String get yourLearningProfile => 'Votre profil d’apprentissage';

  @override
  String get onboardingStepOne => 'ÉTAPE 1 SUR 3';

  @override
  String aboutYou(String firstName) {
    return 'Quelques mots sur vous,\n$firstName.';
  }

  @override
  String get friend => 'ami(e)';

  @override
  String get profileIntro =>
      'Nous adapterons vos découvertes quotidiennes à votre vie et à vos envies d’apprentissage.';

  @override
  String get selectOccupation => 'Choisissez votre profession';

  @override
  String get enterYourAge => 'Saisissez votre âge';

  @override
  String get validAgeRequired => 'Veuillez saisir un âge entre 1 et 120 ans.';

  @override
  String get selectGoal => 'Choisissez un objectif';

  @override
  String get onboardingInfoTitle => 'De petits pas. Une vision plus large.';

  @override
  String get onboardingInfoBody =>
      'Quelques minutes de réflexion peuvent ouvrir une nouvelle façon de voir le monde.';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get profileDetailsEditable =>
      'Vous pourrez modifier ces informations dans votre profil.';

  @override
  String get invalidAge => 'Veuillez saisir un âge valide.';

  @override
  String get profileSaveError => 'Impossible d’enregistrer votre profil.';

  @override
  String get occupationProductDesigner => 'Designer produit';

  @override
  String get occupationSoftwareEngineer => 'Ingénieur logiciel';

  @override
  String get occupationStudent => 'Étudiant(e)';

  @override
  String get occupationTeacher => 'Enseignant(e)';

  @override
  String get occupationHealthcare => 'Santé';

  @override
  String get occupationOther => 'Autre';

  @override
  String get goalBroadenPerspective => 'Élargir mes horizons';

  @override
  String get goalAdvanceCareer => 'Faire progresser ma carrière';

  @override
  String get goalNewSkill => 'Apprendre une nouvelle compétence';

  @override
  String get goalForFun => 'Pour le plaisir';

  @override
  String get editInterests => 'Modifier vos centres d’intérêt';

  @override
  String get yourInterests => 'Vos centres d’intérêt';

  @override
  String get onboardingStepTwo => 'ÉTAPE 2 SUR 3';

  @override
  String get topicsHeadline => 'Qu’est-ce qui\nvous attire ?';

  @override
  String get topicsDescription =>
      'Choisissez les sujets qui éveillent votre curiosité. Laissons aussi une place à la découverte.';

  @override
  String get topicSelectedSingular => '1 thème sélectionné';

  @override
  String topicSelectedPlural(int count) {
    return '$count thèmes sélectionnés';
  }

  @override
  String get topicLimitReached => 'Vous pouvez choisir jusqu’à 3 thèmes.';

  @override
  String get topicsLoadError =>
      'Impossible de charger vos centres d’intérêt. Vérifiez votre connexion.';

  @override
  String topicsSaveError(String error) {
    return 'Impossible d’enregistrer vos centres d’intérêt : $error';
  }

  @override
  String get saveTopics => 'Enregistrer les thèmes';

  @override
  String continueWithTopics(int count) {
    return 'Continuer avec $count thèmes';
  }

  @override
  String get continueWithOneTopic => 'Continuer avec 1 thème';

  @override
  String get interestsEditable =>
      'Vos centres d’intérêt peuvent évoluer. Modifiez-les à tout moment.';

  @override
  String get topicAI => 'IA';

  @override
  String get topicScience => 'Sciences';

  @override
  String get topicPsychology => 'Psychologie';

  @override
  String get topicHealth => 'Santé';

  @override
  String get topicHistory => 'Histoire';

  @override
  String get topicBusiness => 'Affaires';

  @override
  String get topicPhilosophy => 'Philosophie';

  @override
  String get featureComingSoon =>
      'Cette fonctionnalité sera bientôt disponible.';

  @override
  String get categoryGeneral => 'Général';

  @override
  String get welcomeGreeting => 'Bienvenue.';

  @override
  String welcomeGreetingNamed(String firstName) {
    return 'Bienvenue, $firstName.';
  }

  @override
  String get homeSubtitle => 'Une nouvelle idée est un bon point de départ.';

  @override
  String get discoverRandomArticle => 'Découvrir un article aléatoire';

  @override
  String get editTopics => 'Modifier les thèmes';

  @override
  String get discoveringSomethingNew =>
      'À la découverte d\'une nouvelle idée...';

  @override
  String get findingInterestingIdea =>
      'Nous cherchons une idée intéressante pour vous.';

  @override
  String get noDiscoveriesThisTime => 'Aucune découverte cette fois-ci !';

  @override
  String get articleLoadErrorMessage =>
      'Nous n\'avons trouvé aucun article pour le moment.\nEssayons une autre découverte !';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get momentOfDiscovery => 'Un moment de découverte';

  @override
  String get couldNotLoadFullArticle =>
      'Impossible de charger l\'article complet.';

  @override
  String get couldNotUpdateBookmark => 'Impossible de mettre à jour le favori.';

  @override
  String get notEnoughContentForQuiz =>
      'Le contenu de l\'article est insuffisant pour générer un quiz.';

  @override
  String topicQuizTitle(String topic) {
    return 'Quiz $topic';
  }

  @override
  String get takeAQuiz => 'Faire un quiz';

  @override
  String get preparingYourReading => 'Préparation de votre lecture...';

  @override
  String get gatheringKnowledge => 'Rassembler le savoir, une page à la fois.';

  @override
  String get yourLibrary => 'Votre bibliothèque';

  @override
  String get yourLibraryHeading => 'Votre bibliothèque.';

  @override
  String get librarySubtitle =>
      'Toutes vos découvertes enregistrées, au même endroit.';

  @override
  String get searchSavedArticlesHint =>
      'Rechercher dans vos articles enregistrés...';

  @override
  String get noArticlesFound => 'Aucun article trouvé.';

  @override
  String get categoryAll => 'Tous';

  @override
  String get categoryTechnology => 'Technologie';

  @override
  String get categorySaved => 'Enregistré';

  @override
  String get profileLoadError =>
      'Impossible de charger votre profil. Vérifiez votre connexion et réessayez.';

  @override
  String get notProvided => 'Non renseigné';

  @override
  String get defaultUser => 'Utilisateur';

  @override
  String yearsOld(String age) {
    return '$age ans';
  }

  @override
  String get phone => 'Téléphone';

  @override
  String get aboutYouLabel => 'À propos de vous';

  @override
  String get updateSettings => 'Modifier les paramètres';

  @override
  String get yourProfile => 'Votre profil';

  @override
  String get goToLogin => 'Aller à la connexion';

  @override
  String get historyEntryDeleted => 'Entrée d\'historique supprimée.';

  @override
  String get historyDeleteError => 'Impossible de supprimer cette entrée.';

  @override
  String durationSeconds(int seconds) {
    return '$seconds s';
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
  String get readingHistoryLoadError =>
      'Impossible de charger votre historique de lecture.';

  @override
  String get noReadingHistory => 'Aucun historique de lecture pour le moment.';

  @override
  String get articlesOpenedAppearHere =>
      'Les articles que vous ouvrez apparaîtront ici.';

  @override
  String percentCompleted(int progress) {
    return '$progress % terminé';
  }

  @override
  String get profileUpdated => 'Profil mis à jour avec succès.';

  @override
  String get deleteAccountError => 'Impossible de supprimer votre compte.';

  @override
  String get emailCannotBeChanged =>
      'L\'adresse e-mail ne peut pas être modifiée ici.';

  @override
  String get savingQuizResults => 'Enregistrement de vos résultats...';

  @override
  String get noQuestionsAvailable => 'Aucune question disponible.';

  @override
  String get couldNotSaveResults => 'Impossible d\'enregistrer vos résultats.';

  @override
  String get retrySavingResults => 'Réessayer d\'enregistrer';

  @override
  String questionProgress(int current, int total) {
    return 'QUESTION $current SUR $total';
  }

  @override
  String get correctAnswer => 'Correct';

  @override
  String get incorrectAnswer => 'Incorrect';

  @override
  String get chooseAnswerHint => 'Choisissez votre réponse, puis vérifiez';

  @override
  String get seeResults => 'Voir les résultats';

  @override
  String get nextQuestion => 'Question suivante';

  @override
  String get checkAnswer => 'Vérifier la réponse';

  @override
  String get quizSummary => 'Résumé du quiz';

  @override
  String get quizComplete => 'QUIZ TERMINÉ';

  @override
  String get quizResult => 'Résultat';

  @override
  String percentCorrect(int percent) {
    return '($percent % de bonnes réponses)';
  }

  @override
  String get backToHome => 'Retour à l\'accueil';
}

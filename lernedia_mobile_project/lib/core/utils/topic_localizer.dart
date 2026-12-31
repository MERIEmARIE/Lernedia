import '../../l10n/generated/app_localizations.dart';

String localizeTopic(String topic, AppLocalizations l10n) {
  switch (topic.trim().toLowerCase()) {
    case 'all':
      return l10n.categoryAll;
    case 'ai':
      return l10n.topicAI;
    case 'science':
      return l10n.topicScience;
    case 'psychology':
      return l10n.topicPsychology;
    case 'health':
      return l10n.topicHealth;
    case 'history':
      return l10n.topicHistory;
    case 'business':
      return l10n.topicBusiness;
    case 'philosophy':
      return l10n.topicPhilosophy;
    case 'technology':
      return l10n.categoryTechnology;
    case 'general':
      return l10n.categoryGeneral;
    case 'saved':
      return l10n.categorySaved;
    default:
      return topic;
  }
}
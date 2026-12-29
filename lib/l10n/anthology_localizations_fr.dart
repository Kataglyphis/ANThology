// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'anthology_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AnthologyLocalizationsFr extends AnthologyLocalizations {
  AnthologyLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get fileActionFailed =>
      'Impossible d’ouvrir ou d’enregistrer ce fichier.';

  @override
  String get brightness => 'Luminosité';

  @override
  String get toogleBrightness => 'Changer la luminosité';

  @override
  String get switchLang => 'Langue';

  @override
  String get toogleLanguage => 'Changer de langue';

  @override
  String get documentation => 'Documentation';

  @override
  String get selectSeedColor => 'Choisir une couleur de base';

  @override
  String get imprint => 'Mentions légales';

  @override
  String get contact => 'Contact';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get cookieStatement => 'Déclaration relative aux cookies';

  @override
  String get declarationOnAccessibility => 'Déclaration d\'accessibilité';

  @override
  String get copyrightFooterTitle => 'Droits d\'auteur';

  @override
  String get externalLinks => 'Liens externes';

  @override
  String get lastModified => 'Dernière modification';

  @override
  String readingTime(int minutes) {
    return '$minutes min de lecture';
  }

  @override
  String get copyLink => 'Copier le lien de cette page';

  @override
  String get openSourceLicenses => 'Licences open source';

  @override
  String get openSourceLicensesDescription =>
      'Cette page répertorie les paquets tiers et leurs textes de licence utilisés dans cette application.';

  @override
  String get openSourceLicensesError =>
      'Les licences open source n\'ont pas pu être chargées.';

  @override
  String get openSourceLicensesEmpty =>
      'Aucune licence open source n\'est actuellement disponible.';

  @override
  String get openLabel => 'Ouvrir';

  @override
  String get sqliteSelfTestTitle => 'Auto-test SQLite';

  @override
  String get sqliteSelfTestDescription =>
      'Exécute une requête minimale et affiche le résultat.';

  @override
  String get sqliteSelfTestRunLabel => 'Lancer le test';

  @override
  String get sqliteSelfTestRunningLabel => 'En cours…';

  @override
  String get sqliteSelfTestErrorPrefix => 'ERREUR : ';

  @override
  String get rerunSqliteHealthcheck => 'Relancer le contrôle SQLite';

  @override
  String get sqliteError => 'Erreur SQLite';

  @override
  String get sqliteWebHint =>
      'Remarque : sur le web, sqlite3.wasm doit être servi à côté de la page (le build y copie web/sqlite3.wasm).';

  @override
  String get myPerfectDay => 'Ma journée parfaite';

  @override
  String get sleep => 'Sommeil';

  @override
  String get studying => 'Études';

  @override
  String get sports => 'Sport';

  @override
  String get meditation => 'Méditation';

  @override
  String get guitar => 'Guitare';

  @override
  String get familyFriends => 'Famille et amis';

  @override
  String get shortDescriptionTextMyPersona =>
      'Intéressé par de nombreux sujets. J\'aime donner vie à des neurones artificiels.';

  @override
  String get mailMe => 'Envoyez-moi un e-mail';

  @override
  String get copyEmail => 'Copier l’adresse';

  @override
  String get copyCode => 'Copier le code';

  @override
  String get copied => 'Copié';

  @override
  String get spendCoffe => 'Vous pouvez m\'offrir un café';

  @override
  String get blockEntryOverview => 'Aperçu de tous mes articles de blog';

  @override
  String get blockEntryOverviewDescription =>
      'N\'inclut pas les critiques de livres/films/jeux';

  @override
  String get entryRedirectText => 'Lire la suite';

  @override
  String get blogEntriesOverviewLink => 'Aperçu de tous les articles';

  @override
  String get visitBlogEntry => 'Lire l\'article';

  @override
  String get blogEntriesHeading => 'Extraits du blog';

  @override
  String get sourceCode => 'Code source';

  @override
  String copyright(String years) {
    return 'Copyright © $years Jonas Heinle. \nTous droits réservés.';
  }

  @override
  String get disclaimer =>
      'Avertissement : je décline toute responsabilité quant au contenu des liens externes.';

  @override
  String get chatInputHint => 'Message';

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatStop => 'Arrêter';

  @override
  String chatFigures(int tokens, String ttft, String rate) {
    return '$tokens jetons · $ttft ms jusqu\'au premier · $rate jetons/s';
  }

  @override
  String get chatStopped => 'Interrompu';

  @override
  String get chatTruncated => 'Coupé à la limite de jetons';

  @override
  String get agentToolRead => 'Lecture';

  @override
  String get agentToolActs => 'Action';

  @override
  String get agentArguments => 'Arguments';

  @override
  String get agentResult => 'Résultat';

  @override
  String get agentApprove => 'Autoriser';

  @override
  String get agentDeny => 'Refuser';

  @override
  String get agentAwaitingApproval => 'En attente d\'autorisation';

  @override
  String get agentRunning => 'En cours';

  @override
  String get agentDenied => 'Refusé';

  @override
  String agentToolFailed(String name, String error) {
    return '$name a échoué : $error';
  }

  @override
  String agentStep(int number) {
    return 'Étape $number';
  }

  @override
  String agentBudgetLeft(int steps, int tokens, String seconds) {
    return 'Reste $steps étapes, $tokens jetons, $seconds s';
  }

  @override
  String get agentFinished => 'Terminé';

  @override
  String get agentFinishedBudget =>
      'Arrêté à la limite d\'étapes, de jetons ou de temps';

  @override
  String agentFailed(String kind, String message) {
    return 'L\'agent a échoué ($kind) : $message';
  }

  @override
  String get downloadFile => 'Télécharger';

  @override
  String chatThinking(int chars) {
    return '$chars caractères de réflexion';
  }

  @override
  String get chatThinkingShow => 'La réflexion du modèle';

  @override
  String get pageNotFound => 'Cette page n’existe pas';

  @override
  String get pageNotFoundHint =>
      'Le lien est peut-être périmé, ou l’adresse contient une faute de frappe.';

  @override
  String get toStartPage => 'Aller à la page d’accueil';

  @override
  String get searchSite => 'Chercher sur le site';

  @override
  String get searchList => 'Rechercher dans la liste';

  @override
  String get searchNothing => 'Aucun résultat.';

  @override
  String skillProjectsWith(String skill) {
    return 'Projets avec $skill';
  }

  @override
  String skillProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projets',
      one: '1 projet',
    );
    return '$_temp0';
  }

  @override
  String get searchSkills => 'Rechercher une compétence';

  @override
  String get quoteOfTheDay => 'Citation du jour';

  @override
  String get anotherQuote => 'Une autre citation';

  @override
  String get copyQuote => 'Copier la citation';

  @override
  String didYouMean(String route) {
    return 'Vouliez-vous dire $route ?';
  }

  @override
  String get columnTitle => 'Titre';

  @override
  String get columnDate => 'Date';

  @override
  String get columnArticle => 'Article';

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String get chartPeak => 'Valeur maximale';

  @override
  String chartAt(String time) {
    return 'À $time';
  }

  @override
  String get backToTop => 'Retour en haut';

  @override
  String get dataListLoadError =>
      'Impossible de charger cette liste. Réessaie plus tard.';

  @override
  String get sortNewest => 'Les plus récents';

  @override
  String get sortByTitle => 'A–Z';

  @override
  String get paletteHint => 'Aller à une page ou ouvrir un profil';

  @override
  String paletteNoMatch(String query) {
    return 'Rien ne correspond à « $query ».';
  }

  @override
  String paletteOpenProfile(String name) {
    return 'Ouvrir $name';
  }

  @override
  String get paletteLightMode => 'Passer au thème clair';

  @override
  String get paletteDarkMode => 'Passer au thème sombre';

  @override
  String get paletteLanguage => 'Langue';

  @override
  String playFilm(String title) {
    return 'Lire le film : $title';
  }
}

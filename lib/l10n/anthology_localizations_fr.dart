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
      'Impossible de charger cette liste. Réessayez plus tard.';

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

  @override
  String get aboutme => 'À propos de moi';

  @override
  String get aboutMeBlog => 'Lire mon blog';

  @override
  String get imageDetectionFileType => 'Images';

  @override
  String imageDetectionFailed(String message) {
    return 'Échec de la détection : $message';
  }

  @override
  String get imageDetectionPick => 'Choisir une image';

  @override
  String get imageDetectionExample => 'Essayer un exemple';

  @override
  String get imageDetectionDetecting => 'Détection en cours…';

  @override
  String imageDetectionNothing(double threshold) {
    return 'Rien trouvé à partir de $threshold.';
  }

  @override
  String get inferenceDetails => 'Détails techniques';

  @override
  String get cameraNav => 'Caméra';

  @override
  String get cameraModePhoto => 'Photo';

  @override
  String get devicesNav => 'Appareils';

  @override
  String get deviceTitle => 'Carte ESP32-S3';

  @override
  String get deviceIntro =>
      'Une petite carte sur un port USB. Elle indique ici son état, et sa LED se commande d\'ici.';

  @override
  String get deviceIntroCamera =>
      'Dès que la caméra détecte quelque chose, la LED clignote.';

  @override
  String get deviceFailed => 'Il y a un problème avec la carte.';

  @override
  String get devicePort => 'Port série';

  @override
  String get devicePortNone => 'Aucun port série trouvé';

  @override
  String get devicePortSelect => 'Choisir un port';

  @override
  String get devicePortRescan => 'Rechercher à nouveau les ports série';

  @override
  String get devicePortHint =>
      'Brancher la carte par son port USB et relancer la recherche. Elle apparaît comme un appareil série d\'Espressif.';

  @override
  String devicePortCount(int boards, int ports) {
    String _temp0 = intl.Intl.pluralLogic(
      boards,
      locale: localeName,
      other: '$boards cartes Espressif',
      one: '1 carte Espressif',
      zero: 'Aucune carte Espressif',
    );
    String _temp1 = intl.Intl.pluralLogic(
      ports,
      locale: localeName,
      other: '$ports ports série',
      one: '1 port série',
    );
    return '$_temp0 sur $_temp1';
  }

  @override
  String get deviceConnect => 'Connecter';

  @override
  String get deviceDisconnect => 'Déconnecter';

  @override
  String get deviceConnected => 'Connectée';

  @override
  String get deviceConnecting => 'Connexion…';

  @override
  String get deviceDisconnected => 'Non connectée';

  @override
  String get deviceError => 'Erreur';

  @override
  String get deviceUptime => 'Durée de marche';

  @override
  String get deviceFreeHeap => 'Mémoire libre';

  @override
  String get deviceTemperature => 'Température de la puce';

  @override
  String get deviceBootButton => 'Bouton BOOT';

  @override
  String get deviceButtonDown => 'enfoncé';

  @override
  String get deviceButtonUp => 'relâché';

  @override
  String get deviceDetections => 'Dernières détections';

  @override
  String get deviceCamera => 'Caméra de la carte';

  @override
  String get deviceCameraNothing => 'encore rien détecté';

  @override
  String deviceCameraHits(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count détections',
      one: '1 détection',
    );
    return '$_temp0, $percent %';
  }

  @override
  String devicePing(String id) {
    return 'Ping (dernier id $id)';
  }

  @override
  String get deviceLedNote =>
      'La carte montre toute couleur comme allumée et le noir comme éteint. Une détection fait clignoter la LED pendant 120 à 300 ms.';

  @override
  String get deviceWebSerialAdd => 'Ajouter une carte';

  @override
  String get deviceWebSerialHint =>
      'Ajouter la carte : le navigateur demande quel port série cette page peut ouvrir.';

  @override
  String get cameraResolution => 'Résolution';

  @override
  String get cameraFrameRate => 'Images par seconde';

  @override
  String get cameraDetection => 'Détection';

  @override
  String get assistantNav => 'Assistant';

  @override
  String get aiSettings => 'Modèle et réglages';

  @override
  String get aiSourceEndpoint => 'Serveur';

  @override
  String get aiSourceLocal => 'Modèle local';

  @override
  String get aiProvider => 'Moteur d\'exécution';

  @override
  String get aiBaseUrl => 'URL de base (sans /v1)';

  @override
  String get aiModel => 'Modèle';

  @override
  String get aiApiKey => 'Clé d\'API';

  @override
  String get aiSystemPrompt => 'Consigne système';

  @override
  String get aiMaxTokens => 'Nouveaux tokens au maximum';

  @override
  String get aiTemperature => 'Température';

  @override
  String get aiSeed => 'Graine (vide : une nouvelle réponse à chaque fois)';

  @override
  String get aiJsonSchema => 'Schéma JSON de la réponse (vide : texte libre)';

  @override
  String get aiStop => 'Chaînes d\'arrêt, une par ligne';

  @override
  String get aiClear => 'Nouvelle conversation';

  @override
  String get aiErrorModelLoad =>
      'Le modèle n\'a pas pu être chargé ; vérifiez son dossier.';

  @override
  String get aiErrorProvider =>
      'L\'appareil choisi n\'existe pas ici ; choisissez CPU.';

  @override
  String get aiErrorEndpoint =>
      'Le serveur n\'a pas répondu correctement ; vérifiez son adresse et qu\'il fonctionne.';

  @override
  String get aiErrorTimedOut =>
      'Le serveur a mis trop de temps à répondre ; réessayez, ou posez une question plus courte.';

  @override
  String get aiErrorGeneration =>
      'Le modèle s\'est arrêté sur une erreur pendant sa réponse.';

  @override
  String get aiErrorInvalid =>
      'La demande a été refusée ; vérifiez les réglages.';

  @override
  String get aiErrorContextLength =>
      'La conversation est trop longue pour le modèle ; videz-la ou autorisez moins de nouveaux tokens.';

  @override
  String get aiErrorNoAnswer =>
      'Le modèle n\'a pas donné de réponse ; redemandez ou formulez la question autrement.';

  @override
  String get cameraDetectionStart => 'Détecter avec ma caméra';

  @override
  String get aiAdvanced => 'Avancé';

  @override
  String get aiTopK => 'Top-k (0 garde chaque token)';

  @override
  String get aiBrowserExamples => 'À essayer :';

  @override
  String get aiModelsTitle => 'Modèles de langage sur cet appareil';

  @override
  String get aiModelsNote =>
      'Téléchargés depuis la version que nomme le verrou de modèles d\'OxidANT et vérifiés par SHA-256 avant d\'être décompressés.';

  @override
  String aiModelSizeUnknown(String name) {
    return '$name : taille encore inconnue';
  }

  @override
  String get aiModelDownload => 'Télécharger';

  @override
  String get aiModelUse => 'Utiliser';

  @override
  String get aiModelInUse => 'Utilisé';

  @override
  String get aiModelCancel => 'Annuler le téléchargement';

  @override
  String aiModelDownloading(int done, String total) {
    return 'Téléchargement et vérification : $done sur $total Mo';
  }

  @override
  String get aiModelNone => 'Téléchargez d\'abord un modèle';

  @override
  String get aiModelFailedCancelled =>
      'Le téléchargement a été annulé ; rien n\'a été gardé.';

  @override
  String get aiAgentNote =>
      'L\'agent lit l\'état de la caméra, de la détection et de la carte. Il demande avant chaque changement.';

  @override
  String get aiAgentPrompt => 'Demander à l\'agent';

  @override
  String aiAgentEndpoint(String url, String model) {
    return 'le serveur $url ($model)';
  }

  @override
  String aiAgentAnsweredBy(String source) {
    return 'Réponse donnée par $source';
  }

  @override
  String aiAnswersFrom(String source) {
    return 'C\'est $source qui répond.';
  }

  @override
  String get boardHeading => 'Carte';

  @override
  String get statusLedLabel => 'LED d\'état';

  @override
  String get applyButton => 'Appliquer';

  @override
  String get pulseButton => 'Impulsion 0,5 s';

  @override
  String get offButton => 'Éteindre';

  @override
  String detectionSummary(int count, String objects) {
    return '$count trouvés : $objects';
  }

  @override
  String get detectionNone => 'Rien trouvé';

  @override
  String get profilingPartPreprocess => 'Préparer l\'entrée';

  @override
  String get profilingPartModel => 'Calcul du modèle';

  @override
  String get profilingPartPostprocess => 'Décoder la sortie';

  @override
  String get profilingMedian => 'Médiane';
}

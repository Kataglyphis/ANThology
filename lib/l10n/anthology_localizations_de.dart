// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'anthology_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AnthologyLocalizationsDe extends AnthologyLocalizations {
  AnthologyLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get fileActionFailed =>
      'Die Datei konnte nicht geöffnet oder gespeichert werden.';

  @override
  String get brightness => 'Helligkeit';

  @override
  String get toogleBrightness => 'Wechsel Helligkeit';

  @override
  String get switchLang => 'Sprache';

  @override
  String get toogleLanguage => 'Wechsel Sprache';

  @override
  String get documentation => 'Dokumentation';

  @override
  String get selectSeedColor => 'Wähle eine Startfarbe';

  @override
  String get imprint => 'Impressum';

  @override
  String get contact => 'Kontakt';

  @override
  String get privacyPolicy => 'Datenschutz';

  @override
  String get cookieStatement => 'Cookie Erklärung';

  @override
  String get declarationOnAccessibility => 'Erklärung zur Barrierefreiheit';

  @override
  String get copyrightFooterTitle => 'Urheberrecht';

  @override
  String get externalLinks => 'Externe Links';

  @override
  String get lastModified => 'Zuletzt geändert';

  @override
  String readingTime(int minutes) {
    return '$minutes Min. Lesezeit';
  }

  @override
  String get copyLink => 'Link zu dieser Seite kopieren';

  @override
  String get openSourceLicenses => 'Open-Source-Lizenzen';

  @override
  String get openSourceLicensesDescription =>
      'Diese Seite listet Drittanbieter-Pakete und deren Lizenztexte auf, die in dieser App verwendet werden.';

  @override
  String get openSourceLicensesError =>
      'Die Open-Source-Lizenzen konnten nicht geladen werden.';

  @override
  String get openSourceLicensesEmpty =>
      'Derzeit sind keine Open-Source-Lizenzen verfügbar.';

  @override
  String get openLabel => 'Öffnen';

  @override
  String get sqliteSelfTestTitle => 'SQLite Self-Test';

  @override
  String get sqliteSelfTestDescription =>
      'Führt eine minimale Query aus und zeigt das Ergebnis.';

  @override
  String get sqliteSelfTestRunLabel => 'Test ausführen';

  @override
  String get sqliteSelfTestRunningLabel => 'Läuft…';

  @override
  String get sqliteSelfTestErrorPrefix => 'FEHLER: ';

  @override
  String get rerunSqliteHealthcheck => 'SQLite Healthcheck erneut ausführen';

  @override
  String get sqliteError => 'SQLite Fehler';

  @override
  String get sqliteWebHint =>
      'Hinweis: Im Web muss sqlite3.wasm neben der Seite liegen (der Build kopiert web/sqlite3.wasm dorthin).';

  @override
  String get myPerfectDay => 'Mein perfekter Tag';

  @override
  String get sleep => 'Schlaf';

  @override
  String get studying => 'Lernen';

  @override
  String get sports => 'Sport';

  @override
  String get meditation => 'Meditation';

  @override
  String get guitar => 'Gitarre';

  @override
  String get familyFriends => 'Familie und Freunde';

  @override
  String get shortDescriptionTextMyPersona =>
      'Interessiert in vielen Sachen. Ich liebe es künstlichen Neuronen Leben einzuhauchen.​';

  @override
  String get mailMe => 'Schreib mir';

  @override
  String get copyEmail => 'Adresse kopieren';

  @override
  String get copyCode => 'Code kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get spendCoffe => 'Spendiere mir einen Kaffee';

  @override
  String get blockEntryOverview =>
      'Übersicht aller meiner verfassten Blogbeiträge';

  @override
  String get blockEntryOverviewDescription =>
      'Beinhaltet nicht die Kritiken zu Büchern/Filmen/Spielen';

  @override
  String get entryRedirectText => 'Lese mehr darüber';

  @override
  String get blogEntriesOverviewLink => 'Übersicht aller Beiträge';

  @override
  String get visitBlogEntry => 'Beitrag lesen';

  @override
  String get blogEntriesHeading => 'Aus dem Blog';

  @override
  String get sourceCode => 'Quellcode';

  @override
  String copyright(String years) {
    return 'Copyright © $years Jonas Heinle. \nAlle Rechte vorbehalten.';
  }

  @override
  String get disclaimer =>
      'Haftungsausschluss: Für die Inhalte externer \nLinks übernehme ich keine Haftung.';

  @override
  String get chatInputHint => 'Nachricht';

  @override
  String get chatSend => 'Senden';

  @override
  String get chatStop => 'Stopp';

  @override
  String chatFigures(int tokens, String ttft, String rate) {
    return '$tokens Tokens · $ttft ms bis zum ersten · $rate Tokens/s';
  }

  @override
  String get chatStopped => 'Abgebrochen';

  @override
  String get chatTruncated => 'Am Token-Limit abgeschnitten';

  @override
  String get agentToolRead => 'Liest';

  @override
  String get agentToolActs => 'Handelt';

  @override
  String get agentArguments => 'Argumente';

  @override
  String get agentResult => 'Ergebnis';

  @override
  String get agentApprove => 'Erlauben';

  @override
  String get agentDeny => 'Ablehnen';

  @override
  String get agentAwaitingApproval => 'Wartet auf Freigabe';

  @override
  String get agentRunning => 'Läuft';

  @override
  String get agentDenied => 'Abgelehnt';

  @override
  String agentToolFailed(String name, String error) {
    return '$name fehlgeschlagen: $error';
  }

  @override
  String agentStep(int number) {
    return 'Schritt $number';
  }

  @override
  String agentBudgetLeft(int steps, int tokens, String seconds) {
    return 'Noch $steps Schritte, $tokens Tokens, $seconds s';
  }

  @override
  String get agentFinished => 'Fertig';

  @override
  String get agentFinishedBudget =>
      'Am Schritt-, Token- oder Zeitbudget angehalten';

  @override
  String agentFailed(String kind, String message) {
    return 'Der Agent ist fehlgeschlagen ($kind): $message';
  }

  @override
  String get downloadFile => 'Herunterladen';

  @override
  String chatThinking(int chars) {
    return '$chars Zeichen Denken';
  }

  @override
  String get chatThinkingShow => 'Was das Modell gedacht hat';

  @override
  String get pageNotFound => 'Diese Seite gibt es nicht';

  @override
  String get pageNotFoundHint =>
      'Vielleicht ist der Link veraltet oder die Adresse enthält einen Tippfehler.';

  @override
  String get toStartPage => 'Zur Startseite';

  @override
  String get searchSite => 'Seite durchsuchen';

  @override
  String get searchList => 'Liste durchsuchen';

  @override
  String get searchNothing => 'Nichts passt.';

  @override
  String skillProjectsWith(String skill) {
    return 'Projekte mit $skill';
  }

  @override
  String skillProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Projekte',
      one: '1 Projekt',
    );
    return '$_temp0';
  }

  @override
  String get searchSkills => 'Fähigkeiten durchsuchen';

  @override
  String get quoteOfTheDay => 'Zitat des Tages';

  @override
  String get anotherQuote => 'Ein anderes Zitat';

  @override
  String get copyQuote => 'Zitat kopieren';

  @override
  String didYouMean(String route) {
    return 'Meintest du $route?';
  }

  @override
  String get columnTitle => 'Titel';

  @override
  String get columnDate => 'Datum';

  @override
  String get columnArticle => 'Beitrag';

  @override
  String hoursShort(int hours) {
    return '$hours Std.';
  }

  @override
  String get chartPeak => 'Höchster Wert';

  @override
  String chartAt(String time) {
    return 'Bei $time';
  }

  @override
  String get backToTop => 'Nach oben';

  @override
  String get dataListLoadError =>
      'Diese Liste ließ sich nicht laden. Bitte versuche es später noch einmal.';

  @override
  String get sortNewest => 'Neueste zuerst';

  @override
  String get sortByTitle => 'A–Z';

  @override
  String get paletteHint => 'Zu einer Seite springen oder ein Profil öffnen';

  @override
  String paletteNoMatch(String query) {
    return 'Nichts passt zu „$query“.';
  }

  @override
  String paletteOpenProfile(String name) {
    return '$name öffnen';
  }

  @override
  String get paletteLightMode => 'Zum hellen Design wechseln';

  @override
  String get paletteDarkMode => 'Zum dunklen Design wechseln';

  @override
  String get paletteLanguage => 'Sprache';

  @override
  String playFilm(String title) {
    return 'Film abspielen: $title';
  }
}

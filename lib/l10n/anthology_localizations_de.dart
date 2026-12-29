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

  @override
  String get aboutme => 'Über mich';

  @override
  String get aboutMeBlog => 'Zu meinem Blog';

  @override
  String get imageDetectionFileType => 'Bilder';

  @override
  String imageDetectionFailed(String message) {
    return 'Erkennung fehlgeschlagen: $message';
  }

  @override
  String get imageDetectionPick => 'Bild wählen';

  @override
  String get imageDetectionExample => 'Beispiel ausprobieren';

  @override
  String get imageDetectionDetecting => 'Erkennung läuft …';

  @override
  String imageDetectionNothing(double threshold) {
    return 'Nichts ab $threshold gefunden.';
  }

  @override
  String get inferenceDetails => 'Technische Details';

  @override
  String get cameraNav => 'Kamera';

  @override
  String get cameraModePhoto => 'Foto';

  @override
  String get devicesNav => 'Geräte';

  @override
  String get deviceTitle => 'ESP32-S3-Platine';

  @override
  String get deviceIntro =>
      'Eine kleine Platine am USB-Anschluss. Sie meldet hier ihren Zustand, und ihre LED lässt sich schalten.';

  @override
  String get deviceIntroCamera =>
      'Sobald die Kamera etwas erkennt, blitzt die LED auf.';

  @override
  String get deviceFailed => 'Mit der Platine gibt es ein Problem.';

  @override
  String get devicePort => 'Serieller Anschluss';

  @override
  String get devicePortNone => 'Kein serieller Anschluss gefunden';

  @override
  String get devicePortSelect => 'Anschluss wählen';

  @override
  String get devicePortRescan => 'Serielle Anschlüsse neu suchen';

  @override
  String get devicePortHint =>
      'Die Platine am USB-Anschluss einstecken und neu suchen. Sie erscheint als serielles Gerät von Espressif.';

  @override
  String devicePortCount(int boards, int ports) {
    String _temp0 = intl.Intl.pluralLogic(
      boards,
      locale: localeName,
      other: '$boards Espressif-Platinen',
      one: '1 Espressif-Platine',
      zero: 'Keine Espressif-Platine',
    );
    String _temp1 = intl.Intl.pluralLogic(
      ports,
      locale: localeName,
      other: '$ports seriellen Anschlüssen',
      one: '1 seriellen Anschluss',
    );
    return '$_temp0 an $_temp1';
  }

  @override
  String get deviceConnect => 'Verbinden';

  @override
  String get deviceDisconnect => 'Trennen';

  @override
  String get deviceConnected => 'Verbunden';

  @override
  String get deviceConnecting => 'Verbinde …';

  @override
  String get deviceDisconnected => 'Nicht verbunden';

  @override
  String get deviceError => 'Fehler';

  @override
  String get deviceUptime => 'Laufzeit';

  @override
  String get deviceFreeHeap => 'Freier Speicher';

  @override
  String get deviceTemperature => 'Chip-Temperatur';

  @override
  String get deviceBootButton => 'BOOT-Taste';

  @override
  String get deviceButtonDown => 'gedrückt';

  @override
  String get deviceButtonUp => 'losgelassen';

  @override
  String get deviceDetections => 'Letzte Erkennungen';

  @override
  String get deviceCamera => 'Kamera der Platine';

  @override
  String get deviceCameraNothing => 'noch keine Treffer';

  @override
  String deviceCameraHits(int count, int percent) {
    return '$count Treffer, $percent %';
  }

  @override
  String devicePing(String id) {
    return 'Ping (letzte ID $id)';
  }

  @override
  String get deviceLedNote =>
      'Die Platine zeigt jede Farbe als An und Schwarz als Aus. Eine Erkennung lässt die LED 120 bis 300 ms aufblitzen.';

  @override
  String get deviceWebSerialAdd => 'Platine hinzufügen';

  @override
  String get deviceWebSerialHint =>
      'Platine hinzufügen: Der Browser fragt, welchen seriellen Port diese Seite öffnen darf.';

  @override
  String get cameraResolution => 'Auflösung';

  @override
  String get cameraFrameRate => 'Bildrate';

  @override
  String get cameraDetection => 'Erkennung';

  @override
  String get assistantNav => 'Assistent';

  @override
  String get aiSettings => 'Modell und Einstellungen';

  @override
  String get aiSourceEndpoint => 'Endpunkt';

  @override
  String get aiSourceLocal => 'Lokales Modell';

  @override
  String get aiProvider => 'Ausführungsanbieter';

  @override
  String get aiBaseUrl => 'Basis-URL (ohne /v1)';

  @override
  String get aiModel => 'Modell';

  @override
  String get aiApiKey => 'API-Schlüssel';

  @override
  String get aiSystemPrompt => 'Systemprompt';

  @override
  String get aiMaxTokens => 'Höchstens neue Tokens';

  @override
  String get aiTemperature => 'Temperatur';

  @override
  String get aiSeed => 'Seed (leer: jedes Mal eine neue Antwort)';

  @override
  String get aiJsonSchema => 'JSON-Schema der Antwort (leer: freier Text)';

  @override
  String get aiStop => 'Stoppzeichenfolgen, eine pro Zeile';

  @override
  String get aiClear => 'Neues Gespräch';

  @override
  String get aiErrorModelLoad =>
      'Das Modell ließ sich nicht laden; bitte den Modellordner prüfen.';

  @override
  String get aiErrorProvider =>
      'Das gewählte Gerät gibt es hier nicht; bitte CPU wählen.';

  @override
  String get aiErrorEndpoint =>
      'Der Server hat nicht richtig geantwortet. Prüfe die Adresse und ob er läuft.';

  @override
  String get aiErrorTimedOut =>
      'Der Server hat zu lange für die Antwort gebraucht; bitte erneut oder kürzer fragen.';

  @override
  String get aiErrorGeneration =>
      'Das Modell ist beim Antworten mit einem Fehler abgebrochen.';

  @override
  String get aiErrorInvalid =>
      'Die Anfrage wurde abgelehnt; bitte die Einstellungen prüfen.';

  @override
  String get aiErrorContextLength =>
      'Das Gespräch ist zu lang für das Modell; bitte leeren oder weniger neue Tokens erlauben.';

  @override
  String get aiErrorNoAnswer =>
      'Das Modell hat keine Antwort gegeben; bitte erneut oder anders fragen.';

  @override
  String get cameraDetectionStart => 'Auf meiner Kamera erkennen';

  @override
  String get aiAdvanced => 'Erweitert';

  @override
  String get aiTopK => 'Top-k (0 behält jedes Token)';

  @override
  String get aiBrowserExamples => 'Zum Ausprobieren:';

  @override
  String get aiModelsTitle => 'Sprachmodelle auf diesem Gerät';

  @override
  String get aiModelsNote =>
      'Aus dem Release geladen, das OxidANTs Modell-Lock nennt, und vor dem Entpacken per SHA-256 geprüft.';

  @override
  String aiModelSizeUnknown(String name) {
    return '$name: Größe noch unbekannt';
  }

  @override
  String get aiModelDownload => 'Herunterladen';

  @override
  String get aiModelUse => 'Verwenden';

  @override
  String get aiModelInUse => 'In Verwendung';

  @override
  String get aiModelCancel => 'Download abbrechen';

  @override
  String aiModelDownloading(int done, String total) {
    return 'Laden und prüfen: $done von $total MB';
  }

  @override
  String get aiModelNone => 'Erst ein Modell herunterladen';

  @override
  String get aiModelFailedCancelled =>
      'Der Download wurde abgebrochen; nichts wurde behalten.';

  @override
  String get aiAgentNote =>
      'Der Agent liest den Status von Kamera, Erkennung und Platine. Vor jeder Änderung fragt er.';

  @override
  String get aiAgentPrompt => 'Den Agenten fragen';

  @override
  String aiAgentEndpoint(String url, String model) {
    return 'der Endpunkt $url ($model)';
  }

  @override
  String aiAgentAnsweredBy(String source) {
    return 'Geantwortet hat $source';
  }

  @override
  String aiAnswersFrom(String source) {
    return 'Es antwortet $source.';
  }

  @override
  String get boardHeading => 'Platine';

  @override
  String get statusLedLabel => 'Status-LED';

  @override
  String get applyButton => 'Übernehmen';

  @override
  String get pulseButton => 'Impuls 0,5 s';

  @override
  String get offButton => 'Aus';

  @override
  String detectionSummary(int count, String objects) {
    return '$count gefunden: $objects';
  }

  @override
  String get detectionNone => 'Nichts gefunden';

  @override
  String get profilingPartPreprocess => 'Eingabe vorbereiten';

  @override
  String get profilingPartModel => 'Modell rechnen';

  @override
  String get profilingPartPostprocess => 'Ausgabe auswerten';

  @override
  String get profilingMedian => 'Median';
}

// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'anthology_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AnthologyLocalizationsEn extends AnthologyLocalizations {
  AnthologyLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get fileActionFailed => 'Could not open or save this file.';

  @override
  String get brightness => 'Brightness';

  @override
  String get toogleBrightness => 'Toggle brightness';

  @override
  String get switchLang => 'Language';

  @override
  String get toogleLanguage => 'Toggle language';

  @override
  String get documentation => 'Documentation';

  @override
  String get selectSeedColor => 'Select a seed color';

  @override
  String get imprint => 'Imprint';

  @override
  String get contact => 'Contact';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get cookieStatement => 'Cookie statement';

  @override
  String get declarationOnAccessibility => 'Declaration on accessibility';

  @override
  String get copyrightFooterTitle => 'Copyright';

  @override
  String get externalLinks => 'External links';

  @override
  String get lastModified => 'Last modified';

  @override
  String readingTime(int minutes) {
    return '$minutes min read';
  }

  @override
  String get copyLink => 'Copy the link to this page';

  @override
  String get openSourceLicenses => 'Open source licenses';

  @override
  String get openSourceLicensesDescription =>
      'This page lists third-party packages and their license texts used in this app.';

  @override
  String get openSourceLicensesError =>
      'The open source licenses could not be loaded.';

  @override
  String get openSourceLicensesEmpty =>
      'No open source licenses are currently available.';

  @override
  String get openLabel => 'Open';

  @override
  String get sqliteSelfTestTitle => 'SQLite self test';

  @override
  String get sqliteSelfTestDescription =>
      'Runs a minimal query and shows the result.';

  @override
  String get sqliteSelfTestRunLabel => 'Run test';

  @override
  String get sqliteSelfTestRunningLabel => 'Running…';

  @override
  String get sqliteSelfTestErrorPrefix => 'ERROR: ';

  @override
  String get rerunSqliteHealthcheck => 'Re-run SQLite Healthcheck';

  @override
  String get sqliteError => 'SQLite Error';

  @override
  String get sqliteWebHint =>
      'Note: on the web, sqlite3.wasm must be served beside the page (the build copies web/sqlite3.wasm there).';

  @override
  String get myPerfectDay => 'My perfect Day';

  @override
  String get sleep => 'Sleep';

  @override
  String get studying => 'Studying';

  @override
  String get sports => 'Sports';

  @override
  String get meditation => 'Meditation';

  @override
  String get guitar => 'Guitar';

  @override
  String get familyFriends => 'Family and friends';

  @override
  String get shortDescriptionTextMyPersona =>
      'Interested in many things. I love breathing life into artificial neurons.';

  @override
  String get mailMe => 'Mail Me';

  @override
  String get copyEmail => 'Copy the address';

  @override
  String get copyCode => 'Copy the code';

  @override
  String get copied => 'Copied';

  @override
  String get spendCoffe => 'You can get me some coffee';

  @override
  String get blockEntryOverview => 'Overview of all my blog posts';

  @override
  String get blockEntryOverviewDescription =>
      'Does not include reviews of books/movies/games';

  @override
  String get entryRedirectText => 'Read more';

  @override
  String get blogEntriesOverviewLink => 'Overview of all posts';

  @override
  String get visitBlogEntry => 'Read the post';

  @override
  String get blogEntriesHeading => 'From the blog';

  @override
  String get sourceCode => 'Source code';

  @override
  String copyright(String years) {
    return 'Copyright © $years Jonas Heinle. \nAll rights reserved.';
  }

  @override
  String get disclaimer =>
      'Disclaimer: I accept no liability for the content of external links.';

  @override
  String get chatInputHint => 'Message';

  @override
  String get chatSend => 'Send';

  @override
  String get chatStop => 'Stop';

  @override
  String chatFigures(int tokens, String ttft, String rate) {
    return '$tokens tokens · $ttft ms to the first · $rate tokens/s';
  }

  @override
  String get chatStopped => 'Stopped';

  @override
  String get chatTruncated => 'Cut off at the token limit';

  @override
  String get agentToolRead => 'Read';

  @override
  String get agentToolActs => 'Acts';

  @override
  String get agentArguments => 'Arguments';

  @override
  String get agentResult => 'Result';

  @override
  String get agentApprove => 'Approve';

  @override
  String get agentDeny => 'Deny';

  @override
  String get agentAwaitingApproval => 'Waiting for approval';

  @override
  String get agentRunning => 'Running';

  @override
  String get agentDenied => 'Denied';

  @override
  String agentToolFailed(String name, String error) {
    return '$name failed: $error';
  }

  @override
  String agentStep(int number) {
    return 'Step $number';
  }

  @override
  String agentBudgetLeft(int steps, int tokens, String seconds) {
    return '$steps steps, $tokens tokens, $seconds s left';
  }

  @override
  String get agentFinished => 'Finished';

  @override
  String get agentFinishedBudget => 'Stopped at the step, token or time budget';

  @override
  String agentFailed(String kind, String message) {
    return 'The agent failed ($kind): $message';
  }

  @override
  String get downloadFile => 'Download';

  @override
  String chatThinking(int chars) {
    return '$chars characters of thinking';
  }

  @override
  String get chatThinkingShow => 'The model\'s thinking';

  @override
  String get pageNotFound => 'This page does not exist';

  @override
  String get pageNotFoundHint =>
      'The link may be out of date, or the address has a typo.';

  @override
  String get toStartPage => 'Go to the start page';

  @override
  String get searchSite => 'Search the site';

  @override
  String get searchList => 'Search the list';

  @override
  String get searchNothing => 'Nothing matches.';

  @override
  String skillProjectsWith(String skill) {
    return 'Projects with $skill';
  }

  @override
  String skillProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projects',
      one: '1 project',
    );
    return '$_temp0';
  }

  @override
  String get searchSkills => 'Search the skills';

  @override
  String get quoteOfTheDay => 'Quote of the day';

  @override
  String get anotherQuote => 'Another quote';

  @override
  String get copyQuote => 'Copy the quote';

  @override
  String didYouMean(String route) {
    return 'Did you mean $route?';
  }

  @override
  String get columnTitle => 'Title';

  @override
  String get columnDate => 'Date';

  @override
  String get columnArticle => 'Article';

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String get chartPeak => 'Highest value';

  @override
  String chartAt(String time) {
    return 'At $time';
  }

  @override
  String get backToTop => 'Back to top';

  @override
  String get dataListLoadError =>
      'This list could not be loaded. Please try again later.';

  @override
  String get sortNewest => 'Newest first';

  @override
  String get sortByTitle => 'A–Z';

  @override
  String get paletteHint => 'Go to a page or open a profile';

  @override
  String paletteNoMatch(String query) {
    return 'Nothing matches “$query”.';
  }

  @override
  String paletteOpenProfile(String name) {
    return 'Open $name';
  }

  @override
  String get paletteLightMode => 'Switch to light mode';

  @override
  String get paletteDarkMode => 'Switch to dark mode';

  @override
  String get paletteLanguage => 'Language';

  @override
  String playFilm(String title) {
    return 'Play film: $title';
  }
}

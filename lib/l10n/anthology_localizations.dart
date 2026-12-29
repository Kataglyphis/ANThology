// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'anthology_localizations_de.dart';
import 'anthology_localizations_en.dart';
import 'anthology_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AnthologyLocalizations
/// returned by `AnthologyLocalizations.of(context)`.
///
/// Applications need to include `AnthologyLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/anthology_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AnthologyLocalizations.localizationsDelegates,
///   supportedLocales: AnthologyLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AnthologyLocalizations.supportedLocales
/// property.
abstract class AnthologyLocalizations {
  AnthologyLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AnthologyLocalizations? of(BuildContext context) {
    return Localizations.of<AnthologyLocalizations>(
      context,
      AnthologyLocalizations,
    );
  }

  static const LocalizationsDelegate<AnthologyLocalizations> delegate =
      _AnthologyLocalizationsDelegate();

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
    Locale('de'),
    Locale('en'),
    Locale('fr'),
  ];

  /// Shown when a bundled file cannot be opened or saved.
  ///
  /// In en, this message translates to:
  /// **'Could not open or save this file.'**
  String get fileActionFailed;

  /// Label for the light/dark mode affordance.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get brightness;

  /// Tooltip on the button that flips between light and dark mode. Spelling of the key is kept from the apps' original catalogues so the hoist is a pure move.
  ///
  /// In en, this message translates to:
  /// **'Toggle brightness'**
  String get toogleBrightness;

  /// Label of the locale picker. Deliberately neutral: a hard-coded 'Switch (DE/EN)' is wrong for any app shipping a third locale.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get switchLang;

  /// Tooltip on the locale picker.
  ///
  /// In en, this message translates to:
  /// **'Toggle language'**
  String get toogleLanguage;

  /// Label of the app bar's link to the app's documentation site.
  ///
  /// In en, this message translates to:
  /// **'Documentation'**
  String get documentation;

  /// Label of the Material 3 seed-colour picker.
  ///
  /// In en, this message translates to:
  /// **'Select a seed color'**
  String get selectSeedColor;

  /// Footer page title for the legal imprint.
  ///
  /// In en, this message translates to:
  /// **'Imprint'**
  String get imprint;

  /// Footer page title for the contact details.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// Footer page title for the privacy policy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// Footer page title for the cookie declaration.
  ///
  /// In en, this message translates to:
  /// **'Cookie statement'**
  String get cookieStatement;

  /// Footer page title for the accessibility declaration.
  ///
  /// In en, this message translates to:
  /// **'Declaration on accessibility'**
  String get declarationOnAccessibility;

  /// Footer page title for the copyright notice. The notice text itself names a specific rights holder and therefore stays in the consuming app.
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get copyrightFooterTitle;

  /// Heading above the footer's outbound link list.
  ///
  /// In en, this message translates to:
  /// **'External links'**
  String get externalLinks;

  /// Prefix in front of a document's last-modification date.
  ///
  /// In en, this message translates to:
  /// **'Last modified'**
  String get lastModified;

  /// Estimated reading time of a post, beside its date.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min read'**
  String readingTime(int minutes);

  /// Button beside a post's date that copies its address.
  ///
  /// In en, this message translates to:
  /// **'Copy the link to this page'**
  String get copyLink;

  /// Title of OpenSourceLicensesPage.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get openSourceLicenses;

  /// Intro paragraph rendered by OpenSourceLicensesPage.
  ///
  /// In en, this message translates to:
  /// **'This page lists third-party packages and their license texts used in this app.'**
  String get openSourceLicensesDescription;

  /// Shown by OpenSourceLicensesPage when LicenseRegistry fails.
  ///
  /// In en, this message translates to:
  /// **'The open source licenses could not be loaded.'**
  String get openSourceLicensesError;

  /// Shown by OpenSourceLicensesPage when LicenseRegistry yields nothing.
  ///
  /// In en, this message translates to:
  /// **'No open source licenses are currently available.'**
  String get openSourceLicensesEmpty;

  /// Label of OpenButton, which opens the attached document.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openLabel;

  /// Headline of SqliteTestPage.
  ///
  /// In en, this message translates to:
  /// **'SQLite self test'**
  String get sqliteSelfTestTitle;

  /// Sub-headline of SqliteTestPage.
  ///
  /// In en, this message translates to:
  /// **'Runs a minimal query and shows the result.'**
  String get sqliteSelfTestDescription;

  /// Label of the SqliteTestPage button while idle.
  ///
  /// In en, this message translates to:
  /// **'Run test'**
  String get sqliteSelfTestRunLabel;

  /// Label of the SqliteTestPage button while the self test is in flight.
  ///
  /// In en, this message translates to:
  /// **'Running…'**
  String get sqliteSelfTestRunningLabel;

  /// Prefix in front of a thrown SQLite self-test error. Trailing space is intentional.
  ///
  /// In en, this message translates to:
  /// **'ERROR: '**
  String get sqliteSelfTestErrorPrefix;

  /// Button of Sqlite3HealthcheckWidget that runs the check again.
  ///
  /// In en, this message translates to:
  /// **'Re-run SQLite Healthcheck'**
  String get rerunSqliteHealthcheck;

  /// Prefix in front of a failed SQLite healthcheck's error.
  ///
  /// In en, this message translates to:
  /// **'SQLite Error'**
  String get sqliteError;

  /// Hint under a failed SQLite healthcheck: where the web build serves sqlite3.wasm from.
  ///
  /// In en, this message translates to:
  /// **'Note: on the web, sqlite3.wasm must be served beside the page (the build copies web/sqlite3.wasm there).'**
  String get sqliteWebHint;

  /// Title of the bars breaking a day down into activities.
  ///
  /// In en, this message translates to:
  /// **'My perfect Day'**
  String get myPerfectDay;

  /// Perfect-day chart slice.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get sleep;

  /// Perfect-day chart slice.
  ///
  /// In en, this message translates to:
  /// **'Studying'**
  String get studying;

  /// Perfect-day chart slice.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get sports;

  /// Perfect-day chart slice.
  ///
  /// In en, this message translates to:
  /// **'Meditation'**
  String get meditation;

  /// Perfect-day chart slice.
  ///
  /// In en, this message translates to:
  /// **'Guitar'**
  String get guitar;

  /// Perfect-day chart slice.
  ///
  /// In en, this message translates to:
  /// **'Family and friends'**
  String get familyFriends;

  /// One-line bio under the portrait on the about-me table.
  ///
  /// In en, this message translates to:
  /// **'Interested in many things. I love breathing life into artificial neurons.'**
  String get shortDescriptionTextMyPersona;

  /// Label of the mailto button on the about-me table.
  ///
  /// In en, this message translates to:
  /// **'Mail Me'**
  String get mailMe;

  /// Tooltip of the button beside the e-mail address that copies it.
  ///
  /// In en, this message translates to:
  /// **'Copy the address'**
  String get copyEmail;

  /// Tooltip of the button on a code block that copies its code.
  ///
  /// In en, this message translates to:
  /// **'Copy the code'**
  String get copyCode;

  /// Said once something is on the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// Caption under the donation images. Key spelling kept from the apps' original catalogues so the hoist is a pure move.
  ///
  /// In en, this message translates to:
  /// **'You can get me some coffee'**
  String get spendCoffe;

  /// Title of the blog-post overview table.
  ///
  /// In en, this message translates to:
  /// **'Overview of all my blog posts'**
  String get blockEntryOverview;

  /// Subtitle of the blog-post overview table.
  ///
  /// In en, this message translates to:
  /// **'Does not include reviews of books/movies/games'**
  String get blockEntryOverviewDescription;

  /// Text of the cell button that opens a blog post.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get entryRedirectText;

  /// Landing-page link to the blog-post overview. Replaces a hard-coded de/en ternary that silently served English to a third locale.
  ///
  /// In en, this message translates to:
  /// **'Overview of all posts'**
  String get blogEntriesOverviewLink;

  /// Headline of a landing-page entry.
  ///
  /// In en, this message translates to:
  /// **'Read the post'**
  String get visitBlogEntry;

  /// The heading over the blog's entries.
  ///
  /// In en, this message translates to:
  /// **'From the blog'**
  String get blogEntriesHeading;

  /// A post's button to its repository.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// Copyright line rendered in the footer liability block.
  ///
  /// In en, this message translates to:
  /// **'Copyright © {years} Jonas Heinle. \nAll rights reserved.'**
  String copyright(String years);

  /// External-link liability disclaimer rendered in the footer.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer: I accept no liability for the content of external links.'**
  String get disclaimer;

  /// Placeholder of the chat input field.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get chatInputHint;

  /// Tooltip of the button that sends the typed message to the model.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// Tooltip of the button that stops the answer being generated.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get chatStop;

  /// Speed figures under a finished answer: generated tokens, time to the first token, decode rate.
  ///
  /// In en, this message translates to:
  /// **'{tokens} tokens · {ttft} ms to the first · {rate} tokens/s'**
  String chatFigures(int tokens, String ttft, String rate);

  /// Marks an answer the user stopped before it finished.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get chatStopped;

  /// Marks an answer that ended because it reached its token budget.
  ///
  /// In en, this message translates to:
  /// **'Cut off at the token limit'**
  String get chatTruncated;

  /// Badge of a tool call that only reads; it runs without asking.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get agentToolRead;

  /// Badge of a tool call that changes something; it asks for approval first.
  ///
  /// In en, this message translates to:
  /// **'Acts'**
  String get agentToolActs;

  /// Label above the arguments of a tool call.
  ///
  /// In en, this message translates to:
  /// **'Arguments'**
  String get agentArguments;

  /// Label above what a tool returned.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get agentResult;

  /// Button that lets the agent run the tool call.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get agentApprove;

  /// Button that refuses the tool call.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get agentDeny;

  /// State of a tool call the agent may run only after the user approves it.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get agentAwaitingApproval;

  /// State of a tool call that runs.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get agentRunning;

  /// State of a tool call the user refused.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get agentDenied;

  /// Error line of a tool call that failed.
  ///
  /// In en, this message translates to:
  /// **'{name} failed: {error}'**
  String agentToolFailed(String name, String error);

  /// Heading of one step of the agent run.
  ///
  /// In en, this message translates to:
  /// **'Step {number}'**
  String agentStep(int number);

  /// What the agent run may still spend after a step.
  ///
  /// In en, this message translates to:
  /// **'{steps} steps, {tokens} tokens, {seconds} s left'**
  String agentBudgetLeft(int steps, int tokens, String seconds);

  /// The agent run ended on its own.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get agentFinished;

  /// The agent run ended because its budget ran out.
  ///
  /// In en, this message translates to:
  /// **'Stopped at the step, token or time budget'**
  String get agentFinishedBudget;

  /// The agent run broke off with an error.
  ///
  /// In en, this message translates to:
  /// **'The agent failed ({kind}): {message}'**
  String agentFailed(String kind, String message);

  /// Tooltip and screen-reader label of a file's download button
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadFile;

  /// The figures line: how much the model thought before it answered; the answer leaves that out.
  ///
  /// In en, this message translates to:
  /// **'{chars} characters of thinking'**
  String chatThinking(int chars);

  /// Title of the collapsed view that shows the model's thinking on request.
  ///
  /// In en, this message translates to:
  /// **'The model\'s thinking'**
  String get chatThinkingShow;

  /// Title of the 404 page.
  ///
  /// In en, this message translates to:
  /// **'This page does not exist'**
  String get pageNotFound;

  /// Introduction of the 404 page.
  ///
  /// In en, this message translates to:
  /// **'The link may be out of date, or the address has a typo.'**
  String get pageNotFoundHint;

  /// Button of the 404 page.
  ///
  /// In en, this message translates to:
  /// **'Go to the start page'**
  String get toStartPage;

  /// Button of the 404 page that opens the command palette.
  ///
  /// In en, this message translates to:
  /// **'Search the site'**
  String get searchSite;

  /// Hint of the search field above a long table.
  ///
  /// In en, this message translates to:
  /// **'Search the list'**
  String get searchList;

  /// Shown instead of a table when the search matches no row.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches.'**
  String get searchNothing;

  /// Heading of the card that opens at a skill on the about-me page, above the projects that use it.
  ///
  /// In en, this message translates to:
  /// **'Projects with {skill}'**
  String skillProjectsWith(String skill);

  /// Read out by a screen reader after a skill that opens such a card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 project} other{{count} projects}}'**
  String skillProjects(int count);

  /// Hint of the search field above the skills on the about-me page.
  ///
  /// In en, this message translates to:
  /// **'Search the skills'**
  String get searchSkills;

  /// Heading of the card with the day's quote.
  ///
  /// In en, this message translates to:
  /// **'Quote of the day'**
  String get quoteOfTheDay;

  /// Button and heading for a further quote.
  ///
  /// In en, this message translates to:
  /// **'Another quote'**
  String get anotherQuote;

  /// Button that copies the shown quote and its author.
  ///
  /// In en, this message translates to:
  /// **'Copy the quote'**
  String get copyQuote;

  /// Button of the 404 page that leads to the page a mistyped address probably meant.
  ///
  /// In en, this message translates to:
  /// **'Did you mean {route}?'**
  String didYouMean(String route);

  /// Column of the blog-post overview: the post.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get columnTitle;

  /// Column of the blog-post overview: its last change.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get columnDate;

  /// Column of the blog-post overview: the link to the post.
  ///
  /// In en, this message translates to:
  /// **'Article'**
  String get columnArticle;

  /// How long an activity of the perfect day takes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String hoursShort(int hours);

  /// Before each line's highest value, over a chart nobody points at.
  ///
  /// In en, this message translates to:
  /// **'Highest value'**
  String get chartPeak;

  /// Before the values at one moment of a chart.
  ///
  /// In en, this message translates to:
  /// **'At {time}'**
  String chartAt(String time);

  /// The button that scrolls a long page back to its start.
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get backToTop;

  /// Shown instead of a data table whose file could not be read.
  ///
  /// In en, this message translates to:
  /// **'This list could not be loaded. Please try again later.'**
  String get dataListLoadError;

  /// An order for the blog overview's posts.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewest;

  /// An order for the blog overview's posts.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get sortByTitle;

  /// Hint of the command palette's search field, and the tooltip of the button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Go to a page or open a profile'**
  String get paletteHint;

  /// No description provided for @paletteNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”.'**
  String paletteNoMatch(String query);

  /// No description provided for @paletteOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String paletteOpenProfile(String name);

  /// Palette command that turns the light theme on.
  ///
  /// In en, this message translates to:
  /// **'Switch to light mode'**
  String get paletteLightMode;

  /// Palette command that turns the dark theme on.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark mode'**
  String get paletteDarkMode;

  /// Second line under a palette command that switches to the named language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get paletteLanguage;

  /// Screen reader label of the button on a film's still picture.
  ///
  /// In en, this message translates to:
  /// **'Play film: {title}'**
  String playFilm(String title);

  /// No description provided for @aboutme.
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get aboutme;

  /// No description provided for @aboutMeBlog.
  ///
  /// In en, this message translates to:
  /// **'Read my blog'**
  String get aboutMeBlog;

  /// No description provided for @imageDetectionFileType.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get imageDetectionFileType;

  /// No description provided for @imageDetectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Detection failed: {message}'**
  String imageDetectionFailed(String message);

  /// No description provided for @imageDetectionPick.
  ///
  /// In en, this message translates to:
  /// **'Pick an image'**
  String get imageDetectionPick;

  /// No description provided for @imageDetectionExample.
  ///
  /// In en, this message translates to:
  /// **'Try an example'**
  String get imageDetectionExample;

  /// No description provided for @imageDetectionDetecting.
  ///
  /// In en, this message translates to:
  /// **'Detecting…'**
  String get imageDetectionDetecting;

  /// No description provided for @imageDetectionNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing found at {threshold} or more.'**
  String imageDetectionNothing(double threshold);

  /// No description provided for @inferenceDetails.
  ///
  /// In en, this message translates to:
  /// **'Technical details'**
  String get inferenceDetails;

  /// Rail entry and heading of the camera pages.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraNav;

  /// No description provided for @cameraModePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get cameraModePhoto;

  /// No description provided for @devicesNav.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devicesNav;

  /// No description provided for @deviceTitle.
  ///
  /// In en, this message translates to:
  /// **'ESP32-S3 board'**
  String get deviceTitle;

  /// No description provided for @deviceIntro.
  ///
  /// In en, this message translates to:
  /// **'A small board on a USB port. It reports its state here, and you can switch its LED.'**
  String get deviceIntro;

  /// Added to deviceIntro where the app's own camera reports to the board
  ///
  /// In en, this message translates to:
  /// **'Whenever the camera detects something, the LED flashes.'**
  String get deviceIntroCamera;

  /// Over the technical message of a failed scan, connection or command
  ///
  /// In en, this message translates to:
  /// **'There is a problem with the board.'**
  String get deviceFailed;

  /// No description provided for @devicePort.
  ///
  /// In en, this message translates to:
  /// **'Serial port'**
  String get devicePort;

  /// No description provided for @devicePortNone.
  ///
  /// In en, this message translates to:
  /// **'No serial port found'**
  String get devicePortNone;

  /// No description provided for @devicePortSelect.
  ///
  /// In en, this message translates to:
  /// **'Select a port'**
  String get devicePortSelect;

  /// No description provided for @devicePortRescan.
  ///
  /// In en, this message translates to:
  /// **'Rescan serial ports'**
  String get devicePortRescan;

  /// No description provided for @devicePortHint.
  ///
  /// In en, this message translates to:
  /// **'Attach the board with its USB port and rescan. It appears as a serial device from Espressif.'**
  String get devicePortHint;

  /// No description provided for @devicePortCount.
  ///
  /// In en, this message translates to:
  /// **'{boards, plural, =0{No Espressif board} =1{1 Espressif board} other{{boards} Espressif boards}} on {ports, plural, =1{1 serial port} other{{ports} serial ports}}'**
  String devicePortCount(int boards, int ports);

  /// No description provided for @deviceConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get deviceConnect;

  /// No description provided for @deviceDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get deviceDisconnect;

  /// No description provided for @deviceConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get deviceConnected;

  /// No description provided for @deviceConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get deviceConnecting;

  /// No description provided for @deviceDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get deviceDisconnected;

  /// No description provided for @deviceError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get deviceError;

  /// No description provided for @deviceUptime.
  ///
  /// In en, this message translates to:
  /// **'Uptime'**
  String get deviceUptime;

  /// No description provided for @deviceFreeHeap.
  ///
  /// In en, this message translates to:
  /// **'Free heap'**
  String get deviceFreeHeap;

  /// No description provided for @deviceTemperature.
  ///
  /// In en, this message translates to:
  /// **'Chip temperature'**
  String get deviceTemperature;

  /// No description provided for @deviceBootButton.
  ///
  /// In en, this message translates to:
  /// **'BOOT button'**
  String get deviceBootButton;

  /// No description provided for @deviceButtonDown.
  ///
  /// In en, this message translates to:
  /// **'held down'**
  String get deviceButtonDown;

  /// No description provided for @deviceButtonUp.
  ///
  /// In en, this message translates to:
  /// **'released'**
  String get deviceButtonUp;

  /// No description provided for @deviceDetections.
  ///
  /// In en, this message translates to:
  /// **'Latest detections'**
  String get deviceDetections;

  /// No description provided for @deviceCamera.
  ///
  /// In en, this message translates to:
  /// **'On-device camera'**
  String get deviceCamera;

  /// No description provided for @deviceCameraNothing.
  ///
  /// In en, this message translates to:
  /// **'no hits yet'**
  String get deviceCameraNothing;

  /// No description provided for @deviceCameraHits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hit} other{{count} hits}}, {percent} %'**
  String deviceCameraHits(int count, int percent);

  /// No description provided for @devicePing.
  ///
  /// In en, this message translates to:
  /// **'Ping (last id {id})'**
  String devicePing(String id);

  /// No description provided for @deviceLedNote.
  ///
  /// In en, this message translates to:
  /// **'The board shows any colour as on and black as off. A detection flashes the LED for 120 to 300 ms.'**
  String get deviceLedNote;

  /// No description provided for @deviceWebSerialAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a board'**
  String get deviceWebSerialAdd;

  /// No description provided for @deviceWebSerialHint.
  ///
  /// In en, this message translates to:
  /// **'Add the board: the browser asks which serial port this page may open.'**
  String get deviceWebSerialHint;

  /// No description provided for @cameraResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get cameraResolution;

  /// No description provided for @cameraFrameRate.
  ///
  /// In en, this message translates to:
  /// **'Frame rate'**
  String get cameraFrameRate;

  /// No description provided for @cameraDetection.
  ///
  /// In en, this message translates to:
  /// **'Detection'**
  String get cameraDetection;

  /// Rail entry and heading of the assistant's pages.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get assistantNav;

  /// No description provided for @aiSettings.
  ///
  /// In en, this message translates to:
  /// **'Model and settings'**
  String get aiSettings;

  /// No description provided for @aiSourceEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Endpoint'**
  String get aiSourceEndpoint;

  /// No description provided for @aiSourceLocal.
  ///
  /// In en, this message translates to:
  /// **'Local model'**
  String get aiSourceLocal;

  /// No description provided for @aiProvider.
  ///
  /// In en, this message translates to:
  /// **'Execution provider'**
  String get aiProvider;

  /// No description provided for @aiBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'Base URL (without /v1)'**
  String get aiBaseUrl;

  /// No description provided for @aiModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get aiModel;

  /// No description provided for @aiApiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get aiApiKey;

  /// No description provided for @aiSystemPrompt.
  ///
  /// In en, this message translates to:
  /// **'System prompt'**
  String get aiSystemPrompt;

  /// No description provided for @aiMaxTokens.
  ///
  /// In en, this message translates to:
  /// **'Maximum new tokens'**
  String get aiMaxTokens;

  /// No description provided for @aiTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get aiTemperature;

  /// No description provided for @aiSeed.
  ///
  /// In en, this message translates to:
  /// **'Seed (empty: a fresh answer each time)'**
  String get aiSeed;

  /// No description provided for @aiJsonSchema.
  ///
  /// In en, this message translates to:
  /// **'JSON schema for the answer (empty: free text)'**
  String get aiJsonSchema;

  /// No description provided for @aiStop.
  ///
  /// In en, this message translates to:
  /// **'Stop strings, one per line'**
  String get aiStop;

  /// No description provided for @aiClear.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get aiClear;

  /// Shown when the language model directory does not load (kind model_load_failed).
  ///
  /// In en, this message translates to:
  /// **'The model could not be loaded; check the model folder.'**
  String get aiErrorModelLoad;

  /// Shown when the execution provider is missing (kind provider_unavailable).
  ///
  /// In en, this message translates to:
  /// **'The chosen device is not available here; pick CPU.'**
  String get aiErrorProvider;

  /// Shown when the endpoint is unreachable or answers an error status.
  ///
  /// In en, this message translates to:
  /// **'The server did not answer properly; check its address and that it runs.'**
  String get aiErrorEndpoint;

  /// Shown when the endpoint does not connect or answer in time (kind endpoint_timed_out).
  ///
  /// In en, this message translates to:
  /// **'The server took too long to answer; try again, or a shorter question.'**
  String get aiErrorTimedOut;

  /// Shown when generation fails (kind generation_failed).
  ///
  /// In en, this message translates to:
  /// **'The model stopped with an error while answering.'**
  String get aiErrorGeneration;

  /// Shown when the messages or options are invalid (kind invalid_options).
  ///
  /// In en, this message translates to:
  /// **'The request was refused; check the settings.'**
  String get aiErrorInvalid;

  /// Shown when the prompt and the token budget pass the model's context (kind context_length_exceeded).
  ///
  /// In en, this message translates to:
  /// **'The conversation is too long for the model; clear it or allow fewer new tokens.'**
  String get aiErrorContextLength;

  /// Shown when the model ran and said nothing (kind no_answer); the detail names the way out.
  ///
  /// In en, this message translates to:
  /// **'The model gave no answer; ask again or put the question differently.'**
  String get aiErrorNoAnswer;

  /// No description provided for @cameraDetectionStart.
  ///
  /// In en, this message translates to:
  /// **'Detect on my camera'**
  String get cameraDetectionStart;

  /// No description provided for @aiAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get aiAdvanced;

  /// No description provided for @aiTopK.
  ///
  /// In en, this message translates to:
  /// **'Top-k (0 keeps every token)'**
  String get aiTopK;

  /// No description provided for @aiBrowserExamples.
  ///
  /// In en, this message translates to:
  /// **'Try one:'**
  String get aiBrowserExamples;

  /// No description provided for @aiModelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Language models on this device'**
  String get aiModelsTitle;

  /// No description provided for @aiModelsNote.
  ///
  /// In en, this message translates to:
  /// **'Downloaded from the release OxidANT\'s model lock names and checked by SHA-256 before it is unpacked.'**
  String get aiModelsNote;

  /// No description provided for @aiModelSizeUnknown.
  ///
  /// In en, this message translates to:
  /// **'{name}: size not known yet'**
  String aiModelSizeUnknown(String name);

  /// No description provided for @aiModelDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get aiModelDownload;

  /// No description provided for @aiModelUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get aiModelUse;

  /// No description provided for @aiModelInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get aiModelInUse;

  /// No description provided for @aiModelCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get aiModelCancel;

  /// No description provided for @aiModelDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading and checking: {done} of {total} MB'**
  String aiModelDownloading(int done, String total);

  /// No description provided for @aiModelNone.
  ///
  /// In en, this message translates to:
  /// **'Download a model first'**
  String get aiModelNone;

  /// No description provided for @aiModelFailedCancelled.
  ///
  /// In en, this message translates to:
  /// **'The download was cancelled; nothing was kept.'**
  String get aiModelFailedCancelled;

  /// No description provided for @aiAgentNote.
  ///
  /// In en, this message translates to:
  /// **'The agent reads the status of the camera, the detection and the board. It asks before every change.'**
  String get aiAgentNote;

  /// No description provided for @aiAgentPrompt.
  ///
  /// In en, this message translates to:
  /// **'Ask the agent'**
  String get aiAgentPrompt;

  /// No description provided for @aiAgentEndpoint.
  ///
  /// In en, this message translates to:
  /// **'the endpoint {url} ({model})'**
  String aiAgentEndpoint(String url, String model);

  /// No description provided for @aiAgentAnsweredBy.
  ///
  /// In en, this message translates to:
  /// **'Answered by {source}'**
  String aiAgentAnsweredBy(String source);

  /// No description provided for @aiAnswersFrom.
  ///
  /// In en, this message translates to:
  /// **'Answers come from {source}.'**
  String aiAnswersFrom(String source);

  /// No description provided for @boardHeading.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get boardHeading;

  /// No description provided for @statusLedLabel.
  ///
  /// In en, this message translates to:
  /// **'Status LED'**
  String get statusLedLabel;

  /// No description provided for @applyButton.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyButton;

  /// No description provided for @pulseButton.
  ///
  /// In en, this message translates to:
  /// **'Pulse 0.5 s'**
  String get pulseButton;

  /// No description provided for @offButton.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get offButton;

  /// Screen-reader label of the detection overlay
  ///
  /// In en, this message translates to:
  /// **'{count} found: {objects}'**
  String detectionSummary(int count, String objects);

  /// No description provided for @detectionNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get detectionNone;

  /// No description provided for @profilingPartPreprocess.
  ///
  /// In en, this message translates to:
  /// **'Prepare the input'**
  String get profilingPartPreprocess;

  /// No description provided for @profilingPartModel.
  ///
  /// In en, this message translates to:
  /// **'Run the model'**
  String get profilingPartModel;

  /// No description provided for @profilingPartPostprocess.
  ///
  /// In en, this message translates to:
  /// **'Decode the output'**
  String get profilingPartPostprocess;

  /// No description provided for @profilingMedian.
  ///
  /// In en, this message translates to:
  /// **'Median'**
  String get profilingMedian;
}

class _AnthologyLocalizationsDelegate
    extends LocalizationsDelegate<AnthologyLocalizations> {
  const _AnthologyLocalizationsDelegate();

  @override
  Future<AnthologyLocalizations> load(Locale locale) {
    return SynchronousFuture<AnthologyLocalizations>(
      lookupAnthologyLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AnthologyLocalizationsDelegate old) => false;
}

AnthologyLocalizations lookupAnthologyLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AnthologyLocalizationsDe();
    case 'en':
      return AnthologyLocalizationsEn();
    case 'fr':
      return AnthologyLocalizationsFr();
  }

  throw FlutterError(
    'AnthologyLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

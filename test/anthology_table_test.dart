import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:anthology/Media/DataTable/anthology_table.dart';
import 'package:anthology/Media/DataTable/csv_collection.dart';
import 'package:anthology/Media/DataTable/csv_data_list.dart';
import 'package:anthology/Media/DataTable/datacell_content_strategies.dart';
import 'package:anthology/Media/DataTable/table_data.dart';
import 'package:anthology/Pages/csv_collection_page.dart';
import 'package:anthology/Widgets/Status/status_widgets.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/locale_helpers.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:anthology/my_two_cents_config.dart';

import 'support/test_app_attributes.dart';

class _Row extends TableData {
  _Row(this.cells);
  final List<String> cells;

  @override
  List<String> getCells() => cells;
}

const _text = DataCellContentStrategies.text;
const _link = DataCellContentStrategies.textButton;

AnthologyTable<_Row> _table(
  List<_Row> data, {
  List<DataCellContentStrategies> kinds = const [_text, _text],
  List<double> spacing = const [0.4, 0.4],
  int sortColumnIndex = 0,
  bool sortOnLoaded = false,
  bool isAscending = false,
  Widget? header,
}) => AnthologyTable<_Row>(
  dataCategories: [for (var i = 0; i < kinds.length; i++) 'Column $i'],
  title: 'Books',
  description: 'Worth reading',
  data: data,
  spacing: spacing,
  dataCellContentStrategies: kinds,
  entryRedirectText: 'Open',
  sortColumnIndex: sortColumnIndex,
  sortOnLoaded: sortOnLoaded,
  isAscending: isAscending,
  header: header,
);

/// Hosts [child] on a desktop-sized page under a router, so a link cell can navigate.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 1600,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = Size(width, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(body: SingleChildScrollView(child: child)),
      ),
      GoRoute(path: '/review', builder: (_, _) => const Text('the review')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      locale: locale,
      supportedLocales: AnthologyLocalizations.supportedLocales,
      localizationsDelegates: anthologyLocalizationsDelegates,
      builder: anthologyMaterialBuilder,
    ),
  );
  await tester.pumpAndSettle();
}

DataTable _shownTable(WidgetTester tester) =>
    tester.widget<DataTable>(find.byType(DataTable));

List<DataRow> _rows(WidgetTester tester) => _shownTable(tester).rows;

SizedBox _box(DataCell cell) => (cell.child as Padding).child! as SizedBox;

/// What the first cell of each row shows, top to bottom.
List<String> _firstColumn(WidgetTester tester) => [
  for (final row in _rows(tester)) (_box(row.cells.first).child! as Text).data!,
];

List<_Row> _books() => [
  _Row(['Dune', '1965']),
  _Row(['Anathem', '2008']),
  _Row(['Hyperion', '1989']),
];

void main() {
  testWidgets('a long list narrows to the rows holding every word typed', (
    tester,
  ) async {
    final List<_Row> rows = [
      ..._books(),
      for (var i = 0; i < 10; i++) _Row(['Filler $i', '2000']),
    ];
    await _pump(tester, _table(rows));
    expect(find.byType(TextField), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ANA 2008');
    await tester.pumpAndSettle();
    expect(_firstColumn(tester), ['Anathem']);

    await tester.enterText(find.byType(TextField), 'filler 2000');
    await tester.pumpAndSettle();
    expect(_firstColumn(tester), hasLength(10));
    expect(find.byTooltip('Next page'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nowhere');
    await tester.pumpAndSettle();
    expect(find.byType(DataTable), findsNothing);
    expect(find.text('Nothing matches.'), findsOneWidget);
  });

  testWidgets('the search leaves out where a link leads', (tester) async {
    await _pump(
      tester,
      _table(
        [
          for (var i = 0; i < 11; i++)
            _Row(['Book $i', i == 0 ? '/review' : '']),
        ],
        kinds: const [_text, _link],
      ),
    );
    await tester.enterText(find.byType(TextField), 'review');
    await tester.pumpAndSettle();
    expect(find.text('Nothing matches.'), findsOneWidget);
  });

  testWidgets('a list of one page has no search field', (tester) async {
    await _pump(tester, _table(_books()));
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('rows keep the order they came in until sorted', (tester) async {
    await _pump(tester, _table(_books()));
    expect(_firstColumn(tester), ['Dune', 'Anathem', 'Hyperion']);
  });

  testWidgets('sorted on load by its column, descending unless asked', (
    tester,
  ) async {
    await _pump(
      tester,
      _table(_books(), sortColumnIndex: 1, sortOnLoaded: true),
    );
    expect(_firstColumn(tester), ['Anathem', 'Hyperion', 'Dune']);
    await _pump(
      tester,
      _table(
        _books(),
        sortColumnIndex: 1,
        sortOnLoaded: true,
        isAscending: true,
      ),
    );
    expect(_firstColumn(tester), ['Dune', 'Hyperion', 'Anathem']);
  });

  testWidgets('a header tap sorts the way its arrow points', (tester) async {
    await _pump(tester, _table(_books()));
    await tester.tap(find.text('Column 0'));
    await tester.pumpAndSettle();
    expect(_shownTable(tester).sortAscending, isTrue);
    expect(_firstColumn(tester), ['Anathem', 'Dune', 'Hyperion']);
    await tester.tap(find.text('Column 0'));
    await tester.pumpAndSettle();
    expect(_shownTable(tester).sortAscending, isFalse);
    expect(_firstColumn(tester), ['Hyperion', 'Dune', 'Anathem']);
  });

  testWidgets('a table sorted on load sorts by the column tapped next', (
    tester,
  ) async {
    final books = _books();
    await _pump(tester, _table(books, sortColumnIndex: 1, sortOnLoaded: true));
    await tester.tap(find.text('Column 0'));
    await tester.pumpAndSettle();
    expect(_shownTable(tester).sortColumnIndex, 0);
    expect(_firstColumn(tester), ['Anathem', 'Dune', 'Hyperion']);
    // The caller's list is shown sorted, never reordered.
    expect(books.map((b) => b.cells.first), ['Dune', 'Anathem', 'Hyperion']);
  });

  testWidgets(
    'each cell takes its own column, also when two cells hold the same text',
    (tester) async {
      await _pump(
        tester,
        _table(
          [
            _Row(['', '', '/review']),
          ],
          kinds: const [_text, _link, _link],
          spacing: const [0.1, 0.2, 0.3],
        ),
      );
      final cells = _rows(tester).single.cells;
      final widths = [for (final c in cells) _box(c).width!];
      expect(widths[1] / widths[0], closeTo(2, 1e-9));
      expect(widths[2] / widths[0], closeTo(3, 1e-9));
      // An empty link cell shows nothing to press; a filled one opens its route.
      expect(_box(cells[1]).child, isA<Text>());
      await tester.tap(find.widgetWithText(TextButton, 'Open'));
      await tester.pumpAndSettle();
      expect(find.text('the review'), findsOneWidget);
    },
  );

  testWidgets('on a phone each row is an entry, with every cell in view', (
    tester,
  ) async {
    await _pump(
      tester,
      width: 360,
      _table(
        [
          _Row(['Dune', 'A desert planet', '978-3', '/review']),
          for (var i = 0; i < 10; i++) _Row(['Book $i', '', '', '']),
        ],
        kinds: const [_text, _text, _text, _link],
        spacing: const [0.2, 0.2, 0.2, 0.2],
      ),
    );
    expect(find.byType(DataTable), findsNothing);
    expect(find.text('A desert planet'), findsOneWidget);
    expect(find.text('Column 2: 978-3'), findsOneWidget);
    expect(find.text('Book 8'), findsOneWidget);
    expect(find.text('Book 9'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('Book 9'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('the review'), findsOneWidget);
  });

  group('CsvDataList', () {
    testWidgets(
      'shows the file\'s header row as columns and the rest as rows',
      (tester) async {
        await _pump(
          tester,
          _CsvBooks(
            _Bundle({'books.csv': 'Title,Year\nDune,1965\nAnathem,2008\n'}),
          ),
        );
        expect(find.text('Title'), findsOneWidget);
        expect(find.text('Year'), findsOneWidget);
        expect(_firstColumn(tester), ['Dune', 'Anathem']);
      },
    );

    testWidgets(
      'a file that does not load says so in a sentence, with the error under it',
      (tester) async {
        await _pump(tester, _CsvBooks(_Bundle({})));
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byType(StatusNotice), findsOneWidget);
        expect(
          find.textContaining('This list could not be loaded'),
          findsOneWidget,
        );
        expect(find.textContaining('books.csv'), findsOneWidget);
      },
    );
  });

  group('CsvCollectionList', () {
    testWidgets('a cell shows what its column makes of it', (tester) async {
      await _pump(
        tester,
        _collection('Name,Genre,Rest\nAlien,Horror;Film,1979\n', const [
          CsvColumn(width: 0.1),
          CsvColumn(width: 0.2, format: _spaced),
          CsvColumn(width: 0.3),
        ]),
      );
      expect(find.text('Genre'), findsOneWidget);
      final cells = _rows(tester).single.cells;
      expect(
        [for (final cell in cells) (_box(cell).child! as Text).data],
        ['Alien', 'Horror, Film', '1979'],
      );
      expect(_box(cells[2]).width! / _box(cells[0]).width!, closeTo(3, 1e-9));
    });

    testWidgets('a review links the row of its title and leads the list', (
      tester,
    ) async {
      await _pump(
        tester,
        _collection('Title,Comment\nEmma,ignored\nDune,ignored\n', [
          const CsvColumn(width: 0.5),
          CsvColumn.review(width: 0.5, reviews: [_review('Dune')]),
        ], sortedBy: 1),
      );
      expect(_firstColumn(tester), ['Dune', 'Emma']);
      expect(find.text('ignored'), findsNothing);
      expect(find.text('Article'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Read more'));
      await tester.pumpAndSettle();
      expect(find.text('the review'), findsOneWidget);
    });

    testWidgets('without a column to sort by, the file keeps its order', (
      tester,
    ) async {
      await _pump(
        tester,
        _collection('Title\nEmma\nDune\nHamlet\n', const [CsvColumn(width: 1)]),
      );
      expect(_firstColumn(tester), ['Emma', 'Dune', 'Hamlet']);
    });

    testWidgets('the header is made of the cells the table shows', (
      tester,
    ) async {
      await _pump(
        tester,
        _collection('Author,Quote\nAda,a;b\nAlan,c\n', const [
          CsvColumn(width: 0.5),
          CsvColumn(width: 0.5, format: _spaced),
        ], headerBuilder: (_, rows) => Text('$rows')),
      );
      expect(find.text('[[Ada, a, b], [Alan, c]]'), findsOneWidget);
    });

    testWidgets('a row without all its cells is reported, not guessed', (
      tester,
    ) async {
      await _pump(
        tester,
        _collection('Title,Year\nDune\n', const [
          CsvColumn(width: 0.5),
          CsvColumn(width: 0.5),
        ]),
      );
      expect(find.byType(StatusNotice), findsOneWidget);
      expect(find.byType(DataTable), findsNothing);
    });

    testWidgets('another collection in its place brings its own rows', (
      tester,
    ) async {
      final _Bundle files = _Bundle({
        'books.csv': 'Title,Year\nDune,1965\n',
        'films.csv': 'Name\nAlien\n',
      });
      final ValueNotifier<CsvCollection> shown = ValueNotifier<CsvCollection>(
        _described('books.csv', const [
          CsvColumn(width: 0.5),
          CsvColumn(width: 0.5),
        ]),
      );
      addTearDown(shown.dispose);
      await _pump(
        tester,
        ValueListenableBuilder<CsvCollection>(
          valueListenable: shown,
          builder: (_, CsvCollection collection, _) =>
              CsvCollectionList(collection: collection, assetBundle: files),
        ),
      );
      expect(_firstColumn(tester), ['Dune']);
      shown.value = _described('films.csv', const [CsvColumn(width: 1)]);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_firstColumn(tester), ['Alien']);
    });

    testWidgets('its page has the texts of the app\'s language', (
      tester,
    ) async {
      tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'flutter/assets',
        (_) async => ByteData.sublistView(utf8.encode('Titel\nDune\n')),
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMessageHandler(
          'flutter/assets',
          null,
        ),
      );
      final AnimationController rail = AnimationController(vsync: tester);
      addTearDown(rail.dispose);
      final (appAttributes, footer) = testAppAttributes(rail);
      await _pump(
        tester,
        locale: const Locale('de'),
        SizedBox(
          height: 900,
          child: CsvCollectionPage(
            appAttributes: appAttributes,
            footer: footer,
            collection: _described('page.csv', const [CsvColumn(width: 1)]),
          ),
        ),
      );
      expect(find.text('Bücher'), findsOneWidget);
      expect(find.text('Gelesen'), findsOneWidget);
      expect(_firstColumn(tester), ['Dune']);
    });
  });

  testWidgets('shows a header between the heading and the search', (
    tester,
  ) async {
    final List<_Row> many = [
      for (var i = 0; i < 12; i++) _Row(['r$i', 'x']),
    ];
    await _pump(tester, _table(many, header: const Text('the header')));
    final double header = tester.getTopLeft(find.text('the header')).dy;
    expect(header, greaterThan(tester.getTopLeft(find.text('Books')).dy));
    expect(header, lessThan(tester.getTopLeft(find.byType(TextField)).dy));
  });
}

String _spaced(String cell) => cell.replaceAll(';', ', ');

MyTwoCentsConfig _review(String mediaTitle) =>
    MyTwoCentsConfig.fromJsonFile(<String, dynamic>{
      'routingName': '/review',
      'filePath': 'review.md',
      'imageDir': 'images',
      'mediaTitle': mediaTitle,
      'fileBaseDir': 'files/',
    });

CsvCollection _described(
  String dataFilePath,
  List<CsvColumn> columns, {
  int? sortedBy,
  Widget Function(BuildContext, List<List<String>>)? headerBuilder,
}) => CsvCollection(
  dataFilePath: dataFilePath,
  titleBuilder: (BuildContext context) =>
      localizedValue(context, de: 'Bücher', en: 'Books'),
  descriptionBuilder: (BuildContext context) =>
      localizedValue(context, de: 'Gelesen', en: 'Read'),
  columns: columns,
  sortedBy: sortedBy,
  headerBuilder: headerBuilder,
);

/// The list of a collection whose file holds [csv].
CsvCollectionList _collection(
  String csv,
  List<CsvColumn> columns, {
  int? sortedBy,
  Widget Function(BuildContext, List<List<String>>)? headerBuilder,
}) => CsvCollectionList(
  collection: _described(
    'list.csv',
    columns,
    sortedBy: sortedBy,
    headerBuilder: headerBuilder,
  ),
  assetBundle: _Bundle({'list.csv': csv}),
);

/// An asset bundle that holds [files] as text and nothing else.
class _Bundle extends CachingAssetBundle {
  _Bundle(this.files);
  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async {
    final text = files[key];
    if (text == null) throw FlutterError('no asset $key');
    return ByteData.sublistView(utf8.encode(text));
  }
}

class _CsvBooks extends CsvDataList {
  const _CsvBooks(AssetBundle bundle)
    : super(
        dataFilePath: 'books.csv',
        title: 'Books',
        description: 'Worth reading',
        entryRedirectText: 'Open',
        assetBundle: bundle,
      );

  @override
  State<_CsvBooks> createState() => _CsvBooksState();
}

class _CsvBooksState extends CsvDataListState<_Row, _CsvBooks> {
  @override
  Future<(List<_Row>, List<String>)> convertRawCSVDataToFinalLayout(
    List<List<dynamic>> csvListData,
  ) async => (
    [
      for (final line in csvListData.skip(1))
        _Row([for (final v in line) '$v']),
    ],
    [for (final v in csvListData.first) '$v'],
  );

  @override
  List<double> getSpacing(bool isMobileDevice) => const [0.4, 0.4];

  @override
  List<DataCellContentStrategies> getDataCellContentStrategies() => const [
    _text,
    _text,
  ];
}

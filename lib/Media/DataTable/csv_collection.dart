import 'package:anthology/Media/DataTable/csv_data_list.dart';
import 'package:anthology/Media/DataTable/datacell_content_strategies.dart';
import 'package:anthology/Media/DataTable/table_data.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/my_two_cents_config.dart';
import 'package:material_ui/material_ui.dart';

/// One column of a [CsvCollection]: its share of the table's width and what its cells show.
class CsvColumn {
  /// Shows the file's own cell, as [format] changes it.
  const CsvColumn({required this.width, this.format}) : reviews = null;

  /// Links a row to the review of [reviews] whose media title is the row's first cell; the file's own cell is not read.
  const CsvColumn.review({
    required this.width,
    required List<MyTwoCentsConfig> this.reviews,
  }) : format = null;

  final double width;
  final String Function(String cell)? format;
  final List<MyTwoCentsConfig>? reviews;

  /// What the column shows of [row] at its place [index]: a text, or the route of the review.
  String _cellOf(List<dynamic> row, int index) {
    if (reviews case final List<MyTwoCentsConfig> reviews) {
      final String title = '${row.first}';
      return reviews
              .where((MyTwoCentsConfig review) => review.mediaTitle == title)
              .firstOrNull
              ?.routingName ??
          '';
    }
    final String cell = '${row[index]}';
    return format?.call(cell) ?? cell;
  }
}

/// A CSV file shown as a table; the file's first row names the columns.
class CsvCollection {
  const CsvCollection({
    required this.dataFilePath,
    required this.titleBuilder,
    required this.descriptionBuilder,
    required this.columns,
    this.sortedBy,
    this.headerBuilder,
  });

  final String dataFilePath;
  final String Function(BuildContext) titleBuilder;
  final String Function(BuildContext) descriptionBuilder;

  /// One for each column of the file, in its order.
  final List<CsvColumn> columns;

  /// The column that orders the rows at first, last value on top, so the rows with a review lead; the file's order when null.
  final int? sortedBy;

  /// What stands above the table, made of the cells it shows.
  final Widget Function(BuildContext context, List<List<String>> rows)?
  headerBuilder;
}

/// A [CsvCollection] as a searchable table, or a notice when its file cannot be read.
class CsvCollectionList extends StatelessWidget {
  const CsvCollectionList({
    super.key,
    required this.collection,
    this.assetBundle,
  });

  final CsvCollection collection;
  final AssetBundle? assetBundle;

  @override
  Widget build(BuildContext context) => _CollectionTable(
    // Rows of one file never meet the columns of another.
    key: ValueKey<String>(collection.dataFilePath),
    collection: collection,
    title: collection.titleBuilder(context),
    description: collection.descriptionBuilder(context),
    entryRedirectText: AnthologyLocalizations.of(context)!.entryRedirectText,
    assetBundle: assetBundle,
  );
}

class _CollectionTable extends CsvDataList {
  _CollectionTable({
    super.key,
    required this.collection,
    required super.title,
    required super.description,
    required super.entryRedirectText,
    super.assetBundle,
  }) : super(
         dataFilePath: collection.dataFilePath,
         sortColumnIndex: collection.sortedBy ?? 0,
         sortOnLoaded: collection.sortedBy != null,
       );

  final CsvCollection collection;

  @override
  State<_CollectionTable> createState() => _CollectionTableState();
}

class _CollectionRow extends TableData {
  _CollectionRow(this.cells);

  final List<String> cells;

  @override
  List<String> getCells() => cells;
}

class _CollectionTableState
    extends CsvDataListState<_CollectionRow, _CollectionTable> {
  List<CsvColumn> get _columns => widget.collection.columns;

  @override
  Future<(List<_CollectionRow>, List<String>)> convertRawCSVDataToFinalLayout(
    List<List<dynamic>> csvListData,
  ) async => (
    <_CollectionRow>[
      for (final List<dynamic> row in csvListData.skip(1))
        _CollectionRow(<String>[
          for (final (int index, CsvColumn column) in _columns.indexed)
            column._cellOf(row, index),
        ]),
    ],
    List<String>.from(csvListData.first),
  );

  @override
  Widget? buildHeader(BuildContext context, List<_CollectionRow> data) =>
      widget.collection.headerBuilder?.call(context, <List<String>>[
        for (final _CollectionRow row in data) row.cells,
      ]);

  @override
  List<double> getSpacing(bool isMobileDevice) => <double>[
    for (final CsvColumn column in _columns) column.width,
  ];

  @override
  List<DataCellContentStrategies> getDataCellContentStrategies() =>
      <DataCellContentStrategies>[
        for (final CsvColumn column in _columns)
          column.reviews == null
              ? DataCellContentStrategies.text
              : DataCellContentStrategies.textButton,
      ];
}

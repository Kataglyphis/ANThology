import 'dart:math';

import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:anthology/Media/DataTable/datacell_content_strategies.dart';
import 'package:anthology/Media/DataTable/table_data.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/l10n/anthology_localizations.dart';

/// A sortable, paged table under a [PageHeader]; on a phone each row is a short entry instead, so nothing is cut off.
///
/// A list longer than one page gets a search field: a row stays when every word typed appears in one of its cells.
class AnthologyTable<T extends TableData> extends StatefulWidget {
  const AnthologyTable({
    super.key,
    required this.dataCategories,
    required this.title,
    required this.description,
    required this.data,
    required this.spacing,
    required this.dataCellContentStrategies,
    required this.entryRedirectText,
    this.sortColumnIndex = 0,
    this.sortOnLoaded = false,
    this.isAscending = false,
    this.header,
  });
  final String title;
  final String entryRedirectText;
  final List<double> spacing;
  final List<String> dataCategories;
  final List<DataCellContentStrategies> dataCellContentStrategies;
  final List<T> data;
  final String description;
  final bool sortOnLoaded;
  final int sortColumnIndex;
  final bool isAscending;

  /// Shown between the page's heading and the search field.
  final Widget? header;
  @override
  AnthologyTableState<T> createState() => AnthologyTableState<T>();
}

class AnthologyTableState<T extends TableData>
    extends State<AnthologyTable<T>> {
  late int sortColumnIndex = widget.sortColumnIndex;
  late bool isAscending = widget.isAscending;

  /// Rows keep the order they came in until sorted on load or by a header tap.
  late bool _sorted = widget.sortOnLoaded;

  String _query = '';

  /// Whether every word of [_query] appears, case ignored, in some cell of [row]; a link's route does not count.
  bool _matches(T row) {
    final List<String> words = _query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return true;
    final String text = <String>[
      for (final (int column, String entry) in row.getCells().indexed)
        if (!_isLink(column, entry)) entry.toLowerCase(),
    ].join('\n');
    return words.every(text.contains);
  }

  /// The rows in the order shown, narrowed by the search; the caller's list is never reordered.
  List<T> sortedRows() {
    final rows = widget.data.where(_matches).toList();
    if (_sorted) {
      rows.sort((data1, data2) {
        final order = data1.getCells()[sortColumnIndex].compareTo(
          data2.getCells()[sortColumnIndex],
        );
        return isAscending ? order : -order;
      });
    }
    return rows;
  }

  static const double _columnGap = 24;

  /// Below this width the columns have no room side by side.
  static const double _tableFrom = 600;
  static const int _rowsPerPage = 10;

  int _page = 0;

  bool _isLink(int column, String entry) =>
      entry.isNotEmpty &&
      widget.dataCellContentStrategies[column] ==
          DataCellContentStrategies.textButton;

  Widget _link(String route) => Transform.translate(
    // The link's text lines up with its column, its press area reaches past it.
    offset: const Offset(-12, 0),
    child: TextButton(
      onPressed: () => context.go(route),
      child: Text(widget.entryRedirectText),
    ),
  );

  List<DataRow> _dataRows(List<T> rows, List<double> widths) => <DataRow>[
    for (final T row in rows)
      DataRow(
        cells: <DataCell>[
          for (final (int column, String entry) in row.getCells().indexed)
            DataCell(
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: SizedBox(
                  width: widths[column],
                  child: _isLink(column, entry)
                      ? Align(
                          alignment: AlignmentDirectional.centerStart,
                          // The row's height is open, and an Align would fill it.
                          heightFactor: 1,
                          child: _link(entry),
                        )
                      : Text(entry),
                ),
              ),
            ),
        ],
      ),
  ];

  Widget _table(BuildContext context, List<T> rows, double width) {
    final ThemeData theme = Theme.of(context);
    final double room =
        width - _columnGap * (widget.dataCategories.length - 1) - 1;
    final double shares = widget.spacing.fold(0, (double a, double b) => a + b);
    return SingleChildScrollView(
      // Only a text size that widens a header past its column needs it.
      scrollDirection: Axis.horizontal,
      child: DataTable(
        horizontalMargin: 0,
        columnSpacing: _columnGap,
        dataRowMaxHeight: double.infinity,
        sortColumnIndex: sortColumnIndex,
        sortAscending: isAscending,
        columns: <DataColumn>[
          for (final (int index, String column)
              in widget.dataCategories.indexed)
            DataColumn(
              label: Text(
                // A CSV names its link column in one language only.
                widget.dataCellContentStrategies[index] ==
                        DataCellContentStrategies.textButton
                    ? AnthologyLocalizations.of(context)?.columnArticle ??
                          column
                    : column,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              onSort: (int columnIndex, bool ascending) => setState(() {
                sortColumnIndex = columnIndex;
                isAscending = ascending;
                _sorted = true;
                _page = 0;
              }),
            ),
        ],
        rows: _dataRows(rows, <double>[
          for (final double share in widget.spacing) room * share / shares,
        ]),
      ),
    );
  }

  Widget _entry(BuildContext context, List<String> cells) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(cells.first, style: theme.textTheme.titleMedium),
          for (final (int column, String entry) in cells.indexed.skip(1))
            if (_isLink(column, entry))
              _link(entry)
            else if (entry.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  // The second column explains itself; a later one, such as an ISBN, needs its name.
                  column == 1
                      ? entry
                      : '${widget.dataCategories[column]}: $entry',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, List<T> rows) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      const Divider(height: 1),
      for (final T row in rows) ...<Widget>[
        _entry(context, row.getCells()),
        const Divider(height: 1),
      ],
    ],
  );

  Widget _pager(BuildContext context, int first, int end, int count) {
    final MaterialLocalizations l10n = MaterialLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        Text(l10n.pageRowsInfoTitle(first + 1, end, count, false)),
        const SizedBox(width: 8),
        IconButton(
          tooltip: l10n.previousPageTooltip,
          onPressed: first == 0 ? null : () => setState(() => _page--),
          icon: const Icon(Icons.chevron_left),
        ),
        IconButton(
          tooltip: l10n.nextPageTooltip,
          onPressed: end == count ? null : () => setState(() => _page++),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _search(BuildContext context) {
    final AnthologyLocalizations? l10n = AnthologyLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: TextField(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: l10n?.searchList ?? 'Search the list',
            filled: true,
            border: OutlineInputBorder(
              borderRadius: kataglyphisCorners,
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (String value) => setState(() {
            _query = value;
            _page = 0;
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<T> all = sortedRows();
    final int first = _page * _rowsPerPage;
    final int end = min(first + _rowsPerPage, all.length);
    final List<T> rows = all.sublist(first, end);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PageHeader(title: widget.title, intro: widget.description),
        ?widget.header,
        if (widget.data.length > _rowsPerPage) _search(context),
        if (all.isEmpty && _query.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              AnthologyLocalizations.of(context)?.searchNothing ??
                  'Nothing matches.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) =>
                constraints.maxWidth < _tableFrom
                ? _list(context, rows)
                : _table(context, rows, constraints.maxWidth),
          ),
        if (all.length > _rowsPerPage) _pager(context, first, end, all.length),
      ],
    );
  }
}

import 'package:csv/csv.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Media/DataTable/anthology_table.dart';
import 'package:anthology/Media/DataTable/anthology_table_info_provider.dart';
import 'package:anthology/Media/DataTable/table_data.dart';
import 'package:flutter/services.dart';

import 'package:anthology/Widgets/Status/status_widgets.dart';
import 'package:anthology/constants.dart';
import 'package:anthology/l10n/anthology_localizations.dart';

abstract class CsvDataList extends StatefulWidget {
  const CsvDataList({
    super.key,
    required this.dataFilePath,
    required this.title,
    required this.description,
    required this.entryRedirectText,
    this.sortColumnIndex = 0,
    this.sortOnLoaded = false,
    this.isAscending = false,
    this.assetBundle,
  });
  final String title;
  final String entryRedirectText;
  final String dataFilePath;
  final String description;
  final bool sortOnLoaded;
  final int sortColumnIndex;
  final bool isAscending;
  final AssetBundle? assetBundle;
}

abstract class CsvDataListState<T extends TableData, U extends CsvDataList>
    extends State<U>
    with AnthologyTableInfoProvider {
  late Future<(List<T>, List<String>)> _rawCsvData;

  Future<(List<T>, List<String>)> convertRawCSVDataToFinalLayout(
    List<List<dynamic>> csvListData,
  );

  /// What a list shows above its table, built from all its rows; nothing by default.
  Widget? buildHeader(BuildContext context, List<T> data) => null;

  @override
  void initState() {
    super.initState();
    _rawCsvData = _loadDataFromCSV();
  }

  @override
  void didUpdateWidget(covariant U oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dataFilePath != widget.dataFilePath ||
        oldWidget.assetBundle != widget.assetBundle) {
      _rawCsvData = _loadDataFromCSV();
    }
  }

  Future<(List<T>, List<String>)> _loadDataFromCSV() async {
    final rawData = await (widget.assetBundle ?? rootBundle).loadString(
      widget.dataFilePath,
    );
    // csv ^7 uses CsvDecoder/CsvCodec; delimiter auto-detection is built in.
    final List<List<dynamic>> csvListData = const CsvDecoder().convert(rawData);
    Future<(List<T>, List<String>)> finalData = convertRawCSVDataToFinalLayout(
      csvListData,
    );
    return finalData;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _rawCsvData,
      builder: (context, data) {
        if (data.hasData) {
          List<T> csvData = data.requireData.$1;
          List<String> dataCategories = data.requireData.$2;
          //maybe now
          double currentWidth = MediaQuery.of(context).size.width;
          bool isMobileDevice = currentWidth <= narrowScreenWidthThreshold;
          return AnthologyTable(
            dataCategories: dataCategories,
            data: csvData,
            title: widget.title,
            entryRedirectText: widget.entryRedirectText,
            description: widget.description,
            sortColumnIndex: widget.sortColumnIndex,
            isAscending: widget.isAscending,
            sortOnLoaded: widget.sortOnLoaded,
            header: buildHeader(context, csvData),
            spacing: getSpacing(isMobileDevice),
            dataCellContentStrategies: getDataCellContentStrategies(),
          );
        } else if (data.hasError) {
          // A sentence for the reader; the raw error only as the second, smaller line.
          return Align(
            alignment: AlignmentDirectional.topStart,
            child: StatusNotice(
              tone: StatusTone.error,
              icon: Icons.error_outline,
              lines: <String>[
                AnthologyLocalizations.of(context)?.dataListLoadError ??
                    'This list could not be loaded.',
                '${data.error}',
              ],
            ),
          );
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}

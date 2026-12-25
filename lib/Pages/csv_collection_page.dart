import 'package:anthology/Media/DataTable/csv_collection.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/app_attributes.dart';
import 'package:material_ui/material_ui.dart';

/// The page of one [CsvCollection].
class CsvCollectionPage extends StatelessWidget {
  const CsvCollectionPage({
    super.key,
    required this.appAttributes,
    required this.footer,
    required this.collection,
  });

  final AppAttributes appAttributes;
  final Footer footer;
  final CsvCollection collection;

  @override
  Widget build(BuildContext context) => ContentPage(
    appAttributes: appAttributes,
    footer: footer,
    builder: (_, _) => CsvCollectionList(collection: collection),
  );
}

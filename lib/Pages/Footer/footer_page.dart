import 'package:material_ui/material_ui.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Media/Markdown/markdown_page.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/app_attributes.dart';

class FooterPage extends StatefulWidget {
  final AppAttributes appAttributes;
  final Footer footer;
  final String filePathDe;
  final String filePathEn;
  const FooterPage({
    super.key,
    required this.appAttributes,
    required this.footer,
    required this.filePathDe,
    required this.filePathEn,
  });
  @override
  State<StatefulWidget> createState() => FooterPageState();
}

class FooterPageState extends State<FooterPage> {
  @override
  Widget build(BuildContext context) {
    return ContentPage(
      appAttributes: widget.appAttributes,
      footer: widget.footer,
      maxWidth: 760,
      builder: (BuildContext context, _) => MarkdownFilePage(
        currentLocale: Localizations.localeOf(context),
        filePathDe: widget.filePathDe,
        filePathEn: widget.filePathEn,
        useLightMode: widget.appAttributes.useLightMode,
      ),
    );
  }
}

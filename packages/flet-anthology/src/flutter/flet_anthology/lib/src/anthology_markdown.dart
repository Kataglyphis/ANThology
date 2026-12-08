import 'package:anthology/Media/Markdown/markdown_page.dart';
import 'package:flet/flet.dart';
import 'package:flutter/widgets.dart';

class AnthologyMarkdownControl extends StatelessWidget {
  final Control control;

  const AnthologyMarkdownControl({super.key, required this.control});

  @override
  Widget build(BuildContext context) {
    return LayoutControl(
      control: control,
      child: AnthologyMarkdownView(markdown: control.getString("value", "")!),
    );
  }
}

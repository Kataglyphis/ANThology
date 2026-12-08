import 'package:flet/flet.dart';
import 'package:flutter/widgets.dart';

import 'anthology_markdown.dart';

class Extension extends FletExtension {
  @override
  Widget? createWidget(Key? key, Control control) {
    switch (control.type) {
      case "AnthologyMarkdown":
        return AnthologyMarkdownControl(key: key, control: control);
      default:
        return null;
    }
  }
}

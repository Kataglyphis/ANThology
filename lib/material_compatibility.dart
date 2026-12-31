import 'dart:math' as math;

import 'package:anthology/Media/Film/film_player.dart';
import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:material_ui/material_ui.dart';

/// ANThology's catalogue and material_ui's framework delegates, for every MaterialApp an ANThology host builds.
const List<LocalizationsDelegate<dynamic>> anthologyLocalizationsDelegates = [
  AnthologyLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

/// A MaterialApp.builder that gives packages still on flutter/material this app's theme and localizations.
Widget anthologyMaterialBuilder(BuildContext context, Widget? child) =>
    // The official bridge is deprecated as temporary: drop it once markdown_widget imports material_ui.
    // ignore: deprecated_member_use
    MaterialUiCompatibilityBridge(child: child ?? const SizedBox.shrink());

/// Markdown in this app's theme, its lists indented for text at [textScaler]; images tap through material_ui, since markdown_widget's own InkWell needs flutter/material's Material.
MarkdownConfig anthologyMarkdownConfig({
  required bool dark,
  required TextScaler textScaler,
  List<WidgetConfig> configs = const [],
}) => (dark ? MarkdownConfig.darkConfig : MarkdownConfig.defaultConfig).copy(
  configs: [
    // The span around a list enlarges its indent: 32 px on the screen at any text size, or room for a two-digit number.
    ListConfig(marginLeft: math.max(24, 32 / _spanScale(textScaler))),
    ...configs,
    const ImgConfig(builder: _markdownImage),
  ],
);

/// Builds the Markdown that [anthologyMarkdownConfig] styles, with its text enlarged once.
final MarkdownGenerator anthologyMarkdownGenerator = MarkdownGenerator(
  richTextBuilder: _scaledOnce,
  generators: [_link],
);

/// [anthologyMarkdownGenerator] for a language model's text: a picture is only its address, since fetching it could carry the conversation to its server.
final MarkdownGenerator modelMarkdownGenerator = MarkdownGenerator(
  richTextBuilder: _scaledOnce,
  generators: [
    _link,
    SpanNodeGeneratorWithTag(
      tag: MarkdownTag.img.name,
      generator: (element, config, _) =>
          _PictureAddress(element.attributes, config.a.style),
    ),
  ],
);

/// The text scale of the page around the Markdown that holds [context], for what is drawn outside it, such as a tooltip.
TextScaler pageTextScalerOf(BuildContext context) =>
    switch (MediaQuery.textScalerOf(context)) {
      _InSpanTextScaler(:final page) => page,
      final TextScaler scaler => scaler,
    };

// Flutter already scales what a WidgetSpan holds (flutter/flutter#126962), and markdown_widget nests one per heading, list and item.
Widget _scaledOnce(InlineSpan span) => Builder(
  builder: (context) {
    final scaler = MediaQuery.textScalerOf(context);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: _InSpanTextScaler(
          pageTextScalerOf(context),
          DefaultTextStyle.of(context).style.fontSize ?? kDefaultFontSize,
        ),
      ),
      child: Text.rich(span, textScaler: scaler),
    );
  },
);

/// How much Flutter enlarges a WidgetSpan in text of [fontSize].
double _spanScale(TextScaler scaler, [double fontSize = kDefaultFontSize]) =>
    scaler.scale(fontSize) / fontSize;

/// What is left of the [page]'s text scale inside a WidgetSpan in text of [spanFontSize]: nothing if the scale is linear.
@immutable
class _InSpanTextScaler extends TextScaler {
  const _InSpanTextScaler(this.page, this.spanFontSize);

  final TextScaler page;
  final double spanFontSize;

  @override
  double scale(double fontSize) =>
      page.scale(fontSize) / _spanScale(page, spanFontSize);

  @override
  double get textScaleFactor => _spanScale(this);

  @override
  bool operator ==(Object other) =>
      other is _InSpanTextScaler &&
      other.page == page &&
      other.spanFontSize == spanFontSize;

  @override
  int get hashCode => Object.hash(page, spanFontSize);
}

/// Marks an image title that holds the asset key of the film behind the image.
const String filmTitlePrefix = 'film:';

Widget _markdownImage(String url, Map<String, String> attributes) {
  final title = attributes['title'] ?? '';
  if (title.startsWith(filmTitlePrefix)) {
    return FilmPlayer(
      film: title.substring(filmTitlePrefix.length),
      still: url,
      title: attributes['alt'] ?? '',
    );
  }
  final width = double.tryParse(attributes['width'] ?? '');
  final height = double.tryParse(attributes['height'] ?? '');
  final image = url.startsWith('http')
      ? Image.network(url, width: width, height: height, fit: BoxFit.cover)
      : Image.asset(url, width: width, height: height, fit: BoxFit.cover);
  return Builder(
    builder: (context) => InkWell(
      onTap: () => Navigator.of(context).push(
        PageRouteBuilder<void>(
          opaque: false,
          pageBuilder: (_, _, _) => ImageViewer(child: image),
        ),
      ),
      child: Hero(tag: image.hashCode, child: image),
    ),
  );
}

final SpanNodeGeneratorWithTag _link = SpanNodeGeneratorWithTag(
  tag: MarkdownTag.a.name,
  generator: (element, config, _) => _Link(element.attributes, config.a),
);

/// Without markdown_widget's space after each link, which stood before a comma. It kept a tap beside the end of a line off
/// the link; Flutter does that itself now.
class _Link extends LinkNode {
  _Link(super.attributes, super.linkConfig);

  @override
  InlineSpan build() {
    final InlineSpan link = super.build();
    if (link is TextSpan && children.isNotEmpty) link.children?.removeLast();
    return link;
  }
}

/// A picture as its name and address: a web address opens on a tap, anything else is only words.
class _PictureAddress extends SpanNode {
  _PictureAddress(this.attributes, this.link);

  final Map<String, String> attributes;
  final TextStyle link;

  @override
  InlineSpan build() {
    final url = attributes['src'] ?? '';
    final alt = attributes['alt'] ?? '';
    final words = alt.isEmpty ? url : '$alt ($url)';
    final uri = Uri.tryParse(url);
    return uri != null && (uri.isScheme('http') || uri.isScheme('https'))
        ? TextSpan(
            text: words,
            style: parentStyle?.merge(link) ?? link,
            recognizer: TapGestureRecognizer()
              ..onTap = () => BrowserHelper.open(uri),
          )
        : TextSpan(text: words, style: parentStyle);
  }
}

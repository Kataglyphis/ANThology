import 'dart:developer' as developer;
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:markdown_widget/markdown_widget.dart';

import 'package:anthology/Media/copy_text_button.dart';
import 'package:anthology/l10n/anthology_localizations.dart';

// A fenced code block, kept whole, or an HTML comment, which markdown_widget would print as text.
final RegExp _fenceOrComment = RegExp(
  r'(^[ \t]*(```|~~~)[\s\S]*?^[ \t]*\2)|<!--[\s\S]*?-->',
  multiLine: true,
);

final RegExp _fence = RegExp(
  r'^[ \t]*(```|~~~)[\s\S]*?^[ \t]*\1',
  multiLine: true,
);

final RegExp _imageDestination = RegExp(r'(!\[[^\]]*\]\()([^)\s]+)');

// A still that links to a film: any other Markdown reader shows the picture and opens the film.
final RegExp _linkedFilm = RegExp(
  r'\[(!\[[^\]]*\]\([^)\s]+)\)\]\(([^)\s]+\.(?:mp4|webm))\)',
);

/// [markdown] without its HTML comments; fenced code keeps them.
String withoutHtmlComments(String markdown) =>
    markdown.replaceAllMapped(_fenceOrComment, (Match m) => m[1] ?? '');

/// The asset an image [src] of the Markdown file [markdownPath] shows: [src], relative to the file, or under [imageDirectory] by path or name; null when none is bundled.
String? resolveMarkdownImage(
  String src, {
  required String markdownPath,
  required String imageDirectory,
  required Set<String> assets,
}) {
  if (src.contains('://') || src.startsWith('data:')) return null;
  final String directory = markdownPath.substring(
    0,
    markdownPath.lastIndexOf('/') + 1,
  );
  final String images = imageDirectory.isEmpty || imageDirectory.endsWith('/')
      ? imageDirectory
      : '$imageDirectory/';
  String relativeTo(String dir) =>
      Uri.decodeFull(Uri(path: dir).resolve(src).path);
  for (final String candidate in <String>[
    src,
    relativeTo(directory),
    relativeTo(images),
    '$images${src.split('/').last}',
  ]) {
    if (assets.contains(candidate)) return candidate;
  }
  return null;
}

/// [markdown] with each image destination [resolve] maps replaced by its result, and each linked film as its still's title; fenced code is kept as written.
String withResolvedImages(
  String markdown,
  String? Function(String src) resolve,
) {
  String rewrite(String text) => text
      .replaceAllMapped(_linkedFilm, (Match m) {
        if (m[2]!.contains('://')) return m[0]!;
        final String? film = resolve(m[2]!);
        // A film the bundle lacks leaves its still, not a button that fails.
        return film == null ? '${m[1]})' : '${m[1]} "$filmTitlePrefix$film")';
      })
      .replaceAllMapped(
        _imageDestination,
        (Match m) => '${m[1]}${resolve(m[2]!) ?? m[2]}',
      );
  final StringBuffer out = StringBuffer();
  int last = 0;
  for (final Match fence in _fence.allMatches(markdown)) {
    out
      ..write(rewrite(markdown.substring(last, fence.start)))
      ..write(fence[0]);
    last = fence.end;
  }
  return (out..write(rewrite(markdown.substring(last)))).toString();
}

Future<Set<String>>? _bundledAssets;

/// Every asset key of the app's bundle, read once; empty when the manifest cannot be read.
Future<Set<String>> bundledAssets() =>
    _bundledAssets ??= _assetsFromBundle(rootBundle);

Future<Set<String>> _assetsFromBundle(AssetBundle bundle) async {
  try {
    // Cached manifests return a SynchronousFuture, which Future.wait cannot combine safely.
    final manifest = await AssetManifest.loadFromAssetBundle(bundle);
    return manifest.listAssets().toSet();
  } catch (error) {
    developer.log('Error reading the asset manifest: $error');
    return <String>{};
  }
}

class MarkdownFilePage extends StatefulWidget {
  const MarkdownFilePage({
    super.key,
    required this.currentLocale,
    required this.filePathDe,
    required this.filePathEn,
    this.imageDirectory = 'packages/anthology/assets/images/',
    required this.useLightMode,
    this.assetBundle,
  });

  final Locale currentLocale;
  final String filePathDe;
  final String filePathEn;
  final String imageDirectory;
  final bool useLightMode;
  final AssetBundle? assetBundle;

  @override
  MarkdownFilePageState createState() => MarkdownFilePageState();
}

class MarkdownFilePageState extends State<MarkdownFilePage> {
  late Future<String> _markupFileContent;

  @override
  void initState() {
    super.initState();
    _markupFileContent = _loadMarkup();
  }

  @override
  void didUpdateWidget(MarkdownFilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentLocale != widget.currentLocale ||
        oldWidget.filePathDe != widget.filePathDe ||
        oldWidget.filePathEn != widget.filePathEn ||
        oldWidget.imageDirectory != widget.imageDirectory ||
        oldWidget.assetBundle != widget.assetBundle) {
      _markupFileContent = _loadMarkup();
    }
  }

  Future<String> _loadMarkup() {
    final String path = _markupPath();
    final String imageDirectory = widget.imageDirectory;
    final AssetBundle bundle = widget.assetBundle ?? rootBundle;
    // An image path the bundle lacks would be fetched anyway and 404: blog posts name theirs relative to the file.
    return Future.wait<Object>(<Future<Object>>[
      _readMarkupFile(path, bundle),
      widget.assetBundle == null ? bundledAssets() : _assetsFromBundle(bundle),
    ]).then(
      (List<Object> read) => withResolvedImages(
        withoutHtmlComments(read[0] as String),
        (String src) => resolveMarkdownImage(
          src,
          markdownPath: path,
          imageDirectory: imageDirectory,
          assets: read[1] as Set<String>,
        ),
      ),
    );
  }

  /// German when the locale asks for it and the page has it, else English, else German.
  String _markupPath() {
    if (widget.currentLocale.languageCode == 'de' &&
        widget.filePathDe.isNotEmpty) {
      return widget.filePathDe;
    }
    return widget.filePathEn.isNotEmpty ? widget.filePathEn : widget.filePathDe;
  }

  Future<String> _readMarkupFile(String path, AssetBundle bundle) async {
    try {
      return await bundle.loadString(path);
    } catch (e) {
      developer.log("Error reading file: $e");
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AnthologyLocalizations.of(context)!;
    final wrapper = copyableCode(l10n.copyCode, l10n.copied);
    final config = anthologyMarkdownConfig(
      dark: isDark,
      textScaler: MediaQuery.textScalerOf(context),
      configs: [
        ..._themed(Theme.of(context), narrow: isNarrowForTitles(context)),
        codeBlocks(dark: isDark, wrapper: wrapper),
      ],
    );
    return FutureBuilder<String>(
      future: _markupFileContent,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return MarkdownWidget(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            data: snapshot.data!,
            config: config,
            markdownGenerator: anthologyMarkdownGenerator,
          );
        } else if (snapshot.hasError) {
          return Text('${snapshot.error}');
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}

/// A square code block with readable colours at either brightness.
PreConfig codeBlocks({required bool dark, CodeWrapper? wrapper}) {
  final PreConfig config = dark ? PreConfig.darkConfig : const PreConfig();
  return config.copy(
    decoration: BoxDecoration(
      // The highlight theme's own ground: on markdown_widget's #555 and #eff1f3 its colours fall below 4.5:1.
      color: config.theme['root']!.backgroundColor,
      borderRadius: kataglyphisCorners,
    ),
    wrapper: wrapper,
  );
}

/// Wraps a code block with a [CopyTextButton] in its top right corner that copies the block's code as written, without the newline markdown leaves at its end.
CodeWrapper copyableCode(String tooltip, String copiedTooltip) =>
    (Widget child, String code, String language) => Stack(
      children: <Widget>[
        child,
        Positioned(
          top: 4,
          right: 4,
          // The tooltip is drawn in the overlay, outside the span that scales the block, so it takes the page's text scale.
          child: Builder(
            builder: (BuildContext context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: pageTextScalerOf(context)),
              child: CopyTextButton(
                text: code.replaceFirst(RegExp(r'\n+$'), ''),
                tooltip: tooltip,
                copiedTooltip: copiedTooltip,
              ),
            ),
          ),
        ),
      ],
    );

/// Headings, text and links in the app's theme: markdown_widget's own link blue is unreadable on a dark page.
List<WidgetConfig> _themed(ThemeData theme, {required bool narrow}) {
  final TextTheme text = theme.textTheme;
  final ColorScheme scheme = theme.colorScheme;
  return <WidgetConfig>[
    PConfig(
      textStyle: (text.bodyLarge ?? const TextStyle()).copyWith(height: 1.6),
    ),
    LinkConfig(
      style: TextStyle(
        color: scheme.primary,
        decoration: TextDecoration.underline,
        decorationColor: scheme.primary,
      ),
    ),
    H1Config(
      style:
          (narrow ? text.headlineMedium : text.displaySmall) ??
          const TextStyle(),
    ),
    H2Config(style: text.headlineSmall ?? const TextStyle()),
    H3Config(style: text.titleLarge ?? const TextStyle()),
    HrConfig(height: 1, color: scheme.outlineVariant),
    BlockquoteConfig(
      sideColor: scheme.primary,
      textColor: scheme.onSurfaceVariant,
    ),
  ];
}

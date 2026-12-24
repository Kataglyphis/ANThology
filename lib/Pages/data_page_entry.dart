import 'package:anthology/Media/Image/sized_asset_image.dart';
import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// One way into a collection: a picture or an [icon], what it is, and the whole row opens it.
class DataPageEntry extends StatelessWidget {
  const DataPageEntry({
    super.key,
    required this.label,
    required this.routerPath,
    required this.description,
    this.imagePath,
    this.icon = Icons.folder_open_outlined,
    this.note,
  });

  final String label;
  final String routerPath;
  final String description;
  final String? imagePath;

  /// Shown when there is no [imagePath].
  final IconData icon;

  /// A quiet last line.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return MergeSemantics(
      child: InkWell(
        borderRadius: kataglyphisCorners,
        onTap: () => context.go(routerPath),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: kataglyphisCorners,
                child: SizedBox(
                  width: 96,
                  height: 128,
                  child: imagePath == null
                      ? ColoredBox(
                          color: scheme.surfaceContainerHigh,
                          child: Icon(icon, size: 36, color: scheme.primary),
                        )
                      : SizedAssetImage(
                          imagePath!,
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(label, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
                    ),
                    if (note case final String note) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        note,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

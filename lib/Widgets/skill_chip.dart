import 'dart:async';
import 'dart:math' as math;

import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:material_ui/material_ui.dart';
import 'package:anthology/Media/Image/sized_asset_image.dart';
import 'package:anthology/l10n/anthology_localizations.dart';

/// A project that shows a skill in use.
class SkillProject {
  const SkillProject({
    required this.name,
    required this.onOpen,
    this.description = '',
    this.image,
  });

  final String name;
  final String description;

  /// A bundled asset, the project's logo or screenshot.
  final String? image;

  /// Runs inside the click itself: a browser lets nothing later open a new tab.
  final VoidCallback onOpen;
}

/// One skill as a small tag. With [projects] it is a button for a card that links to them.
///
/// The card opens under a resting mouse, on a tap and from the keyboard. Leaving it, a tap elsewhere, scrolling and Esc
/// close it.
class SkillChip extends StatefulWidget {
  const SkillChip(
    this.skill, {
    super.key,
    this.projects = const <SkillProject>[],
    this.minHeight = 0,
    this.onOpened,
  });

  final String skill;
  final List<SkillProject> projects;

  /// The height of the tag's box; the tag is centred in it, and a tap anywhere in the box counts.
  final double minHeight;

  /// Told when the card opens, so that a table can close the one before.
  final ValueChanged<MenuController>? onOpened;

  @override
  State<SkillChip> createState() => _SkillChipState();
}

class _SkillChipState extends State<SkillChip> {
  // The first keeps a mouse that only passes by from opening cards; the second lets it cross the gap to the card.
  static const Duration _openAfter = Duration(milliseconds: 120);
  static const Duration _closeAfter = Duration(milliseconds: 250);
  static const double _screenMargin = 16;
  static const double _cardPadding = 6;

  final MenuController _card = MenuController();
  final FocusNode _chipFocus = FocusNode();
  final FocusNode _firstProject = FocusNode();
  Timer? _timer;
  bool _hovered = false;
  bool _focused = false;
  double _shift = 0;

  double get _cardWidth =>
      math.min(352, MediaQuery.sizeOf(context).width - 2 * _screenMargin);

  @override
  void dispose() {
    _timer?.cancel();
    _chipFocus.dispose();
    _firstProject.dispose();
    super.dispose();
  }

  // Called for a moving mouse only: onEnter also fires when a chip scrolls under a resting one.
  void _enter() {
    if (_hovered) return;
    setState(() => _hovered = true);
    _timer?.cancel();
    _timer = Timer(_openAfter, _open);
  }

  void _leave() {
    if (!_hovered) return;
    setState(() => _hovered = false);
    _timer?.cancel();
    _timer = Timer(_closeAfter, _card.close);
  }

  // At the screen's right edge the menu would jump to the tag's other side; moved left, it stays under the tag.
  void _open() {
    if (_card.isOpen) return;
    widget.onOpened?.call(_card);
    final RenderBox tag = context.findRenderObject()! as RenderBox;
    final double furthestLeft =
        MediaQuery.sizeOf(context).width - _screenMargin - _cardWidth;
    setState(
      () => _shift = math.min(
        0,
        furthestLeft - tag.localToGlobal(Offset.zero).dx,
      ),
    );
    _card.open();
  }

  void _repaint() {
    if (mounted) setState(() {});
  }

  void _activate() {
    _timer?.cancel();
    if (_card.isOpen && !_hovered) return _card.close();
    _open();
    final bool byKeyboard =
        !_hovered &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    if (byKeyboard) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _card.isOpen) _firstProject.requestFocus();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget box = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: widget.projects.isEmpty ? 0 : widget.minHeight,
        minHeight: widget.minHeight,
      ),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: _Tag(
          widget.skill,
          linked: widget.projects.isNotEmpty,
          lit: _hovered || _focused || _card.isOpen,
        ),
      ),
    );
    if (widget.projects.isEmpty) return box;

    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AnthologyLocalizations? l10n = AnthologyLocalizations.of(context);
    return MenuAnchor(
      controller: _card,
      childFocusNode: _chipFocus,
      animated: !MediaQuery.disableAnimationsOf(context),
      alignmentOffset: Offset(_shift, 6),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll<Color>(scheme.surfaceContainer),
        surfaceTintColor: const WidgetStatePropertyAll<Color>(
          Colors.transparent,
        ),
        elevation: const WidgetStatePropertyAll<double>(6),
        shadowColor: WidgetStatePropertyAll<Color>(
          scheme.shadow.withValues(alpha: 0.4),
        ),
        side: WidgetStatePropertyAll<BorderSide>(
          BorderSide(color: scheme.outlineVariant),
        ),
        shape: WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(borderRadius: kataglyphisCorners),
        ),
        padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.all(_cardPadding),
        ),
      ),
      onOpen: _repaint,
      onClose: _repaint,
      menuChildren: <Widget>[
        MouseRegion(
          onEnter: (_) => _enter(),
          onExit: (_) => _leave(),
          child: _ProjectsCard(
            skill: widget.skill,
            projects: widget.projects,
            width: _cardWidth - 2 * _cardPadding,
            firstFocus: _firstProject,
            onOpen: (SkillProject project) {
              project.onOpen();
              _card.close();
            },
          ),
        ),
      ],
      builder: (BuildContext context, MenuController card, Widget? child) =>
          MouseRegion(
            onHover: (_) => _enter(),
            onExit: (_) => _leave(),
            child: MergeSemantics(
              child: Semantics(
                button: true,
                expanded: card.isOpen,
                hint: l10n?.skillProjects(widget.projects.length),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    focusNode: _chipFocus,
                    onTap: _activate,
                    onFocusChange: (bool on) => setState(() => _focused = on),
                    // The tag lights up itself; ink would fill the taller box around it.
                    overlayColor: const WidgetStatePropertyAll<Color>(
                      Colors.transparent,
                    ),
                    splashFactory: NoSplash.splashFactory,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
      child: box,
    );
  }
}

/// The skill's name on a quiet surface; a linked one has an outline and a small arrow, and lights up when in use.
class _Tag extends StatelessWidget {
  const _Tag(this.skill, {required this.linked, required this.lit});

  final String skill;
  final bool linked;
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color foreground = lit
        ? scheme.onSecondaryContainer
        : scheme.onSurface;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: lit ? scheme.secondaryContainer : scheme.surfaceContainerHigh,
        borderRadius: kataglyphisCorners,
        border: Border.all(
          color: !linked
              ? Colors.transparent
              : lit
              ? scheme.primary
              : scheme.outlineVariant,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(
            child: Text(
              skill,
              style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
            ),
          ),
          if (linked) ...<Widget>[
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_outward,
              size: 14,
              color: lit ? foreground : scheme.primary,
            ),
          ],
        ],
      ),
    );
  }
}

/// The projects behind one skill, each a row that opens it.
class _ProjectsCard extends StatelessWidget {
  const _ProjectsCard({
    required this.skill,
    required this.projects,
    required this.width,
    required this.firstFocus,
    required this.onOpen,
  });

  final String skill;
  final List<SkillProject> projects;

  /// Fixed: the menu asks for its content's own width, which the picture cannot answer.
  final double width;
  final FocusNode firstFocus;
  final ValueChanged<SkillProject> onOpen;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
            child: Text(
              AnthologyLocalizations.of(context)?.skillProjectsWith(skill) ??
                  'Projects with $skill',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final (int i, SkillProject project) in projects.indexed)
            _ProjectRow(
              project: project,
              focusNode: i == 0 ? firstFocus : null,
              onTap: () => onOpen(project),
            ),
        ],
      ),
    );
  }
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow({
    required this.project,
    required this.onTap,
    this.focusNode,
  });

  final SkillProject project;
  final VoidCallback onTap;
  final FocusNode? focusNode;

  static const double _picture = 44;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String? image = project.image;
    return MergeSemantics(
      child: Semantics(
        link: true,
        child: InkWell(
          focusNode: focusNode,
          onTap: onTap,
          borderRadius: kataglyphisCorners,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: <Widget>[
                ClipRRect(
                  borderRadius: kataglyphisCorners,
                  child: ColoredBox(
                    color: scheme.surfaceContainerHighest,
                    child: SizedBox.square(
                      dimension: _picture,
                      child: image == null
                          ? Icon(
                              Icons.code,
                              size: 20,
                              color: scheme.onSurfaceVariant,
                            )
                          : SizedAssetImage(
                              image,
                              fit: BoxFit.cover,
                              excludeFromSemantics: true,
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        project.name,
                        maxLines: project.description.isEmpty ? 3 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                      if (project.description.isNotEmpty)
                        Text(
                          project.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.open_in_new,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

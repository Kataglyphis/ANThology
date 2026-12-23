import 'package:material_ui/material_ui.dart';

import 'package:anthology/Media/Files/file_actions.dart';
import 'package:anthology/Media/Film/film_view_native.dart'
    if (dart.library.js_interop) 'package:anthology/Media/Film/film_view_web.dart'
    as platform;
import 'package:anthology/l10n/anthology_localizations.dart';

/// A bundled film behind its [still]: nothing of it loads before a press, which plays it in the page on the web and opens it elsewhere.
class FilmPlayer extends StatefulWidget {
  const FilmPlayer({
    super.key,
    required this.film,
    required this.still,
    required this.title,
  });

  /// The film's asset key.
  final String film;

  /// The asset key of the 16:9 picture shown until the film plays.
  final String still;

  /// What the film shows, for screen readers.
  final String title;

  @override
  State<FilmPlayer> createState() => _FilmPlayerState();
}

class _FilmPlayerState extends State<FilmPlayer> {
  bool _playing = false;
  bool _playerHasKeys = false;
  final FocusNode _player = FocusNode(debugLabel: 'FilmPlayer');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The router keeps a page alive after it is left, so its film would go on talking.
    if (!TickerMode.valuesOf(context).enabled && _playing) platform.pauseFilm();
  }

  @override
  void dispose() {
    if (_playing) platform.pauseFilm();
    _player.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(FilmPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.film != widget.film) _playing = false;
  }

  void _start() {
    if (platform.filmPlaysInPage) {
      setState(() => _playing = true);
      return;
    }
    performFileAction(
      context,
      () => FileActionsScope.of(context).open(widget.film),
    );
  }

  void _playerFocusChanged(bool focused) {
    _playerHasKeys = focused;
    if (mounted && focused) _player.requestFocus();
  }

  void _failed() {
    if (!mounted) return;
    setState(() => _playing = false);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(AnthologyLocalizations.of(context)!.fileActionFailed),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 16 / 9,
    child: _playing
        // Flutter would take Tab and the arrows from the browser's player, whose sound button only they reach.
        ? Focus(
            focusNode: _player,
            includeSemantics: false,
            onKeyEvent: (_, _) => _playerHasKeys
                ? KeyEventResult.skipRemainingHandlers
                : KeyEventResult.ignored,
            child: platform.filmView(
              film: widget.film,
              still: widget.still,
              title: widget.title,
              onFailed: _failed,
              onFocusChange: _playerFocusChanged,
            ),
          )
        : _still(context),
  );

  Widget _still(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(
          widget.still,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
        // Above the picture: ink on the page's own Material would be hidden behind it.
        Material(
          type: MaterialType.transparency,
          child: Semantics(
            button: true,
            label: AnthologyLocalizations.of(context)!.playFilm(widget.title),
            child: InkWell(
              onTap: _start,
              focusColor: scheme.primary.withValues(alpha: 0.35),
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: 40,
                      color: scheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

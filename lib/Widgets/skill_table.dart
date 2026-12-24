import 'dart:async';
import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:material_ui/material_ui.dart';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:anthology/Widgets/skill_chip.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/user_settings.dart';

/// The skills JSON as groups of chips under their headings, with a search field above that narrows them.
class SkillTable extends StatefulWidget {
  const SkillTable({
    super.key,
    required this.userSettings,
    required this.aboutMeFile,
    this.assetBundle,
    this.projectsOf,
  });

  final UserSettings userSettings;
  final String aboutMeFile;

  /// Bundle the skills JSON is read from; defaults to [rootBundle], injectable for test fixtures.
  final AssetBundle? assetBundle;

  /// The projects behind a skill, by its text in the JSON; their skills open a card with links to them.
  final List<SkillProject> Function(String skill)? projectsOf;

  @override
  State<SkillTable> createState() => _SkillTableState();
}

class _SkillTableState extends State<SkillTable> {
  late Future<(List<String>, List<List<dynamic>>)> _skillTableJson;
  String _query = '';
  MenuController? _openCard;

  // The mouse can reach the next skill before the last card's closing delay is over.
  void _closeOthers(MenuController card) {
    if (_openCard != card) _openCard?.close();
    _openCard = card;
  }

  /// The groups the search leaves: a heading that matches keeps its whole group, otherwise only matching skills stay.
  List<(String, List<dynamic>)> _shown(
    List<String> keys,
    List<List<dynamic>> values,
  ) {
    final String query = _query.trim().toLowerCase();
    return <(String, List<dynamic>)>[
      for (final (int i, String key) in keys.indexed)
        if (query.isEmpty || key.toLowerCase().contains(query))
          (key, values[i])
        else if (values[i]
                .where((dynamic s) => '$s'.toLowerCase().contains(query))
                .toList()
            case final List<dynamic> hits when hits.isNotEmpty)
          (key, hits),
    ];
  }

  Widget _search(BuildContext context) {
    final AnthologyLocalizations? l10n = AnthologyLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: TextField(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: l10n?.searchSkills ?? 'Search the skills',
            filled: true,
            border: OutlineInputBorder(
              borderRadius: kataglyphisCorners,
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (String value) => setState(() => _query = value),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _skillTableJson = _readJson();
  }

  @override
  void didUpdateWidget(SkillTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.aboutMeFile != widget.aboutMeFile ||
        oldWidget.assetBundle != widget.assetBundle) {
      _skillTableJson = _readJson();
    }
  }

  // Fetch content from the json file
  Future<(List<String>, List<List<dynamic>>)> _readJson() async {
    final jsonData = await (widget.assetBundle ?? rootBundle).loadString(
      widget.aboutMeFile,
    );
    final Map<String, dynamic> list = json.decode(jsonData);
    List<List<dynamic>> values = [];
    List<String> keys = list.keys.toList();
    for (int i = 0; i < keys.length; i++) {
      var val = list[keys[i]];
      // no support right now for nested object notations
      if (val is List) {
        values.add(val);
      } else if (val == null) {
        values.add(["not known"]);
      } else {
        values.add([val]);
      }
    }

    return (keys, values);
  }

  /// "Languages (in projects)" as a title and the quieter line under it.
  Widget _heading(BuildContext context, String key) {
    final ThemeData theme = Theme.of(context);
    final int note = key.indexOf('(');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          (note < 0 ? key : key.substring(0, note)).trim(),
          style: theme.textTheme.titleMedium,
        ),
        if (note >= 0)
          Text(
            key.substring(note).replaceAll(RegExp(r'^\(|\)$'), '').trim(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  Widget _skills(BuildContext context, List<dynamic> skills) {
    final List<(String, List<SkillProject>)> chips =
        <(String, List<SkillProject>)>[
          for (final dynamic skill in skills)
            (
              '$skill',
              widget.projectsOf?.call('$skill') ?? const <SkillProject>[],
            ),
        ];
    // Where fingers tap, a group with links gives every skill a finger's height, so its rows stay even.
    final bool tall =
        Theme.of(context).materialTapTargetSize ==
            MaterialTapTargetSize.padded &&
        chips.any(((String, List<SkillProject>) chip) => chip.$2.isNotEmpty);
    return Wrap(
      // Typing starts the tags afresh: one replaced under the mouse would never hear that it left.
      key: ValueKey<String>(_query),
      spacing: 8,
      runSpacing: tall ? 0 : 8,
      children: <Widget>[
        for (final (String skill, List<SkillProject> projects) in chips)
          SkillChip(
            skill,
            projects: projects,
            minHeight: tall ? kMinInteractiveDimension : 0,
            onOpened: _closeOthers,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _skillTableJson,
    builder: (context, data) {
      if (data.hasError) return Center(child: Text("${data.error}"));
      if (!data.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      final (List<String> keys, List<List<dynamic>> values) = data.requireData;
      final List<(String, List<dynamic>)> shown = _shown(keys, values);
      return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          // Side by side a phone leaves ~160 px per title, which breaks "Programmiersprachen" mid-word.
          final bool wide = constraints.maxWidth >= 520;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _search(context),
              ),
              if (shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    AnthologyLocalizations.of(context)?.searchNothing ??
                        'Nothing matches.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              for (final (String key, List<dynamic> skills)
                  in shown) ...<Widget>[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(flex: 2, child: _heading(context, key)),
                            const SizedBox(width: 24),
                            Expanded(flex: 3, child: _skills(context, skills)),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _heading(context, key),
                            const SizedBox(height: 10),
                            _skills(context, skills),
                          ],
                        ),
                ),
              ],
            ],
          );
        },
      );
    },
  );
}

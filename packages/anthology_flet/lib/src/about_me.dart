import 'dart:convert';

import 'package:anthology/Pages/AboutMePage/about_me_layout.dart';
import 'package:anthology/Pages/AboutMePage/skill_projects.dart';
import 'package:anthology/Pages/content_page.dart' show ContentPage;
import 'package:anthology/Widgets/skill_table.dart';
import 'package:anthology/kataglyphis_profile.dart';
import 'package:anthology/user_settings.dart';
import 'package:flet/flet.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The client's own assets with [_told] on top, so that widgets which read assets show what Python sent.
class ToldAssets extends CachingAssetBundle {
  ToldAssets(this._told);

  final Map<String, Uint8List> _told;

  @override
  Future<ByteData> load(String key) async => switch (_told[key]) {
    final Uint8List bytes => ByteData.sublistView(bytes),
    null => await rootBundle.load(key),
  };
}

/// Who runs the app: the portrait and the contact, beside what the app says about itself and the skills.
class AboutMeControl extends StatefulWidget {
  const AboutMeControl({super.key, required this.control});

  final Control control;

  @override
  State<AboutMeControl> createState() => _AboutMeControlState();
}

class _AboutMeControlState extends State<AboutMeControl> {
  late UserSettings _person;
  late AssetBundle _assets;
  late String _skillsFile;
  String? _profile;
  String? _skills;

  Control get _control => widget.control;

  /// The profile's files as Python read them; kept until one changes, since a new bundle loads all of them again.
  void _read() {
    final String profile = _control.getString('profile', '{}')!;
    final String skills = _control.getString('skills', '{}')!;
    if (profile == _profile && skills == _skills) return;
    _profile = profile;
    _skills = skills;
    _person = parseKataglyphisProfile(jsonDecode(profile));
    _skillsFile = _person.aboutMeFileEn!;
    _assets = ToldAssets(<String, Uint8List>{
      _person.assetPathImgOfMe!: ?_control.get<Uint8List>('photo'),
      _skillsFile: utf8.encode(skills),
    });
  }

  @override
  Widget build(BuildContext context) {
    _read();
    return LayoutControl(
      control: _control,
      child: DefaultAssetBundle(
        bundle: _assets,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) => AboutMeColumns(
            userSettings: _person,
            wide: box.maxWidth >= ContentPage.wideFrom,
            links: _control.buildWidgets('links'),
            facts: <Widget>[
              ..._control.buildWidgets('controls'),
              SkillTable(
                userSettings: _person,
                aboutMeFile: _skillsFile,
                assetBundle: _assets,
                projectsOf: skillProjects,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

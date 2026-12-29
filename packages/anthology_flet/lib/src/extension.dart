import 'package:anthology/Licenses/bundled_licenses.dart';
import 'package:flet/flet.dart';
import 'package:flutter/widgets.dart';

import 'about_me.dart';
import 'chat.dart';
import 'document.dart';
import 'figures.dart';
import 'page_parts.dart';
import 'shell.dart';
import 'status.dart';

/// Builds each `Anthology…` control of the Python side from the widget of the same name.
class Extension extends FletExtension {
  /// The client's own NOTICES leave out the fonts this package brings along.
  @override
  void ensureInitialized() => registerAnthologyLicenses();

  @override
  Widget? createWidget(Key? key, Control control) => switch (control.type) {
    'AnthologyShell' => ShellControl(key: key, control: control),
    'AnthologyPageColumn' => PageColumnControl(key: key, control: control),
    'AnthologyModeHeader' => ModeHeaderControl(key: key, control: control),
    'AnthologyStageCard' => StageCardControl(key: key, control: control),
    'AnthologyDetailsTile' => DetailsTileControl(key: key, control: control),
    'AnthologyTitledCard' => TitledCardControl(key: key, control: control),
    'AnthologyFigureTiles' => FigureTilesControl(key: key, control: control),
    'AnthologyLineChart' => LineChartControl(key: key, control: control),
    'AnthologyStatusLine' => StatusLineControl(key: key, control: control),
    'AnthologyStatusNotice' => StatusNoticeControl(key: key, control: control),
    'AnthologyChatPanel' => ChatPanelControl(key: key, control: control),
    'AnthologyAgentPanel' => AgentPanelControl(key: key, control: control),
    'AnthologyAboutMe' => AboutMeControl(key: key, control: control),
    'AnthologyLegalText' => LegalTextControl(key: key, control: control),
    _ => null,
  };
}

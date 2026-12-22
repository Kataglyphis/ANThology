import 'package:material_ui/material_ui.dart';
import 'package:anthology/Pages/Home/button_names.dart';

import 'package:anthology/Pages/Home/Widgets/expanded_color_seed_action.dart';
import 'package:anthology/Pages/Home/Widgets/language_button.dart';

import 'package:anthology/app_attributes.dart';

class ExpandedTrailingActions extends StatelessWidget {
  const ExpandedTrailingActions({
    super.key,
    required this.appAttributes,
    required this.buttonNames,
  });

  final AppAttributes appAttributes;
  final ButtonNames buttonNames;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints.tightFor(width: 250),
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (buttonNames.language != null &&
              appAttributes.handleLanguageSelect != null)
            if (appAttributes.currentLanguageIndex != null &&
                (appAttributes.appSettings.supportedLocales?.length ?? 0) >= 2)
              Row(
                children: [
                  Expanded(child: Text(buttonNames.language!)),
                  LanguageButton(
                    supportedLocales:
                        appAttributes.appSettings.supportedLocales!,
                    currentLanguageIndex: appAttributes.currentLanguageIndex!,
                    handleLanguageSelect: appAttributes.handleLanguageSelect!,
                    compact: false,
                    title: buttonNames.language!,
                  ),
                ],
              ),
          const Divider(),
          if (buttonNames.brightness != null)
            Row(
              children: [
                Expanded(child: Text(buttonNames.brightness!)),
                if (appAttributes.handleBrightnessChange != null)
                  Switch(
                    value: appAttributes.useLightMode,
                    onChanged: (value) {
                      appAttributes.handleBrightnessChange!(value);
                    },
                  ),
              ],
            ),
          const Divider(),
          if (buttonNames.color != null &&
              appAttributes.handleColorSelect != null)
            ExpandedColorSeedAction(
              handleColorSelect: appAttributes.handleColorSelect,
              colorSelected: appAttributes.colorSelected,
            ),
        ],
      ),
    );
  }
}

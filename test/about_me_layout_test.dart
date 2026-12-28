import 'package:anthology/Media/email_button.dart';
import 'package:anthology/Pages/AboutMePage/Widgets/about_me_table.dart';
import 'package:anthology/Pages/AboutMePage/about_me_layout.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_app_attributes.dart';

Future<void> _pump(
  WidgetTester tester,
  double width, {
  List<Widget> links = const <Widget>[],
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final rail = AnimationController(vsync: tester);
  addTearDown(rail.dispose);
  final (attributes, footer) = testAppAttributes(rail);
  attributes.userSettings.assetPathImgOfMe = 'assets/images/logo.png';
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: anthologyLocalizationsDelegates,
      builder: anthologyMaterialBuilder,
      supportedLocales: AnthologyLocalizations.supportedLocales,
      home: Scaffold(
        body: AboutMeLayout(
          appAttributes: attributes,
          footer: footer,
          facts: const <Widget>[Text('skills'), Text('charts')],
          links: links,
        ),
      ),
    ),
  );
  await tester.pump();
  expect(tester.takeException(), isNull);
}

void main() {
  for (final (double width, bool beside) in const [
    (1200.0, true),
    (400.0, false),
  ]) {
    testWidgets(
      'at ${width.toInt()} px the facts stand ${beside ? 'beside' : 'under'} the person',
      (tester) async {
        await _pump(tester, width);
        final Rect person = tester.getRect(
          find.byType(AboutMeTable, skipOffstage: false),
        );
        final Rect facts = tester.getRect(
          find.text('skills', skipOffstage: false),
        );
        if (beside) {
          expect(facts.left - person.right, 64);
          expect(facts.top, person.top);
        } else {
          expect(facts.top - person.bottom, 48);
        }
        expect(
          tester.getTopLeft(find.text('charts', skipOffstage: false)).dy,
          greaterThan(facts.bottom),
        );
        // The address is text: a read-only field would be one more target, too low for a finger.
        expect(find.byType(EditableText, skipOffstage: false), findsNothing);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      },
    );
  }

  testWidgets(
    'a link stands beside the mail button and under it without the room',
    (tester) async {
      Future<(Rect, Rect)> mailAndLink(double linkWidth) async {
        await _pump(
          tester,
          400,
          links: <Widget>[
            SizedBox(
              width: linkWidth,
              child: FilledButton(onPressed: () {}, child: const Text('blog')),
            ),
          ],
        );
        return (
          tester.getRect(find.byType(EMailButton, skipOffstage: false)),
          tester.getRect(
            find.widgetWithText(FilledButton, 'blog', skipOffstage: false),
          ),
        );
      }

      final (Rect mail, Rect beside) = await mailAndLink(80);
      expect(beside.left - mail.right, 12);
      expect(beside.center.dy, mail.center.dy);
      final (Rect same, Rect under) = await mailAndLink(320);
      expect(same, mail);
      expect(under.left, mail.left);
      expect(under.top - mail.bottom, 8);
    },
  );
}

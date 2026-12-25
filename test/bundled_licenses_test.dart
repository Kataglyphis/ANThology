import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:anthology/Licenses/bundled_licenses.dart';

/// A bundle that serves one text and records which keys were asked for.
class _TextBundle extends CachingAssetBundle {
  _TextBundle(this.text);

  final String text;
  final List<String> asked = <String>[];

  @override
  Future<ByteData> load(String key) async {
    asked.add(key);
    return ByteData.sublistView(Uint8List.fromList(text.codeUnits));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    LicenseRegistry.reset();
    resetAnthologyLicenseRegistration();
  });

  test('assetLicense names the packages and carries the asset text', () async {
    final _TextBundle bundle = _TextBundle('licence text');
    final List<LicenseEntry> entries = await assetLicense(bundle, <String>[
      'Some Font',
    ], 'packages/x/LICENSE').toList();
    expect(entries, hasLength(1));
    expect(entries.single.packages, <String>['Some Font']);
    expect(entries.single.paragraphs.single.text, 'licence text');
    expect(bundle.asked, <String>['packages/x/LICENSE']);
  });

  test('registerAnthologyLicenses adds Roboto once, from its asset', () async {
    final _TextBundle bundle = _TextBundle('Apache License');
    registerAnthologyLicenses(bundle: bundle);
    registerAnthologyLicenses(bundle: bundle);
    final List<LicenseEntry> roboto = await LicenseRegistry.licenses
        .where((LicenseEntry e) => e.packages.contains('Roboto'))
        .toList()
        .timeout(const Duration(seconds: 10));
    expect(roboto, hasLength(1));
    expect(bundle.asked, <String>[robotoLicenseAsset]);
  });

  test(
    'registerFallbackFontLicenses lists both families, from the asset',
    () async {
      final _TextBundle bundle = _TextBundle('OFL text');
      registerFallbackFontLicenses(bundle: bundle);
      final LicenseEntry entry = await LicenseRegistry.licenses
          .firstWhere(
            (LicenseEntry e) => e.packages.contains('Noto Color Emoji'),
          )
          .timeout(const Duration(seconds: 10));
      expect(entry.packages, <String>[
        'Noto Color Emoji',
        'Noto Sans Symbols 2',
      ]);
      expect(entry.paragraphs.single.text, 'OFL text');
      expect(bundle.asked, <String>[fallbackFontLicenseAsset]);
    },
  );

  for (final (String asset, List<String> phrases) in <(String, List<String>)>[
    (
      robotoLicenseAsset,
      <String>['Apache License', 'Version 2.0, January 2004'],
    ),
    (
      fallbackFontLicenseAsset,
      <String>[
        'SIL OPEN FONT LICENSE Version 1.1',
        'Noto Color Emoji: Copyright 2013 Google LLC',
        'Noto Sans Symbols 2: Copyright 2022 The Noto Project Authors',
      ],
    ),
  ]) {
    test(
      '$asset is declared in pubspec.yaml and is the licence text',
      () {
        expect(asset, startsWith('packages/anthology/'));
        final String path = asset.substring('packages/anthology/'.length);
        expect(File('pubspec.yaml').readAsStringSync(), contains('- $path'));
        final String text = File(path).readAsStringSync();
        for (final String phrase in phrases) {
          expect(text, contains(phrase));
        }
      },
      // Reads the checkout; a browser test serves no files.
      testOn: 'vm',
    );
  }

  test(
    'the OFL notice covers every fallback font the hub fetches',
    () {
      final String lock = File(
        'third_party/ANTfrastructure/linux/scripts/05-frameworks/flutter/fallback-fonts.lock',
      ).readAsStringSync();
      final Set<String> fetched = <String>{
        for (final RegExpMatch url in RegExp(
          r'fonts\.gstatic\.com/s/([a-z0-9]+)/',
        ).allMatches(lock))
          url[1]!,
      };
      expect(<String>{
        for (final String family in fallbackFontFamilies)
          family.toLowerCase().replaceAll(' ', ''),
      }, fetched);
    },
    // Reads the hub's checkout.
    testOn: 'vm',
  );
}

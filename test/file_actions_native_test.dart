@TestOn('vm')
library;

import 'dart:io';

import 'package:anthology/Media/Files/file_actions_native.dart';
import 'package:file_selector/file_selector.dart' show XFile, XTypeGroup;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Bundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = Uint8List.fromList([0, 1, 2, 3, 4]);
    return ByteData.sublistView(bytes, 1, 4);
  }
}

void main() {
  test(
    'native open extracts exact bundled bytes and isolates identical filenames',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'anthology-files-test',
      );
      addTearDown(() => directory.delete(recursive: true));
      final opened = <File>[];
      final actions = NativeFileActions(
        bundle: _Bundle(),
        temporaryDirectory: () async => directory,
        openFile: (file) async => opened.add(file),
      );
      await actions.open('packages/anthology/first/example.pdf');
      await actions.open('assets/second/example.pdf');
      expect(opened, hasLength(2));
      expect(opened[0].path, isNot(opened[1].path));
      expect(await opened[0].readAsBytes(), [1, 2, 3]);
      expect(await opened[1].readAsBytes(), [1, 2, 3]);
      await expectLater(actions.open('../example.pdf'), throwsArgumentError);
    },
  );

  test(
    'native save hands bytes, original filename and MIME type to the save dialog',
    () async {
      (Uint8List, String, String)? saved;
      final actions = NativeFileActions(
        bundle: _Bundle(),
        saveFile: (bytes, name, mime) async => saved = (bytes, name, mime),
      );
      await actions.save('packages/anthology/Example File.pdf');
      expect(saved!.$1, [1, 2, 3]);
      expect(saved!.$2, 'Example File.pdf');
      expect(saved!.$3, 'application/pdf');
    },
  );

  test(
    'native saveBytes hands the bytes, name and MIME type to the save dialog unchanged',
    () async {
      (Uint8List, String, String)? saved;
      final actions = NativeFileActions(
        bundle: _Bundle(),
        saveFile: (bytes, name, mime) async => saved = (bytes, name, mime),
      );
      await actions.saveBytes(
        Uint8List.fromList(<int>[7, 8]),
        'colony.png',
        'image/png',
      );
      expect(saved!.$1, <int>[7, 8]);
      expect(saved!.$2, 'colony.png');
      expect(saved!.$3, 'image/png');
    },
  );

  test(
    'native pick filters the dialog and returns the chosen name and bytes',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'anthology-pick-test',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File(
        '${directory.path}${Platform.pathSeparator}two_cats.jpg',
      )..writeAsBytesSync([7, 8, 9]);
      final groups = <List<XTypeGroup>>[];
      XFile? chosen = XFile(file.path);
      final actions = NativeFileActions(
        chooseFile: (types) async {
          groups.add(types);
          return chosen;
        },
      );
      final picked = await actions.pickFile(
        label: 'Images',
        extensions: const ['jpg', 'png'],
        mimeTypes: const ['image/jpeg', 'image/png'],
      );
      expect(picked!.name, 'two_cats.jpg');
      expect(picked.bytes, [7, 8, 9]);
      final group = groups.single.single;
      expect(group.label, 'Images');
      expect(group.extensions, ['jpg', 'png']);
      expect(group.mimeTypes, ['image/jpeg', 'image/png']);

      chosen = null;
      expect(await actions.pickFile(), isNull);
      expect(groups.last.single.allowsAny, isTrue);
    },
  );

  test("native pickFolder returns the dialog's folder, or null", () async {
    String? chosen = '/papers';
    final actions = NativeFileActions(chooseFolder: () async => chosen);
    expect(await actions.pickFolder(), '/papers');
    chosen = null;
    expect(await actions.pickFolder(), isNull);
  });

  test('native openPath hands the path over as a file address', () async {
    final launched = <Uri>[];
    final actions = NativeFileActions(
      launch: (uri) async {
        launched.add(uri);
        return true;
      },
    );
    final path = File('A letter #2.pdf').absolute.path;
    await actions.openPath(path);
    expect(launched.single, pathAddress(path, windows: Platform.isWindows));
  });

  test('a name with a percent sign keeps it in either system', () {
    // Windows decodes an address twice: once in the plugin, once in the shell.
    final windows = pathAddress(r'C:\bills\May%20bill 5%.pdf', windows: true);
    expect(
      Uri.decodeFull(Uri.decodeFull('$windows')),
      'file:///C:/bills/May%20bill 5%.pdf',
    );
    final linux = pathAddress('/bills/May%20bill 5%.pdf', windows: false);
    expect(linux.toFilePath(windows: false), '/bills/May%20bill 5%.pdf');
  });

  test('a hash sign in a folder or a name is none of the address', () {
    const path = r'C:\C# 5%\Eins #2.docx';
    // What the plugin hands to the shell: a hash sign there ends the path.
    final once = Uri.decodeComponent('${pathAddress(path, windows: true)}');
    expect(once, isNot(contains('#')));
    expect(Uri.decodeComponent(once), 'file:///C:/C# 5%/Eins #2.docx');
    final linux = pathAddress('/C# 5%/Eins #2.docx', windows: false);
    expect(linux.toFilePath(windows: false), '/C# 5%/Eins #2.docx');
  });

  test('a bundled file opens from a folder with a hash sign, too', () async {
    final directory = await Directory.systemTemp.createTemp('anthology C# ');
    addTearDown(() => directory.delete(recursive: true));
    final launched = <Uri>[];
    final actions = NativeFileActions(
      bundle: _Bundle(),
      temporaryDirectory: () async => directory,
      launch: (uri) async {
        launched.add(uri);
        return true;
      },
    );
    await actions.open('assets/example.pdf');
    expect(
      launched.single,
      pathAddress(
        '${directory.path}/anthology/assets/example.pdf',
        windows: Platform.isWindows,
      ),
    );
  });

  final refusals = <String, Future<bool> Function(Uri)>{
    'nothing opens it': (uri) async => false,
    'the plugin fails': (uri) => throw PlatformException(
      code: 'open_error',
      message: 'Failed to open $uri',
    ),
  };
  for (final MapEntry(key: reason, value: launch) in refusals.entries) {
    test('a failed openPath names no path when $reason', () async {
      final actions = NativeFileActions(launch: launch);
      await expectLater(
        actions.openPath(File('secret.pdf').absolute.path),
        throwsA(
          isA<StateError>().having(
            (error) => '$error',
            'text',
            isNot(contains('secret')),
          ),
        ),
      );
    });
  }
}

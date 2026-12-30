import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'package:anthology/Media/Files/file_actions_contract.dart';

FileActions createFileActions() => const WebFileActions();

/// Browser actions use Flutter's asset URL prefix in every build mode.
class WebFileActions implements FileActions {
  const WebFileActions();

  @override
  Future<void> open(String asset) async {
    web.window.open('assets/$asset', '_blank', 'noopener');
  }

  @override
  Future<void> save(String asset) async {
    web.HTMLAnchorElement()
      ..href = 'assets/$asset'
      ..download = asset.split('/').last
      ..click();
  }

  @override
  Future<void> saveBytes(
    Uint8List bytes,
    String filename,
    String mimeType,
  ) async {
    final String url = web.URL.createObjectURL(
      web.Blob(<JSAny>[bytes.toJS].toJS, web.BlobPropertyBag(type: mimeType)),
    );
    web.HTMLAnchorElement()
      ..href = url
      ..download = filename
      ..click();
    // The download has taken the bytes by then; the address would keep them in memory until the page closes.
    Timer(const Duration(seconds: 10), () => web.URL.revokeObjectURL(url));
  }

  @override
  Future<PickedFile?> pickFile({
    String label = '',
    List<String> extensions = const <String>[],
    List<String> mimeTypes = const <String>[],
  }) {
    final input = web.HTMLInputElement()
      ..type = 'file'
      ..accept = <String>[
        ...mimeTypes,
        for (final extension in extensions) '.$extension',
      ].join(',');
    final picked = Completer<PickedFile?>();
    void done(PickedFile? file) {
      if (!picked.isCompleted) picked.complete(file);
    }

    input.onchange = ((web.Event _) {
      final file = input.files?.item(0);
      if (file == null) {
        done(null);
        return;
      }
      file.arrayBuffer().toDart.then(
        (buffer) => done((name: file.name, bytes: buffer.toDart.asUint8List())),
        onError: (Object _) => done(null),
      );
    }).toJS;
    // A dialog closed without a file fires cancel, not change.
    input.oncancel = ((web.Event _) => done(null)).toJS;
    input.click();
    return picked.future;
  }

  @override
  Future<String?> pickFolder() async => null;

  @override
  Future<void> openPath(String path) async =>
      throw UnsupportedError('A browser opens no path of this computer');
}

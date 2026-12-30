import 'dart:typed_data';

import 'package:anthology/Media/Files/file_actions.dart';

/// A [FileActions] that opens no dialog: it records each call and [pickFile] answers [picked].
class FakeFileActions implements FileActions {
  FakeFileActions({this.picked, this.folder});

  /// What the next [pickFile] returns; `null` is a cancelled dialog.
  PickedFile? picked;

  /// What [pickFolder] returns; `null` is a cancelled dialog.
  String? folder;

  /// Every [openPath] call.
  final List<String> openedPaths = <String>[];

  final List<String> opened = <String>[];
  final List<String> saved = <String>[];
  final List<({String label, List<String> extensions, List<String> mimeTypes})>
  picks = <({String label, List<String> extensions, List<String> mimeTypes})>[];

  @override
  Future<void> open(String asset) async => opened.add(asset);

  @override
  Future<void> save(String asset) async => saved.add(asset);

  /// Each [saveBytes] call: the bytes, the file name and the MIME type.
  final List<({Uint8List bytes, String filename, String mimeType})> savedBytes =
      <({Uint8List bytes, String filename, String mimeType})>[];

  @override
  Future<void> saveBytes(
    Uint8List bytes,
    String filename,
    String mimeType,
  ) async =>
      savedBytes.add((bytes: bytes, filename: filename, mimeType: mimeType));

  @override
  Future<PickedFile?> pickFile({
    String label = '',
    List<String> extensions = const <String>[],
    List<String> mimeTypes = const <String>[],
  }) async {
    picks.add((label: label, extensions: extensions, mimeTypes: mimeTypes));
    return picked;
  }

  @override
  Future<String?> pickFolder() async => folder;

  @override
  Future<void> openPath(String path) async => openedPaths.add(path);
}

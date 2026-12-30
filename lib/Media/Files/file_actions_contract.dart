import 'dart:typed_data';

/// A file the user chose: its base name and its bytes.
typedef PickedFile = ({String name, Uint8List bytes});

/// Actions on an asset key, including `packages/<package>/...` keys, the platform's dialogs, and paths of this computer.
abstract interface class FileActions {
  Future<void> open(String asset);

  Future<void> save(String asset);

  /// Offers [bytes] made at run time, such as a picture the page drew, for saving as [filename] of type [mimeType].
  Future<void> saveBytes(Uint8List bytes, String filename, String mimeType);

  /// One file from the platform's open dialog, filtered by [extensions] (no dots; all Windows reads) and [mimeTypes]; `null` if cancelled.
  Future<PickedFile?> pickFile({
    String label = '',
    List<String> extensions = const <String>[],
    List<String> mimeTypes = const <String>[],
  });

  /// The path of a folder from the platform's dialog; `null` if cancelled, and in the browser, which names no path.
  Future<String?> pickFolder();

  /// Shows the file or folder at [path] in the program this computer has for it. A failure never names the path, so it
  /// may be logged. The browser has no paths and refuses.
  Future<void> openPath(String path);
}

class File {
  File({
    required this.title,
    required this.additionalInfo,
    required this.baseDir,
    this.label,
  });

  /// The file's name in [baseDir].
  String title;
  String additionalInfo;
  String baseDir;

  /// What a reader sees instead of the file name.
  String? label;
}

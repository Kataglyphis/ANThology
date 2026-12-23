import 'package:flutter/widgets.dart';

/// False: off the web a film opens in the system's own player.
const bool filmPlaysInPage = false;

void pauseFilm() {}

Widget filmView({
  required String film,
  required String still,
  required String title,
  required VoidCallback onFailed,
  required ValueChanged<bool> onFocusChange,
}) => throw UnsupportedError('films play in the page only on the web');

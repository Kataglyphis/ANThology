import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// True: the browser's own player brings keyboard, screen reader, full screen and sound controls.
const bool filmPlaysInPage = true;

web.HTMLVideoElement? _running;

void pauseFilm() => _running?.pause();

/// The film in a `<video>` that starts at once and silent.
Widget filmView({
  required String film,
  required String still,
  required String title,
  required VoidCallback onFailed,
  required ValueChanged<bool> onFocusChange,
}) => HtmlElementView.fromTagName(
  tagName: 'video',
  onElementCreated: (Object element) {
    final video = element as web.HTMLVideoElement;
    video
      ..controls = true
      ..playsInline = true
      // Muted, or Safari refuses to start a film whose element is made after the press.
      ..muted = true
      ..autoplay = true
      ..ariaLabel = title
      ..poster = 'assets/$still'
      ..src = 'assets/$film'
      ..onplay = ((web.Event _) {
        if (_running != video) _running?.pause();
        _running = video;
        // Else a film left with its page starts by itself on the way back.
        video.autoplay = false;
      }).toJS
      ..onfocus = ((web.Event _) => onFocusChange(true)).toJS
      ..onblur = ((web.Event _) => onFocusChange(false)).toJS
      ..onerror = ((JSAny? _) => onFailed()).toJS;
    video.style
      ..width = '100%'
      ..height = '100%'
      ..backgroundColor = 'black';
    // The pressed button is gone, so the keyboard would start again at the top of the page.
    video.addEventListener(
      'loadedmetadata',
      ((web.Event _) => video.focus(
        web.FocusOptions(preventScroll: true),
      )).toJS,
      web.AddEventListenerOptions(once: true),
    );
  },
);

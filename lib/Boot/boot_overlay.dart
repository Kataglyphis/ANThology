import 'boot_overlay_native.dart'
    if (dart.library.js_interop) 'boot_overlay_web.dart';

/// Fades out and removes the start screen the shared `web/index.html` paints before Flutter boots; a no-op off the web.
///
/// `KataglyphisAppShell` calls it once its first page is drawn.
void dismissBootOverlay() => dismissBootOverlayImpl();

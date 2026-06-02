// lib/core/services/map_style_service.dart

import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Loads and applies light / dark Google Map styles based on the current theme.
///
/// Both style files already ship in `assets/map_styles/`. The strings are
/// cached after the first load so every map screen can reuse them cheaply.
class MapStyleService {
  static String? _darkStyle;
  static String? _lightStyle;

  static Future<void> _ensureLoaded() async {
    if (_darkStyle != null && _lightStyle != null) return;
    try {
      _darkStyle ??=
          await rootBundle.loadString('assets/map_styles/dark_theme.json');
      _lightStyle ??=
          await rootBundle.loadString('assets/map_styles/light_theme.json');
    } catch (_) {
      // If the assets are missing we simply fall back to the default map style.
    }
  }

  /// Applies the matching style (dark/light) to [controller].
  static Future<void> apply(
    GoogleMapController controller, {
    required bool isDark,
  }) async {
    await _ensureLoaded();
    final style = isDark ? _darkStyle : _lightStyle;
    if (style != null) {
      await controller.setMapStyle(style);
    }
  }
}

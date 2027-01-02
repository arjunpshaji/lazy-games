import 'dart:io';
import 'package:flutter/services.dart';

bool _loaded = false;

/// Loads the app's bundled typography into Flutter's test font cache so widget
/// and fake-user layout assertions reflect real glyph metrics (not Ahem boxes).
Future<void> loadAppFonts() async {
  if (_loaded) return;
  _loaded = true;

  Future<void> loadFamily(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      final bytes = await File(path).readAsBytes();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await loadFamily('SofiaSansExtraCondensed', [
    'assets/fonts/SofiaSansExtraCondensed.ttf',
  ]);
  await loadFamily('MartianMono', [
    'assets/fonts/MartianMono.ttf',
  ]);
  await loadFamily('Manrope', [
    'assets/fonts/Manrope-Regular.ttf',
    'assets/fonts/Manrope-Medium.ttf',
    'assets/fonts/Manrope-SemiBold.ttf',
    'assets/fonts/Manrope-Bold.ttf',
  ]);
}

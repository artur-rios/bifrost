import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

import 'src/tokens.g.dart';

Future<void>? _loading;

/// Loads every font of the asset manifest into the test engine, so that text
/// and icons render as themselves in widget tests and goldens instead of in
/// the boxes of the test font.
///
/// Each family is registered under its manifest name and, when that name has
/// no `packages/` prefix, also under `packages/bifrost_ui/<name>`: the theme
/// asks for `Geist` of the package `bifrost_ui`, which an app's manifest
/// spells `packages/bifrost_ui/Geist` and this package's own manifest spells
/// `Geist`. Safe to call more than once.
Future<void> loadBifrostFonts() => _loading ??= _load();

Future<void> _load() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<Object?>;

  for (final entry in manifest) {
    final family = (entry! as Map<String, Object?>)['family']! as String;
    final fonts = (entry as Map<String, Object?>)['fonts']! as List<Object?>;
    final names = <String>{
      family,
      if (!family.startsWith('packages/'))
        'packages/${BifrostFonts.package}/$family',
    };
    for (final name in names) {
      final loader = FontLoader(name);
      for (final font in fonts) {
        final asset = (font! as Map<String, Object?>)['asset']! as String;
        loader.addFont(rootBundle.load(asset));
      }
      await loader.load();
    }
  }
}

import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:step_quest/core/sprite_palette.dart';
import 'package:step_quest/data/shop_catalog.dart';
import 'package:step_quest/widgets/pixel_sprite.dart';

/// The shipped body (assets/character/base/base.png) must be drawn in the key
/// skin ramp, or every skin tone would look the same.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<Set<int>> coloursOf(String id) async {
    final item = kShopCatalog.firstWhere((i) => i.id == id);
    final sprite = await SpriteLoader.instance.load(item, item.colors);
    expect(sprite, isNotNull, reason: '$id has no art');
    final data = await sprite!.image
        .toByteData(format: ui.ImageByteFormat.rawStraightRgba);
    final px = data!.buffer.asUint8List();
    return {
      for (var i = 0; i < px.length; i += 4)
        if (px[i + 3] != 0) (px[i] << 16) | (px[i + 1] << 8) | px[i + 2],
    };
  }

  setUp(() => SpriteLoader.instance.useBundle(rootBundle));

  test('the body uses every key skin shade', () async {
    final colours = await coloursOf('base_fair');
    expect(colours, containsAll(kKeyRamps[ColorZone.skin]!));
  });

  test('each skin tone recolours the body', () async {
    for (final tone in ['light', 'medium', 'brown', 'dark']) {
      final colours = await coloursOf('base_$tone');
      expect(colours, containsAll(kSkinPalettes[tone]!), reason: tone);
      expect(colours.intersection(kKeyRamps[ColorZone.skin]!.toSet()), isEmpty,
          reason: '$tone still shows the key skin');
    }
  });
}

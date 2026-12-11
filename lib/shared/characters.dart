import 'dart:ui';

import 'draw.dart';

/// How A and B look, shared by every mini game.
///
/// A (Alessandra) is Italian: very light brown skin and dark hair.
/// B (Bogdan) is Slavic: fair skin, reddish blond hair and freckles.
class Looks {
  static const int aSkin = 0xD9A27A;
  static const int aHair = 0x22160F;
  static const int aHairShade = 0x150D09;
  static const int aBrow = 0x1A0F0A;

  static const int bSkin = 0xF6D6BE;
  static const int bHair = 0xD98A4A;
  static const int bHairShade = 0xB8682E;
  static const int bBrow = 0xB06A38;
  static const int freckle = 0xB8643A;
}

/// A few freckles across B's nose and cheeks. [center] is between the eyes,
/// just under them; [s] scales the spread to the size of the face.
void drawFreckles(Canvas c, Offset center, double s, {double alpha = 0.75}) {
  const spots = [
    Offset(-3.4, 0.2), Offset(-2.2, 1.3), Offset(-3.0, 2.2), Offset(-1.0, 0.6),
    Offset(1.0, 0.6), Offset(2.2, 1.3), Offset(3.4, 0.2), Offset(3.0, 2.2),
  ];
  final p = fill(hex(Looks.freckle, alpha));
  final r = (0.35 * s).clamp(0.4, 1.4);
  for (final o in spots) {
    c.drawCircle(center + o * s, r, p);
  }
}

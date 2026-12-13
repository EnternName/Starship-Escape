import 'package:flutter_test/flutter_test.dart';
import 'package:starship_escape/bar/bar_scene.dart';
import 'package:starship_escape/bar/bar_script.dart';
import 'package:starship_escape/minigames.dart';

void main() {
  test('the bar scene plays every line in order and ends on the last', () {
    final s = BarScene();
    var guard = 0;
    while (!s.ended && guard++ < 200) {
      for (var i = 0; i < 120; i++) {
        s.update(1 / 60);
      }
      if (!s.ended) s.advance();
    }
    expect(s.index, barScript.length - 1);
    expect(s.ended, isTrue);
    expect(s.bLook, greaterThan(0.9));
    expect(s.glass, greaterThan(0.9));
  });

  test('a tap while typing finishes the line instead of skipping it', () {
    final s = BarScene();
    s.update(1 / 60);
    expect(s.typing, isTrue);
    s.advance();
    expect(s.index, 0);
    expect(s.typing, isFalse);
  });

  test('the story runs bar, party, keep warm, rocket; the rest are secret', () {
    expect([for (final g in miniGames) if (!g.secret) g.title], ['THE BAR', 'THE PARTY', 'KEEP WARM', 'ROOFTOP RUN']);
    expect([for (final g in miniGames) if (g.secret) g.title], ['STAGE FRIGHT', 'WORKSHOP']);
  });

  test('with a next chapter, the last line continues instead of replaying', () {
    var next = 0;
    final s = BarScene(onNext: () => next++);
    for (var i = 0; i < 200 && !s.ended; i++) {
      s.advance();
    }
    expect(s.ended, isTrue);
    expect(next, 0);
    s.advance();
    expect(next, 1);
    expect(s.index, barScript.length - 1);
  });
}

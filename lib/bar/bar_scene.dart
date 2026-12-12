import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../shared/characters.dart';
import '../shared/draw.dart';
import '../shared/stage_frame.dart';
import 'bar_script.dart';

const double _w = 960, _h = 540;
const double _ax = 300, _bx = 660, _counterY = 372;

/// The bar where A and B meet: a short scene, not a game. Space, Enter or a
/// tap shows the next line.
class BarScreen extends StatefulWidget {
  const BarScreen({super.key, required this.onExit, this.onNext});
  final VoidCallback onExit;

  /// Continues into the next chapter once the scene has ended.
  final VoidCallback? onNext;

  @override
  State<BarScreen> createState() => _BarScreenState();
}

class _BarScreenState extends State<BarScreen> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final BarScene _scene = BarScene(onNext: widget.onNext);
  final FocusNode _focus = FocusNode();
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((d) {
      final dt = ((d - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
      _last = d;
      _scene.update(dt);
    })
      ..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focus.dispose();
    _scene.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.arrowRight) {
      _scene.advance();
    } else if (k == LogicalKeyboardKey.keyR) {
      _scene.restart();
    } else if (k == LogicalKeyboardKey.escape) {
      widget.onExit();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    _scene.reduceMotion = MediaQuery.of(context).disableAnimations;
    return StageFrame(
      onExit: widget.onExit,
      stage: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _scene.advance,
          child: RepaintBoundary(child: CustomPaint(painter: _BarPainter(_scene), size: Size.infinite)),
        ),
      ),
      caption: [
        keyHint(['Space', ' or ', 'tap', ' next line']),
        keyHint(['R', ' replay']),
        const Text('Where it starts: a bar, a glance, and a feeling neither of them expected.', style: TextStyle(color: ashColor, fontSize: 13)),
      ],
    );
  }
}

class BarSpark {
  BarSpark(this.x, this.y, this.vx, this.vy, this.life, this.color);
  double x, y, vx, vy, life;
  final double max = 1.2;
  final Color color;
}

/// The scene's state, advanced by a ticker. Plain Dart so tests can drive it.
class BarScene extends ChangeNotifier {
  bool reduceMotion = false;
  double real = 0;

  /// Called on the last line, instead of replaying, to go to the next chapter.
  final VoidCallback? onNext;

  /// Index of the current line, and how much of it has been typed.
  int index = 0;
  double typed = 0;

  // Acting, each eased toward its target.
  double aLook = 0, bLook = 0, wave = 0, glass = 0, shake = 0, flash = 0, sparkK = 0, endK = 0, intro = 0;
  final List<BarSpark> sparks = [];
  final math.Random _rng = math.Random(4);

  BarLine get line => barScript[index];
  bool get typing => typed < line.text.length;
  bool get ended => line.cue == Cue.end && !typing;

  BarScene({this.onNext}) {
    _apply(line.cue);
  }

  void restart() {
    index = 0;
    typed = 0;
    aLook = bLook = wave = glass = shake = flash = sparkK = endK = intro = 0;
    sparks.clear();
    _apply(line.cue);
  }

  void advance() {
    if (typing) {
      typed = line.text.length.toDouble();
      return;
    }
    if (index >= barScript.length - 1) {
      final next = onNext;
      next != null ? next() : restart();
      return;
    }
    index++;
    typed = 0;
    _apply(line.cue);
  }

  void _apply(Cue c) {
    switch (c) {
      case Cue.quake:
        shake = reduceMotion ? 0 : 10;
        flash = 1;
      case Cue.spark:
        for (var i = 0; i < 40; i++) {
          _burst();
        }
      default:
        break;
    }
  }

  bool _reached(Cue c) {
    for (var i = 0; i <= index; i++) {
      if (barScript[i].cue == c) return true;
    }
    return false;
  }

  void _burst() {
    final x = (_ax + _bx) / 2 + (_rng.nextDouble() - 0.5) * 60;
    final y = 250 + (_rng.nextDouble() - 0.5) * 40;
    final an = _rng.nextDouble() * math.pi * 2;
    final sp = 40 + _rng.nextDouble() * 120;
    final col = _rng.nextBool() ? const Color(0xFFFF6B8F) : const Color(0xFFFFD36B);
    sparks.add(BarSpark(x, y, math.cos(an) * sp, math.sin(an) * sp - 30, 0.6 + _rng.nextDouble() * 0.6, col));
  }

  void update(double dt) {
    real += dt;
    intro = math.min(1, intro + dt / 1.2);
    typed = math.min(line.text.length.toDouble(), typed + dt * 42);
    double toward(double v, double target, double rate) => v + (target - v) * math.min(1, dt * rate);
    aLook = toward(aLook, _reached(Cue.lookAtB) ? 1 : 0, 4);
    bLook = toward(bLook, _reached(Cue.bTurns) ? 1 : 0, 3);
    glass = toward(glass, _reached(Cue.slideGlass) ? 1 : 0, 2.2);
    sparkK = toward(sparkK, _reached(Cue.spark) ? 1 : 0, 2);
    endK = toward(endK, ended ? 1 : 0, 1.2);
    // A keeps waving for as long as her line is up.
    wave = toward(wave, line.cue == Cue.wave ? 1 : 0, 8);
    shake = math.max(0, shake - dt * 14);
    flash = math.max(0, flash - dt * 1.6);
    if (sparkK > 0.5 && _rng.nextDouble() < dt * 6 && !reduceMotion) _burst();
    for (final s in sparks) {
      s.x += s.vx * dt;
      s.y += s.vy * dt;
      s.vy += 40 * dt;
      s.life -= dt;
    }
    sparks.removeWhere((s) => s.life <= 0);
    notifyListeners();
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.s) : super(repaint: s);
  final BarScene s;

  double get real => s.real;

  @override
  void paint(Canvas c, Size size) {
    final k = size.width / _w;
    c.save();
    c.scale(k, size.height / _h);
    c.clipRect(const Rect.fromLTWH(0, 0, _w, _h));
    final ox = s.shake > 0 ? math.sin(real * 70) * s.shake : 0.0;
    final oy = s.shake > 0 ? math.cos(real * 55) * s.shake * 0.6 : 0.0;
    c.save();
    c.translate(ox, oy);
    _room(c);
    _person(c, _ax, true);
    _person(c, _bx, false);
    _counter(c);
    _glasses(c);
    c.restore();
    for (final p in s.sparks) {
      final a = (p.life / p.max).clamp(0.0, 1.0);
      c.drawCircle(Offset(p.x, p.y), 2 + a * 2, glow(p.color.withValues(alpha: a)));
    }
    if (s.sparkK > 0.05) {
      // A warm thread of light between their eyes.
      final p0 = Offset(_ax + 20, 200), p1 = Offset(_bx - 20, 200);
      for (var i = 0; i <= 14; i++) {
        final q = Offset.lerp(p0, p1, i / 14)!;
        final tw = math.sin(real * 9 + i) * 0.5 + 0.5;
        c.drawCircle(q.translate(0, math.sin(real * 4 + i * 0.7) * 4), 1.5 + tw * 1.5, glow(rgba(255, 190, 210, s.sparkK * (0.2 + tw * 0.4))));
      }
    }
    if (s.flash > 0) rect(c, 0, 0, _w, _h, glow(rgba(255, 150, 80, s.flash * 0.35)));
    // Vignette.
    rect(c, 0, 0, _w, _h,
        shaderPaint(radial(const Offset(_w / 2, _h / 2), _h * 1.05, [const Color(0x00000000), const Color(0x00000000), hex(0x05020C, 0.6)], [0, 0.55, 1])));
    _dialogue(c);
    if (s.intro < 1) rect(c, 0, 0, _w, _h, fill(hex(0x05020C, 1 - s.intro)));
    if (s.endK > 0.01) _endCard(c);
    c.restore();
  }

  void _room(Canvas c) {
    rect(c, 0, 0, _w, _h, shaderPaint(linear(Offset.zero, const Offset(0, _h), [hex(0x2A1630), hex(0x1A0E22)])));
    // Window onto the burning sky, with a rocket climbing now and then.
    const win = Rect.fromLTWH(60, 60, 200, 170);
    c.drawRRect(RRect.fromRectAndRadius(win, const Radius.circular(8)),
        shaderPaint(linear(win.topCenter, win.bottomCenter, [hex(0x5A1A3A), hex(0xFF7A3D), hex(0xFFC46B)])));
    c.save();
    c.clipRect(win);
    for (var i = 0; i < 6; i++) {
      final bx = 60 + i * 36.0, bh = 30 + (i * 37 % 50).toDouble();
      rect(c, bx, 230 - bh, 30, bh, fill(hex(0x2A1028)));
    }
    final rt = (real % 7) / 7;
    if (rt < 0.6) {
      final ry = 230 - rt / 0.6 * 220;
      rect(c, 190, ry, 4, 12, fill(hex(0xF4EFFC)));
      c.drawCircle(Offset(192, ry + 16), 5, glow(rgba(255, 210, 120, 0.8)));
      line(c, 192, ry + 18, 192, 232, stroke(rgba(255, 230, 200, 0.35), 3));
    }
    c.restore();
    rr(c, 56, 56, 208, 178, 10, stroke(hex(0x3A2040), 8));
    line(c, 160, 60, 160, 230, stroke(hex(0x3A2040), 5));
    // Neon sign.
    final on = math.sin(real * 13) > -0.9 || math.sin(real * 3.1) > 0.2;
    final neon = hex(0xFF6B8F, on ? 1 : 0.25);
    drawText(c, 'LAST CALL', 620, 110, size: 34, family: fontDisplay, color: neon, align: TextAlign.center);
    if (on) c.drawCircle(const Offset(620, 98), 90, glow(rgba(255, 107, 143, 0.08)));
    // Shelves and bottles.
    for (final y in const [170.0, 230.0]) {
      rect(c, 440, y, 380, 6, fill(hex(0x4A2A3A)));
      for (var i = 0; i < 11; i++) {
        final x = 452 + i * 34.0;
        final col = [0x9FE3FF, 0xFFD36B, 0x7CD36B, 0xFF8FB8, 0xE8772E][(i + y.toInt()) % 5];
        rr(c, x, y - 34, 14, 34, 4, fill(hex(col, 0.55)));
        rect(c, x + 5, y - 44, 4, 10, fill(hex(col, 0.55)));
      }
    }
    // Hanging lamps.
    for (final x in const [_ax, _bx]) {
      line(c, x, 0, x, 40, stroke(hex(0x3A2040), 2));
      c.drawPath(Path()..moveTo(x - 18, 52)..lineTo(x + 18, 52)..lineTo(x + 10, 40)..lineTo(x - 10, 40)..close(), fill(hex(0x3A2040)));
      c.drawCircle(Offset(x, 140), 140, shaderPaint(radial(Offset(x, 140), 140, [rgba(255, 200, 140, 0.16), rgba(255, 200, 140, 0)]), add: true));
    }
  }

  void _counter(Canvas c) {
    rect(c, 0, _counterY, _w, 14, fill(hex(0x8A4A2A)));
    rect(c, 0, _counterY, _w, 3, fill(hex(0xC07A4A)));
    rect(c, 0, _counterY + 14, _w, _h - _counterY, shaderPaint(linear(const Offset(0, _counterY), const Offset(0, _h), [hex(0x4A2418), hex(0x24100C)])));
    for (var i = 0; i < 8; i++) {
      rect(c, i * 130.0 + 20, _counterY + 26, 2, _h, fill(hex(0x1A0A08, 0.5)));
    }
  }

  void _glasses(Canvas c) {
    final rattle = s.shake > 0 ? math.sin(real * 60) * s.shake * 0.3 : 0.0;
    // B's glass.
    _glass(c, _bx - 40 + rattle, hex(0xFFC46B));
    // A's glass slides down the counter toward B.
    final gx = lerpD(_ax + 46, _bx - 82, ease(s.glass));
    _glass(c, gx - rattle, hex(0xFF6B8F));
    if (s.glass > 0.05 && s.glass < 0.95) {
      for (var i = 1; i < 6; i++) {
        c.drawCircle(Offset(gx - i * 10, _counterY - 4), 2, fill(rgba(255, 255, 255, 0.12 * (6 - i) / 6)));
      }
    }
  }

  void _glass(Canvas c, double x, Color drink) {
    final p = Path()
      ..moveTo(x - 9, _counterY - 30)
      ..lineTo(x + 9, _counterY - 30)
      ..lineTo(x + 7, _counterY)
      ..lineTo(x - 7, _counterY)
      ..close();
    rr(c, x - 7, _counterY - 18, 14, 17, 2, fill(drink.withValues(alpha: 0.75)));
    c.drawPath(p, fill(rgba(255, 255, 255, 0.12)));
    c.drawPath(p, stroke(rgba(255, 255, 255, 0.5), 1.4));
  }

  /// A seated person, from the waist up, above the counter.
  void _person(Canvas c, double x, bool isA) {
    final face = isA ? 1.0 : -1.0;
    final breathe = math.sin(real * 1.8 + (isA ? 0 : 1.3)) * 1.5;
    final skin = hex(isA ? Looks.aSkin : Looks.bSkin);
    final hair = hex(isA ? Looks.aHair : Looks.bHair);
    final jacket = isA ? hex(0xE0456A) : hex(0x2E9C9C);
    final jacketD = isA ? hex(0x9A2440) : hex(0x1E6A6A);
    // Where the head points: B looks down at the glass until A gets through.
    final look = isA ? s.aLook : s.bLook;
    final headX = x + face * (4 + look * 6);
    final headY = 196 + breathe + (isA ? 0 : (1 - look) * 10);
    // Stool top peeks out below the counter, then the back.
    c.save();
    c.translate(x, 0);
    c.scale(face, 1);
    // A's long hair falls behind her shoulders.
    if (isA) {
      c.drawPath(
          Path()
            ..moveTo(-26, 186 + breathe)
            ..quadraticBezierTo(-40, 240, -30, 292)
            ..lineTo(10, 292)
            ..quadraticBezierTo(10, 240, 6, 186 + breathe)
            ..close(),
          fill(hex(Looks.aHairShade)));
    }
    // Torso.
    final torso = Path()
      ..moveTo(-38, _counterY)
      ..quadraticBezierTo(-40, 250 + breathe, -24, 232 + breathe)
      ..lineTo(24, 232 + breathe)
      ..quadraticBezierTo(40, 250 + breathe, 38, _counterY)
      ..close();
    c.drawPath(torso, shaderPaint(linear(Offset(0, 232 + breathe), const Offset(0, _counterY), [jacket, jacketD])));
    rect(c, -6, 226 + breathe, 12, 12, fill(skin));
    // Back arm resting on the counter.
    line(c, -22, 250 + breathe, 18, _counterY - 8, stroke(jacketD, 14, cap: StrokeCap.round));
    c.drawCircle(const Offset(24, _counterY - 8), 7, fill(skin));
    c.restore();

    // Head.
    c.save();
    c.translate(headX, headY);
    c.scale(face, 1);
    c.rotate((isA ? 0.0 : (1 - look) * 0.22) + (isA && s.wave > 0 ? math.sin(real * 10) * 0.03 : 0));
    c.drawCircle(Offset.zero, 26, fill(skin));
    // Hair: A's dark and long with a side part, B's reddish blond and a bit messy.
    if (isA) {
      c.drawPath(
          Path()
            ..moveTo(-27, 8)
            ..quadraticBezierTo(-32, -26, -4, -30)
            ..quadraticBezierTo(24, -32, 27, -6)
            ..quadraticBezierTo(12, -18, -4, -14)
            ..quadraticBezierTo(-14, -6, -16, 12)
            ..close(),
          fill(hair));
    } else {
      c.drawPath(
          Path()
            ..moveTo(-26, 4)
            ..quadraticBezierTo(-30, -28, 0, -30)
            ..quadraticBezierTo(28, -30, 26, -10)
            ..lineTo(18, -16)
            ..lineTo(14, -10)
            ..lineTo(6, -18)
            ..lineTo(0, -12)
            ..quadraticBezierTo(-14, -10, -16, 6)
            ..close(),
          fill(hair));
      for (var i = 0; i < 3; i++) {
        c.drawCircle(Offset(-14 + i * 12.0, -28 + (i.isOdd ? -3 : 0)), 7, fill(hair));
      }
    }
    // Eye, brow and a small smile, toward the other.
    final blink = math.sin(real * 1.3 + (isA ? 0 : 2)) > 0.985;
    final ex = 11.0, ey = isA ? -2.0 : -2.0 + (1 - look) * 3;
    if (blink || (!isA && look < 0.3)) {
      line(c, ex - 4, ey, ex + 4, ey, stroke(hex(0x1A0F22), 2.2, cap: StrokeCap.round));
    } else {
      c.drawOval(Rect.fromCenter(center: Offset(ex, ey), width: 8, height: 9), fill(hex(0xFFFFFF)));
      c.drawCircle(Offset(ex + 1.5, ey + 0.5), 2.6, fill(hex(0x2A1A14)));
    }
    final browUp = (isA ? s.wave * 3 : look * 2) + s.sparkK * 1.5;
    line(c, ex - 6, ey - 9 - browUp, ex + 5, ey - 10 - browUp, stroke(hex(isA ? Looks.aBrow : Looks.bBrow), 2.4, cap: StrokeCap.round));
    if (!isA) drawFreckles(c, Offset(ex, ey + 9), 1.7, alpha: 0.75);
    final smile = isA ? 0.4 + s.sparkK * 0.6 : look * 0.4 + s.sparkK * 0.6;
    c.drawArc(Rect.fromCenter(center: Offset(ex - 2, 12), width: 10 + smile * 4, height: 4 + smile * 5), 0.2, math.pi - 0.4, false,
        stroke(hex(0x6A2A2A), 2, cap: StrokeCap.round));
    if (s.sparkK > 0.1) {
      c.drawOval(Rect.fromCenter(center: Offset(ex + 2, 8), width: 10, height: 5), fill(rgba(255, 90, 130, 0.35 * s.sparkK)));
    }
    c.restore();

    // A's front arm waves when she calls out.
    if (isA) {
      final up = s.wave;
      final sw = math.sin(real * 12) * 0.35 * up;
      final sh = Offset(x + 22, 244 + breathe);
      final hand = Offset(x + 22 + lerpD(20, 22, up) + sw * 20, lerpD(_counterY - 10, 150, up));
      final elbow = Offset.lerp(sh, hand, 0.5)! + Offset(14 * (1 - up) + 10 * up, 6 - 8 * up);
      c.drawPath(Path()..moveTo(sh.dx, sh.dy)..lineTo(elbow.dx, elbow.dy)..lineTo(hand.dx, hand.dy), stroke(jacket, 14, cap: StrokeCap.round));
      c.drawCircle(hand, 8, fill(skin));
    }
  }

  void _dialogue(Canvas c) {
    final l = s.line;
    final shown = l.text.substring(0, s.typed.floor().clamp(0, l.text.length));
    const box = Rect.fromLTWH(120, 420, 720, 96);
    c.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(12)), fill(rgba(14, 10, 28, 0.86)));
    final edge = switch (l.who) { Who.a => hex(0xFF6B8F), Who.b => hex(0x4FD1C5), Who.narrator => hex(0xB3A9C9) };
    c.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(12)), stroke(edge.withValues(alpha: 0.7), 1.5));
    final name = switch (l.who) { Who.a => 'A', Who.b => 'B', Who.narrator => '' };
    if (name.isNotEmpty) {
      rr(c, box.left + 18, box.top - 14, 40, 26, 8, fill(edge));
      drawText(c, name, box.left + 38, box.top + 6, size: 15, family: fontDisplay, color: hex(0x1A0F22), align: TextAlign.center);
    }
    final tp = TextPainter(
      text: TextSpan(
          text: shown,
          style: TextStyle(
              fontFamily: fontBody,
              fontSize: 21,
              height: 1.3,
              fontStyle: l.who == Who.narrator ? FontStyle.italic : FontStyle.normal,
              color: l.who == Who.narrator ? hex(0xD8D0EA) : hex(0xF4EFFC))),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: box.width - 60);
    tp.paint(c, Offset(box.left + 30, box.top + 24));
    if (!s.typing && !s.ended && math.sin(real * 5) > -0.2) {
      final p = Path()..moveTo(box.right - 30, box.bottom - 22)..lineTo(box.right - 20, box.bottom - 22)..lineTo(box.right - 25, box.bottom - 15)..close();
      c.drawPath(p, fill(edge));
    }
    drawText(c, '${s.index + 1} / ${barScript.length}', box.right - 14, box.top - 8, size: 11, color: hex(0xB3A9C9, 0.8), align: TextAlign.right);
  }

  void _endCard(Canvas c) {
    final a = s.endK;
    rect(c, 0, 0, _w, 400, fill(rgba(14, 10, 28, 0.55 * a)));
    drawText(c, 'A  &  B  ·  THE NIGHT IT STARTED', _w / 2, 150, size: 13, color: hex(0xFF9AB0, a), weight: FontWeight.w600, align: TextAlign.center);
    drawText(c, 'THE BAR', _w / 2 + 3, 233, size: 72, family: fontDisplay, color: hex(0xFF6B8F, a), align: TextAlign.center);
    drawText(c, 'THE BAR', _w / 2, 230, size: 72, family: fontDisplay, color: hex(0xF4EFFC, a), align: TextAlign.center);
    final more = s.onNext != null;
    drawText(c, more ? 'Next: the party.' : 'Next: the party. Press Esc for the menu.', _w / 2, 280, size: 16, color: hex(0xB3A9C9, a), align: TextAlign.center);
    if (s.endK > 0.8 && math.sin(real * 4) > -0.3) {
      drawText(c, more ? 'PRESS SPACE OR TAP FOR THE NEXT CHAPTER  ·  R TO WATCH AGAIN' : 'PRESS SPACE OR TAP TO WATCH AGAIN', _w / 2, 330,
          size: 16, color: hex(0x9FE3FF, a), weight: FontWeight.w600, align: TextAlign.center);
    }
  }

  @override
  bool shouldRepaint(covariant _BarPainter old) => false;
}

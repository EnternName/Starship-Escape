import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../shared/stage_frame.dart';
import 'party_game.dart';

/// The Party: the top-down crowd mini game.
class PartyScreen extends StatefulWidget {
  const PartyScreen({super.key, required this.onExit, this.onNext});
  final VoidCallback onExit;

  /// Continues into the next chapter once B has noticed A.
  final VoidCallback? onNext;

  @override
  State<PartyScreen> createState() => _PartyScreenState();
}

class _PartyScreenState extends State<PartyScreen> {
  PartyGame? _game;

  @override
  Widget build(BuildContext context) {
    final game = _game ??= PartyGame(reduceMotion: MediaQuery.of(context).disableAnimations, onExit: widget.onExit, onNext: widget.onNext);
    final touch = isTouchDevice;
    return StageFrame(
      onExit: widget.onExit,
      stage: Listener(onPointerDown: (_) => game.onStageTap(), child: GameWidget(game: game)),
      overlay: touch ? _DPad(game: game) : null,
      caption: [
        if (!touch) ...[
          keyHint(['← ↑ → ↓', ' or ', 'W A S D', ' move']),
          keyHint(['R', ' restart']),
          keyHint(['M', ' sound']),
        ],
        const Text('You are A. Get in front of B and stay there until B notices you.', style: TextStyle(color: ashColor, fontSize: 13)),
      ],
    );
  }
}

class _DPad extends StatelessWidget {
  const _DPad({required this.game});
  final PartyGame game;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final s = box.maxWidth < 600 ? 40.0 : 56.0;
      Widget b(String label, void Function(bool) f) => TouchButton(size: s, label: label, onChange: f);
      return Align(
        alignment: Alignment.bottomLeft,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: SizedBox(
            width: s * 3,
            height: s * 3,
            child: Stack(children: [
              Positioned(left: s, top: 0, child: b('▲', (v) => game.setTouch(u: v))),
              Positioned(left: 0, top: s, child: b('◀', (v) => game.setTouch(l: v))),
              Positioned(left: s * 2, top: s, child: b('▶', (v) => game.setTouch(r: v))),
              Positioned(left: s, top: s * 2, child: b('▼', (v) => game.setTouch(d: v))),
            ]),
          ),
        ),
      );
    });
  }
}

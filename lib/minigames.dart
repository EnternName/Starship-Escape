import 'package:flutter/widgets.dart';

import 'bar/bar_scene.dart';
import 'bench/bench_screen.dart';
import 'game/runner_screen.dart';
import 'games/stage/stage_screen.dart';
import 'games/workshop/workshop_screen.dart';
import 'party/party_screen.dart';

/// One entry in the mini game menu.
///
/// To add a game: build a screen widget that takes an `onExit` callback
/// (and `onNext`, if it is a story chapter that leads into the next one)
/// (wrap it in `StageFrame` from `shared/stage_frame.dart` to match the look),
/// then add one line to [miniGames]. The list is in story order, with the
/// secret games last.
class MiniGame {
  const MiniGame({required this.title, required this.tagline, required this.view, required this.accent, required this.build, this.secret = false});

  final String title;
  final String tagline;

  /// Shown on the card, for example "SIDE VIEW" or "TOP DOWN".
  final String view;
  final Color accent;
  /// Builds the screen. [onNext] continues into the next story chapter; it is
  /// null for the last chapter and for the secret games.
  final Widget Function(VoidCallback onExit, VoidCallback? onNext) build;

  /// An Easter egg: hidden from the menu until unlocked.
  final bool secret;
}

final List<MiniGame> miniGames = [
  MiniGame(
    title: 'THE BAR',
    tagline: 'Neither of them came to meet anyone. A spots B across the bar and tries to catch his eye.',
    view: 'SCENE',
    accent: const Color(0xFFFF6B8F),
    build: (onExit, onNext) => BarScreen(onExit: onExit, onNext: onNext),
  ),
  MiniGame(
    title: 'THE PARTY',
    tagline: 'The venue is packed and B is oblivious. As A, push through the crowd and get noticed.',
    view: 'TOP DOWN',
    accent: const Color(0xFFFF8FB8),
    build: (onExit, onNext) => PartyScreen(onExit: onExit, onNext: onNext),
  ),
  MiniGame(
    title: 'KEEP WARM',
    tagline: 'A and B wait on a frozen launch pad. Hug and kiss to stay cozy, then board on time.',
    view: 'TAP',
    accent: const Color(0xFFFF5C8A),
    build: (onExit, onNext) => BenchScreen(onExit: onExit, onNext: onNext),
  ),
  MiniGame(
    title: 'ROOFTOP RUN',
    tagline: 'A and B run across the collapsing city together. Reach a rocket before the last one leaves.',
    view: 'SIDE VIEW',
    accent: const Color(0xFFFF7A3D),
    build: (onExit, _) => RunnerScreen(onExit: onExit),
  ),
  // Parked outside the story for now: Easter eggs, shown once the player
  // types "encore" on the menu or taps the title five times.
  MiniGame(
    title: 'STAGE FRIGHT',
    tagline: 'Show night on the ship. Hit the timing bar on cue, or A and B go off script.',
    view: 'TIMING',
    accent: const Color(0xFFFF8FB8),
    secret: true,
    build: (onExit, _) => StageScreen(onExit: onExit),
  ),
  MiniGame(
    title: 'WORKSHOP',
    tagline: 'Movement class with the other performers. Hit each arrow as it reaches the ring.',
    view: 'RHYTHM',
    accent: const Color(0xFFFFD166),
    secret: true,
    build: (onExit, _) => WorkshopScreen(onExit: onExit),
  ),
];

import 'audio/backend.dart';

/// Sound effects. Every sound is fetched and decoded in the background as
/// soon as the first game opens, so nothing has to load mid-game. Browsers
/// only let audio start after the player interacts, so [init] is called from
/// an input handler.
class Sfx {
  Sfx({this.ambient = true}) {
    _preloaded ??= AudioBackend.preload(_files).catchError((Object _) {});
  }

  static Future<void>? _preloaded;

  /// Whether the background rumble plays.
  final bool ambient;

  static const _files = [
    'jump.wav', 'land.wav', 'hit.wav', 'boom.wav', 'creak.wav', 'lucky.wav', 'shortcut.wav',
    'launch.wav', 'win.wav', 'lose.wav', 'debris.wav', 'rumble.wav',
    'ws_on0.wav', 'ws_on1.wav', 'ws_on2.wav', 'ws_on3.wav', 'ws_back0.wav', 'ws_back1.wav', 'ws_back2.wav', 'ws_back3.wav',
    'ws_chime0.wav', 'ws_chime1.wav', 'ws_chime2.wav', 'ws_chime3.wav', 'ws_oops.wav',
  ];

  bool _started = false;
  bool muted = false;
  AudioLoop? _rumble;
  bool _disposed = false;
  double _rumbleVol = -1;

  Future<void> init() async {
    // Resume every time: phones suspend audio when the page is backgrounded.
    try {
      AudioBackend.unlock();
    } catch (_) {}
    if (_started) return;
    _started = true;
    try {
      await _preloaded;
      if (ambient && !_disposed) _rumble = await AudioBackend.loop('rumble.wav', muted ? 0 : 0.15);
      if (_disposed) _rumble?.stop();
    } catch (_) {
      // Audio is optional; the game plays fine without it.
    }
  }

  /// Stops the background rumble. Call when the game closes.
  void dispose() {
    _disposed = true;
    _rumble?.stop();
    _rumble = null;
  }

  void toggleMute() {
    muted = !muted;
    _rumbleVol = -1;
    rumble(0);
  }

  /// Sets the background rumble, which swells during quakes.
  void rumble(double quake) {
    final v = muted ? 0.0 : (0.12 + quake * 0.2).clamp(0.0, 0.6);
    if ((v - _rumbleVol).abs() < 0.04) return;
    _rumbleVol = v;
    try {
      _rumble?.setVolume(v);
    } catch (_) {}
  }

  Future<void> _play(String name, double volume) async {
    if (!_started || muted) return;
    try {
      await AudioBackend.play(name, volume);
    } catch (_) {}
  }

  void jump() => _play('jump.wav', 0.3);
  void land() => _play('land.wav', 0.4);
  void hit() => _play('hit.wav', 0.6);
  void boom() => _play('boom.wav', 0.7);
  void creak() => _play('creak.wav', 0.25);
  void lucky() => _play('lucky.wav', 0.35);
  void shortcut() => _play('shortcut.wav', 0.7);
  void launch() => _play('launch.wav', 0.8);
  void win() => _play('win.wav', 0.5);
  void lose() => _play('lose.wav', 0.5);
  void debris() => _play('debris.wav', 0.3);

  // Workshop: one beat of drums and bass over chord [chord] (0..3), the hit
  // chime for a move (0..3), and a wrong step.
  void groove(int chord) => _play('ws_on$chord.wav', 0.55);
  void backbeat(int chord) => _play('ws_back$chord.wav', 0.5);
  void chime(int move) => _play('ws_chime$move.wav', 0.35);
  void oops() => _play('ws_oops.wav', 0.5);
}

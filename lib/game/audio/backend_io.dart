import 'package:flame_audio/flame_audio.dart';

/// Native and test builds: flame_audio, with a small pool per sound.
class AudioBackend {
  static final Map<String, AudioPool> _pools = {};

  static Future<void> preload(List<String> files) async {
    await FlameAudio.audioCache.loadAll(files);
  }

  static void unlock() {}

  static Future<void> play(String name, double volume) async {
    final pool = _pools[name] ??= await FlameAudio.createPool(name, maxPlayers: 4);
    await pool.start(volume: volume);
  }

  static Future<AudioLoop> loop(String name, double volume) async => _IoLoop(await FlameAudio.loop(name, volume: volume));
}

abstract class AudioLoop {
  void setVolume(double v);
  void stop();
}

class _IoLoop implements AudioLoop {
  _IoLoop(this._p);
  final AudioPlayer _p;
  @override
  void setVolume(double v) => _p.setVolume(v);
  @override
  void stop() => _p.dispose();
}

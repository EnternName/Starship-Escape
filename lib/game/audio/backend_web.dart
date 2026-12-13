import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:web/web.dart' as web;

/// Web builds: plain Web Audio. Every sound is fetched and decoded once,
/// up front, and each play is a cheap buffer source on one shared
/// AudioContext. audioplayers makes an <audio> element and an AudioContext
/// per player, which stutters on phones, Safari most of all.
class AudioBackend {
  static web.AudioContext? _ctx;
  static final Map<String, web.AudioBuffer> _buffers = {};
  static final Map<String, Future<void>> _loading = {};

  static web.AudioContext get _context => _ctx ??= web.AudioContext();

  /// Fetches and decodes [files]. Needs no user gesture: the context starts
  /// suspended and [unlock] resumes it on the first input.
  static Future<void> preload(List<String> files) => Future.wait([for (final f in files) _load(f)]);

  static Future<void> _load(String f) => _loading[f] ??= () async {
        final url = ui_web.assetManager.getAssetUrl('assets/audio/$f');
        final res = await web.window.fetch(url.toJS).toDart;
        final bytes = await res.arrayBuffer().toDart;
        _buffers[f] = await _context.decodeAudioData(bytes).toDart;
      }();

  /// Call from an input handler: browsers only start audio after a gesture.
  static void unlock() {
    final c = _context;
    if (c.state != 'running') c.resume();
  }

  static Future<void> play(String name, double volume) async {
    final buf = _buffers[name];
    if (buf == null) {
      _load(name);
      return; // Not decoded yet; skip rather than wait and play late.
    }
    _source(buf, volume).start();
  }

  static Future<AudioLoop> loop(String name, double volume) async {
    await _load(name);
    final s = _WebLoop(_buffers[name]!, volume);
    return s;
  }

  static ({web.AudioBufferSourceNode src, web.GainNode gain}) _node(web.AudioBuffer buf, double volume) {
    final c = _context;
    final src = c.createBufferSource()..buffer = buf;
    final gain = c.createGain();
    gain.gain.value = volume;
    src.connect(gain);
    gain.connect(c.destination);
    return (src: src, gain: gain);
  }

  static web.AudioBufferSourceNode _source(web.AudioBuffer buf, double volume) => _node(buf, volume).src;
}

abstract class AudioLoop {
  void setVolume(double v);
  void stop();
}

class _WebLoop implements AudioLoop {
  _WebLoop(web.AudioBuffer buf, double volume) {
    final n = AudioBackend._node(buf, volume);
    _src = n.src..loop = true;
    _gain = n.gain;
    _src.start();
  }
  late final web.AudioBufferSourceNode _src;
  late final web.GainNode _gain;

  @override
  void setVolume(double v) => _gain.gain.value = v;
  @override
  void stop() {
    try {
      _src.stop();
    } catch (_) {}
    _src.disconnect();
  }
}

import 'package:audioplayers/audioplayers.dart';

import '../../../../core/constants/ambient_sounds.dart';
import '../../domain/repositories/white_noise_port.dart';

/// audioplayers-backed ambience + end chime. Every call swallows playback
/// errors: audio is a nicety and must never break a focus session.
class AudioWhiteNoise implements WhiteNoisePort {
  AudioWhiteNoise();

  final AudioPlayer _ambient = AudioPlayer();
  final AudioPlayer _chime = AudioPlayer();
  String? _playingId;

  @override
  Future<void> play(String soundId) async {
    if (!AmbientSounds.enabled) return;
    final asset = AmbientSounds.assetFor(soundId);
    if (asset == null) return;
    if (_playingId == soundId) return;
    try {
      await _ambient.setReleaseMode(ReleaseMode.loop);
      await _ambient.setVolume(0.6);
      await _ambient.play(AssetSource(asset));
      _playingId = soundId;
    } catch (_) {
      _playingId = null;
    }
  }

  @override
  Future<void> stop() async {
    _playingId = null;
    try {
      await _ambient.stop();
    } catch (_) {}
  }

  @override
  Future<void> playEndChime() async {
    try {
      await _chime.setReleaseMode(ReleaseMode.release);
      await _chime.play(AssetSource(AmbientSounds.endChimeAsset));
    } catch (_) {}
  }

  Future<void> dispose() async {
    try {
      await _ambient.dispose();
      await _chime.dispose();
    } catch (_) {}
  }
}

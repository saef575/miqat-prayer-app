import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AdhanAudioService {
  AdhanAudioService._() {
    _player.onPlayerStateChanged.listen((state) {
      isPlayingAdhan.value = state == PlayerState.playing && _currentIsAdhan;
    });
    _player.onPlayerComplete.listen((_) {
      _currentIsAdhan = false;
      isPlayingAdhan.value = false;
    });
  }

  static final AdhanAudioService instance = AdhanAudioService._();

  final AudioPlayer _player = AudioPlayer();
  final ValueNotifier<bool> isPlayingAdhan = ValueNotifier<bool>(false);
  bool _currentIsAdhan = false;

  Future<bool> playAdhan() async {
    try {
      await _player.stop();
      _currentIsAdhan = true;
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.play(AssetSource('audio/adhan_makkah.mp3'));
      isPlayingAdhan.value = true;
      return true;
    } catch (_) {
      _currentIsAdhan = false;
      isPlayingAdhan.value = false;
      return false;
    }
  }

  Future<bool> playPreAdhanChime() async {
    try {
      await _player.stop();
      _currentIsAdhan = false;
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.play(AssetSource('audio/pre_adhan_chime.wav'));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {
      // Ignore stop errors if player isn't active
    }
    _currentIsAdhan = false;
    isPlayingAdhan.value = false;
  }
}

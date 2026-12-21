import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hey_you/service/audio_manager.dart';

class _FakeAudioPlaybackBackend implements AudioPlaybackBackend {
  final StreamController<void> _completeController =
      StreamController<void>.broadcast();

  int playCount = 0;
  int pauseCount = 0;
  int resumeCount = 0;
  int stopCount = 0;
  String? lastAsset;
  double? lastVolume;
  bool _paused = false;

  @override
  bool get isPaused => _paused;

  @override
  Stream<void> get onComplete => _completeController.stream;

  @override
  Future<void> playAsset(String asset, {required double volume}) async {
    playCount++;
    lastAsset = asset;
    lastVolume = volume;
    _paused = false;
  }

  @override
  Future<void> pause() async {
    pauseCount++;
    _paused = true;
  }

  @override
  Future<void> resume() async {
    resumeCount++;
    _paused = false;
  }

  @override
  Future<void> stop() async {
    stopCount++;
    _paused = false;
  }

  Future<void> dispose() async {
    await _completeController.close();
  }
}

void main() {
  late _FakeAudioPlaybackBackend backend;
  late AudioManager audioManager;

  setUp(() {
    backend = _FakeAudioPlaybackBackend();
    audioManager = AudioManager.forTesting(backend);
  });

  tearDown(() async {
    await audioManager.disposeForTesting();
    await backend.dispose();
  });

  test('menjeda backsound saat aplikasi keluar/background dan melanjutkan saat kembali', () async {
    await audioManager.startIfNeeded();
    expect(audioManager.isPlaying.value, isTrue);
    expect(backend.playCount, 1);

    await audioManager.handleAppLifecycleState(AppLifecycleState.paused);
    expect(audioManager.isPlaying.value, isFalse);
    expect(backend.pauseCount, 1);

    await audioManager.handleAppLifecycleState(AppLifecycleState.resumed);
    expect(audioManager.isPlaying.value, isTrue);
    expect(backend.resumeCount, 1);
  });

  test('juga menjeda backsound saat AppLifecycleState.inactive atau hidden', () async {
    await audioManager.startIfNeeded();
    expect(audioManager.isPlaying.value, isTrue);

    await audioManager.handleAppLifecycleState(AppLifecycleState.inactive);
    expect(audioManager.isPlaying.value, isFalse);
    expect(backend.pauseCount, 1);

    await audioManager.handleAppLifecycleState(AppLifecycleState.resumed);
    expect(audioManager.isPlaying.value, isTrue);
    expect(backend.resumeCount, 1);

    await audioManager.handleAppLifecycleState(AppLifecycleState.hidden);
    expect(audioManager.isPlaying.value, isFalse);
    expect(backend.pauseCount, 2);
  });

  test('tidak memutar otomatis saat resumed jika user menjeda secara manual', () async {
    await audioManager.startIfNeeded();
    await audioManager.togglePlayPause();
    expect(audioManager.isPlaying.value, isFalse);
    expect(backend.pauseCount, 1);

    await audioManager.handleAppLifecycleState(AppLifecycleState.paused);
    await audioManager.handleAppLifecycleState(AppLifecycleState.resumed);

    expect(audioManager.isPlaying.value, isFalse);
    expect(backend.resumeCount, 0);
  });

  test('menghentikan backsound saat AppLifecycleState.detached', () async {
    await audioManager.startIfNeeded();
    expect(audioManager.isPlaying.value, isTrue);

    await audioManager.handleAppLifecycleState(AppLifecycleState.detached);
    expect(audioManager.isPlaying.value, isFalse);
    expect(backend.stopCount, 1);

    await audioManager.handleAppLifecycleState(AppLifecycleState.resumed);
    expect(audioManager.isPlaying.value, isFalse);
    expect(backend.resumeCount, 0);
  });

  test('menunda autoplay jika startIfNeeded dipanggil saat aplikasi di background', () async {
    await audioManager.handleAppLifecycleState(AppLifecycleState.paused);
    await audioManager.startIfNeeded();

    expect(backend.playCount, 0);
    expect(audioManager.isPlaying.value, isFalse);

    await audioManager.handleAppLifecycleState(AppLifecycleState.resumed);
    expect(backend.playCount, 1);
    expect(audioManager.isPlaying.value, isTrue);
  });
}

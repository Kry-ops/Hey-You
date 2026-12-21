import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

// ============================================================
// DATA LAGU
// ============================================================

class MusicTrack {
  const MusicTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.asset,
  });

  final String id;
  final String title;
  final String artist;
  final String asset;
}

// ============================================================
// BACKEND PEMUTAR AUDIO (MEMUDAHKAN PENGUJIAN)
// ============================================================

@visibleForTesting
abstract class AudioPlaybackBackend {
  Future<void> playAsset(String asset, {required double volume});
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  bool get isPaused;
  Stream<void> get onComplete;
}

class _AudioPlayersBackend implements AudioPlaybackBackend {
  _AudioPlayersBackend(this.player);

  final AudioPlayer player;
  bool _paused = false;

  @override
  bool get isPaused => _paused || player.state == PlayerState.paused;

  @override
  Stream<void> get onComplete => player.onPlayerComplete;

  @override
  Future<void> playAsset(String asset, {required double volume}) async {
    _paused = false;
    try {
      await player.play(AssetSource(asset), volume: volume);
    } on MissingPluginException {
      // Abaikan jika plugin audio tidak tersedia (misalnya saat widget test).
    }
  }

  @override
  Future<void> pause() async {
    _paused = true;
    try {
      await player.pause();
    } on MissingPluginException {
      // Abaikan jika plugin audio tidak tersedia.
    }
  }

  @override
  Future<void> resume() async {
    _paused = false;
    try {
      await player.resume();
    } on MissingPluginException {
      // Abaikan jika plugin audio tidak tersedia.
    }
  }

  @override
  Future<void> stop() async {
    _paused = false;
    try {
      await player.stop();
    } on MissingPluginException {
      // Abaikan jika plugin audio tidak tersedia.
    }
  }
}

// ============================================================
// AUDIO MANAGER
// ============================================================

class AudioManager {
  AudioManager._internal(this._backend, [this._musicPlayer]) {
    _completeSubscription = _backend.onComplete.listen((_) {
      _playNext();
    });
  }

  factory AudioManager._createInstance() {
    final player = AudioPlayer();
    return AudioManager._internal(
      _AudioPlayersBackend(player),
      player,
    );
  }

  @visibleForTesting
  factory AudioManager.forTesting(AudioPlaybackBackend backend) {
    return AudioManager._internal(backend);
  }

  static AudioManager _instance = AudioManager._createInstance();

  static AudioManager get instance => _instance;

  @visibleForTesting
  static void setInstanceForTesting(AudioManager manager) {
    _instance = manager;
  }

  final AudioPlaybackBackend _backend;
  final AudioPlayer? _musicPlayer;
  StreamSubscription<void>? _completeSubscription;

  // ==========================================================
  // DAFTAR BACKSOUND
  // Path dimulai dari dalam folder assets/, bukan assets/
  // ==========================================================
  static const List<MusicTrack> tracks = [
    MusicTrack(
      id: 'split_memmories',
      title: 'Kesukaan gueh #1',
      artist: 'A',
      asset:
          'music_assets/backsound_music_assets/split_memmories_by_idoberg.mp3',
    ),
    MusicTrack(
      id: 'cc1',
      title: 'Kesukaan gueh #2',
      artist: 'A',
      asset:
          'music_assets/backsound_music_assets/cc1_music_by_andriih.mp3',
    ),
    MusicTrack(
      id: 'cc2',
      title: 'Kesukaan gueh #3',
      artist: 'A',
      asset:
          'music_assets/backsound_music_assets/cc2_music_by_andriih.mp3',
    ),
    MusicTrack(
      id: 'soft_chillhop',
      title: 'Kesukaan gueh #4 ',
      artist: 'A',
      asset:
          'music_assets/backsound_music_assets/soft_chillhop_by_desifreemusic.mp3',
    ),
    MusicTrack(
      id: 'bookshop_afternoon',
      title: 'Kesukaan gueh #1',
      artist: 'A',
      asset:
          'music_assets/backsound_music_assets/bookshop_afternoon_by_alex_morgan.mp3',
    ),
  ];

  // ID Lagu yang dicentang secara default.
  final Set<String> _selectedIds = {
    'cc1',
    'cc2',
    'split_memmories',
    'soft_chillhop',
    'bookshop_afternoon',
  };

  Set<String> get selectedIds => Set.unmodifiable(_selectedIds);

  final ValueNotifier<MusicTrack?> currentTrack =
      ValueNotifier<MusicTrack?>(null);

  final ValueNotifier<bool> isPlaying = ValueNotifier<bool>(false);

  AudioPlayer get musicPlayer {
    final player = _musicPlayer;
    if (player == null) {
      throw StateError('musicPlayer is not available in test mode.');
    }
    return player;
  }

  List<MusicTrack> get selectedTracks => tracks
      .where((track) => _selectedIds.contains(track.id))
      .toList();

  int _currentIndex = -1;
  bool _started = false;
  bool _isAppInForeground = true;
  bool _pausedByLifecycle = false;
  bool _pendingAutoStart = false;

  // ==========================================================
  // PENANGANAN LIFECYCLE APLIKASI
  // ==========================================================

  Future<void> handleAppLifecycleState(AppLifecycleState state) async {
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _isAppInForeground = false;
        if (isPlaying.value) {
          _pausedByLifecycle = true;
          isPlaying.value = false;
          await _backend.pause();
        }
      case AppLifecycleState.detached:
        _isAppInForeground = false;
        _pausedByLifecycle = false;
        _pendingAutoStart = false;
        isPlaying.value = false;
        await _backend.stop();
      case AppLifecycleState.resumed:
        _isAppInForeground = true;
        if (_pendingAutoStart && !_started) {
          _pendingAutoStart = false;
          await startIfNeeded();
        } else if (_pausedByLifecycle) {
          _pausedByLifecycle = false;
          final current = currentTrack.value;
          if (selectedTracks.isNotEmpty && current != null) {
            if (_backend.isPaused) {
              await _backend.resume();
              if (!_isAppInForeground) {
                _pausedByLifecycle = true;
                isPlaying.value = false;
                await _backend.pause();
                return;
              }
              isPlaying.value = true;
            } else {
              await _playTrack(current);
            }
          }
        }
    }
  }

  // ==========================================================
  // AUTO PLAY SAAT HOME DIBUKA
  // ==========================================================

  Future<void> startIfNeeded() async {
    if (_started) return;

    final queue = selectedTracks;
    if (queue.isEmpty) return;

    if (!_isAppInForeground) {
      _pendingAutoStart = true;
      return;
    }

    _started = true;
    await _playTrack(queue.first);
  }

  // ==========================================================
  // TERAPKAN PILIHAN PLAYLIST
  // ==========================================================

  Future<void> applyPlaylist(Set<String> ids) async {
    _pausedByLifecycle = false;
    _selectedIds
      ..clear()
      ..addAll(ids);

    final queue = selectedTracks;

    if (queue.isEmpty) {
      _started = false;
      _pendingAutoStart = false;
      _currentIndex = -1;

      await _backend.stop();
      currentTrack.value = null;
      isPlaying.value = false;
      return;
    }

    final current = currentTrack.value;

    // Pertahankan lagu aktif jika masih dipilih.
    if (current != null &&
        _selectedIds.contains(current.id) &&
        isPlaying.value) {
      _currentIndex = queue.indexWhere(
        (track) => track.id == current.id,
      );
      _started = true;
      return;
    }

    _started = true;
    await _playTrack(
      current != null && _selectedIds.contains(current.id)
          ? current
          : queue.first,
    );
  }

  // ==========================================================
  // PUTAR LAGU
  // ==========================================================

  Future<void> _playTrack(MusicTrack track) async {
    final queue = selectedTracks;
    if (queue.isEmpty) return;

    _currentIndex = queue.indexWhere(
      (item) => item.id == track.id,
    );

    if (_currentIndex < 0) return;

    currentTrack.value = track;

    if (!_isAppInForeground) {
      _pausedByLifecycle = true;
      isPlaying.value = false;
      return;
    }

    await _backend.playAsset(
      track.asset,
      volume: 0.35,
    );

    if (!_isAppInForeground) {
      _pausedByLifecycle = true;
      isPlaying.value = false;
      await _backend.pause();
      return;
    }

    isPlaying.value = true;
  }

  // ==========================================================
  // PLAY / PAUSE
  // ==========================================================

  Future<void> togglePlayPause() async {
    if (selectedTracks.isEmpty) return;
    _pausedByLifecycle = false;

    if (isPlaying.value) {
      await _backend.pause();
      isPlaying.value = false;
    } else {
      final current = currentTrack.value;
      if (current == null) {
        await startIfNeeded();
      } else if (_backend.isPaused) {
        await _backend.resume();
        if (!_isAppInForeground) {
          _pausedByLifecycle = true;
          isPlaying.value = false;
          await _backend.pause();
          return;
        }
        isPlaying.value = true;
      } else {
        await _playTrack(current);
      }
    }
  }

  // ==========================================================
  // NEXT / PREVIOUS
  // ==========================================================

  Future<void> next() async {
    _pausedByLifecycle = false;
    await _playNext();
  }

  Future<void> previous() async {
    _pausedByLifecycle = false;
    final queue = selectedTracks;
    if (queue.isEmpty) return;

    if (_currentIndex <= 0) {
      await _playTrack(queue.last);
    } else {
      await _playTrack(queue[_currentIndex - 1]);
    }
  }

  Future<void> _playNext() async {
    final queue = selectedTracks;

    if (queue.isEmpty) {
      _started = false;
      currentTrack.value = null;
      isPlaying.value = false;
      return;
    }

    final nextIndex = (_currentIndex + 1) % queue.length;
    await _playTrack(queue[nextIndex]);
  }

  @visibleForTesting
  Future<void> disposeForTesting() async {
    await _completeSubscription?.cancel();
    currentTrack.dispose();
    isPlaying.dispose();
  }
}

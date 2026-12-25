// music_popup.dart
import 'package:flutter/material.dart';

import '../../core/app_assets.dart';
import '../../core/app_theme.dart';
import '../../widgets/asset_or_icon.dart';
import '../../service/audio_manager.dart';

class MusicPopup extends StatefulWidget {
  const MusicPopup({super.key});

  @override
  State<MusicPopup> createState() => _MusicPopupState();
}

class _MusicPopupState extends State<MusicPopup> {
  final AudioManager _audio = AudioManager.instance;

  late Set<String> _draftSelection;

  @override
  void initState() {
    super.initState();

    // Salin pilihan yang aktif agar perubahan checkbox
    // baru diterapkan setelah tombol Apply ditekan.
    _draftSelection = Set<String>.from(_audio.selectedIds);
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;

    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 390),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: palette.surfaceBorder,
              width: 1.2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            bottom: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // JUDUL POPUP
                Text(
                  'Music',
                  style: TextStyle(
                    color: palette.onSurface,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),

                const SizedBox(height: 12),

                // PANEL PEMUTAR
                _buildPlayer(palette),

                const SizedBox(height: 20),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Music List:',
                    style: TextStyle(
                      color: palette.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // PLAYLIST DENGAN TINGGI TETAP
                SizedBox(
                  height: 224,
                  child: Scrollbar(
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: AudioManager.tracks.length,
                      itemBuilder: (context, index) {
                        final track = AudioManager.tracks[index];
                        final checked =
                            _draftSelection.contains(track.id);

                        return SizedBox(
                          height: 30,
                          child: Row(
                            children: [
                              SizedBox(
                                width: 28,
                                child: _MusicCheckbox(
                                  value: checked,
                                  palette: palette,
                                  onChanged: (value) {
                                    setState(() {
                                      if (value) {
                                        _draftSelection.add(track.id);
                                      } else {
                                        _draftSelection.remove(track.id);
                                      }
                                    });
                                  },
                                ),
                              ),

                              const SizedBox(width: 10),

                              Expanded(
                                child: Text(
                                  '${track.title} by ${track.artist}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: palette.onSurface,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // APPLY
                FilledButton(
                  onPressed: () async {
                    await _audio.applyPlaylist(_draftSelection);

                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.primaryAccent,
                    foregroundColor: palette.onAccent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Apply',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayer(AppPalette palette) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: palette.popupBackground,
        borderRadius: BorderRadius.circular(16),
        border: palette.popupBorder.a > 0
            ? Border.all(color: palette.popupBorder, width: 1)
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // NAMA LAGU YANG SEDANG DIPUTAR
          ValueListenableBuilder(
            valueListenable: _audio.currentTrack,
            builder: (context, track, _) {
              return Column(
                children: [
                  Text(
                    track?.title ?? 'No Music Selected',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.onPopup,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    track?.artist ?? 'Pilih lagu untuk memulai',
                    style: TextStyle(
                      color: palette.onPopup,
                      fontSize: 10,
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 10),

          // PROGRESS BAR DAN DURASI
          StreamBuilder<Duration>(
            stream: _audio.musicPlayer.onPositionChanged,
            initialData: Duration.zero,
            builder: (context, positionSnapshot) {
              final position =
                  positionSnapshot.data ?? Duration.zero;

              return StreamBuilder<Duration>(
                stream: _audio.musicPlayer.onDurationChanged,
                builder: (context, durationSnapshot) {
                  final duration =
                      durationSnapshot.data ?? Duration.zero;

                  final maxMs = duration.inMilliseconds > 0
                      ? duration.inMilliseconds.toDouble()
                      : 1.0;

                  final currentMs = position.inMilliseconds
                      .toDouble()
                      .clamp(0.0, maxMs);

                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDuration(position),
                            style: TextStyle(
                              color: palette.onPopup,
                              fontSize: 9,
                            ),
                          ),
                          Text(
                            _formatDuration(duration),
                            style: TextStyle(
                              color: palette.onPopup,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 18,
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 3,
                            thumbShape:
                                const RoundSliderThumbShape(
                              enabledThumbRadius: 0,
                            ),
                            overlayShape:
                                const RoundSliderOverlayShape(
                              overlayRadius: 8,
                            ),
                            activeTrackColor: palette.primaryAccent,
                            inactiveTrackColor: palette.onPopup,
                            thumbColor: palette.primaryAccent,
                          ),
                          child: Slider(
                            min: 0,
                            max: maxMs,
                            value: currentMs,
                            onChanged: duration.inMilliseconds <= 0
                                ? null
                                : (value) {
                                    _audio.musicPlayer.seek(
                                      Duration(
                                        milliseconds: value.round(),
                                      ),
                                    );
                                  },
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),

          const SizedBox(height: 2),

          // KONTROL PEMUTAR
          ValueListenableBuilder<bool>(
            valueListenable: _audio.isPlaying,
            builder: (context, playing, _) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Previous',
                    onPressed: _audio.previous,
                    icon: Icon(
                      Icons.skip_previous_rounded,
                      color: palette.onPopup,
                      size: 26,
                    ),
                  ),
                  IconButton(
                    tooltip: playing ? 'Pause' : 'Play',
                    onPressed: _audio.togglePlayPause,
                    icon: Icon(
                      playing
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: palette.onPopup,
                      size: 36,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next',
                    onPressed: _audio.next,
                    icon: Icon(
                      Icons.skip_next_rounded,
                      color: palette.onPopup,
                      size: 26,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}


// =====================================================================
// CUSTOM MUSIC CHECKBOX
// =====================================================================

class _MusicCheckbox extends StatelessWidget {
  const _MusicCheckbox({
    required this.value,
    required this.palette,
    required this.onChanged,
  });

  final bool value;
  final AppPalette palette;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: SizedBox(
        width: 28,
        height: 28,
        child: Center(
          child: Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.popupBackground,
              border: Border.all(
                color: palette.onPopup,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: value
                ? AssetOrIcon(
                    assetPath: AppAssets.iconCheck,
                    fallbackIcon: Icons.check_rounded,
                    size: 17,
                    color: palette.primaryAccent,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
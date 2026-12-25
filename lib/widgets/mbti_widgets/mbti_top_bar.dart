// mbti_top_bar.dart
import 'package:flutter/material.dart';

import '../../core/app_assets.dart';
import '../../core/app_theme.dart';
import '../../widgets/app_popup_menu.dart';
import '../../widgets/asset_or_icon.dart';
import '../../utils/mbti_layout.dart';

import '../music_widgets/music_popup.dart';

//  BAGIAN 5 — KOMPONEN BAGIAN ATAS
// Tombol kembali, tombol menu, dan progress soal.
class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.onBack,
    required this.onMenu,
  });

  final VoidCallback onBack;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _SquareButton(
          assetPath: AppAssets.iconBack,
          fallbackIcon: Icons.chevron_left,
          backgroundColor: palette.topButtonBg,
          iconColor: palette.topButtonIcon,
          onTap: onBack,
        ),

        // Dropdown menu.
        AppPopupMenuButton(
          tooltip: 'Menu',
          buttonBackgroundColor: palette.topButtonBg,
          buttonIconColor: palette.topButtonIcon,
          buttonRadius: MbtiLayout.topButtonRadius,
          items: const [
            AppPopupMenuItemData(
              value: 'help',
              label: 'Petunjuk',
              assetPath: AppAssets.iconPetunjuk,
              fallbackIcon: Icons.help_outline_rounded,
            ),
            AppPopupMenuItemData(
              value: 'greeting',
              label: 'Hai NYET 🫶',
              assetPath: AppAssets.iconHaiNyet,
              fallbackIcon: Icons.favorite_border_rounded,
            ),
            AppPopupMenuItemData(
              value: 'music',
              label: 'Backsound Music',
              assetPath: AppAssets.iconMusicMBTI,
              fallbackIcon: Icons.library_music_rounded,
            ),
          ],
          onSelected: (value) {
            final dialogPalette = AppPalette.of(context);
            if (value == 'help') {
              showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  backgroundColor: dialogPalette.popupBackground,
                  surfaceTintColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  title: Text(
                    'Petunjuk',
                    style: TextStyle(
                      color: dialogPalette.onPopup,
                      fontSize: 18,
                    ),
                  ),
                  content: Text(
                    'Pilih jawaban yang paling relevan dengan dirimu. '
                    'Usahakan jawab dengan hati. Setelah itu bisa tekan '
                    'NEXT untuk lanjut (っ °Д °;)っ',
                    style: TextStyle(
                      color: dialogPalette.onPopup,
                      fontSize: 13,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                      },
                      child: Text(
                        'Mengerti',
                        style: TextStyle(
                          color: dialogPalette.onPopup,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            } else if (value == 'greeting') {
              showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  backgroundColor: dialogPalette.popupBackground,
                  surfaceTintColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  content: Text(
                    'Nyari apa sih, ga ada apa apa disini （￣︶￣）',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: dialogPalette.onPopup,
                      fontSize: 16,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                      },
                      child: Text(
                        'Dah sana lanjut',
                        style: TextStyle(
                          color: dialogPalette.onPopup,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            } else if (value == 'music') {
              showDialog<void>(
                context: context,
                barrierDismissible: true,
                builder: (_) => const MusicPopup(),
              );
            }
          },
        ),
      ],
    );
  }
}


class _SquareButton extends StatelessWidget {
  const _SquareButton({
    required this.assetPath,
    required this.fallbackIcon,
    required this.backgroundColor,
    required this.iconColor,
    required this.onTap,
  });
  final String assetPath;
  final IconData fallbackIcon;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: MbtiLayout.topButtonSize,
        height: MbtiLayout.topButtonSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(MbtiLayout.topButtonRadius),
        ),
        child: AssetOrIcon(
          assetPath: assetPath,
          fallbackIcon: fallbackIcon,
          size: MbtiLayout.topButtonIconSize,
          color: iconColor,
        ),
      ),
    );
  }
}

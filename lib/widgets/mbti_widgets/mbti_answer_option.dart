// mbti_answer_option.dart
import 'package:flutter/material.dart';

import '../../core/app_text.dart';
import '../../core/app_assets.dart';
import '../../core/app_theme.dart';
import '../../utils/mbti_layout.dart';
import '../asset_or_icon.dart';

// KOMPONEN PILIHAN JAWABAN MBTI
// Menampilkan pilihan jawaban dengan ikon centang kustom.
class AnswerOption extends StatelessWidget {
  const AnswerOption({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    // Ukuran bulatan di sebelah kiri.
    const circleSize = MbtiLayout.answerHeight - 12;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: MbtiLayout.answerHeight,
        padding: const EdgeInsets.symmetric(horizontal: 6),

        // Warna berubah sesuai kondisi pilihan.
        decoration: BoxDecoration(
          color: selected ? palette.primaryAccent : palette.answerIdle,
          borderRadius: BorderRadius.circular(
            MbtiLayout.answerHeight / 2,
          ),
        ),

        child: Row(
          children: [
            // Bulatan berisi ikon centang ketika dipilih.
            Container(
              width: circleSize,
              height: circleSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: palette.onAccent,
                shape: BoxShape.circle,
              ),

              // Ikon hanya muncul jika jawaban dipilih.
              child: selected
                  ? AssetOrIcon(
                      assetPath: AppAssets.iconCheck,
                      fallbackIcon: Icons.check_rounded,
                      size: 18,
                      color: palette.primaryAccent,
                    )
                  : null,
            ),

            const SizedBox(width: 12),

            // Teks jawaban.
            Expanded(
              child: Text(
                label,
                style: AppText.answer.copyWith(color: palette.onAccent),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

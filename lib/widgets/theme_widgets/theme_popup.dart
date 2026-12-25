import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../service/theme_manager.dart';

/// Dialog pemilih tema aplikasi: Classic Cream, Dark Mode, dan Edisi Natal.
class ThemePopup extends StatelessWidget {
  const ThemePopup({super.key});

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
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            bottom: false,
            child: ValueListenableBuilder<AppThemeMode>(
              valueListenable: ThemeManager.instance.themeMode,
              builder: (context, activeMode, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Pilih Tema',
                      style: TextStyle(
                        color: palette.onSurface,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pilih suasana favoritmu',
                      style: TextStyle(
                        color: palette.onSurface.withValues(alpha: 0.78),
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (int i = 0; i < AppThemeMode.values.length; i++) ...[
                      _ThemeOptionTile(
                        mode: AppThemeMode.values[i],
                        selected: activeMode == AppThemeMode.values[i],
                        palette: palette,
                        onTap: () => ThemeManager.instance.setTheme(
                          AppThemeMode.values[i],
                        ),
                      ),
                      if (i != AppThemeMode.values.length - 1)
                        const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.primaryAccent,
                        foregroundColor: palette.onAccent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Tutup',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    required this.mode,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final AppThemeMode mode;
  final bool selected;
  final AppPalette palette;
  final VoidCallback onTap;

  IconData _iconForMode() {
    switch (mode) {
      case AppThemeMode.light:
        return Icons.wb_sunny_rounded;
      case AppThemeMode.dark:
        return Icons.dark_mode_rounded;
      case AppThemeMode.christmas:
        return Icons.ac_unit_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = AppTheme.paletteFor(mode);
    final highlightBorder = palette.isFestiveChristmas
        ? palette.festiveGold
        : palette.primaryAccent;
    final swatchColors = [
      preview.scaffoldBackground,
      preview.primaryAccent,
      mode == AppThemeMode.christmas
          ? preview.festiveGold
          : preview.secondaryAccent,
    ];

    return Material(
      color: palette.popupBackground,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? highlightBorder
                  : palette.onPopup.withValues(alpha: 0.16),
              width: selected ? 2.0 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: preview.scaffoldBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: preview.surfaceBorder.withValues(alpha: 0.65),
                  ),
                ),
                child: Icon(
                  _iconForMode(),
                  color: preview.isFestiveChristmas
                      ? preview.festiveGold
                      : preview.primaryAccent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            mode.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.onPopup,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (mode == AppThemeMode.christmas) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: preview.primaryAccent,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: preview.festiveGold,
                                width: 0.9,
                              ),
                            ),
                            child: Text(
                              'SPECIAL EDITION',
                              style: TextStyle(
                                color: preview.onAccent,
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mode.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.onPopup.withValues(alpha: 0.78),
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        for (int i = 0; i < swatchColors.length; i++) ...[
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: swatchColors[i],
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: palette.onPopup.withValues(alpha: 0.35),
                                width: 0.8,
                              ),
                            ),
                          ),
                          if (i != swatchColors.length - 1)
                            const SizedBox(width: 5),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected
                    ? highlightBorder
                    : palette.onPopup.withValues(alpha: 0.4),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

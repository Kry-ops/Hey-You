import 'package:flutter/material.dart';

import '../core/app_assets.dart';
import '../core/app_colors.dart';
import 'asset_or_icon.dart';

/// Konfigurasi ukuran dan tampilan standar popup menu kanan atas.
class AppPopupMenuStyle {
  const AppPopupMenuStyle._();

  static const double menuWidth = 230.0;
  static const double menuVerticalPadding = 4.0;
  static const double menuHorizontalPadding = 14.0;
  static const double menuItemHeight = 42.0;
  static const double menuRadius = 12.0;
  static const double menuElevation = 8.0;
  static const double menuIconSize = 22.0;
  static const double menuIconTextGap = 12.0;
  static const double menuTextSize = 14.0;

  static const double triggerButtonSize = 30.0;
  static const double triggerButtonRadius = 10.0;
  static const double triggerButtonIconSize = 16.0;
}

/// Data satu item di dalam popup menu kanan atas.
class AppPopupMenuItemData {
  const AppPopupMenuItemData({
    required this.value,
    required this.label,
    required this.fallbackIcon,
    this.assetPath,
  });

  final String value;
  final String label;
  final String? assetPath;
  final IconData fallbackIcon;
}

/// Tombol popup menu kanan atas dengan ukuran konsisten di seluruh halaman.
class AppPopupMenuButton extends StatelessWidget {
  const AppPopupMenuButton({
    super.key,
    required this.items,
    required this.onSelected,
    this.tooltip = 'Menu',
    this.buttonBackgroundColor = AppColors.dark,
    this.buttonIconColor = AppColors.cream,
    this.buttonRadius = AppPopupMenuStyle.triggerButtonRadius,
    this.buttonIconAssetPath = AppAssets.iconMenu,
    this.buttonFallbackIcon = Icons.sort,
  });

  final List<AppPopupMenuItemData> items;
  final ValueChanged<String> onSelected;
  final String tooltip;
  final Color buttonBackgroundColor;
  final Color buttonIconColor;
  final double buttonRadius;
  final String buttonIconAssetPath;
  final IconData buttonFallbackIcon;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      color: AppColors.cream,
      surfaceTintColor: Colors.transparent,
      elevation: AppPopupMenuStyle.menuElevation,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      menuPadding: const EdgeInsets.symmetric(
        vertical: AppPopupMenuStyle.menuVerticalPadding,
      ),
      constraints: const BoxConstraints(
        minWidth: AppPopupMenuStyle.menuWidth,
        maxWidth: AppPopupMenuStyle.menuWidth,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppPopupMenuStyle.menuRadius),
      ),
      onSelected: onSelected,
      itemBuilder: (context) {
        return [
          for (final item in items)
            PopupMenuItem<String>(
              value: item.value,
              height: AppPopupMenuStyle.menuItemHeight,
              padding: const EdgeInsets.symmetric(
                horizontal: AppPopupMenuStyle.menuHorizontalPadding,
              ),
              child: Row(
                children: [
                  if (item.assetPath != null)
                    AssetOrIcon(
                      assetPath: item.assetPath!,
                      fallbackIcon: item.fallbackIcon,
                      size: AppPopupMenuStyle.menuIconSize,
                      color: AppColors.dark,
                    )
                  else
                    Icon(
                      item.fallbackIcon,
                      size: AppPopupMenuStyle.menuIconSize,
                      color: AppColors.dark,
                    ),
                  const SizedBox(width: AppPopupMenuStyle.menuIconTextGap),
                  Expanded(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: AppPopupMenuStyle.menuTextSize,
                        fontWeight: FontWeight.w500,
                        color: AppColors.dark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ];
      },
      child: Container(
        width: AppPopupMenuStyle.triggerButtonSize,
        height: AppPopupMenuStyle.triggerButtonSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: buttonBackgroundColor,
          borderRadius: BorderRadius.circular(buttonRadius),
        ),
        child: AssetOrIcon(
          assetPath: buttonIconAssetPath,
          fallbackIcon: buttonFallbackIcon,
          size: AppPopupMenuStyle.triggerButtonIconSize,
          color: buttonIconColor,
        ),
      ),
    );
  }
}

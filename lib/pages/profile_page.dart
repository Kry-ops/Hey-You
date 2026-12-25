import 'package:flutter/material.dart';

import '../core/app_assets.dart';
import '../core/app_text.dart';
import '../core/app_theme.dart';
import '../model/mbti_data.dart';
import '../model/mbti_history_entry.dart';
import '../model/user_profile.dart';
import '../service/local_database.dart';
import '../service/theme_manager.dart';
import '../utils/app_page_route.dart';
import '../utils/date_formatter.dart';
import '../utils/mbti_layout.dart';
import '../widgets/app_popup_menu.dart';
import '../widgets/asset_or_icon.dart';
import '../widgets/music_widgets/music_popup.dart';
import '../widgets/theme_widgets/theme_popup.dart';
import 'test_mbti_page.dart';

/// Halaman Profile dengan akun dummy dan History Test MBTI dari database lokal.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.database});

  final LocalDatabase? database;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  LocalDatabase get _db => widget.database ?? LocalDatabase.instance;

  bool _isLoading = true;
  String? _errorMessage;
  UserProfile? _user;
  List<MbtiHistoryEntry> _history = const [];

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await _db.getActiveUser();
      final history = await _db.getMbtiHistory(userId: user.id);

      if (!mounted) return;
      setState(() {
        _user = user;
        _history = history;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data profile: $error';
        _isLoading = false;
      });
    }
  }

  Future<void> _openMbtiTest() async {
    await Navigator.of(context).push(
      AppPageRoute.smooth(page: TestMbtiPage(database: _db)),
    );

    if (!mounted) return;
    await _loadProfileData();
  }

  void _openThemePopup() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => const ThemePopup(),
    );
  }

  void _handleMenuSelected(String value) {
    final palette = AppPalette.of(context);

    switch (value) {
      case 'music':
        showDialog<void>(
          context: context,
          barrierDismissible: true,
          builder: (_) => const MusicPopup(),
        );
        break;
      case 'new_test':
        _openMbtiTest();
        break;
      case 'account_info':
        showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: palette.popupBackground,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            title: Text(
              'Info Akun Dummy',
              style: TextStyle(
                color: palette.onPopup,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: Text(
              'Akun ini masih menggunakan akun dummy lokal sementara. '
              'Setiap hasil Test MBTI dan tanggal pengerjaannya disimpan '
              'secara lokal di database SQLite perangkatmu.',
              style: TextStyle(
                color: palette.onPopup,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(
                  'Mengerti',
                  style: TextStyle(color: palette.onPopup),
                ),
              ),
            ],
          ),
        );
        break;
    }
  }

  Future<void> _confirmDeleteEntry(MbtiHistoryEntry entry) async {
    final id = entry.id;
    if (id == null) return;

    final palette = AppPalette.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: palette.popupBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: Text(
          'Hapus History?',
          style: TextStyle(
            color: palette.onPopup,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Hapus hasil ${entry.mbtiType} (${formatTanggalWaktu(entry.takenAt)}) '
          'dari daftar history?',
          style: TextStyle(color: palette.onPopup),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Batal',
              style: TextStyle(color: palette.onPopup),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Hapus',
              style: TextStyle(
                color: palette.secondaryAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await _db.deleteMbtiHistory(id);
    if (!mounted) return;
    await _loadProfileData();
  }

  Future<void> _confirmClearAllHistory() async {
    final user = _user;
    if (user == null || _history.isEmpty) return;

    final palette = AppPalette.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: palette.popupBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: Text(
          'Hapus Semua History?',
          style: TextStyle(
            color: palette.onPopup,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Semua catatan hasil Test MBTI di akun dummy ini akan dihapus '
          'dari database lokal.',
          style: TextStyle(color: palette.onPopup),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Batal',
              style: TextStyle(color: palette.onPopup),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Hapus Semua',
              style: TextStyle(
                color: palette.secondaryAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await _db.clearMbtiHistory(userId: user.id);
    if (!mounted) return;
    await _loadProfileData();
  }

  void _showHistoryDetail(MbtiHistoryEntry entry) {
    final palette = AppPalette.of(context);
    final titleColor = palette.isFestiveChristmas
        ? palette.festiveGold
        : palette.primaryAccent;
    final percents = [
      entry.ePercent,
      entry.sPercent,
      entry.tPercent,
      entry.jPercent,
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.onSurface.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  formatTanggalLengkap(entry.takenAt),
                  style: TextStyle(
                    color: palette.onSurface.withValues(alpha: 0.8),
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  entry.mbtiType,
                  style: AppText.bigCode.copyWith(color: palette.onSurface),
                ),
                Text(
                  entry.mbtiTitle,
                  style: AppText.heading.copyWith(color: titleColor),
                ),
                if (entry.description.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    entry.description,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: palette.onSurface,
                      fontSize: 14.5,
                      height: 1.45,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                for (int i = 0; i < pairs.length; i++) ...[
                  _DimensionPercentBar(
                    first: pairs[i][0],
                    second: pairs[i][1],
                    firstPercent: percents[i],
                  ),
                  if (i != pairs.length - 1) const SizedBox(height: 12),
                ],
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.primaryAccent,
                      foregroundColor: palette.onAccent,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      'Tutup',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Scaffold(
      backgroundColor: palette.scaffoldBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final contentWidth =
                constraints.maxWidth * MbtiLayout.contentWidth;

            return Center(
              child: SizedBox(
                width: contentWidth,
                height: constraints.maxHeight,
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _buildTopBar(palette),
                    const SizedBox(height: 18),
                    Expanded(child: _buildContent(palette)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopBar(AppPalette palette) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            width: MbtiLayout.topButtonSize,
            height: MbtiLayout.topButtonSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.topButtonBg,
              borderRadius: BorderRadius.circular(MbtiLayout.topButtonRadius),
            ),
            child: AssetOrIcon(
              assetPath: AppAssets.iconBack,
              fallbackIcon: Icons.chevron_left,
              size: MbtiLayout.topButtonIconSize,
              color: palette.topButtonIcon,
            ),
          ),
        ),
        Text(
          'PROFILE',
          style: TextStyle(
            color: palette.onBackground,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        AppPopupMenuButton(
          tooltip: 'Menu Profile',
          buttonBackgroundColor: palette.topButtonBg,
          buttonIconColor: palette.topButtonIcon,
          buttonRadius: MbtiLayout.topButtonRadius,
          onSelected: _handleMenuSelected,
          items: const [
            AppPopupMenuItemData(
              value: 'music',
              label: 'Backsound Music',
              assetPath: AppAssets.iconMusicMBTI,
              fallbackIcon: Icons.library_music_rounded,
            ),
            AppPopupMenuItemData(
              value: 'new_test',
              label: 'Test MBTI Baru',
              assetPath: AppAssets.iconMbti,
              fallbackIcon: Icons.checklist_rounded,
            ),
            AppPopupMenuItemData(
              value: 'account_info',
              label: 'Info Akun',
              assetPath: AppAssets.iconPetunjuk,
              fallbackIcon: Icons.info_outline_rounded,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContent(AppPalette palette) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(color: palette.onBackground),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.surfaceBorder, width: 1.1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                color: palette.secondaryAccent,
                size: 40,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: palette.onSurface, fontSize: 14),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loadProfileData,
                style: FilledButton.styleFrom(
                  backgroundColor: palette.primaryAccent,
                  foregroundColor: palette.onAccent,
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final user = _user!;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildAccountCard(user, palette),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'History Test MBTI',
                style: TextStyle(
                  color: palette.onBackground,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (_history.isNotEmpty)
                TextButton.icon(
                  onPressed: _confirmClearAllHistory,
                  style: TextButton.styleFrom(
                    foregroundColor: palette.secondaryAccent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                  label: const Text(
                    'Hapus Semua',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (_history.isEmpty)
            _buildEmptyHistoryCard(palette)
          else
            for (int i = 0; i < _history.length; i++) ...[
              _HistoryItemCard(
                entry: _history[i],
                onTap: () => _showHistoryDetail(_history[i]),
                onDelete: () => _confirmDeleteEntry(_history[i]),
              ),
              if (i != _history.length - 1) const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }

  Widget _buildAccountCard(UserProfile user, AppPalette palette) {
    final latestType = _history.isNotEmpty ? _history.first.mbtiType : '-';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: palette.surfaceBorder != palette.surface
            ? Border.all(color: palette.surfaceBorder, width: 1.1)
            : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.popupBackground,
                  shape: BoxShape.circle,
                ),
                child: AssetOrIcon(
                  assetPath: AppAssets.navProfile,
                  fallbackIcon: Icons.account_circle_outlined,
                  size: 34,
                  color: palette.onPopup,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.onSurface,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (user.isDummy) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: palette.secondaryAccent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'DUMMY',
                              style: TextStyle(
                                color: palette.onAccent,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@${user.username}',
                      style: TextStyle(
                        color: palette.onSurface.withValues(alpha: 0.75),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      user.bio,
                      style: TextStyle(
                        color: palette.onSurface.withValues(alpha: 0.88),
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _AccountStatTile(
                  label: 'Total Tes',
                  value: '${_history.length}x',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AccountStatTile(
                  label: 'MBTI Terakhir',
                  value: latestType,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ValueListenableBuilder<AppThemeMode>(
            valueListenable: ThemeManager.instance.themeMode,
            builder: (context, mode, _) {
              return Material(
                color: palette.onSurface.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: _openThemePopup,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: palette.surfaceBorder.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.palette_outlined,
                          size: 18,
                          color: palette.isFestiveChristmas
                              ? palette.festiveGold
                              : palette.onSurface,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tema: ${mode.label}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.onSurface,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          'Ubah',
                          style: TextStyle(
                            color: palette.isFestiveChristmas
                                ? palette.festiveGold
                                : palette.secondaryAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: palette.isFestiveChristmas
                              ? palette.festiveGold
                              : palette.secondaryAccent,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHistoryCard(AppPalette palette) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: palette.surfaceBorder != palette.surface
            ? Border.all(color: palette.surfaceBorder, width: 1.1)
            : null,
      ),
      child: Column(
        children: [
          AssetOrIcon(
            assetPath: AppAssets.iconMbti,
            fallbackIcon: Icons.checklist_rounded,
            size: 38,
            color: palette.onSurface,
          ),
          const SizedBox(height: 12),
          Text(
            'Belum ada history Test MBTI',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Selesaikan Test MBTI terlebih dahulu agar hasil dan tanggalnya '
            'tersimpan di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.onSurface.withValues(alpha: 0.8),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _openMbtiTest,
            style: FilledButton.styleFrom(
              backgroundColor: palette.primaryAccent,
              foregroundColor: palette.onAccent,
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 11,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: const Text(
              'Mulai Test MBTI',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountStatTile extends StatelessWidget {
  const _AccountStatTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: palette.onSurface.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: palette.onSurface.withValues(alpha: 0.75),
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: palette.onSurface,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryItemCard extends StatelessWidget {
  const _HistoryItemCard({
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  final MbtiHistoryEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: palette.surfaceBorder != palette.surface
                ? Border.all(
                    color: palette.surfaceBorder.withValues(alpha: 0.8),
                    width: 1.0,
                  )
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.primaryAccent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  entry.mbtiType,
                  style: TextStyle(
                    color: palette.onAccent,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.mbtiTitle.isNotEmpty
                          ? entry.mbtiTitle
                          : entry.mbtiType,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.onSurface,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 13,
                          color: palette.onSurface.withValues(alpha: 0.78),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            formatTanggalWaktu(entry.takenAt),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.onSurface.withValues(alpha: 0.85),
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ketuk untuk detail',
                      style: TextStyle(
                        color: palette.onSurface.withValues(alpha: 0.55),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Hapus history',
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: palette.onSurface.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DimensionPercentBar extends StatelessWidget {
  const _DimensionPercentBar({
    required this.first,
    required this.second,
    required this.firstPercent,
  });

  final String first;
  final String second;
  final double firstPercent;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final clamped = firstPercent.clamp(0.0, 1.0);
    final firstPct = (clamped * 100).round();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${letterNames[first]} $firstPct%',
              style: AppText.answer.copyWith(color: palette.onSurface),
            ),
            Text(
              '${100 - firstPct}% ${letterNames[second]}',
              style: AppText.answer.copyWith(color: palette.onSurface),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LayoutBuilder(
          builder: (context, constraints) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 10,
                child: Stack(
                  children: [
                    Container(color: palette.answerIdle),
                    Container(
                      width: constraints.maxWidth * clamped,
                      color: palette.primaryAccent,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

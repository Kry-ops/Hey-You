// home_page.dart
import 'package:flutter/material.dart';

import 'profile_page.dart';
import 'test_mbti_page.dart';
import '../core/app_assets.dart';
import '../core/app_theme.dart';
import '../utils/app_page_route.dart';
import '../utils/home_layout.dart';
import '../widgets/home_widgets/video_header.dart';
import '../widgets/home_widgets/swipe_feature_button.dart';
import '../widgets/home_widgets/custom_bottom_nav.dart';
import '../widgets/asset_or_icon.dart';
import '../widgets/home_widgets/swipe_instruction.dart';
import '../pages/sementara.dart';

import '../service/audio_manager.dart';
import '../widgets/music_widgets/music_popup.dart';
import '../widgets/theme_widgets/theme_popup.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Indeks menu navbar yang sedang aktif.
  int _navIndex = 0;

  // Daftar menu navbar.
  static const List<NavItemData> _navItems = [
    NavItemData(
      label: 'HOME',
      assetPath: AppAssets.navHome,
      fallbackIcon: Icons.home_rounded,
    ),
    NavItemData(
      label: 'PETS',
      assetPath: AppAssets.navPets,
      fallbackIcon: Icons.pets,
    ),
    NavItemData(
      label: 'PROFILE',
      assetPath: AppAssets.navProfile,
      fallbackIcon: Icons.account_circle_outlined,
    ),
  ];

  // untuk musik  
  @override
  void initState() {
    super.initState();

    // Mulai backsound saat Home pertama kali dibuka.
    AudioManager.instance.startIfNeeded();
  }
  // Membuka halaman tujuan.
  Future<void> _openPage(Widget page) {
    return Navigator.of(context).push(
      AppPageRoute.smooth(page: page),
    );
  }

  // Menangani pilihan dropdown untuk pengaturan aplikasi.
  void _handleMenuSelection(String value) {
    switch (value) {
      case 'settings':
        _openPage(const PlaceholderPage('Settings'));
        break;
      case 'theme':
        showDialog<void>(
          context: context,
          barrierDismissible: true,
          builder: (_) => const ThemePopup(),
        );
        break;
      case 'music':
        showDialog<void>(
          context: context,
          barrierDismissible: true,
          builder: (_) => const MusicPopup(),
        );
        break;
    }
  }

  // Menangani navigasi navbar bawah.
  Future<void> _handleNavTap(int index) async {
    setState(() {
      _navIndex = index;
    });

    // Home adalah halaman yang sedang dibuka.
    if (index == 0) return;

    switch (index) {
      case 1:
        await _openPage(const PlaceholderPage('Pets'));
        break;
      case 2:
        await _openPage(const ProfilePage());
        break;
    }

    if (!mounted) return;
    setState(() {
      _navIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Scaffold(
      backgroundColor: palette.scaffoldBackground,

      // SafeArea menjaga konten agar tidak tertutup status bar.
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final screenHeight = constraints.maxHeight;

            // Lebar konten mengikuti ukuran layar.
            final contentWidth = screenWidth * HomeLayout.contentWidth;

            // Margin kiri dan kanan navbar.
            final navSideSpace =
                screenWidth * (1 - HomeLayout.navbarWidth) / 7;

            return SizedBox(
              width: screenWidth,
              height: screenHeight,
              child: Stack(
                children: [
                  // 1. SI KUCINGGGGGG
                  Positioned(
                    right: -screenWidth * 0.17,
                    bottom: HomeLayout.navbarHeight + 3,
                    child: IgnorePointer(
                      child: AssetOrIcon(
                        assetPath: AppAssets.cat,
                        fallbackIcon: Icons.pets,
                        size: screenWidth * HomeLayout.catSize,
                      ),
                    ),
                  ),

                  // 2. KONTEN UTAMA
                  SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      0,
                      HomeLayout.topSpace,
                      0,
                      HomeLayout.navbarHeight + 30,
                    ),
                    child: Center(
                      child: SizedBox(
                        width: contentWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // HEADER CAROUSEL GAMBAR.
                            VideoHeader(
                              onMenuSelected: _handleMenuSelection,
                            ),
                            if (palette.isFestiveChristmas) ...[
                              const SizedBox(height: 14),
                              Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.surface,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: palette.festiveGold,
                                      width: 1.1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.ac_unit_rounded,
                                        size: 14,
                                        color: palette.festiveGold,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Edisi Spesial Natal',
                                        style: TextStyle(
                                          color: palette.onSurface,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.7,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            // PETUNJUK SWIPE.
                            SizedBox(
                              height: HomeLayout.swipeInstructionSpacing,
                            ),

                            const SwipeInstruction(
                              label: 'SWIPE KE KANAN TOMBOLNYA',
                              assetPath: AppAssets.iconSwipe,
                              fallbackIcon: Icons.swipe_right_alt_rounded,
                              rightAssetPath: AppAssets.iconPanahSwipe,
                              rightFallbackIcon: Icons.arrow_forward_rounded,
                            ),

                            SizedBox(
                              height: HomeLayout.swipeInstructionSpacing,
                            ),


                            // FITUR 1 — TEST MBTI
                            SwipeFeatureButton(
                              label: 'Test MBTI',
                              assetPath: AppAssets.iconMbti,
                              fallbackIcon: Icons.checklist_rounded,
                              color: palette.primaryAccent,
                              onCompleted: () {
                                _openPage(const TestMbtiPage());
                              },
                            ),

                            SizedBox(height: HomeLayout.buttonGap),

                            // FITUR 2 — CHOSE ONE
                            SwipeFeatureButton(
                              label: 'Chose One',
                              assetPath: AppAssets.iconPickOne,
                              fallbackIcon: Icons.touch_app_rounded,
                              color: palette.secondaryAccent,
                              onCompleted: () {
                                _openPage(const PlaceholderPage('Chose One'));
                              },
                            ),

                            SizedBox(height: HomeLayout.buttonGap),

                            // FITUR 3 — PUZZLE GAME
                            SwipeFeatureButton(
                              label: 'Puzzle Game',
                              assetPath: AppAssets.iconPuzzle,
                              fallbackIcon: Icons.extension_rounded,
                              color: palette.tertiaryAccent,
                              onCompleted: () {
                                _openPage(const PlaceholderPage('Puzzle Game'));
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 3. NAVBAR BAWAH
                  Positioned(
                    left: navSideSpace,
                    right: navSideSpace,
                    bottom: HomeLayout.bottomSpace,
                    child: CustomBottomNav(
                      items: _navItems,
                      currentIndex: _navIndex,
                      onTap: _handleNavTap,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
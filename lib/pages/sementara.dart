import 'package:flutter/material.dart';

import '../core/app_theme.dart';

// BAGIAN 3 — HALAMAN SEMENTARA
// Digunakan untuk Settings, Pets, dan fitur yang belum tersedia.

class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Scaffold(
      backgroundColor: palette.scaffoldBackground,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: palette.scaffoldBackground,
        foregroundColor: palette.onBackground,
        elevation: 0,
      ),
      body: Center(
        child: Text(
          'Halaman $title',
          style: TextStyle(
            color: palette.onBackground,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Kumpulan gradient yang dipakai berulang di seluruh aplikasi.
/// Gunakan class ini untuk konsistensi tampilan.
class AppGradients {
  AppGradients._();

  /// Gradient utama — dari biru terang ke biru gelap (header, tombol utama)
  static const LinearGradient primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primaryLight, AppColors.primaryDark],
  );

  /// Gradient header halaman (arah dari atas ke bawah, lebih dramatis)
  static const LinearGradient header = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.gradientHeaderStart, AppColors.gradientHeaderEnd],
  );

  /// Gradient lembut untuk card highlight
  static const LinearGradient softCard = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primarySoft, Color(0xFFF0F2FF)],
  );

  /// Gradient tombol aksen (pink — untuk Get Started)
  static const LinearGradient accent = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFFF6B9D), Color(0xFFFF4E8A)],
  );
}

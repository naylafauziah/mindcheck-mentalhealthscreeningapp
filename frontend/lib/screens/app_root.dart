import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/history_provider.dart';
import 'main_shell.dart';
import 'onboarding/get_started_screen.dart';
import 'splash_screen.dart';

/// Root widget yang menentukan halaman mana yang ditampilkan
/// berdasarkan status autentikasi.
///
/// Alur navigasi:
/// 1. [auth.isLoading]        → [SplashScreen]   (auto-login sedang berjalan)
/// 2. [auth.isAuthenticated]  → [MainShell]      (sudah login)
/// 3. [!auth.isAuthenticated] → [GetStartedScreen] (belum login -> landing page)
class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  bool _didInit = false;
  bool _isInitializing = true; // true sampai _initialize() selesai

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInit) return;
    _didInit = true;
    _initialize();
  }

  Future<void> _initialize() async {
    // Jalankan auto-login
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    await auth.tryAutoLogin();

    // Jika auto-login berhasil, muat data riwayat agar langsung tersedia
    if (auth.isAuthenticated && mounted) {
      try {
        await context.read<HistoryProvider>().load();
      } catch (_) {
        // Tidak perlu menggagalkan auto-login jika history gagal dimuat
      }
    }

    // Tandai inisialisasi selesai — baru boleh routing
    if (!mounted) return;
    setState(() => _isInitializing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        // 1. Tampilkan splash saat proses loading awal atau init belum selesai
        if (_isInitializing || auth.isLoading || !_didInit) {
          return const SplashScreen();
        }

        // 2. Jika SUDAH login, langsung masuk ke MainShell (Aplikasi Utama)
        if (auth.isAuthenticated) {
          return const MainShell();
        }

        // 3. Jika BELUM login, selalu jadikan GetStartedScreen sebagai Landing Page
        return GetStartedScreen(onFinish: () {});
      },
    );
  }
}

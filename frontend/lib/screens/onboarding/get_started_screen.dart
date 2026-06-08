import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_colors.dart';
import '../../core/app_gradients.dart';
import '../../widgets/gradient_button.dart';
import '../auth/login_screen.dart';
import '../auth/register_screen.dart';

/// Halaman onboarding yang ditampilkan hanya satu kali saat aplikasi
/// pertama kali diinstal / dijalankan.
///
/// Navigasi dari [AppRoot] berdasarkan flag [SharedPreferences] 'has_seen_onboarding'.
/// Setelah tombol ditekan, flag akan di-set true oleh [AppRoot].
class GetStartedScreen extends StatefulWidget {
  const GetStartedScreen({super.key, required this.onFinish});

  /// Callback dipanggil setelah pengguna memilih lanjut
  /// agar [AppRoot] bisa menyimpan flag onboarding.
  final VoidCallback onFinish;

  @override
  State<GetStartedScreen> createState() => _GetStartedScreenState();
}

class _GetStartedScreenState extends State<GetStartedScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  late final AnimationController _floatController;
  late final Animation<Offset> _floatAnim1;
  late final Animation<Offset> _floatAnim2;
  late final Animation<Offset> _floatAnim3;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _floatAnim1 = Tween<Offset>(begin: const Offset(0, -0.05), end: const Offset(0, 0.05))
        .animate(CurvedAnimation(parent: _floatController, curve: Curves.easeInOutSine));
    _floatAnim2 = Tween<Offset>(begin: const Offset(0, 0.05), end: const Offset(0, -0.05))
        .animate(CurvedAnimation(parent: _floatController, curve: Curves.easeInOut));
    _floatAnim3 = Tween<Offset>(begin: const Offset(0, -0.03), end: const Offset(0, 0.06))
        .animate(CurvedAnimation(parent: _floatController, curve: Curves.easeInOutQuad));
  }

  @override
  void dispose() {
    _floatController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _goToRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Top part (Blue Background with Illustration & Tagline)
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: AppGradients.header,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                    child: Stack(
                      children: [
                        // Lingkaran dekorasi 1
                        Positioned(
                          top: -60,
                          right: -60,
                          child: Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.08),
                            ),
                          ),
                        ),
                        // Lingkaran dekorasi 2
                        Positioned(
                          top: 80,
                          left: -40,
                          child: Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.06),
                            ),
                          ),
                        ),

                        // Content utama yang ada di area biru
                        SafeArea(
                          bottom: false,
                          child: SizedBox(
                            width: double.infinity,
                            child: Column(
                              children: [
                                SizedBox(height: size.height * 0.04),
                              _buildIllustration(),
                              const SizedBox(height: 24),

                              // — Tagline —
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 32),
                                child: Column(
                                  children: [
                                    const Text(
                                      'Hei, apa kabar?',
                                      style: TextStyle(
                                        fontFamily: 'Nunito',
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'MindCheck membantu kamu mengenali\nkondisi mentalmu lebih baik.',
                                      style: TextStyle(
                                        fontFamily: 'Nunito',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white.withOpacity(0.85),
                                        height: 1.5,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 48),
                            ],
                          ),
                        ),
                      ),
                    ],
                    ),
                  ),
                ),

                // Bottom part (White Background with Intermezo Card & Buttons)
                SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      const SizedBox(height: 32),
                      
                      // — Intermezo SRQ-20 —
                      _buildSrqIntermezo(),
                      const SizedBox(height: 28),

                      // — Tombol aksi —
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          children: [
                            GradientButton(
                              onPressed: _goToRegister,
                              label: 'Mulai Sekarang',
                              icon: Icons.arrow_forward_rounded,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: OutlinedButton(
                                onPressed: _goToLogin,
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: AppColors.primary, width: 1.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: const Text('Sudah punya akun? Masuk'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Widget bantuan untuk membuat glassmorphism floating badge
  Widget _buildGlassBadge(String text, Animation<Offset> animation, BorderRadius borderRadius) {
    return SlideTransition(
      position: animation,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: borderRadius,
              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
            ),
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Ilustrasi utama menggunakan gambar asset dan floating glassmorphism badges.
  Widget _buildIllustration() {
    return SizedBox(
      width: 280,
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Lingkaran foto utama
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.15),
              border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/illustration_main.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.self_improvement_rounded,
                  size: 90,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // Floating Badge 1 (Kiri Atas -> buntut di Kanan Bawah)
          Positioned(
            top: 20,
            left: 5,
            child: _buildGlassBadge('Deteksi Dini', _floatAnim1, const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(4),
            )),
          ),
          
          // Floating Badge 2 (Kiri Bawah -> buntut di Kanan Atas)
          Positioned(
            bottom: 20,
            left: 20,
            child: _buildGlassBadge('Peduli Diri', _floatAnim2, const BorderRadius.only(
              topLeft: Radius.circular(24),
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
              topRight: Radius.circular(4),
            )),
          ),

          // Floating Badge 3 (Kanan -> buntut di Kiri Bawah)
          Positioned(
            top: 80,
            right: 0,
            child: _buildGlassBadge('Edukasi', _floatAnim3, const BorderRadius.only(
              topRight: Radius.circular(24),
              bottomRight: Radius.circular(24),
              bottomLeft: Radius.circular(24),
              topLeft: Radius.circular(4),
            )),
          ),
        ],
      ),
    );
  }

  /// Intermezo card: penjelasan bahwa ini screening SRQ-20, bukan diagnosis.
  Widget _buildSrqIntermezo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.9),
              AppColors.primarySoft.withOpacity(0.7),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Sebelum kamu mulai',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'MindCheck menggunakan instrumen SRQ-20 (Self Reporting Questionnaire) — alat skrining kesehatan mental yang diakui secara internasional.',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 10),
            // Poin-poin penting
            _srqPoint(
              Icons.calendar_today_rounded,
              'Kamu akan menjawab 20 pertanyaan berdasarkan apa yang kamu rasakan dalam 30 hari terakhir.',
            ),
            const SizedBox(height: 6),
            _srqPoint(
              Icons.search_rounded,
              'Ini adalah skrining awal — bukan diagnosis profesional. Hasilnya membantu kamu mengenali kondisi mentalmu.',
            ),
            const SizedBox(height: 6),
            _srqPoint(
              Icons.lock_rounded,
              'Semua jawabanmu bersifat pribadi dan hanya bisa dilihat oleh kamu.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _srqPoint(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

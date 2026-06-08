import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_colors.dart';
import '../../core/display_status_helper.dart';
import '../../core/app_gradients.dart';
import '../../providers/diagnosis_provider.dart';
import '../../providers/education_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/questionnaire_provider.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/mental_score_gauge.dart';
import '../../widgets/soft_card.dart';
import '../education/education_detail_screen.dart';
import '../education/education_screen.dart';
import 'questionnaire_screen.dart';

/// Halaman Hasil Pemeriksaan.
///
/// Menampilkan:
/// - Gauge skor kesehatan mental (0–20) dari [DiagnosisResult.totalScore]
/// - Pesan motivasi berbasis total_score (3 level tampilan)
/// - Chip gejala yang terdeteksi
/// - Saran intervensi per gejala (dari backend via [DiagnosisProvider.interventions])
/// - Tombol aksi: Edukasi • Ulangi • Beranda
class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  void initState() {
    super.initState();
    // Pastikan artikel edukasi tersedia saat user tap card "Langkah Kecil"
    Future.microtask(() {
      if (!mounted) return;
      final edu = context.read<EducationProvider>();
      if (edu.articles.isEmpty && !edu.isLoading) {
        edu.load();
      }
    });
  }

  // Label yang lebih ramah untuk kunci gejala dari backend
  String _symptomLabel(String key) {
    const labels = {
      'somatik': 'Gejala Somatik',
      'penurunan_energi': 'Penurunan Energi',
      'depresi': 'Gejala Depresi',
      'cemas': 'Gejala Cemas',
      'kognitif': 'Gejala Kognitif',
    };
    return labels[key] ?? key;
  }

  // Penjelasan ramah per gejala
  String _symptomExplain(String key) {
    const explains = {
      'somatik':
          'Kamu mungkin lebih sering merasakan keluhan fisik saat pikiran sedang berat.',
      'penurunan_energi':
          'Kamu mungkin merasa lebih cepat lelah atau sulit menjaga energi.',
      'depresi':
          'Kamu mungkin merasa lelah secara emosional atau kehilangan semangat.',
      'cemas':
          'Kamu mungkin sedang banyak mengkhawatirkan hal-hal tertentu dan merasa sulit untuk rileks.',
      'kognitif':
          'Kamu mungkin lebih sulit fokus, berpikir jernih, atau mengambil keputusan.',
    };
    return explains[key] ?? 'Ada beberapa hal yang bisa kamu perhatikan.';
  }

  // Ikon per gejala
  IconData _symptomIcon(String key) {
    const icons = {
      'somatik': Icons.healing_rounded,
      'penurunan_energi': Icons.battery_2_bar_rounded,
      'depresi': Icons.cloud_rounded,
      'cemas': Icons.sentiment_dissatisfied_rounded,
      'kognitif': Icons.psychology_rounded,
    };
    return icons[key] ?? Icons.info_outline_rounded;
  }

  /// Navigasi kembali ke beranda dengan cara yang bersih:
  /// set tab index ke 0, lalu pop semua halaman sampai root.
  void _goHome(BuildContext context) {
    context.read<NavigationProvider>().setIndex(0);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _retakeQuestionnaire(BuildContext context) {
    context.read<DiagnosisProvider>().clear();
    context.read<QuestionnaireProvider>().reset();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const QuestionnaireScreen()),
    );
  }

  /// Membuka link pencarian psikolog di browser eksternal.
  Future<void> _openPsychologistLink() async {
    final uri = Uri.parse('https://himpsi.or.id/cari-psikolog');
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      // Tampilkan pesan ringan di bawah jika browser eksternal gagal dibuka.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Link belum bisa dibuka. Coba lagi nanti.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final diagnosisProvider = context.watch<DiagnosisProvider>();
    final diagnosis = diagnosisProvider.result;
    final interventions = diagnosisProvider.interventions;
    final positives = diagnosis?.positiveKeys ?? const <String>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Gradient Header ──
          SliverToBoxAdapter(
            child: _buildHeader(context, diagnosis),
          ),

          // ── Konten ──
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 140),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 20),

                if (diagnosis == null) ...[
                  _buildNullState(context),
                ] else if (positives.isEmpty) ...[
                  // Kondisi baik-baik saja (tidak ada gejala spesifik terdeteksi)
                  // Tetap tampilkan status sesuai level total_score
                  _buildHealthyState(context, diagnosis.totalScore),
                ] else ...[
                  // Gauge skor — selalu gunakan display status dari helper
                  _buildScoreSection(
                    context,
                    diagnosis.totalScore,
                  ),
                  const SizedBox(height: 20),

                  // Chip gejala terdeteksi
                  _buildSymptomChips(context, positives),
                  const SizedBox(height: 20),

                  // Saran intervensi per gejala
                  ...positives.map((key) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _buildInterventionCard(
                            context, key, interventions[key]?.description),
                      )),

                  // Catatan penting / card "Kamu tidak sendirian"
                  _buildDisclaimerCard(context, diagnosis.totalScore),
                ],

                const SizedBox(height: 24),
                // ── Tombol aksi ──
                _buildActionButtons(context, diagnosis == null, positives),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Bagian-bagian UI
  // ─────────────────────────────────────────────

  Widget _buildHeader(BuildContext context, dynamic diagnosis) {
    // Gunakan pesan berbasis total_score, bukan pesan dari backend secara langsung,
    // agar tidak menampilkan teks "tidak baik-baik saja" di UI.
    final String message;
    if (diagnosis != null) {
      message = getDisplayMessage(diagnosis.totalScore as int);
    } else {
      message =
          'Terima kasih sudah menjawab. Hasil pemeriksaanmu ada di bawah.';
    }

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppGradients.header,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 30),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back button
            IconButton(
              onPressed: () => _goHome(context),
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 20),
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),
            const Text(
              'Hasil Pemeriksaan 🔍',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.25)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.chat_bubble_outline_rounded,
                      color: Colors.white, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      message,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.92),
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreSection(BuildContext context, int score) {
    // Label, warna, dan background selalu dari helper 3 level (berbasis total_score),
    // tidak menggunakan classification dari backend agar tidak tampil
    // teks "tidak baik baik saja" di UI.
    return SoftCard(
      elevated: true,
      child: Column(
        children: [
          Text('Skor Kesehatan Mental',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Berdasarkan jawaban kamu hari ini',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          // Kirimkan display status dari helper, bukan classification asli dari backend
          MentalScoreGauge(
            score: score,
            maxScore: 20,
            classification: getDisplayStatus(score),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: getDisplayBackgroundColor(score),
              borderRadius: BorderRadius.circular(40),
            ),
            child: Text(
              getDisplayStatus(score),
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: getDisplayColor(score),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _classificationSubtitle(score),
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _classificationSubtitle(int score) {
    if (score <= 5) {
      return 'Tetap jaga pola hidupmu yang sehat ya! Kamu sudah melakukan hal yang tepat. 💪';
    }
    if (score <= 12) {
      return 'Yuk, coba langkah-langkah kecil berikut untuk merawat dirimu lebih baik.';
    }
    return 'Kami menyarankan kamu untuk berbicara dengan profesional, kamu tidak harus menghadapinya sendirian. 💙';
  }

  Widget _buildSymptomChips(BuildContext context, List<String> positives) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Gejala yang Terdeteksi',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: positives.map((key) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.dangerSoft,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: AppColors.danger.withOpacity(0.25)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_symptomIcon(key), size: 14, color: AppColors.danger),
                  const SizedBox(width: 6),
                  Text(
                    _symptomLabel(key),
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildInterventionCard(
      BuildContext context, String key, String? description) {
    // Cari artikel edukasi yang sesuai dengan gejala ini
    void openEducationDetail() {
      final eduProvider = context.read<EducationProvider>();

      // Mapping key gejala → kata kunci display_name di education articles
      final keywordMap = <String, String>{
        'somatik': 'somatik',
        'cemas': 'cemas',
        'depresi': 'depresi',
        'kognitif': 'kognitif',
        'penurunan_energi': 'energi',
      };
      final keyword = keywordMap[key] ?? key;

      final article = eduProvider.articles.firstWhere(
        (a) => a.symptom.toLowerCase().contains(keyword),
        orElse: () => eduProvider.articles.isNotEmpty
            ? eduProvider.articles.first
            : throw Exception('No articles'),
      );

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => EducationDetailScreen(article: article),
        ),
      );
    }

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header gejala
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child:
                    Icon(_symptomIcon(key), size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _symptomLabel(key),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Penjelasan ramah
          Text(
            _symptomExplain(key),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),

          // Saran dari backend — bisa ditekan untuk ke halaman edukasi
          GestureDetector(
            onTap: description != null ? openEducationDetail : null,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
                border: description != null
                    ? Border.all(
                        color: AppColors.primary.withOpacity(0.3),
                        width: 1,
                      )
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.tips_and_updates_rounded,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Langkah Kecil yang Bisa Dicoba',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      if (description != null) ...[
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 12,
                          color: AppColors.primary,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  description == null
                      ? const _DescriptionShimmer()
                      : Text(
                          description,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                            height: 1.5,
                          ),
                        ),
                  if (description != null) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Ketuk untuk lihat tips lengkap →',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimerCard(BuildContext context, int score) {
    // Card "Kamu tidak sendirian" — hanya ditampilkan untuk skor 13–20 (level merah)
    if (score > 12) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFEDE9FE), Color(0xFFFEE2E2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.danger.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text('💙', style: TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Kamu tidak sendirian',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF6D28D9),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Hasil skrining menunjukkan bahwa kamu mungkin membutuhkan dukungan lebih lanjut. Kondisi yang kamu rasakan penting untuk diperhatikan, dan kamu tidak harus menghadapinya sendiri.',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF4C1D95),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Kamu dapat mulai dengan berbicara kepada orang yang kamu percaya. Selain itu, disarankan untuk berkonsultasi dengan tenaga profesional seperti psikolog, psikiater, atau konselor agar mendapatkan bantuan yang lebih tepat.',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF4C1D95),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Jika kondisi dirasakan semakin berat atau muncul pikiran untuk menyakiti diri, segera cari bantuan dari layanan kesehatan terdekat.',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF4C1D95),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 14),
            // Tombol "Cari Psikolog Terdekat"
            InkWell(
              onTap: _openPsychologistLink,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFF6D28D9).withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6D28D9).withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_searching_rounded,
                      size: 16,
                      color: Color(0xFF6D28D9),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Cari Psikolog Terdekat',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF6D28D9),
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(
                      Icons.open_in_new_rounded,
                      size: 14,
                      color: Color(0xFF6D28D9),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Untuk skor kuning (6–12): tampilkan catatan ringan
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.tips_and_updates_rounded,
              color: AppColors.warning, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Coba langkah-langkah kecil di atas secara rutin. Ingat, ini bukan diagnosis medis, kamu bisa konsultasikan ke profesional kapan saja jika butuh.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF92400E),
                    height: 1.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthyState(BuildContext context, int score) {
    // Tampilkan status berdasarkan total_score — meskipun tidak ada gejala spesifik.
    // Jika score 0–5: tampilkan kondisi baik-baik saja.
    // Jika score 6–12 atau 13–20: tampilkan status sesuai level total_score.
    final bool isGood = score <= 5;

    return Column(
      children: [
        SoftCard(
          elevated: true,
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: getDisplayBackgroundColor(score),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  isGood
                      ? Icons.check_circle_rounded
                      : Icons.sentiment_neutral_rounded,
                  color: getDisplayColor(score),
                  size: 36,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isGood
                    ? 'Kondisimu Terlihat Baik! 🎉'
                    : getDisplayStatus(score),
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                getDisplayMessage(score),
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              if (isGood) ...[
                const SizedBox(height: 4),
                const Text(
                  'Pertahankan kebiasaan baik seperti tidur cukup, makan bergizi, dan menjaga hubungan sosialmu. 💪',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),
              // Kirimkan display status dari helper, bukan classification asli dari backend
              MentalScoreGauge(
                score: score,
                maxScore: 20,
                classification: getDisplayStatus(score),
              ),
            ],
          ),
        ),
        // Untuk skor 13–20 tanpa gejala spesifik, tetap tampilkan card "Kamu tidak sendirian"
        if (score > 12) ...[
          const SizedBox(height: 16),
          _buildDisclaimerCard(context, score),
        ],
      ],
    );
  }

  Widget _buildNullState(BuildContext context) {
    return SoftCard(
      child: Column(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.warning, size: 40),
          const SizedBox(height: 12),
          Text(
            'Hasil belum tersedia',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Coba ulangi pemeriksaan ya.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
      BuildContext context, bool isNull, List<String> positives) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isNull && positives.isNotEmpty)
          GradientButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const EducationScreen()),
            ),
            label: 'Pelajari Lebih Lanjut',
            icon: Icons.menu_book_rounded,
            height: 50,
          ),
        if (!isNull && positives.isNotEmpty) const SizedBox(height: 12),
        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            onPressed: () => _retakeQuestionnaire(context),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Ulangi Pemeriksaan'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 46,
          child: TextButton.icon(
            onPressed: () => _goHome(context),
            icon: const Icon(Icons.home_rounded, size: 18),
            label: const Text('Kembali ke Beranda'),
          ),
        ),
      ],
    );
  }
}

/// Placeholder shimmer saat deskripsi intervensi sedang dimuat dari API.
class _DescriptionShimmer extends StatefulWidget {
  const _DescriptionShimmer();

  @override
  State<_DescriptionShimmer> createState() => _DescriptionShimmerState();
}

class _DescriptionShimmerState extends State<_DescriptionShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 0.9).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _bar(200, _anim.value),
          const SizedBox(height: 6),
          _bar(150, _anim.value),
        ],
      ),
    );
  }

  Widget _bar(double width, double opacity) => Container(
        width: width,
        height: 12,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(opacity * 0.3),
          borderRadius: BorderRadius.circular(6),
        ),
      );
}

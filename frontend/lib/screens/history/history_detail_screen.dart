import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_colors.dart';
import '../../core/display_status_helper.dart';
import '../../models/history_item.dart';
import '../../models/intervention.dart';
import '../../providers/education_provider.dart';
import '../../services/mental_health_api.dart';
import '../../widgets/soft_card.dart';
import '../education/education_detail_screen.dart';

/// Halaman detail riwayat pemeriksaan.
///
/// Menampilkan tanggal, skor (jika tersedia), gejala yang terdeteksi,
/// dan saran intervensi dari backend per gejala.
///
/// Status yang ditampilkan dihitung dari total_score menggunakan
/// helper 3 level tampilan (bukan dari field classification database),
/// sesuai saran psikolog untuk interpretasi UI yang lebih informatif.
class HistoryDetailScreen extends StatefulWidget {
  const HistoryDetailScreen({super.key, required this.item});

  final HistoryItem item;

  @override
  State<HistoryDetailScreen> createState() => _HistoryDetailScreenState();
}

class _HistoryDetailScreenState extends State<HistoryDetailScreen> {
  final Map<String, Intervention> _interventions = {};
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadInterventions);
    Future.microtask(() {
      if (!mounted) return;
      final edu = context.read<EducationProvider>();
      if (edu.articles.isEmpty && !edu.isLoading) {
        edu.load();
      }
    });
  }

  Future<void> _loadInterventions() async {
    final positives = widget.item.symptoms.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
    if (positives.isEmpty) return;

    setState(() => _loading = true);
    try {
      final api = context.read<MentalHealthApi>();
      for (final k in positives) {
        try {
          final intervention = await api.fetchIntervention(k);
          _interventions[k] = intervention;
          if (mounted) setState(() {});
        } catch (_) {
          // Abaikan error per-item; tampilkan gejala lain tetap
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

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

  String _symptomExplain(String key) {
    const explains = {
      'somatik': 'Keluhan fisik kadang ikut muncul saat pikiran sedang berat.',
      'penurunan_energi':
          'Energi bisa turun ketika tubuh dan pikiran kelelahan.',
      'depresi':
          'Perasaan sedih atau hampa bisa datang dan pergi, dan itu valid.',
      'cemas':
          'Kamu mungkin sedang banyak mengkhawatirkan sesuatu dan merasa sulit untuk tenang.',
      'kognitif':
          'Sulit fokus bisa terjadi ketika kamu sedang banyak memikirkan sesuatu.',
    };
    return explains[key] ??
        'Ada hal yang bisa kamu perhatikan dari gejala ini.';
  }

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

  Future<void> _openEducationDetail(String key) async {
    final eduProvider = context.read<EducationProvider>();
    if (eduProvider.articles.isEmpty && !eduProvider.isLoading) {
      try {
        await eduProvider.load();
      } catch (_) {
        // Tampilkan pesan ringan di bawah jika edukasi gagal dimuat.
      }
    }
    if (!mounted) return;

    final keywordMap = <String, String>{
      'somatik': 'somatik',
      'cemas': 'cemas',
      'depresi': 'depresi',
      'kognitif': 'kognitif',
      'penurunan_energi': 'energi',
    };
    final keyword = keywordMap[key] ?? key;
    final articles = eduProvider.articles;

    if (articles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Edukasi belum tersedia. Coba lagi nanti.'),
        ),
      );
      return;
    }

    final article = articles.firstWhere(
      (a) => a.symptom.toLowerCase().contains(keyword),
      orElse: () => articles.first,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EducationDetailScreen(article: article),
      ),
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
    final df = DateFormat('EEEE, dd MMMM yyyy • HH:mm', 'id_ID');
    final positives = widget.item.symptoms.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
    final count = positives.length;
    final score = widget.item.totalScore;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Riwayat')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // — Header info tanggal & skor —
          SoftCard(
            elevated: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.calendar_today_rounded,
                          color: AppColors.primary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            df.format(widget.item.date),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Pemeriksaan Awal',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 10),
                // Skor total dan status 3 level
                Row(
                  children: [
                    // Badge gejala
                    _buildSummaryChip(
                      context,
                      _symptomSummaryLabel(count, score),
                      _symptomSummaryBackgroundColor(count, score),
                      _symptomSummaryColor(count, score),
                    ),
                    const SizedBox(width: 8),
                    // Badge status 3 level berdasarkan total_score
                    _buildSummaryChip(
                      context,
                      'Skor $score',
                      getDisplayBackgroundColor(score),
                      getDisplayColor(score),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Label status 3 level
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: getDisplayBackgroundColor(score),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    getDisplayStatus(score),
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: getDisplayColor(score),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // — Detail gejala —
          if (positives.isEmpty)
            _buildNoSymptomCard(context, score)
          else ...[
            Text(
              'Gejala yang Terdeteksi',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ...positives.map(
              (key) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _buildSymptomCard(context, key),
              ),
            ),
          ],

          // — Disclaimer / Card "Kamu tidak sendirian" —
          const SizedBox(height: 4),
          _buildDisclaimer(context, score),
          const SizedBox(height: 60),
        ],
      ),
    );
  }

  Widget _buildSummaryChip(
      BuildContext context, String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }

  String _symptomSummaryLabel(int count, int score) {
    if (count > 0) return '$count gejala terdeteksi';
    if (score <= 5) return 'Tidak ada gejala menonjol';
    return 'Gejala spesifik belum terdeteksi';
  }

  Color _symptomSummaryBackgroundColor(int count, int score) {
    if (count > 0) return AppColors.dangerSoft;
    return getDisplayBackgroundColor(score);
  }

  Color _symptomSummaryColor(int count, int score) {
    if (count > 0) return AppColors.danger;
    return getDisplayColor(score);
  }

  Widget _buildNoSymptomCard(BuildContext context, int score) {
    final isGood = score <= 5;

    return SoftCard(
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: getDisplayBackgroundColor(score),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isGood
                  ? Icons.check_circle_rounded
                  : Icons.sentiment_neutral_rounded,
              color: getDisplayColor(score),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isGood
                  ? 'Tidak ada gejala menonjol pada pemeriksaan ini. Tetap jaga keseimbangan hidupmu ya!'
                  : getDisplayMessage(score),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSymptomCard(BuildContext context, String key) {
    final description = _interventions[key]?.description;

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
              Text(
                _symptomLabel(key),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _symptomExplain(key),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          // Saran dari backend
          GestureDetector(
            onTap: description != null ? () => _openEducationDetail(key) : null,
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
                          'Saran',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      if (description != null)
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 12,
                          color: AppColors.primary,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description ??
                        (_loading
                            ? 'Menyiapkan rekomendasi...'
                            : 'Rekomendasi belum tersedia.'),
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

  /// Disclaimer / card peringatan.
  ///
  /// Untuk skor 13–20: tampilkan card "Kamu tidak sendirian" dengan
  /// teks saran psikolog dan tombol "Cari Psikolog Terdekat".
  /// Untuk skor lainnya: tampilkan catatan umum.
  Widget _buildDisclaimer(BuildContext context, int score) {
    if (score > 12) {
      // Card "Kamu tidak sendirian" untuk skor tinggi (13–20)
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

    // Catatan umum untuk skor 0–12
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
          const Icon(Icons.info_outline_rounded,
              color: AppColors.warning, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Ini adalah catatan pemeriksaan, bukan diagnosis medis. Jika kamu membutuhkan bantuan lebih, konsultasikan dengan profesional.',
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
}

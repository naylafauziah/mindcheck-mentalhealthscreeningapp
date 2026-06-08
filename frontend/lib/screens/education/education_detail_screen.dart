import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/education_article.dart';
import '../../widgets/soft_card.dart';

/// Mapping nama symptom → asset ilustrasi lokal.
String _illustrationForSymptom(String symptom) {
  final key = symptom.toLowerCase();
  if (key.contains('cemas') || key.contains('stress') || key.contains('stres')) {
    return 'assets/images/edu_stres.png';
  }
  if (key.contains('depresi') || key.contains('sedih')) {
    return 'assets/images/edu_depresi.png';
  }
  if (key.contains('somatik') || key.contains('fisik')) {
    return 'assets/images/edu_somatik.png';
  }
  if (key.contains('kognitif') || key.contains('konsentrasi')) {
    return 'assets/images/edu_kognitif.png';
  }
  if (key.contains('energi') || key.contains('lelah')) {
    return 'assets/images/edu_energi.png';
  }
  return 'assets/images/edu_default.png';
}

/// Icon untuk setiap symptom.
IconData _iconForSymptom(String symptom) {
  final key = symptom.toLowerCase();
  if (key.contains('cemas') || key.contains('stress')) return Icons.psychology_rounded;
  if (key.contains('depresi')) return Icons.sentiment_dissatisfied_rounded;
  if (key.contains('somatik')) return Icons.healing_rounded;
  if (key.contains('kognitif')) return Icons.memory_rounded;
  if (key.contains('energi')) return Icons.battery_alert_rounded;
  return Icons.self_improvement_rounded;
}

class EducationDetailScreen extends StatelessWidget {
  final EducationArticle article;

  const EducationDetailScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    final illustration = _illustrationForSymptom(article.symptom);
    final icon = _iconForSymptom(article.symptom);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // — Hero header with illustration —
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.primary,
            elevation: 0,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back_rounded,
                    color: Colors.white, size: 20),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primaryLight,
                      AppColors.primaryDark,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 28),
                        // Illustration
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            illustration,
                            width: 100,
                            height: 100,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(icon, size: 50,
                                  color: Colors.white.withOpacity(0.60)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Symptom badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.20),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(icon, size: 14, color: Colors.white),
                              const SizedBox(width: 6),
                              Text(
                                article.symptom,
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // — Content —
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    article.title,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // — Section: Tentang Gejala Ini —
                  if (article.symptomDescription.isNotEmpty) ...[
                    _buildSectionHeader(
                      icon: Icons.info_outline_rounded,
                      title: 'Tentang ${article.symptom}',
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 10),
                    SoftCard(
                      child: Text(
                        article.symptomDescription,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.7,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // — Section: Deskripsi —
                  if (article.description.isNotEmpty) ...[
                    _buildSectionHeader(
                      icon: Icons.description_rounded,
                      title: 'Deskripsi',
                      color: AppColors.accent,
                    ),
                    const SizedBox(height: 10),
                    SoftCard(
                      child: Text(
                        article.description,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.7,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // — Section: Edukasi —
                  if (article.education.isNotEmpty) ...[
                    _buildSectionHeader(
                      icon: Icons.school_rounded,
                      title: 'Edukasi',
                      color: AppColors.success,
                    ),
                    const SizedBox(height: 10),
                    SoftCard(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.successSoft,
                          AppColors.surface,
                        ],
                      ),
                      border: Border.all(
                          color: AppColors.success.withOpacity(0.15)),
                      child: Text(
                        article.education,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 14,
                          color: AppColors.textPrimary,
                          height: 1.7,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // — Section: Tips —
                  if (article.tips.isNotEmpty) ...[
                    _buildSectionHeader(
                      icon: Icons.tips_and_updates_rounded,
                      title: 'Tips yang Bisa Dicoba',
                      color: AppColors.warning,
                    ),
                    const SizedBox(height: 12),
                    ...article.tips.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final tip = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _TipCard(index: idx, tip: tip),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Tip Card Widget
// ─────────────────────────────────────────────────────────────

class _TipCard extends StatelessWidget {
  final int index;
  final String tip;

  const _TipCard({required this.index, required this.tip});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nomor bulat
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.warning, Color(0xFFF59E0B)],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              tip,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 14,
                color: AppColors.textPrimary,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

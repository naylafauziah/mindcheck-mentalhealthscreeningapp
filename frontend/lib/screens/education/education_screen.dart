import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_gradients.dart';
import '../../models/education_article.dart';
import '../../providers/education_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import 'education_detail_screen.dart';

/// Mapping nama symptom (lowercase / display_name) → asset ilustrasi lokal.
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

/// Warna gradient berbeda per symptom agar list terasa hidup.
List<Color> _gradientForIndex(int index) {
  const palettes = [
    [Color(0xFF7C8FF7), Color(0xFF5B6EF5)],
    [Color(0xFFFF6B9D), Color(0xFFFF4E8A)],
    [Color(0xFF22C55E), Color(0xFF16A34A)],
    [Color(0xFFF59E0B), Color(0xFFD97706)],
    [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
  ];
  return palettes[index % palettes.length];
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

class EducationScreen extends StatefulWidget {
  const EducationScreen({super.key});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen>
    with SingleTickerProviderStateMixin {
  bool _didLoad = false;
  late final AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLoad) return;
    _didLoad = true;
    Future.microtask(() async {
      if (!mounted) return;
      final provider = context.read<EducationProvider>();
      await provider.load();
      if (mounted) _animCtrl.forward();
    });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // — Header —
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: AppColors.primary,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppGradients.header),
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text(
                        'Edukasi Kesehatan Mental',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pahami gejala dan cara mengatasinya',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.80),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),

          // — Body —
          SliverToBoxAdapter(
            child: Consumer<EducationProvider>(
              builder: (context, edu, _) {
                if (edu.isLoading && edu.articles.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: LoadingView(message: 'Memuat konten edukasi...'),
                  );
                }
                if (edu.errorMessage != null && edu.articles.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: ErrorView(
                      title: 'Tidak bisa memuat edukasi',
                      message: edu.errorMessage!,
                      onRetry: () => edu.load(),
                    ),
                  );
                }

                return FadeTransition(
                  opacity: _animCtrl,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                    child: Column(
                      children: List.generate(edu.articles.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _EducationCard(
                            article: edu.articles[index],
                            gradientColors: _gradientForIndex(index),
                          ),
                        );
                      }),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Education Card Widget
// ─────────────────────────────────────────────────────────────

class _EducationCard extends StatelessWidget {
  final EducationArticle article;
  final List<Color> gradientColors;

  const _EducationCard({
    required this.article,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final illustration = _illustrationForSymptom(article.symptom);
    final icon = _iconForSymptom(article.symptom);

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => EducationDetailScreen(article: article),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradientColors[0].withOpacity(0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // — Top gradient area with illustration —
            Container(
              height: 140,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradientColors
                      .map((c) => c.withOpacity(0.15))
                      .toList(),
                ),
              ),
              child: Stack(
                children: [
                  // Decorative circle
                  Positioned(
                    right: -20,
                    top: -20,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: gradientColors[0].withOpacity(0.08),
                      ),
                    ),
                  ),
                  // Illustration
                  Positioned(
                    right: 12,
                    bottom: 8,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        illustration,
                        width: 110,
                        height: 110,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            color: gradientColors[0].withOpacity(0.10),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(icon, size: 48,
                              color: gradientColors[0].withOpacity(0.50)),
                        ),
                      ),
                    ),
                  ),
                  // Content left side
                  Positioned(
                    left: 20,
                    top: 20,
                    right: 130,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Symptom badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: gradientColors[0].withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(icon, size: 13,
                                  color: gradientColors[0]),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  article.symptom,
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: gradientColors[0],
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Title
                        Text(
                          article.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // — Bottom section: description preview + tips count —
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.description.length > 100
                        ? '${article.description.substring(0, 100)}...'
                        : article.description,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (article.tips.isNotEmpty) ...[
                        const Icon(Icons.tips_and_updates_rounded,
                            size: 14, color: AppColors.warning),
                        const SizedBox(width: 4),
                        Text(
                          '${article.tips.length} tips tersedia',
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.warning,
                          ),
                        ),
                      ],
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: gradientColors,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Baca',
                              style: TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.arrow_forward_rounded,
                                size: 14, color: Colors.white),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

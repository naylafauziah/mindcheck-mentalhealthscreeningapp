import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_gradients.dart';
import '../../providers/diagnosis_provider.dart';
import '../../providers/questionnaire_provider.dart';
import '../../widgets/loading_view.dart';
import 'result_screen.dart';

/// Halaman kuesioner — menampilkan pertanyaan satu per satu.
///
/// Tombol [Ya] dan [Tidak] berukuran besar dengan desain pill-shaped.
/// Progress bar animasi di AppBar menunjukkan persentase kemajuan.
class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen>
    with SingleTickerProviderStateMixin {
  bool _submitting = false;
  bool _isAnswering = false; // mencegah double-tap antar pertanyaan

  // Animasi slide saat ganti pertanyaan
  late final AnimationController _slideController;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0.5, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    ));
    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _answer(BuildContext context, int value) async {
    // Double-tap guard: abaikan tap jika sedang proses
    if (_submitting || _isAnswering) return;
    _isAnswering = true;

    final qp = context.read<QuestionnaireProvider>();
    qp.answerCurrent(value);

    final moved = qp.moveNext();
    if (moved) {
      // Animasi slide untuk pertanyaan berikutnya
      _slideController.reset();
      _slideController.forward();
      _isAnswering = false;
      return;
    }

    // Semua pertanyaan sudah dijawab — submit
    setState(() => _submitting = true);
    try {
      final dp = context.read<DiagnosisProvider>();
      await dp.submit(qp.answers);
      if (!context.mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ResultScreen()),
      );
    } catch (_) {
      if (!context.mounted) return;
      // Cek apakah hasil sudah tersimpan meski ada error network
      final dp = context.read<DiagnosisProvider>();
      if (dp.result != null) {
        // Hasil ada → langsung navigasi ke ResultScreen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ResultScreen()),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memproses hasil. Pastikan kamu terhubung ke internet.'),
          duration: Duration(seconds: 3),
        ),
      );
    } finally {
      if (mounted) setState(() {
        _submitting = false;
        _isAnswering = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QuestionnaireProvider>(
      builder: (context, qp, _) {
        final question = qp.currentQuestion;
        final total = qp.questions.length;
        final currentNum = qp.currentIndex + 1;
        final progress = total == 0 ? 0.0 : currentNum / total;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Pemeriksaan Awal'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppColors.primarySoft,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 4,
              ),
            ),
          ),
          body: SafeArea(
            child: question == null
                ? const LoadingView(message: 'Memuat pertanyaan...')
                : Column(
                    children: [
                      // — Banner kalimat 30 hari —
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        color: AppColors.primarySoft,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.calendar_month_rounded,
                                size: 14, color: AppColors.primary),
                            SizedBox(width: 6),
                            Text(
                              'Jawab sesuai yang kamu rasakan dalam 30 hari terakhir',
                              style: TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // — Nomor & persentase —
                              Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Pertanyaan $currentNum dari $total',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${(progress * 100).toInt()}%',
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // — Kartu pertanyaan dengan animasi slide —
                        Expanded(
                          child: SlideTransition(
                            position: _slideAnim,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                gradient: AppGradients.softCard,
                                borderRadius: BorderRadius.circular(24),
                                border:
                                    Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoft,
                                      borderRadius:
                                          BorderRadius.circular(18),
                                    ),
                                    child: const Icon(
                                      Icons.help_outline_rounded,
                                      color: AppColors.primary,
                                      size: 30,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    question.text,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(height: 1.4),
                                  ),
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius:
                                          BorderRadius.circular(40),
                                      border: Border.all(
                                          color: AppColors.border),
                                    ),
                                    child: Text(
                                      'Jawab sesuai kondisimu belakangan ini.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // — Tombol Ya / Tidak —
                        if (_submitting)
                          const Center(
                            child: Column(
                              children: [
                                CircularProgressIndicator(),
                                SizedBox(height: 12),
                                Text(
                                  'Mengolah hasil dengan tenang...',
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Row(
                            children: [
                              // — Ya —
                              Expanded(
                                child: _AnswerButton(
                                  label: 'Ya',
                                  icon: Icons.check_circle_rounded,
                                  color: AppColors.primary,
                                  bgColor: AppColors.primarySoft,
                                  onTap: () => _answer(context, 1),
                                ),
                              ),
                              const SizedBox(width: 16),
                              // — Tidak —
                              Expanded(
                                child: _AnswerButton(
                                  label: 'Tidak',
                                  icon: Icons.cancel_rounded,
                                  color: AppColors.textSecondary,
                                  bgColor: AppColors.background,
                                  onTap: () => _answer(context, 0),
                                  bordered: true,
                                ),
                              ),
                            ],
                          ),
                              const SizedBox(height: 16),
                            ],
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
}

/// Tombol jawaban besar bergaya pill dengan icon dan label.
class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.onTap,
    this.bordered = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: bordered ? AppColors.border : color.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: bordered
              ? null
              : [
                  BoxShadow(
                    color: color.withOpacity(0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

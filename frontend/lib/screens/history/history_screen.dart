import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../providers/history_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/soft_card.dart';
import 'history_detail_screen.dart';

/// Halaman Riwayat Pemeriksaan.
///
/// Menampilkan daftar pemeriksaan yang pernah dilakukan beserta
/// tanggal dan badge klasifikasi berwarna.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _didLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLoad) return;
    _didLoad = true;
    Future.microtask(() => context.read<HistoryProvider>().load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pemeriksaan'),
        actions: [
          IconButton(
            onPressed: () => context.read<HistoryProvider>().load(),
            icon: const Icon(Icons.refresh_rounded, size: 22),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: Consumer<HistoryProvider>(
        builder: (context, history, _) {
          // — Loading state —
          if (history.isLoading && history.items.isEmpty) {
            return const LoadingView(message: 'Memuat riwayat...');
          }

          // — Error state —
          if (history.errorMessage != null && history.items.isEmpty) {
            return ErrorView(
              title: 'Gagal Memuat Riwayat',
              message: history.errorMessage!,
              onRetry: history.load,
            );
          }

          // — Empty state —
          if (history.items.isEmpty) {
            return _buildEmptyState(context);
          }

          // — List state —
          return RefreshIndicator(
            onRefresh: history.load,
            color: AppColors.primary,
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: history.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = history.items[index];
                return _HistoryCard(item: item);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.history_rounded,
                color: AppColors.primary,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Belum Ada Riwayat',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Riwayat pemeriksaan kamu akan muncul di sini setelah kamu menyelesaikan pemeriksaan pertama.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Card item riwayat dengan tanggal, badge gejala, dan badge klasifikasi.
class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.item});

  final dynamic item;

  Color _badgeColor(int count) {
    if (count == 0) return AppColors.success;
    if (count <= 2) return AppColors.warning;
    return AppColors.danger;
  }

  Color _badgeBg(int count) {
    if (count == 0) return AppColors.successSoft;
    if (count <= 2) return AppColors.warningSoft;
    return AppColors.dangerSoft;
  }

  String _badgeLabel(int count) {
    if (count == 0) return 'Kondisi Baik';
    if (count <= 2) return '$count Gejala';
    return '$count Gejala';
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd MMM yyyy • HH:mm', 'id_ID');
    final count = item.positiveCount as int;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => HistoryDetailScreen(item: item),
        ),
      ),
      child: SoftCard(
        child: Row(
          children: [
            // — Icon tanggal —
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.assignment_rounded,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),

            // — Info utama —
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    df.format(item.date as DateTime),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  // Badge klasifikasi
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _badgeBg(count),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _badgeLabel(count),
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _badgeColor(count),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // — Chevron —
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

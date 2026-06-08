import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// Card dasar dengan sudut melengkung dan shadow lembut.
///
/// Gunakan [gradient] untuk tampilan card yang lebih visual (misal: header).
/// Gunakan [elevated] untuk card dengan bayangan lebih menonjol.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding,
    this.gradient,
    this.color,
    this.elevated = false,
    this.borderRadius = 20,
    this.border,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final LinearGradient? gradient;
  final Color? color;
  final bool elevated;
  final double borderRadius;
  final Border? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? AppColors.surface) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border ??
            (gradient == null
                ? Border.all(color: AppColors.border, width: 1)
                : null),
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.10),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );
  }
}

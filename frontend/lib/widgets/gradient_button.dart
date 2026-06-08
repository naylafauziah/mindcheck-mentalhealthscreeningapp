import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_gradients.dart';

/// Tombol dengan background gradient linear.
///
/// Gunakan sebagai pengganti [ElevatedButton] untuk CTA utama
/// agar tampilan lebih premium dan sesuai desain aplikasi.
///
/// Contoh penggunaan:
/// ```dart
/// GradientButton(
///   onPressed: () {},
///   label: 'Mulai Pemeriksaan',
///   icon: Icons.play_arrow_rounded,
/// )
/// ```
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.gradient,
    this.isLoading = false,
    this.width = double.infinity,
    this.height = 52,
    this.borderRadius = 16,
  });

  final VoidCallback? onPressed;
  final String label;
  final IconData? icon;
  final LinearGradient? gradient;
  final bool isLoading;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onPressed == null || isLoading;
    final gradient0 = gradient ?? AppGradients.primary;

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isDisabled
              ? LinearGradient(
                  colors: gradient0.colors
                      .map((c) => c.withOpacity(0.5))
                      .toList(),
                )
              : gradient0,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: isDisabled
              ? null
              : [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(borderRadius),
          child: InkWell(
            onTap: isDisabled ? null : onPressed,
            borderRadius: BorderRadius.circular(borderRadius),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

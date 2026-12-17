import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Purple check-box logo with a few decorative dots, as in the design.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 90});

  final double size;

  @override
  Widget build(BuildContext context) {
    final box = size;
    final area = size * 1.8;
    Widget dot(double l, double t, double s, Color c) => Positioned(
      left: l * area,
      top: t * area,
      child: Container(
        width: s,
        height: s,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      ),
    );

    return SizedBox(
      width: area,
      height: area,
      child: Stack(
        alignment: Alignment.center,
        children: [
          dot(0.08, 0.38, 7, AppColors.medium),
          dot(0.14, 0.58, 6, AppColors.textMuted),
          dot(0.86, 0.30, 7, AppColors.textDark),
          dot(0.88, 0.62, 8, AppColors.primaryLight),
          dot(0.48, 0.92, 5, AppColors.primary),
          const Positioned(
            right: 12,
            top: 20,
            child: Icon(Icons.auto_awesome, size: 12, color: Color(0xFFF5C044)),
          ),
          Container(
            width: box,
            height: box,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(box * 0.2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: box * 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

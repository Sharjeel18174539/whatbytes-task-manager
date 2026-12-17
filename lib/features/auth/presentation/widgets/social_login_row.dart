import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Social buttons from the design. Only email/password sign-in is enabled,
/// so these tell the user that.
class SocialLoginRow extends StatelessWidget {
  const SocialLoginRow({super.key});

  @override
  Widget build(BuildContext context) {
    void notAvailable(String name) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('$name sign-in is coming soon. Use email for now.'),
          ),
        );
    }

    Widget button(String name, Color color, Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Material(
        color: color,
        shape: const CircleBorder(),
        elevation: 4,
        shadowColor: color.withValues(alpha: 0.4),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => notAvailable(name),
          child: SizedBox(width: 54, height: 54, child: Center(child: child)),
        ),
      ),
    );

    const style = TextStyle(
      color: Colors.white,
      fontSize: 22,
      fontWeight: FontWeight.w700,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        button('Facebook', AppColors.facebook, const Text('f', style: style)),
        button('Google', AppColors.google, const Text('G', style: style)),
        button(
          'Apple',
          AppColors.apple,
          const Icon(Icons.apple, color: Colors.white, size: 26),
        ),
      ],
    );
  }
}

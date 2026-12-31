import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The BBQ+Rice wordmark drawn in type (no logo image is bundled):
/// "BBQ" and "RICE" heavy and tight, the "+" in gold like a spark off the grill.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark(
      {super.key, this.size = 40, this.onDark = true, this.subtitle = true});

  final double size;
  final bool onDark;
  final bool subtitle;

  @override
  Widget build(BuildContext context) {
    final ink = onDark ? Colors.white : AppColors.charcoal;
    final word = TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w900,
      letterSpacing: -size * 0.03,
      height: 1,
      color: ink,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(children: [
            TextSpan(text: 'BBQ', style: word),
            TextSpan(
              text: '+',
              style: word.copyWith(
                color: onDark ? AppColors.gold : AppColors.primary,
                fontSize: size * 1.08,
              ),
            ),
            TextSpan(text: 'RICE', style: word),
          ]),
          textAlign: TextAlign.center,
        ),
        if (subtitle) ...[
          SizedBox(height: size * 0.22),
          Text(
            'KOREAN BBQ BOWL',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: (size * 0.26).clamp(10, 16).toDouble(),
              fontWeight: FontWeight.w700,
              letterSpacing: size * 0.09,
              color: onDark
                  ? Colors.white.withValues(alpha: 0.72)
                  : AppColors.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}

/// Small square mark for app bars: a charcoal tile with an ember flame.
class BrandBadge extends StatelessWidget {
  const BrandBadge({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.charcoalSoft, AppColors.charcoal],
        ),
      ),
      child: Icon(Icons.local_fire_department_rounded,
          size: size * 0.62, color: AppColors.ember),
    );
  }
}

/// Charcoal panel with a warm glow rising from the bottom, like coals under a
/// grill. Used behind the wordmark on the login screen.
class GrillGlow extends StatelessWidget {
  const GrillGlow({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.charcoal),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, 1.35),
            radius: 1.25,
            colors: [
              AppColors.ember.withValues(alpha: 0.55),
              AppColors.primary.withValues(alpha: 0.18),
              Colors.transparent,
            ],
            stops: const [0, 0.45, 1],
          ),
        ),
        child: CustomPaint(painter: _GrateLines(), child: child),
      ),
    );
  }
}

/// Faint diagonal grill marks across the charcoal.
class _GrateLines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    const gap = 34.0;
    for (var x = -size.height; x < size.width; x += gap) {
      canvas.drawLine(
          Offset(x, size.height), Offset(x + size.height, 0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

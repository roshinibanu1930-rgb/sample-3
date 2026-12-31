import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class EventEchoLogo extends StatelessWidget {
  const EventEchoLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryPurple, Color(0xFF9C7CFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryPurple.withValues(alpha: 0.28),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft concentric echo rings
          Container(
            width: size * 0.72,
            height: size * 0.72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
                width: size * 0.03,
              ),
            ),
          ),
          Container(
            width: size * 0.50,
            height: size * 0.50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.45),
                width: size * 0.03,
              ),
            ),
          ),
          // Center special-moment icon
          Icon(
            Icons.favorite_rounded,
            color: Colors.white,
            size: size * 0.28,
          ),
        ],
      ),
    );
  }
}

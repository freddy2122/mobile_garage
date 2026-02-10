import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Avatar pour un garage : photo réseau ou initiales en fallback.
/// Gère les erreurs de chargement (404, timeout, etc.) en affichant les initiales.
class GarageAvatar extends StatelessWidget {
  const GarageAvatar({
    super.key,
    this.photoUrl,
    required this.initials,
    this.radius = 28,
    this.fontSize,
  });

  final String? photoUrl;
  final String initials;
  final double radius;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final effectiveFontSize = fontSize ?? (radius * 0.65).clamp(14.0, 36.0);

    if (photoUrl == null || photoUrl!.trim().isEmpty) {
      return _buildFallback(effectiveFontSize);
    }

    return ClipOval(
      child: SizedBox(
        width: radius * 2,
        height: radius * 2,
        child: Image.network(
          photoUrl!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallback(effectiveFontSize),
        ),
      ),
    );
  }

  Widget _buildFallback(double effectiveFontSize) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.makenaBlue.withOpacity(0.2),
      child: Text(
        initials,
        style: TextStyle(
          fontSize: effectiveFontSize,
          fontWeight: FontWeight.bold,
          color: AppColors.makenaBlue,
        ),
      ),
    );
  }
}

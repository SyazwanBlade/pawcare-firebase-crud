import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Soft pastel blobs with scattered paw prints, used behind auth screens.
class PawBackground extends StatelessWidget {
  final Widget child;
  const PawBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: AppColors.background)),
        _blob(top: -120, right: -80, size: 300, color: AppColors.lavenderLight),
        _blob(top: 180, left: -110, size: 220, color: AppColors.peachLight),
        _blob(bottom: -90, right: -60, size: 260, color: AppColors.mintLight),
        _paw(top: 70, left: 30, angle: -0.4, color: AppColors.lavender),
        _paw(top: 140, right: 40, angle: 0.5, color: AppColors.peach),
        _paw(bottom: 120, left: 40, angle: 0.3, color: AppColors.mint),
        _paw(bottom: 60, right: 70, angle: -0.6, color: AppColors.rose),
        Positioned.fill(child: SafeArea(child: child)),
      ],
    );
  }

  Widget _blob({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required double size,
    required Color color,
  }) =>
      Positioned(
        top: top,
        left: left,
        right: right,
        bottom: bottom,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      );

  Widget _paw({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required double angle,
    required Color color,
  }) =>
      Positioned(
        top: top,
        left: left,
        right: right,
        bottom: bottom,
        child: Transform.rotate(
          angle: angle,
          child: Icon(Icons.pets, size: 28, color: color.withValues(alpha: 0.35)),
        ),
      );
}

/// Centers content and caps its width so layouts look good on tablets/web.
class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;
  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 460,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

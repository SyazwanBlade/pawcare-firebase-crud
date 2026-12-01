import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/paw_background.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Page 1: Startup / welcome screen.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: PawBackground(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: ResponsiveCenter(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 32),
                    const _HeroBadge(),
                    const SizedBox(height: 28),
                    Text('PawCare', style: text.displaySmall),
                    const SizedBox(height: 8),
                    Text(
                      'Every service your furry friend needs,\nall in one cosy place.',
                      textAlign: TextAlign.center,
                      style: text.bodyLarge?.copyWith(
                          color: AppColors.inkSoft, height: 1.4),
                    ),
                    const SizedBox(height: 28),
                    const Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _FeaturePill(Icons.content_cut, 'Grooming',
                            AppColors.rose, AppColors.roseLight),
                        _FeaturePill(Icons.medical_services_outlined, 'Vet care',
                            AppColors.mint, AppColors.mintLight),
                        _FeaturePill(Icons.directions_walk, 'Walks',
                            AppColors.sky, AppColors.skyLight),
                        _FeaturePill(Icons.home_outlined, 'Pet sitting',
                            AppColors.peach, AppColors.peachLight),
                      ],
                    ),
                    const SizedBox(height: 44),
                    FilledButton.icon(
                      icon: const Icon(Icons.person_add_alt_1_outlined),
                      label: const Text('New User Account'),
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const RegisterScreen())),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.login_rounded),
                      label: const Text('Login'),
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const LoginScreen())),
                    ),
                    const SizedBox(height: 24),
                    Text('Made with love for pets everywhere',
                        style: text.bodySmall
                            ?.copyWith(color: AppColors.inkSoft)),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 170,
            height: 170,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.lavender, AppColors.rose],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          const Icon(Icons.pets, size: 84, color: Colors.white),
          Positioned(top: 6, right: 6, child: _mini(Icons.favorite, AppColors.rose)),
          Positioned(bottom: 10, left: 0, child: _mini(Icons.star_rounded, AppColors.butter)),
        ],
      ),
    );
  }

  Widget _mini(IconData icon, Color color) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: color.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Icon(icon, color: color, size: 22),
      );
}

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  const _FeaturePill(this.icon, this.label, this.color, this.background);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, color: AppColors.ink)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../router/routes.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_button.dart';

/// The three opening slides. It is stateful because it remembers
/// which slide is showing and owns a PageController.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const List<_Slide> _slides = <_Slide>[
    _Slide(
      title: 'Find Your Dream Stay',
      subtitle: 'Beachfront hotels and cozy camps all over Dahab.',
      image: 'assets/images/ali_baba_hotel_1.jpg',
    ),
    _Slide(
      title: 'From camps to resorts',
      subtitle: 'Compare prices, photos and services in one place.',
      image: 'assets/images/dahab_paradise_1.jpg',
    ),
    _Slide(
      title: 'Save your favourites',
      subtitle: 'Keep the places you love in one list, ready for later.',
      image: 'assets/images/sea_stars_apartments_1.jpg',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    // Saving the flag changes the auth state, so the guard in the router
    // stops sending the person back to this screen.
    await ref.read(authProvider.notifier).completeOnboarding();
    if (!mounted) return;
    context.go(AppRoutes.login);
  }

  void _next() {
    if (_page == _slides.length - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _slides.length - 1;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          PageView.builder(
            controller: _controller,
            itemCount: _slides.length,
            onPageChanged: (index) => setState(() => _page = index),
            itemBuilder: (context, index) => Image.asset(
              _slides[index].image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const ColoredBox(color: AppColors.brand),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  AppColors.scrim,
                  Colors.transparent,
                  AppColors.scrimStrong,
                ],
                stops: <double>[0.0, 0.45, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Align(
                    alignment: Alignment.topRight,
                    child: TextButton(
                      onPressed: _finish,
                      child: const Text(
                        'Skip',
                        style: TextStyle(color: AppColors.card, fontSize: 15),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(_slides[_page].title,
                      style: AppTextStyles.onboardingTitle),
                  const SizedBox(height: 12),
                  Text(
                    _slides[_page].subtitle,
                    style: AppTextStyles.onImageSubtitle,
                  ),
                  const SizedBox(height: 24),
                  _buildDots(),
                  const SizedBox(height: 24),
                  GradientButton(
                    label: isLast ? 'Get Started' : 'Next',
                    icon: isLast ? Icons.check : Icons.arrow_forward,
                    onPressed: _next,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      children: List<Widget>.generate(_slides.length, (index) {
        final active = index == _page;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.only(right: 6),
          height: 8,
          width: active ? 26 : 8,
          decoration: BoxDecoration(
            color: active ? AppColors.card : AppColors.onImageFaint,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

/// The text of one slide.
class _Slide {
  const _Slide({
    required this.title,
    required this.subtitle,
    required this.image,
  });

  final String title;
  final String subtitle;
  final String image;
}

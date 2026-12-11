import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/providers/auth_provider.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _floatController;
  int _currentPage = 0;

  static const List<_OnboardingData> _pages = [
    _OnboardingData(
      image: 'assets/images/onboard_1.png',
      title: 'Find Amazing Opportunities',
      subtitle: 'Hackathons, internships, events\nand more – all in one place.',
    ),
    _OnboardingData(
      image: 'assets/images/onboard_2.png',
      title: 'Connect with\nLike-minded People',
      subtitle: 'Build teams, find teammates\nand grow together.',
    ),
    _OnboardingData(
      image: 'assets/images/onboard_3.png',
      title: 'Build Your Future',
      subtitle: 'Get personalized recommendations\nand AI-powered guidance.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _checkExistingSession();
    _pageController = PageController();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (!isTest) {
      _floatController.repeat(reverse: true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final page in _pages) {
      precacheImage(AssetImage(page.image), context);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  Future<void> _checkExistingSession() async {
    final isLoggedIn = await AuthNotifier.isSessionLoggedIn();
    final isAdmin = await AuthNotifier.isSessionAdmin();
    if (isLoggedIn && mounted) {
      context.go(isAdmin ? '/admin' : '/home');
    }
  }

  void _navigateToLogin() {
    context.go('/auth/signin');
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _navigateToLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final bgColor = context.bg;
    final orangeColor = AppColors.primary;
    final inactiveDotColor = isDark ? Colors.white24 : AppColors.lavenderBorder;
    final titleColor = context.textPrimaryColor;
    final subtitleColor = context.textSecondaryColor;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: bgColor,
        systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: Column(
            children: [
              // Top Bar with back navigation and skip button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: SizedBox(
                  height: 38,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Back button (shown on page 2 and 3)
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 250),
                        opacity: _currentPage > 0 ? 1.0 : 0.0,
                        child: GestureDetector(
                          onTap: () {
                            if (_currentPage > 0) {
                              _pageController.animateToPage(
                                _currentPage - 1,
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeInOutCubic,
                              );
                            }
                          },
                          behavior: HitTestBehavior.opaque,
                          child: SizedBox(
                            width: 38,
                            height: 38,
                            child: Center(
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 18,
                                color: titleColor,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Skip button
                      GestureDetector(
                        onTap: _navigateToLogin,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkCard : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: context.borderColor,
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            'Skip',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: context.textSecondaryColor,
                              letterSpacing: -0.1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 3-Page Carousel
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics: const BouncingScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final data = _pages[index];
                    return _buildPageItem(
                      data: data,
                      titleColor: titleColor,
                      subtitleColor: subtitleColor,
                    );
                  },
                ),
              ),

              // Bottom Indicator & CTA Button
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 3 circular dots indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_pages.length, (index) {
                        final isCurrent = _currentPage == index;
                        return GestureDetector(
                          onTap: () {
                            _pageController.animateToPage(
                              index,
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeInOutCubic,
                            );
                          },
                          behavior: HitTestBehavior.opaque,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 3.5),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isCurrent ? orangeColor : inactiveDotColor,
                            ),
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 28),

                    // Primary solid orange CTA button
                    Container(
                      width: double.infinity,
                      height: 52,
                      decoration: BoxDecoration(
                        color: orangeColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: orangeColor.withValues(alpha: 0.32),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: _nextPage,
                          child: Center(
                            child: Text(
                              _currentPage == _pages.length - 1
                                  ? 'Get Started'
                                  : 'Next',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageItem({
    required _OnboardingData data,
    required Color titleColor,
    required Color subtitleColor,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenHeight = constraints.maxHeight;
        final illustrationHeight = (screenHeight * 0.52).clamp(180.0, 310.0);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(flex: 1),

              // Illustration with subtle floating animation
              AnimatedBuilder(
                animation: _floatController,
                builder: (context, child) {
                  final offset =
                      math.sin(_floatController.value * math.pi) * 4.0;
                  return Transform.translate(
                    offset: Offset(0, offset),
                    child: child,
                  );
                },
                child: Container(
                  height: illustrationHeight,
                  alignment: Alignment.center,
                  child: Image.asset(
                    data.image,
                    fit: BoxFit.contain,
                    cacheWidth: 700,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ),

              const Spacer(flex: 1),

              // Title
              Text(
                data.title,
                textAlign: TextAlign.center,
                style: AppTypography.heading(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                  height: 1.25,
                  letterSpacing: -0.4,
                ),
              ),

              const SizedBox(height: 10),

              // Subtitle
              Text(
                data.subtitle,
                textAlign: TextAlign.center,
                style: AppTypography.description(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: subtitleColor,
                  height: 1.45,
                ),
              ),

              const Spacer(flex: 1),
            ],
          ),
        );
      },
    );
  }
}

class _OnboardingData {
  final String image;
  final String title;
  final String subtitle;

  const _OnboardingData({
    required this.image,
    required this.title,
    required this.subtitle,
  });
}

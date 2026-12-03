import 'dart:ui';
import 'package:flutter/material.dart';
import '../authentication/login_page.dart';

class _OnboardingSlideData {
  final String imagePath;
  final String title;
  final String description;

  const _OnboardingSlideData({
    required this.imagePath,
    required this.title,
    required this.description,
  });
}

class SplashScreen2 extends StatefulWidget {
  final int initialPage;

  const SplashScreen2({
    super.key,
    this.initialPage = 0,
  });

  @override
  State<SplashScreen2> createState() => _SplashScreen2State();
}

class _SplashScreen2State extends State<SplashScreen2> {
  static const List<_OnboardingSlideData> _slides = [
    _OnboardingSlideData(
      imagePath: 'assets/images/ilustrasi_1.png',
      title: 'Perjalanan Terapi Terukur',
      description:
          'Pantau setiap sesi hemodialisis Anda secara digital melalui visualisasi data yang akurat dan mudah dipahami.',
    ),
    _OnboardingSlideData(
      imagePath: 'assets/images/ilustrasi_2.png',
      title: 'Analisis Kesehatan Cerdas',
      description:
          'Dapatkan rekomendasi manajemen cairan dan tren kesehatan berdasarkan data terapi Anda secara praktis.',
    ),
  ];

  late final PageController _pageController;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(0, _slides.length - 1);
    _pageController = PageController(initialPage: _currentPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handlePrimaryAction() {
    if (_currentPage < _slides.length - 1) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              Expanded(
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    dragDevices: const {
                      PointerDeviceKind.touch,
                      PointerDeviceKind.mouse,
                      PointerDeviceKind.trackpad,
                    },
                  ),
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      final slide = _slides[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          children: [
                            const Spacer(),
                            Image.asset(
                              slide.imagePath,
                              height: 270,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 44),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0D1B34),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              slide.description,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.6,
                                color: Color(0xFF333333),
                              ),
                            ),
                            const Spacer(),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final active = index == _currentPage;
                  return Padding(
                    padding: EdgeInsets.only(
                      right: index == _slides.length - 1 ? 0 : 8,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: active ? 26 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active
                            ? const Color(0xFF0077FF)
                            : const Color(0xFFDCE6F5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _handlePrimaryAction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0077FF),
                      foregroundColor: const Color(0xFFFFFFFF),
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      isLastPage ? 'Mulai' : 'Lanjut',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

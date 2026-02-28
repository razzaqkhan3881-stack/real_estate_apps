import 'package:flutter/material.dart';
import 'package:real_estate_apps/core/widgets/my_elevatedbutton.dart';
import 'package:real_estate_apps/features/auth/presentation/screens/home_hub_screens/onboardingcontent.dart';
import 'package:real_estate_apps/features/auth/presentation/screens/home_hub_screens/onboardingpage.dart';
import 'package:real_estate_apps/features/auth/presentation/screens/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  final List<OnboardingContent> _pages = [
    OnboardingContent(
      title: "AI-Powered Discovery",
      description:
          "Find your dream home with intelligent recommendations based on your preferences.",
      image: "assets/images/onboarding1.png",
    ),
    OnboardingContent(
      title: "Virtual AR Tours",
      description:
          "Experience properties from anywhere in the world with high-fidelity 3D and AR tours.",
      image: "assets/images/onboarding2.png",
    ),
    OnboardingContent(
      title: "Smart Contracts",
      description:
          "Secure your future with blockchain-backed digital signatures and instant invoicing.",
      image: "assets/images/onboarding3.png",
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _pages.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) =>
                OnboardingPage(content: _pages[index]),
          ),
          Positioned(
            bottom: 50,
            left: 30,
            right: 30,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _pages.length,
                    (index) => _buildIndicator(index == _currentIndex),
                  ),
                ),
                const SizedBox(height: 20),
                MyElevatedButton(
                  text: _currentIndex == _pages.length - 1
                      ? 'Get Started'
                      : 'Next',
                  backgroundColor: const Color(0xFF2563EB),
                  borderRadius: 12,
                  height: 50,
                  fontWeight: FontWeight.bold,
                  width: double.infinity,
                  onTap: () {
                    if (_currentIndex == _pages.length - 1) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicator(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(right: 8),
      height: 8,
      width: 40,
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF2563EB) : const Color(0xFFCBD5E1),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:homestay/utils/constants.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildPage(
        title: 'Discover Homestays',
        desc: 'Find authentic stays across Bhutan with verified hosts.',
        icon: Icons.home,
      ),
      _buildPage(
        title: 'Easy Booking',
        desc: 'Request bookings and chat with hosts seamlessly.',
        icon: Icons.event_available,
      ),
      _buildPage(
        title: 'Host with Confidence',
        desc: 'List your homestay and manage bookings in one place.',
        icon: Icons.verified_user,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                children: pages,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
                    child: const Text('Skip'),
                  ),
                  Row(
                    children: List.generate(
                      pages.length,
                      (i) => Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _index ? AppColors.primary : Colors.grey[300],
                        ),
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (_index < pages.length - 1) {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        Navigator.pushReplacementNamed(context, AppRoutes.login);
                      }
                    },
                    child: Text(_index == pages.length - 1 ? 'Get Started' : 'Next'),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPage({required String title, required String desc, required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 120, color: AppColors.primary),
          const SizedBox(height: 24),
          Text(title, style: AppTextStyles.heading1, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(desc, style: AppTextStyles.body1, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}



import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:freshclean/screens/login_screen.dart';
import 'package:lottie/lottie.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  bool lastPage = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        child: Stack(
          children: [
            /// PAGEVIEW
            PageView(
              controller: _controller,
              onPageChanged: (index) {
                setState(() {
                  lastPage = index == 2;
                });
              },
              children: const [
                OnboardPage(
                  animation: "assets/animations/pickup.json",
                  title: "Easy Pickup",
                  subtitle: "Schedule laundry pickup anytime from your phone.",
                ),

                OnboardPage(
                  animation: "assets/animations/tracking.json",
                  title: "Track in Real-Time",
                  subtitle: "Monitor your laundry progress live.",
                ),

                OnboardPage(
                  animation: "assets/animations/delivery.json",
                  title: "Fast Delivery",
                  subtitle: "Fresh clothes delivered straight to your door.",
                ),
              ],
            ),

            /// BOTTOM CONTROLS
            Positioned(
              bottom: 60,
              left: 30,
              right: 30,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      _controller.jumpToPage(2);
                    },
                    child: const Text(
                      "Skip",
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                  ),

                  SmoothPageIndicator(
                    controller: _controller,
                    count: 3,
                    effect: const ExpandingDotsEffect(
                      activeDotColor: Colors.black,
                      dotColor: Color.fromARGB(137, 60, 59, 59),
                      dotHeight: 8,
                      dotWidth: 8,
                      expansionFactor: 3,
                    ),
                  ),

                  lastPage
                      ? GestureDetector(
                          onTap: () {
                            // navigate to login
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            "Start",
                            style: TextStyle(color: Colors.black, fontSize: 16),
                          ),
                        )
                      : GestureDetector(
                          onTap: () {
                            _controller.nextPage(
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.ease,
                            );
                          },
                          child: const Text(
                            "Next",
                            style: TextStyle(color: Colors.black, fontSize: 16),
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardPage extends StatelessWidget {
  final String animation;
  final String title;
  final String subtitle;

  const OnboardPage({
    super.key,
    required this.animation,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            /// LOTTIE ANIMATION
            Lottie.asset(
              animation,
              height: 300,
              repeat: true,
              animate: true,
              errorBuilder: (context, error, stackTrace) {
                return Text("Error loading animation");
              },
            ),

            const SizedBox(height: 40),

            /// GLASS CARD
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

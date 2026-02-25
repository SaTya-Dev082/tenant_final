import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:tenant_new/app/modules/onboarding/views/first_screen.dart';
import 'package:tenant_new/app/modules/onboarding/views/second_screen.dart';
import 'package:tenant_new/app/modules/onboarding/views/third_screen.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController pageController = PageController();
  int currentPage = 0;
  bool isLastPage = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        child: PageView(
          onPageChanged: (index) {
            setState(() {
              isLastPage = index == 2;
            });
          },
          controller: pageController,
          children: const [
            OnboardingScreenOne(),
            OnboardingScreenTwo(),
            OnboardingScreenThree(),
          ],
        ),
      ),

      bottomSheet: isLastPage
          ? SizedBox()
          : Container(
              height: 82,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              // decoration: BoxDecoration(color: kColorPrimary),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () {
                      pageController.jumpToPage(2);
                    },
                    child: Text("Skip", style: TextStyle(fontSize: 20)),
                  ),
                  Center(
                    child: SmoothPageIndicator(
                      controller: pageController,
                      count: 2 + 1,
                      effect: WormEffect(
                        activeDotColor: Colors.blue,
                        dotColor: Colors.grey,
                        spacing: 5,
                        dotHeight: 8,
                        dotWidth: 8,
                      ),
                      onDotClicked: (index) => pageController.animateToPage(
                        index,
                        duration: Duration(milliseconds: 400),
                        curve: Curves.easeIn,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      pageController.nextPage(
                        duration: Duration(milliseconds: 400),
                        curve: Curves.easeIn,
                      );
                    },
                    child: Text(
                      "Next",
                      style: TextStyle(fontSize: 20, color: Colors.green),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

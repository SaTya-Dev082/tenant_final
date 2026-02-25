import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:tenant_new/app/modules/profile/views/profile_view.dart';
import 'package:tenant_new/app/modules/room/views/room_view.dart';
import 'package:tenant_new/app/modules/tenant/views/tenant_view.dart';

import '../../home/views/home_view.dart';
import '../controllers/main_page_controller.dart';

class MainPageView extends StatelessWidget {
  MainPageView({super.key});

  final PageController pageController = PageController();
  final MainPageController controller = Get.put(MainPageController());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MainPageController>(
      builder: (c) => Scaffold(
        body: PageView(
          controller: pageController,
          onPageChanged: (index) => c.changeBottomIndex(index: index),
          children: [HomeView(), RoomView(), TenantView(), ProfileScreen()],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: c.currentIndex,
          selectedItemColor: Colors.orange,
          onTap: (index) {
            c.changeBottomIndex(index: index);
            pageController.jumpToPage(index);
          },
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.room_preferences_outlined),
              activeIcon: Icon(Icons.room_preferences),
              label: "Room",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              activeIcon: Icon(Icons.people_alt),
              label: "Tenant",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              activeIcon: Icon(Icons.account_circle_rounded),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }
}

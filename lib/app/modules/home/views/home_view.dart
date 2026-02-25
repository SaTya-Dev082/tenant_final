import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:tenant_new/app/modules/owner/controllers/owner_controller.dart';
import 'package:tenant_new/app/modules/payment/views/create_payment_view.dart';
import 'package:tenant_new/app/modules/profile/views/profile_view.dart';
import 'package:tenant_new/app/modules/room/controllers/room_controller.dart';
import 'package:tenant_new/app/modules/room/views/create_property_view.dart';
import 'package:tenant_new/app/modules/room/views/room_available_view.dart';
import 'package:tenant_new/app/modules/room/views/room_detail_view.dart';

import '../../../data/provider/api_provider.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final OwnerController ownerController = Get.put(OwnerController());
  final PageController pageController = PageController();
  final RoomController roomController = Get.put(RoomController());

  // Banner Items
  final List<Map<String, String>> banners = [
    {
      "url":
          "https://i.pinimg.com/736x/2e/47/4d/2e474d3fafeb9382a0371fa71ad06d3f.jpg",
      "title":
          "Experience speed, style, and innovation with iPhone’s sleek design and smooth performance.",
      "subtitle": "Up to 50% off",
    },
    {
      "url":
          "https://i.pinimg.com/1200x/0c/51/27/0c5127538906bb8a974adf3f804f21b3.jpg",
      "title":
          "Lightweight and comfortable jersey, perfect for sports and everyday wear.",
      "subtitle": "Trending now",
    },
    {
      "url":
          "https://i.pinimg.com/736x/6a/dd/c6/6addc6468b14a8183ad0715cfaa2940d.jpg",
      "title":
          "Mac delivers powerful performance, a stunning display, and a sleek design for everyday work.",
      "subtitle": "Trending now",
    },
    {
      "url":
          "https://i.pinimg.com/1200x/5b/ac/6b/5bac6b1c6662f18830470614ff19c809.jpg",
      "title":
          "Comfortable and durable jacket, ideal for daily wear and cool weather.",
      "subtitle": "Trending now",
    },
    {
      "url":
          "https://i.pinimg.com/736x/15/7e/ee/157eee79bb69a668aa12b87ed978f559.jpg",
      "title": "Comfortable and durable shoes designed for everyday wear.",
      "subtitle": "Trending now",
    },
  ];
  int currentPage = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    startAutoSlide();
    roomController.getRoomsByStatus("available");
  }

  void startAutoSlide() {
    timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (currentPage < banners.length - 1) {
        currentPage++;

        pageController.animateToPage(
          currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      } else {
        // last page → jump to first WITHOUT animation
        currentPage = 0;
        pageController.jumpToPage(0);
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            spacing: 5,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () {
                      Get.to(ProfileScreen());
                    },
                    child: Obx(() {
                      final owner = ownerController.currentUser.value;
                      final avatarPath = (owner.avatar ?? "").trim();
                      final avatarUrl = avatarPath.isEmpty
                          ? null
                          : "$imagePath$avatarPath";

                      return Row(
                        spacing: 15,
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundImage: avatarUrl != null
                                ? NetworkImage(avatarUrl)
                                : null,
                            child: avatarUrl == null
                                ? const Icon(Icons.person)
                                : null,
                          ),
                          Text(
                            "Welcome, ${owner.name}",
                            style: TextStyle(fontSize: 20),
                          ),
                        ],
                      );
                    }),
                  ),

                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.notifications_active_outlined),
                  ),
                ],
              ),

              /// Banner
              Stack(
                children: [
                  SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: PageView.builder(
                      itemCount: banners.length,
                      controller: pageController,
                      onPageChanged: (index) {
                        setState(() {
                          currentPage = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        final banner = banners[index];
                        return buildBanner(
                          url: banner["url"]!,
                          title: banner["title"]!,
                          subtitle: banner["subtitle"]!,
                        );
                      },
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 125,
                    child: SmoothPageIndicator(
                      controller: pageController,
                      count: banners.length,
                      effect: WormEffect(
                        activeDotColor: Colors.orange,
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
                ],
              ),

              /// Feature
              SizedBox(
                height: 105,
                width: double.infinity,
                child: buildBlockFeature(),
              ),

              buildSlide(),

              /// Available Room
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 30,
                    width: 100,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: const Text(
                        "Available",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                  ),

                  TextButton(
                    onPressed: () {
                      Get.to(RoomAvailableView());
                    },
                    child: Text(
                      "See all",
                      style: TextStyle(fontSize: 16, color: Color(0xFF111827)),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 220, child: buildRoomByStatus()),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildBanner({
    required String url,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2FF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  width: 200,
                  height: 150,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(subtitle, style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Image.network(
                  url,
                  width: 160,
                  height: 160,
                  fit: BoxFit.fill,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSlide() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2FF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Image.asset(
                  "assets/images/slider.png",
                  width: 160,
                  height: 160,
                  fit: BoxFit.fill,
                ),
              ),
              SizedBox(
                width: 200,
                height: 150,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Room Rent",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "This property isn’t taking reservations on our site right now. But don’t worry, you can find tons of other nearby properties right here.",
                      style: TextStyle(color: Colors.grey),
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
  // Block feature (Make payment, Payment history, Maintenance request, My lease)

  List features = [
    {
      "icon": Icons.payments_outlined,
      "text": "Make Payment",
      "onTap": () {
        Get.to(() => CreateRoomProperties());
      },
    },
    {
      "icon": Icons.payments_rounded,
      "text": "Payment",
      "onTap": () {
        Get.to(() => CreatePaymentView());
      },
    },
  ];
  Widget buildBlockFeature() {
    return GridView.builder(
      itemCount: features.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8.2,
        crossAxisSpacing: 8.2,
        childAspectRatio: 5 / 2.8,
      ),
      itemBuilder: (context, index) {
        final feature = features[index];
        return InkWell(
          onTap: () {
            feature["onTap"]();
            print(feature["text"]);
          },
          child: Card(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 5,
              children: [
                Icon(feature["icon"], color: Colors.orange, size: 30),
                Text(
                  feature["text"],
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Get room by status(available)
  Widget buildRoomByStatus() {
    return Obx(() {
      final list = roomController.availableRooms;

      if (list.isEmpty) {
        return const Center(child: Text("No available rooms"));
      }

      return ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: 5,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final room = list[index];

          final photoPath = (room.photos != null && room.photos!.isNotEmpty)
              ? (room.photos!.first.photosPath ?? "")
              : "";

          final hasImage = photoPath.trim().isNotEmpty;
          final imageUrl = hasImage ? "$imagePath$photoPath" : "";

          return SizedBox(
            width: 260,
            child: InkWell(
              onTap: () => Get.to(() => RoomDetailView(room: room)),
              child: Card(
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // image
                    SizedBox(
                      height: 140,
                      width: double.infinity,
                      child: hasImage
                          ? CachedNetworkImage(
                              imageUrl: imageUrl,
                              fit: BoxFit.cover,
                              placeholder: (c, _) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              errorWidget: (c, _, __) => Container(
                                color: Colors.grey.shade300,
                                child: const Icon(Icons.broken_image),
                              ),
                            )
                          : Container(
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: Icon(Icons.image_not_supported),
                              ),
                            ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                room.roomNumber ?? "",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                "\$${room.price ?? 0}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            room.description ?? "",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    });
  }

  Widget buildSlider() {
    return SizedBox(
      height: 170,
      width: double.infinity,
      child: Card(
        child: Stack(
          children: [
            CachedNetworkImage(
              imageUrl:
                  "https://i.pinimg.com/736x/b6/fc/5e/b6fc5e65b5d4c4e43049b1494fcc6e6b.jpg",
              height: 170,
              width: double.infinity,
            ),
            Positioned(
              bottom: 5,
              left: 7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    "",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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

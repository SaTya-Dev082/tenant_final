import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tenant_new/app/modules/room/controllers/room_controller.dart';
import 'package:tenant_new/app/modules/room/views/room_detail_view.dart';

import '../../../data/provider/api_provider.dart';

class RoomAvailableView extends StatefulWidget {
  const RoomAvailableView({super.key});

  @override
  State<RoomAvailableView> createState() => _RoomAvailableViewState();
}

class _RoomAvailableViewState extends State<RoomAvailableView> {
  final RoomController roomController = Get.put(RoomController());
  @override
  void initState() {
    super.initState();
    // roomController.getRoomsByStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Room Available"),
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: Icon(Icons.arrow_back_outlined),
        ),
      ),
      body: Obx(() {
        final list = roomController.availableRooms;

        if (list.isEmpty) {
          return const Center(child: Text("No available rooms"));
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: roomController.availableRooms.length,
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
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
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
          },
        );
      }),
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tenant_new/app/data/provider/api_provider.dart';
import 'package:tenant_new/app/modules/room/views/create_room_view.dart';
import 'package:tenant_new/app/modules/room/views/room_detail_view.dart';

import '../controllers/room_controller.dart';

class RoomView extends GetView<RoomController> {
  RoomView({super.key});
  final RoomController roomController = Get.put(RoomController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rooms'), centerTitle: true),
      body: RefreshIndicator(
        onRefresh: () async {
          return await roomController.getRooms();
        },
        child: Obx(() {
          if (controller.rooms.isEmpty) {
            return const Center(child: Text("No rooms"));
          }

          return ListView.builder(
            itemCount: controller.rooms.length,
            itemBuilder: (context, index) {
              final room = controller.rooms[index];
              final st = statusStyle(room.status);

              // ✅ get first photo url safely
              final photoPath = (room.photos != null && room.photos!.isNotEmpty)
                  ? room.photos!.first.photosPath
                  : "";

              final imageUrl = (photoPath != null && photoPath.isNotEmpty)
                  ? "$imagePath$photoPath"
                  : "No image";

              return SizedBox(
                height: 200,
                width: double.infinity,
                child: InkWell(
                  onTap: () {
                    Get.to(RoomDetailView(room: room));
                  },
                  child: Card(
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            CachedNetworkImage(
                              imageUrl: imageUrl,
                              height: 130,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              placeholder: (c, _) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              errorWidget: (c, _, __) =>
                                  Container(color: Colors.grey.shade300),
                            ),

                            // ✅ Status badge top-right
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: st.color.withOpacity(0.92),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      st.icon,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      st.label,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    room.roomNumber ?? "",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 18,
                                    ),
                                  ),
                                  Text(
                                    "\$${room.price ?? 0}",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 18,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                room.description ?? "",
                                maxLines: 1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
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
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(() => CreateRoomView());
        },
        tooltip: "Add new room",
        child: CircleAvatar(child: Icon(Icons.add)),
      ),
    );
  }
}

class _RoomStatusStyle {
  final Color color;
  final IconData icon;
  final String label;

  const _RoomStatusStyle(this.color, this.icon, this.label);
}

_RoomStatusStyle statusStyle(String? status) {
  final s = (status ?? '').toLowerCase().trim();

  switch (s) {
    case 'available':
      return const _RoomStatusStyle(
        Colors.green,
        Icons.check_circle,
        'Available',
      );
    case 'occupied':
      return const _RoomStatusStyle(
        Colors.orange,
        Icons.home_rounded,
        'Occupied',
      );
    case 'maintenance':
      return const _RoomStatusStyle(
        Colors.red,
        Icons.build_circle,
        'Maintenance',
      );
    default:
      return const _RoomStatusStyle(Colors.grey, Icons.help, 'Unknown');
  }
}

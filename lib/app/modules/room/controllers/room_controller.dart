import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:tenant_new/app/data/provider/storage_provider.dart';

import '../../../data/model/room_model.dart';
import '../../../data/provider/api_provider.dart';

class RoomController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    getRooms();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  List<File> selectedImages = [];

  final ImagePicker _picker = ImagePicker();

  Future<void> pickImages() async {
    final List<XFile>? images = await _picker.pickMultiImage();

    if (images != null) {
      selectedImages = images.map((e) => File(e.path)).toList();
    }
    update();
  }

  final RxList<Room> rooms = <Room>[].obs;

  Future<void> getRooms() async {
    try {
      final token = StorageProvider.token;

      final response = await http.get(
        Uri.parse(baseUrlRoom),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        final raw = jsonData["data"];

        // ✅ handle both List and single Map
        if (raw is List) {
          final list = raw.map((e) => Room.fromJson(e)).toList();
          rooms.assignAll(list);
        } else if (raw is Map<String, dynamic>) {
          rooms.assignAll([Room.fromJson(raw)]);
        } else {
          rooms.clear();
        }
      } else {
        rooms.clear();
        debugPrint("getRooms failed: ${response.statusCode} ${response.body}");
      }
    } catch (e) {
      rooms.clear();
      debugPrint("getRooms error: $e");
    }
  }

  final RxList<Room> availableRooms = <Room>[].obs;
  Future<void> getRoomsByStatus(String status) async {
    try {
      final token = StorageProvider.token;

      // ✅ Option A: backend expects query ?status=available
      final uri = Uri.parse(
        "$baseUrlRoom/by-status",
      ).replace(queryParameters: {"status": status});

      // ❗ Option B (បើ backend ជា path): Uri.parse("$baseUrlRoom/by-status/$status");

      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final raw = jsonData["data"];

        if (raw is List) {
          availableRooms.assignAll(raw.map((e) => Room.fromJson(e)).toList());
        } else if (raw is Map<String, dynamic>) {
          availableRooms.assignAll([Room.fromJson(raw)]);
        } else {
          availableRooms.clear();
        }
      } else {
        availableRooms.clear();
        debugPrint(
          "getRoomsByStatus failed: ${response.statusCode} ${response.body}",
        );
      }
    } catch (e) {
      availableRooms.clear();
      debugPrint("getRoomsByStatus error: $e");
    }
  }

  Future<void> createRoom({
    required String roomNumber,
    required String status,
    required String description,
    required String price,
    required List<File> photos,
  }) async {
    try {
      var uri = Uri.parse(baseUrlRoom);
      final token = StorageProvider.token;

      var request = http.MultipartRequest("POST", uri);

      request.headers.addAll({
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      });

      request.fields['room_number'] = roomNumber;
      request.fields['status'] = status;
      request.fields['price'] = price;
      request.fields['description'] = description;

      for (var photo in photos) {
        request.files.add(
          await http.MultipartFile.fromPath('photos[]', photo.path),
        );
      }

      final response = await http.Response.fromStream(await request.send());
      final data = jsonDecode(response.body);

      print(response.body);

      if (response.statusCode == 201) {
        getRooms();
        Get.back();
        Get.snackbar("Success", "Room created successfully!");
      } else {
        Get.snackbar("Error", data['message'] ?? "Failed");
      }
    } catch (e) {
      print(e.toString());
      Get.snackbar("Error", e.toString());
    }
  }

  /// Create room properties
  Future<bool> createProperty({
    required int roomId,
    required double roomRent,
    required double water,
    required double electricity,
    required double trash,
    required double parking,
  }) async {
    try {
      final token = StorageProvider.token;

      final body = <String, String>{
        "room_rent": roomRent.toString(),
        "water": water.toString(),
        "electricity": electricity.toString(),
        "trash": trash.toString(),
        "parking": parking.toString(),
      };

      final response = await http.post(
        Uri.parse("$baseUrlProperty/$roomId"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: body, // ✅ string map
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        Get.back();
        Get.snackbar(
          "Success",
          "Create property successfully",
          backgroundColor: const Color(0xFF4BB543),
          colorText: Colors.white,
        );
        return true;
      } else {
        Get.snackbar("Error", data['message']?.toString() ?? "Create failed");
        return false;
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
      return false;
    }
  }
}

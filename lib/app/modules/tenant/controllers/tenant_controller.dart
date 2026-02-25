import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:tenant_new/app/data/model/tenant_model.dart';
import 'package:tenant_new/app/data/provider/storage_provider.dart';

import '../../../data/provider/api_provider.dart';

class TenantController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    getTenants();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  Future<void> createTenant({
    required String roomId,
    required String name,
    required String phoneNumber,
    required String email,
    required String startDate,
    required String endDate,
    File? imageFile,
  }) async {
    try {
      var uri = Uri.parse(baseUrlTenant);
      final token = StorageProvider.token;

      var request = http.MultipartRequest("POST", uri);
      request.headers.addAll({
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      });

      // Send normal fields
      request.fields['room_id'] = roomId.toString();
      request.fields['name'] = name;
      request.fields['email'] = email;
      request.fields['phone_number'] = phoneNumber;
      request.fields['start_date'] = startDate;
      request.fields['end_date'] = endDate;
      // Send image (if exists)
      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'image_path', // must match Laravel request name
            imageFile.path,
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        Get.back();
        Get.snackbar("Success", "Tenant created successfully!");
      } else {
        Get.snackbar("Error", data['message'] ?? "Failed to create tenant");
      }
    } catch (e) {
      print(e.toString());
      Get.snackbar("Error", e.toString());
    }
  }

  final RxList<TenantModel> tenants = <TenantModel>[].obs;

  Future<void> getTenants() async {
    try {
      final token = StorageProvider.token;

      final response = await http.get(
        Uri.parse(baseUrlTenant),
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
          final list = raw.map((e) => TenantModel.fromJson(e)).toList();
          tenants.assignAll(list);
        } else if (raw is Map<String, dynamic>) {
          tenants.assignAll([TenantModel.fromJson(raw)]);
        } else {
          tenants.clear();
        }
      } else {
        tenants.clear();
        debugPrint("getRooms failed: ${response.statusCode} ${response.body}");
      }
    } catch (e) {
      tenants.clear();
      debugPrint("getRooms error: $e");
    }
  }
}

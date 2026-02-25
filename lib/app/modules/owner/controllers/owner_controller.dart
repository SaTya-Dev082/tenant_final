import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:tenant_new/app/modules/main_page/views/main_page_view.dart';

import '../../../data/model/owner_model.dart';
import '../../../data/provider/api_provider.dart';
import '../../../data/provider/storage_provider.dart';

class OwnerController extends GetxController {
  //TODO: Implement OwnerController
  @override
  void onInit() {
    super.onInit();
    getProfile();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  bool isLoading = false;
  var ownerList = <OwnerModel>[];

  final Rx<OwnerModel> currentUser = OwnerModel.empty().obs;

  Future<void> getProfile() async {
    try {
      final token = StorageProvider
          .token; // បើ token load async ត្រូវ await StorageProvider.getToken()
      debugPrint("TOKEN => $token");

      if (token == null || token.toString().trim().isEmpty) {
        debugPrint("No token. Skip getProfile()");
        return;
      }

      final url = Uri.parse("$baseUrlOwner/profile");
      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final userJson = jsonDecode(response.body);

        final userMap = userJson["user"] ?? userJson["data"] ?? userJson;
        currentUser.value = OwnerModel.fromJson(
          Map<String, dynamic>.from(userMap),
        );
      } else {
        // ✅ show server message if exist
        String msg = "Request failed (${response.statusCode})";
        try {
          final err = jsonDecode(response.body);
          msg = err["message"] ?? msg;
        } catch (_) {}
        Get.snackbar("Error", msg);
      }
    } catch (e) {
      debugPrint("getProfile error => $e");
      Get.snackbar("Error", e.toString());
    }
  }

  // Update user profile
  Future<void> updateProfile({
    required String name,
    required String email,
    File? avatar,
  }) async {
    try {
      // Get the token from storage
      final token = await StorageProvider.token;

      final url = "$baseUrlOwner/profile"; // Backend API URL

      // Create a multipart request to send data
      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers['Authorization'] = 'Bearer $token';

      // Add fields (name and email) to the request
      request.fields['name'] = name;
      request.fields['email'] = email;

      // If there's an avatar, add it to the request
      if (avatar != null) {
        request.files.add(
          await http.MultipartFile.fromPath('avatar', avatar.path),
        );
      }

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final data = jsonDecode(response.body);

      // Handle the response based on status code
      if (response.statusCode == 200) {
        // Successfully updated
        Get.back();
        Get.snackbar(
          "Success",
          "Profile updated successfully",
          backgroundColor: const Color(0xFF4BB543),
          colorText: Colors.white,
        );
        getProfile();
      } else {
        // Handle failure
        Get.snackbar("Error", data['message'] ?? "Profile update failed");
      }
    } catch (e) {
      // Handle errors
      Get.snackbar("Error", e.toString());
    }
  }
}

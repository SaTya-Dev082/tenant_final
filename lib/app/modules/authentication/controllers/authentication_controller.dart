import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:tenant_new/app/modules/authentication/views/sign_in_view.dart';

import '../../../data/provider/api_provider.dart';
import '../../../data/provider/storage_provider.dart';

class AuthenticationController extends GetxController {
  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  final RxBool isLoading = false.obs;

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    File? avatar,
  }) async {
    try {
      isLoading.value = true;

      final request = http.MultipartRequest(
        'POST',
        Uri.parse("$baseUrlOwner/register"),
      );

      request.headers.addAll({'Accept': 'application/json'});

      request.fields.addAll({
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'password_confirmation': passwordConfirmation,
      });

      if (avatar != null) {
        request.files.add(
          await http.MultipartFile.fromPath('avatar', avatar.path),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        await StorageProvider.saveToken(data["token"]);
        Get.snackbar(
          "Success",
          "Registration successful",
          backgroundColor: const Color(0xFF4BB543),
          colorText: Colors.white,
        );
        return true;
      }

      // Laravel validation errors (422)
      if (response.statusCode == 422 && data is Map && data["errors"] is Map) {
        final errors = data["errors"] as Map;
        final firstKey = errors.keys.first;
        final firstMsg = (errors[firstKey] as List).first.toString();
        Get.snackbar("Error", firstMsg);
        return false;
      }

      Get.snackbar("Error", data['message']?.toString() ?? 'Register failed');
      return false;
    } catch (e) {
      Get.snackbar("Error", e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrlOwner/login"),
        headers: {'Accept': 'application/json'},
        body: {'email': email, 'password': password},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        await StorageProvider.saveToken(data['token']);
        Get.snackbar(
          "Success",
          "User logged in successfully",
          backgroundColor: const Color(0xFF4BB543),
          colorText: Colors.white,
        );
        return true;
      } else {
        Get.snackbar("Error", data['message'] ?? "Login failed");
        return false;
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
      return false;
    }
  }

  Future<void> logoutCurrent() async {
    final token = StorageProvider.token;

    final response = await http.post(
      Uri.parse("$baseUrlOwner/logout/current"),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      await StorageProvider.clearToken();
      Get.offAll(SignInView());
    }
  }

  Future<void> logoutAll() async {
    final token = StorageProvider.token;

    final response = await http.post(
      Uri.parse("$baseUrlOwner/logout/all"),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      await StorageProvider.clearToken();
    }
  }
}

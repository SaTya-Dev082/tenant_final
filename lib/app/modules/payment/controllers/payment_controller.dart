import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:tenant_new/app/data/model/payment_model.dart';

import '../../../data/provider/api_provider.dart';
import '../../../data/provider/storage_provider.dart';

class PaymentController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    // getPayments();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  Future<bool> createPayment({
    required String tenantId,
    required String monthId,
    required String yearId,
  }) async {
    try {
      var url = Uri.parse(baseUrlPayment);
      final token = StorageProvider.token;
      final response = await http.post(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: {'tenant_id': tenantId, 'month_id': monthId, 'year_id': yearId},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        Get.back();
        Get.snackbar(
          "Success",
          "Create payment successfully",
          backgroundColor: const Color(0xFF4BB543),
          colorText: Colors.white,
        );
        return true;
      } else {
        Get.snackbar("Error", data['message'] ?? "create failed");
        return false;
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
      return false;
    }
  }

  final RxList<PaymentModel> payments = <PaymentModel>[].obs;

  Future<void> getPayments() async {
    try {
      final token = StorageProvider.token;

      final response = await http.get(
        Uri.parse(baseUrlPayment),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        final raw = jsonData["data"];
        print(raw);

        // ✅ handle both List and single Map
        if (raw is List) {
          final list = raw.map((e) => PaymentModel.fromJson(e)).toList();
          payments.assignAll(list);
        } else if (raw is Map<String, dynamic>) {
          payments.assignAll([PaymentModel.fromJson(raw)]);
        } else {
          payments.clear();
        }
      } else {
        payments.clear();
        debugPrint(
          "get payment failed: ${response.statusCode} ${response.body}",
        );
      }
    } catch (e) {
      payments.clear();
      debugPrint("get payment error: $e");
    }
  }

  Future<void> getPaymentsByTenant({required String tenantId}) async {
    try {
      final token = StorageProvider.token;

      final response = await http.get(
        Uri.parse("$baseUrlPayment/tenant/$tenantId"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final raw = jsonData["data"];

        if (raw is List) {
          payments.assignAll(raw.map((e) => PaymentModel.fromJson(e)).toList());
        } else if (raw is Map<String, dynamic>) {
          payments.assignAll([PaymentModel.fromJson(raw)]);
        } else {
          payments.clear();
        }
      } else {
        payments.clear();
      }
    } catch (e) {
      payments.clear();
    }
  }

  RxList<Map<String, dynamic>> paymentDetails = <Map<String, dynamic>>[].obs;

  /// Payment detail error message (for PaymentDetailView)
  final RxnString detailError = RxnString();
  final Rxn<Map<String, dynamic>> paymentDetail = Rxn<Map<String, dynamic>>();
  Future<void> getPropertyByPayment(int paymentId) async {
    try {
      final token = StorageProvider.token;
      final url = "$baseUrlPayment/$paymentId";

      final res = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (res.statusCode != 200) {
        paymentDetails.clear();
        paymentDetail.value = null;
        detailError.value =
            "Payment detail failed: ${res.statusCode} ${res.body}";
        return null;
      }

      final decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic>) {
        paymentDetails.clear();
        paymentDetail.value = null;
        detailError.value = "Invalid response format: ${res.body}";
      }

      final data = decoded["data"];
      print(data);
    } catch (e) {
      paymentDetails.clear();
      paymentDetail.value = null;
      detailError.value = e.toString();
    }
  }
}

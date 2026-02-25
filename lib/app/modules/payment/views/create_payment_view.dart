import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../data/provider/api_provider.dart';
import '../../../data/provider/storage_provider.dart';
import '../controllers/payment_controller.dart';

class TenantOption {
  final int id;
  final String name;

  TenantOption({required this.id, required this.name});

  factory TenantOption.fromJson(Map<String, dynamic> json) {
    return TenantOption(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: (json['name'] ?? '').toString(),
    );
  }
}

class CreatePaymentView extends StatefulWidget {
  const CreatePaymentView({super.key});

  @override
  State<CreatePaymentView> createState() => _CreatePaymentViewState();
}

class _CreatePaymentViewState extends State<CreatePaymentView> {
  final _formKey = GlobalKey<FormState>();
  final PaymentController paymentController = Get.put(PaymentController());

  int? selectedTenantId;
  int? selectedMonthId;
  int? selectedYearId;

  List<TenantOption> tenants = [];
  List<Map<String, dynamic>> months = [];
  List<Map<String, dynamic>> years = [];

  bool loadingTenants = true;
  bool loadingMonths = true;
  bool loadingYears = true;

  @override
  void initState() {
    super.initState();
    _initLoad();
  }

  Future<void> _initLoad() async {
    await Future.wait([_loadTenants(), _loadMonths(), _loadYears()]);
  }

  List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map && decoded['data'] is List) return decoded['data'];
    return [];
  }

  // ---------------- Tenants ----------------

  Future<List<TenantOption>> _getTenants() async {
    final token = StorageProvider.token;
    final res = await http.get(
      Uri.parse("$urlLink/tenants"),
      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );

    if (res.statusCode != 200) {
      throw Exception("Get tenants failed: ${res.statusCode} ${res.body}");
    }

    final decoded = jsonDecode(res.body);
    final list = _extractList(decoded);

    return list.map((e) => TenantOption.fromJson(e)).toList();
  }

  Future<void> _loadTenants() async {
    try {
      setState(() => loadingTenants = true);

      final data = await _getTenants();
      if (!mounted) return;

      setState(() {
        tenants = data;
        selectedTenantId = tenants.isNotEmpty ? tenants.first.id : null;
        loadingTenants = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loadingTenants = false);
      Get.snackbar("Error", e.toString());
    }
  }

  // ---------------- Months ----------------

  Future<List<Map<String, dynamic>>> _getMonths() async {
    final res = await http.get(
      Uri.parse("$urlLink/months"),
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer ${StorageProvider.token}",
      },
    );

    if (res.statusCode != 200) {
      throw Exception("Get months failed: ${res.statusCode} ${res.body}");
    }

    final decoded = jsonDecode(res.body);
    final list = _extractList(decoded);

    return list
        .map((e) => {"id": e["id"], "name": e["name"].toString()})
        .toList();
  }

  Future<void> _loadMonths() async {
    try {
      setState(() => loadingMonths = true);

      final data = await _getMonths();
      if (!mounted) return;

      setState(() {
        months = data;
        selectedMonthId = months.isNotEmpty ? months.first["id"] as int : null;
        loadingMonths = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loadingMonths = false);
      Get.snackbar("Error", e.toString());
    }
  }

  // ---------------- Years ----------------

  Future<List<Map<String, dynamic>>> _getYears() async {
    final res = await http.get(
      Uri.parse("$urlLink/years"),
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer ${StorageProvider.token}",
      },
    );

    if (res.statusCode != 200) {
      throw Exception("Get years failed: ${res.statusCode} ${res.body}");
    }

    final decoded = jsonDecode(res.body);
    final list = _extractList(decoded);

    return list
        .map((e) => {"id": e["id"], "year": e["year"].toString()})
        .toList();
  }

  Future<void> _loadYears() async {
    try {
      setState(() => loadingYears = true);

      final data = await _getYears();
      if (!mounted) return;

      setState(() {
        years = data;
        selectedYearId = years.isNotEmpty ? years.first["id"] as int : null;
        loadingYears = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loadingYears = false);
      Get.snackbar("Error", e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = loadingTenants || loadingMonths || loadingYears;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Payment"),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_outlined),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),

                  // ✅ Tenant dropdown (shows name, sends id)
                  SizedBox(
                    height: 54,
                    child: DropdownButtonFormField<int>(
                      value: selectedTenantId,
                      isExpanded: true,
                      menuMaxHeight: 280,
                      decoration: const InputDecoration(
                        labelText: "Tenant",
                        prefixIcon: Icon(Icons.location_on_outlined),
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      items: tenants.map((t) {
                        return DropdownMenuItem<int>(
                          value: t.id,
                          child: Text(t.name),
                        );
                      }).toList(),
                      onChanged: isLoading
                          ? null
                          : (v) => setState(() => selectedTenantId = v),
                      validator: (v) =>
                          v == null ? "Please select tenant" : null,
                    ),
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 54,
                          child: DropdownButtonFormField<int>(
                            value: selectedMonthId,
                            isExpanded: true,
                            menuMaxHeight: 250,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                            items: months.map((m) {
                              return DropdownMenuItem<int>(
                                value: m["id"] as int,
                                child: Text(m["name"].toString()),
                              );
                            }).toList(),
                            onChanged: isLoading
                                ? null
                                : (v) => setState(() => selectedMonthId = v),
                            validator: (v) => v == null ? "Select month" : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 54,
                          child: DropdownButtonFormField<int>(
                            value: selectedYearId,
                            isExpanded: true,
                            menuMaxHeight: 250,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                            items: years.map((y) {
                              return DropdownMenuItem<int>(
                                value: y["id"] as int,
                                child: Text(y["year"].toString()),
                              );
                            }).toList(),
                            onChanged: isLoading
                                ? null
                                : (v) => setState(() => selectedYearId = v),
                            validator: (v) => v == null ? "Select year" : null,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: isLoading
                          ? null
                          : () async {
                              final ok =
                                  _formKey.currentState?.validate() ?? false;
                              if (!ok) return;

                              await paymentController.createPayment(
                                tenantId: selectedTenantId.toString(), // ✅ id
                                monthId: selectedMonthId.toString(),
                                yearId: selectedYearId.toString(),
                              );
                            },
                      child: isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              "Create Payment",
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

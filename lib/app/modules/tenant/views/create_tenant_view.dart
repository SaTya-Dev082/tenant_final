import 'dart:convert';
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:tenant_new/app/data/provider/storage_provider.dart';
import 'package:tenant_new/app/modules/home/controllers/home_controller.dart';
import 'package:tenant_new/app/modules/owner/controllers/owner_controller.dart';
import 'package:tenant_new/app/modules/tenant/controllers/tenant_controller.dart';

import '../../../data/provider/api_provider.dart';
import '../../authentication/views/input_field.dart';

class CreateTenant extends StatefulWidget {
  const CreateTenant({super.key});

  @override
  State<CreateTenant> createState() => _CreateTenantState();
}

class _CreateTenantState extends State<CreateTenant> {
  // store id + room_number
  final roomIdController = TextEditingController();
  final roomController = TextEditingController();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final HomeController homeController = Get.put(HomeController());
  final OwnerController ownerController = Get.put(OwnerController());
  final TenantController tenantController = Get.put(TenantController());

  List<Map<String, dynamic>> rooms = [];
  int? selectedIndexRoom;

  bool isLoadingRooms = false;
  String? roomError;

  int _asInt(dynamic v) => int.tryParse(v.toString()) ?? 0;

  Future<List<Map<String, dynamic>>> getRoom() async {
    final token = StorageProvider.token;

    final response = await http.get(
      Uri.parse(baseUrlRoom),
      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );

    if (response.statusCode != 200) {
      throw Exception("Get room fails: ${response.statusCode}");
    }

    final jsonData = jsonDecode(response.body);
    final List roomsData = (jsonData["data"] ?? []) as List;

    return roomsData.map<Map<String, dynamic>>((room) {
      return {"id": room["id"], "room_number": room["room_number"] ?? ""};
    }).toList();
  }

  void _setSelectedRoomById(int id) {
    if (rooms.isEmpty) return;

    final selectedRoom = rooms.firstWhere(
      (r) => _asInt(r["id"]) == id,
      orElse: () => rooms.first,
    );

    selectedIndexRoom = _asInt(selectedRoom["id"]);
    roomIdController.text = selectedIndexRoom.toString(); // ✅ id
    roomController.text = (selectedRoom["room_number"] ?? "")
        .toString(); // ✅ room_number
  }

  Future<void> loadingRoom() async {
    setState(() {
      isLoadingRooms = true;
      roomError = null;
    });

    try {
      final list = await getRoom();
      if (!mounted) return;

      setState(() {
        rooms = list;
        if (rooms.isNotEmpty) {
          _setSelectedRoomById(_asInt(rooms.first["id"]));
        } else {
          selectedIndexRoom = null;
          roomIdController.clear();
          roomController.clear();
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        roomError = e.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() {
        isLoadingRooms = false;
      });
    }
  }

  Future<void> _pickDate(TextEditingController controller) async {
    FocusScope.of(context).requestFocus(FocusNode());

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1960),
      lastDate: DateTime(2028),
    );

    if (picked == null) return; // ✅ Cancel safe

    controller.text = DateFormat("yyyy-MM-dd").format(picked);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadingRoom();
    });
  }

  @override
  void dispose() {
    roomIdController.dispose();
    roomController.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Row(
                    spacing: 75,
                    children: [
                      IconButton(
                        onPressed: () {
                          Get.back();
                        },
                        icon: Icon(Icons.arrow_back_outlined),
                      ),
                      Text(
                        'Create Tenant',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Avatar picker
                  GetBuilder<HomeController>(
                    builder: (controller) => Center(
                      child: SizedBox(
                        height: 120,
                        width: 120,
                        child: InkWell(
                          onTap: () =>
                              controller.pickImage(ImageSource.gallery),
                          child: Stack(
                            children: [
                              Container(
                                height: 120,
                                width: 120,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    // color: kColorPrimary,
                                    width: 2,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(60),
                                  child: controller.avatar != null
                                      ? Image.file(
                                          File(controller.avatar!.path),
                                          fit: BoxFit.cover,
                                        )
                                      : Image.network(
                                          "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
                                          fit: BoxFit.cover,
                                        ),
                                ),
                              ),
                              Positioned(
                                bottom: -10,
                                right: 42,
                                child: CircleAvatar(
                                  radius: 18,
                                  // backgroundColor: kColorPrimary,
                                  child: const Icon(
                                    Icons.camera_alt_outlined,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Select Room (with loading + error)
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          "Select Room",
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                      Expanded(
                        child: isLoadingRooms
                            ? const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: LinearProgressIndicator(),
                              )
                            : roomError != null
                            ? Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      "Load failed",
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: loadingRoom,
                                    icon: const Icon(Icons.refresh),
                                  ),
                                ],
                              )
                            : DropdownButton<int>(
                                isExpanded: true,
                                value: selectedIndexRoom,
                                hint: const Text("Choose room"),
                                items: rooms.map((room) {
                                  final id = _asInt(room["id"]);
                                  final roomNumber = (room["room_number"] ?? "")
                                      .toString();

                                  return DropdownMenuItem<int>(
                                    value: id,
                                    child: Text(
                                      roomNumber,
                                      style: const TextStyle(fontSize: 18),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    _setSelectedRoomById(value); // ✅ correct
                                  });
                                },
                              ),
                      ),
                    ],
                  ),

                  Input(
                    label: 'Name',
                    hint: 'Enter Name',
                    icon: Icons.person_outline_outlined,
                    controller: nameController,
                  ),
                  Input(
                    label: 'Email',
                    hint: 'Enter Email',
                    icon: Icons.email_outlined,
                    controller: emailController,
                  ),
                  Input(
                    controller: phoneController,
                    label: 'Phone Number',
                    hint: 'Enter Phone Number',
                    icon: Icons.local_phone_outlined,
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          onTap: () => _pickDate(startDateController),
                          controller: startDateController,
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: "Start-Date",
                            border: OutlineInputBorder(),
                            hintText: "YYYY-MM-DD",
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return "Select Date";
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: TextFormField(
                          onTap: () => _pickDate(endDateController),
                          controller: endDateController,
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: "End-Date",
                            border: OutlineInputBorder(),
                            hintText: "YYYY-MM-DD",
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return "Select Date";
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  GetBuilder<TenantController>(
                    builder: (controller) => SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ButtonStyle(
                          backgroundColor: WidgetStatePropertyAll(
                            // kColorPrimary,
                            Colors.orange,
                          ),
                          foregroundColor: const WidgetStatePropertyAll(
                            Colors.white,
                          ),
                        ),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            final roomId = roomIdController.text;
                            final roomNumber = roomController.text;

                            final name = nameController.text.trim();
                            final email = emailController.text.trim();
                            final phone = phoneController.text.trim();
                            final start = startDateController.text.trim();
                            final end = endDateController.text.trim();

                            controller.createTenant(
                              roomId: roomId,
                              name: name,
                              phoneNumber: phone,
                              email: email,
                              startDate: start,
                              endDate: end,
                              imageFile: homeController.avatar,
                            );

                            print(
                              "Room_id: $roomId\n"
                              "Room_number: $roomNumber\n"
                              "Name: $name\n"
                              "Email: $email\n"
                              "Phone: $phone\n"
                              "Start-Date: $start\n"
                              "End-Date: $end",
                            );
                          }
                        },
                        child: Text(
                          'Create Tenant',
                          style: TextStyle(fontSize: 20),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

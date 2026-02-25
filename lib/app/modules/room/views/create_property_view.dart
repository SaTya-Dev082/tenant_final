import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../authentication/views/input_field.dart';
import '../../../data/provider/api_provider.dart';
import '../../../data/provider/storage_provider.dart';
import '../controllers/room_controller.dart';

class RoomItem {
  final int id;
  final String roomNumber;
  final double roomRent; // from room table (price)

  RoomItem({
    required this.id,
    required this.roomNumber,
    required this.roomRent,
  });

  factory RoomItem.fromJson(Map<String, dynamic> json) {
    return RoomItem(
      id: int.tryParse(json['id'].toString()) ?? 0,
      roomNumber: (json['room_number'] ?? '').toString(),
      roomRent:
          double.tryParse(json['price']?.toString() ?? '') ??
          0, // ✅ use "price"
    );
  }
}

class CreateRoomProperties extends StatefulWidget {
  const CreateRoomProperties({super.key});

  @override
  State<CreateRoomProperties> createState() => _CreateRoomPropertiesState();
}

class _CreateRoomPropertiesState extends State<CreateRoomProperties> {
  final waterController = TextEditingController();
  final electricityController = TextEditingController();
  final trashController = TextEditingController();
  final parkingController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final RoomController roomController = Get.put(RoomController());

  bool loadingRooms = true;
  String? roomError;

  List<RoomItem> rooms = [];
  RoomItem? selectedRoom;

  double _toDouble(String v) => double.tryParse(v.trim()) ?? 0;

  @override
  void initState() {
    super.initState();
    _loadRooms();
  }

  Future<void> _loadRooms() async {
    try {
      setState(() {
        loadingRooms = true;
        roomError = null;
      });

      final token = StorageProvider.token;
      final res = await http.get(
        Uri.parse(baseUrlRoom), // ✅ rooms endpoint
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (res.statusCode != 200) {
        throw Exception("Get rooms failed: ${res.statusCode} ${res.body}");
      }

      final decoded = jsonDecode(res.body);
      final raw = (decoded["data"] ?? []) as List;

      final list = raw.map((e) => RoomItem.fromJson(e)).toList();

      if (!mounted) return;
      setState(() {
        rooms = list;
        selectedRoom = rooms.isNotEmpty ? rooms.first : null;
        loadingRooms = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        roomError = e.toString();
        loadingRooms = false;
      });
    }
  }

  @override
  void dispose() {
    waterController.dispose();
    electricityController.dispose();
    trashController.dispose();
    parkingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rentText = selectedRoom == null
        ? "-"
        : selectedRoom!.roomRent.toStringAsFixed(2);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Properties"),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_outlined),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: loadingRooms
              ? const Center(child: CircularProgressIndicator())
              : roomError != null
              ? Center(child: Text(roomError!))
              : Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 10),

                        // ✅ Room Dropdown
                        DropdownButtonFormField<RoomItem>(
                          value: selectedRoom,
                          menuMaxHeight: 500,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: "Select Room",
                            border: OutlineInputBorder(),
                          ),

                          items: rooms.map((r) {
                            return DropdownMenuItem(
                              value: r,
                              child: Text(
                                "${r.roomNumber}  (Rent: ${r.roomRent.toStringAsFixed(2)})",
                              ),
                            );
                          }).toList(),
                          onChanged: (v) => setState(() => selectedRoom = v),
                          validator: (v) =>
                              v == null ? "Please select room" : null,
                        ),
                        const SizedBox(height: 12),

                        Input(
                          label: 'Water',
                          hint: 'Enter water',
                          icon: Icons.water_drop_outlined,
                          controller: waterController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                        Input(
                          label: 'Electricity',
                          hint: 'Enter Electricity',
                          icon: Icons.electrical_services_outlined,
                          controller: electricityController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                        Input(
                          controller: trashController,
                          label: 'Trash',
                          hint: 'Enter Trash',
                          icon: Icons.restore_from_trash_outlined,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                        Input(
                          controller: parkingController,
                          label: 'Parking',
                          hint: 'Enter Parking',
                          icon: Icons.local_parking_outlined,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),

                        const SizedBox(height: 12),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () async {
                              final ok =
                                  _formKey.currentState?.validate() ?? false;
                              if (!ok) return;
                              if (selectedRoom == null) {
                                Get.snackbar("Error", "Please select room");
                                return;
                              }

                              await roomController.createProperty(
                                roomId: selectedRoom!.id,
                                roomRent:
                                    selectedRoom!.roomRent, // ✅ from room table
                                water: _toDouble(waterController.text),
                                electricity: _toDouble(
                                  electricityController.text,
                                ),
                                trash: _toDouble(trashController.text),
                                parking: _toDouble(parkingController.text),
                              );
                            },
                            child: const Text(
                              "Create Property",
                              style: TextStyle(fontSize: 18),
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

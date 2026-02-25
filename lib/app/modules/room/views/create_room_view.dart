import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tenant_new/app/modules/room/controllers/room_controller.dart';

import '../../authentication/views/input_field.dart';

class CreateRoomView extends StatefulWidget {
  const CreateRoomView({super.key});

  @override
  State<CreateRoomView> createState() => _CreateRoomViewState();
}

class _CreateRoomViewState extends State<CreateRoomView> {
  final roomNumberController = TextEditingController();
  final descriptionController = TextEditingController();
  final statusController = TextEditingController();
  final priceController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  final ImagePicker _picker = ImagePicker();
  List<File> selectedImages = [];

  Future<void> pickImages() async {
    final List<XFile>? images = await _picker.pickMultiImage();

    if (images != null) {
      setState(() {
        selectedImages = images.map((e) => File(e.path)).toList();
      });
    }
  }

  List<String> status = ["available", "occupied", "maintenance"];
  String? selectedValue = "available"; // Set default to "available"

  final RoomController roomController = Get.put(RoomController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Create new room"),
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: Icon(Icons.arrow_back_outlined),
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
                  Input(
                    label: 'Room Number',
                    hint: 'Enter Room Number',
                    icon: Icons.room_outlined,
                    controller: roomNumberController,
                  ),
                  Row(
                    spacing: 20,
                    children: [
                      Expanded(
                        child: Input(
                          controller: priceController,
                          label: 'Price',
                          hint: 'Enter Price',
                          icon: Icons.price_change_outlined,
                          keyboardType: TextInputType.numberWithOptions(),
                        ),
                      ),
                      Expanded(
                        child: DropdownButton<String>(
                          value: selectedValue,
                          hint: Text("Select Status"),
                          items: status.map((String item) {
                            return DropdownMenuItem<String>(
                              value: item,
                              child: Text(item, style: TextStyle(fontSize: 20)),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              selectedValue = newValue;
                              statusController.text = newValue.toString();
                            });
                          },
                          style: TextStyle(color: Colors.blue, fontSize: 16),
                        ),
                      ),
                    ],
                  ),

                  Input(
                    controller: descriptionController,
                    label: 'Description (Optional)',
                    hint: 'Enter Description',
                    icon: Icons.description_outlined,
                  ),
                  ElevatedButton(
                    onPressed: pickImages,
                    child: const Text("Choose Images"),
                  ),

                  const SizedBox(height: 10),

                  // 👉 Show images only if selected
                  if (selectedImages.isNotEmpty) ...[
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: selectedImages.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 5,
                            mainAxisSpacing: 5,
                          ),
                      itemBuilder: (context, index) {
                        return Stack(
                          children: [
                            Positioned.fill(
                              child: Image.file(
                                selectedImages[index],
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 5,
                              right: 5,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedImages.removeAt(index);
                                  });
                                },
                                child: const CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.red,
                                  child: Icon(
                                    Icons.close,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                  ],

                  // 👉 Button always at bottom
                  GetBuilder<RoomController>(
                    builder: (controller) {
                      return SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ButtonStyle(
                            backgroundColor: WidgetStatePropertyAll(
                              Colors.blue,
                            ),
                            foregroundColor: WidgetStatePropertyAll(
                              Colors.white,
                            ),
                          ),
                          onPressed: () {
                            String roomNumber = roomNumberController.text;
                            String description = descriptionController.text;
                            String price = priceController.text;
                            if (_formKey.currentState!.validate()) {
                              controller.createRoom(
                                roomNumber: roomNumber,
                                status:
                                    selectedValue ??
                                    "available", // default value
                                description: description,
                                price: price,
                                photos: selectedImages,
                              );
                            }
                          },
                          child: Text(
                            'Create Room',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      );
                    },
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

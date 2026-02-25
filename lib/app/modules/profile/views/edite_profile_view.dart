import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tenant_new/app/data/model/owner_model.dart';
import 'package:tenant_new/app/data/provider/api_provider.dart';
import 'package:tenant_new/app/modules/authentication/views/input_field.dart';
import 'package:tenant_new/app/modules/home/controllers/home_controller.dart';
import 'package:tenant_new/app/modules/owner/controllers/owner_controller.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.owner});
  final OwnerModel owner;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final OwnerController ownerController = Get.put(OwnerController());
  final HomeController homeController = Get.put(HomeController());
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String avatar = "";

  @override
  void initState() {
    super.initState();

    // Ensure owner data is available before setting controllers
    if (widget.owner != null) {
      usernameController.text = widget.owner.name ?? '';
      emailController.text = widget.owner.email ?? '';
      avatar = widget.owner.avatar ?? ""; // Avoid null check errors
    }
  }

  // Save changes to the profile
  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      await ownerController.updateProfile(
        name: usernameController.text,
        email: emailController.text,
        avatar: homeController.avatar,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        centerTitle: true,
        // leading: IconButton(
        //   onPressed: () {
        //     Get.back();
        //   },
        //   icon: Icon(Icons.arrow_back_outlined),
        // ),
      ),
      body: SingleChildScrollView(
        // Make the body scrollable
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  homeController.pickImage(ImageSource.gallery);
                },
                child: GetBuilder<HomeController>(
                  builder: (controller) => ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: SizedBox(
                      width: 100,
                      height: 100,
                      child: controller.avatar != null
                          // 🟢 New picked image
                          ? Image.file(controller.avatar!, fit: BoxFit.cover)
                          // 🔵 Old avatar from DB
                          : CachedNetworkImage(
                              imageUrl:
                                  ownerController.currentUser.value.avatar !=
                                      null
                                  ? "$baseHost${ownerController.currentUser.value.avatar}"
                                  : "",
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.person, size: 50),
                            ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16),
              // Username Input Field
              TextFormField(
                controller: usernameController,
                decoration: InputDecoration(
                  labelText: "Username",
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter your username";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Email Input Field
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "Email or Phone Number",
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter your email or phone number";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              // Save changes button
              GetBuilder<OwnerController>(
                builder: (controller) =>
                    primaryButton("Save Changes", onPressed: _saveProfile),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Custom button widget
  Widget primaryButton(String text, {required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF5B5ACB),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, color: Colors.white),
        ),
      ),
    );
  }
}

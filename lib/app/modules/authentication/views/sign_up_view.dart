import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tenant_new/app/modules/authentication/views/input_field.dart';
import 'package:tenant_new/app/modules/authentication/views/sign_in_view.dart';
import 'package:tenant_new/app/modules/authentication/views/socail_media.dart';

import '../../home/controllers/home_controller.dart';
import '../../main_page/views/main_page_view.dart';
import '../../owner/controllers/owner_controller.dart';
import '../controllers/authentication_controller.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordConfirmController =
      TextEditingController();

  final _formKey = GlobalKey<FormState>();

  final HomeController homeController = Get.put(HomeController());
  final AuthenticationController authenticationController = Get.put(
    AuthenticationController(),
  );
  final OwnerController ownerController = Get.put(OwnerController());

  bool isShowPassword = false;
  bool isShowPasswordConfirm = false;
  @override
  void dispose() {
    passwordController.dispose();
    emailController.dispose();
    usernameController.dispose();
    passwordConfirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Center(
                    child: Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  GetBuilder<HomeController>(
                    builder: (hc) => Center(
                      child: SizedBox(
                        height: 120,
                        width: 120,
                        child: InkWell(
                          onTap: () => hc.pickImage(ImageSource.gallery),
                          child: Stack(
                            children: [
                              Container(
                                height: 120,
                                width: 120,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(width: 2),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(60),
                                  child: hc.avatar != null
                                      ? Image.file(
                                          hc.avatar!,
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
                  Input(
                    label: 'Username',
                    hint: 'Create your username',
                    icon: Icons.person_outline,
                    controller: usernameController,
                  ),

                  Input(
                    label: 'Email or Phone Number',
                    hint: 'Enter your email or phone number',
                    icon: Icons.email_outlined,
                    controller: emailController,
                  ),

                  Input(
                    controller: passwordController,
                    label: 'Password',
                    hint: 'Enter your password',
                    icon: Icons.lock_outline,
                    // obscuringCharacter: "*",
                    obscure: true,
                  ),
                  Input(
                    controller: passwordConfirmController,
                    label: 'Password Confirmation',
                    hint: 'Create your password confirmation',
                    icon: Icons.lock_outline,
                    obscure: true,
                  ),
                  Obx(
                    () => SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: authenticationController.isLoading.value
                            ? null
                            : () async {
                                final ok =
                                    _formKey.currentState?.validate() ?? false;
                                if (!ok) return;

                                // optional: check password match quick
                                if (passwordController.text.trim() !=
                                    passwordConfirmController.text.trim()) {
                                  Get.snackbar(
                                    "Error",
                                    "Password confirmation not match",
                                  );
                                  return;
                                }

                                final success = await authenticationController
                                    .register(
                                      name: usernameController.text,
                                      email: emailController.text,
                                      password: passwordController.text,
                                      passwordConfirmation:
                                          passwordConfirmController.text,
                                      avatar: homeController.avatar, // ✅ XFile?
                                    );

                                if (success) {
                                  Get.offAll(() => MainPageView());
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5B5BD6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: authenticationController.isLoading.value
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Create account',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFFEDEDED),
                                ),
                              ),
                      ),
                    ),
                  ),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account?',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                        TextButton(
                          onPressed: () {
                            Get.offAll(SignInView());
                          },
                          child: Text(
                            'Sig In',
                            // style: TextStyle(
                            //   color: kColorPrimary,
                            //   fontSize: kSizeMedium,
                            //   decoration: TextDecoration.underline,
                            // ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SocialButton(
                    onPressed: () {},
                    text: 'Sign Up with Google',
                    icon:
                        "https://i.pinimg.com/736x/1f/7d/49/1f7d49965c8f8d21314f6a39c1d92c3c.jpg",
                  ),
                  const SizedBox(height: 12),
                  SocialButton(
                    onPressed: () {},
                    text: 'Sign Up with Facebook',
                    icon:
                        "https://i.pinimg.com/736x/7b/ed/39/7bed398644d61cae7c4dd853b558a1c9.jpg",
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

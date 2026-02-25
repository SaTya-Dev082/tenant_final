import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:tenant_new/app/modules/owner/controllers/owner_controller.dart';
import 'package:tenant_new/app/modules/payment/views/payment_method_view.dart';

import '../../../data/provider/api_provider.dart';
import '../../authentication/controllers/authentication_controller.dart';
import '../controllers/profile_controller.dart';
import 'edite_profile_view.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final AuthenticationController authenticationController = Get.put(
    AuthenticationController(),
  );
  final OwnerController ownerController = Get.put(OwnerController());
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          "Profile",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Profile Picture and Info
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Obx(() {
                  final user = ownerController.currentUser.value;
                  final isLoading =
                      user.id == 0 && (user.name.isEmpty && user.email.isEmpty);
                  if (isLoading) {
                    return const CircleAvatar(
                      radius: 28,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  }
                  final avatar = (user.avatar ?? "").trim();
                  if (avatar.isEmpty) {
                    return const CircleAvatar(
                      radius: 28,
                      child: Icon(Icons.person_rounded),
                    );
                  }
                  return CircleAvatar(
                    radius: 50,
                    backgroundImage: NetworkImage("$imagePath$avatar"),
                  );
                }),
                const SizedBox(width: 16),
                Obx(() {
                  final user = ownerController.currentUser.value;
                  final isLoading =
                      user.id == 0 && (user.name.isEmpty && user.email.isEmpty);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        isLoading
                            ? "Loading..."
                            : (user.name.isEmpty ? "User" : user.name),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 2),
                      Text(
                        isLoading ? "" : user.email,
                        style: TextStyle(
                          fontSize: 16,
                          color: scheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
            const SizedBox(height: 20),

            // Section Title
            const Text(
              'Account Information',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const Divider(),
            _buildListTile(
              icon: Icons.card_membership,
              title: "Membership Card",
              onTap: () {},
            ),
            const SizedBox(height: 10),

            // Section Title
            const Text(
              'Personal Information',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const Divider(),
            _buildListTile(
              icon: Icons.account_circle,
              title: "Personal Info",
              onTap: () {},
            ),
            _buildListTile(
              icon: Icons.person_outline_outlined,
              title: "Edit Profile",
              onTap: () {
                final owner = ownerController.currentUser.value;
                Get.to(() => EditProfileScreen(owner: owner));
              },
            ),
            _buildListTile(
              icon: Icons.card_travel,
              title: "Travel requirements",
              onTap: () {},
            ),
            _buildListTile(
              icon: Icons.flight_takeoff,
              title: "Flight preferences",
              onTap: () {},
            ),
            const SizedBox(height: 10),

            // Section Title
            const Text(
              'Payment Information',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const Divider(),
            _buildListTile(
              icon: Icons.payment,
              title: "Payment methods",
              onTap: () {
                Get.to(PaymentMethodView());
              },
            ),
            _buildListTile(
              icon: Icons.card_giftcard,
              title: "Baggages",
              onTap: () {},
            ),
            const SizedBox(height: 20),

            // Logout Button
            ElevatedButton(
              onPressed: () async {
                await authenticationController.logoutCurrent();
                // Get.offAllNamed('/login');
              },

              style: ButtonStyle(
                foregroundColor: WidgetStatePropertyAll(Colors.red),
                backgroundColor: WidgetStatePropertyAll(Colors.grey.shade100),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                    side: BorderSide(color: Colors.grey),
                  ),
                ),
              ),
              child: const Text('Log out current device'),
            ),
            SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async {
                await authenticationController.logoutAll();
                // Get.offAllNamed('/login');
              },

              style: ButtonStyle(
                foregroundColor: WidgetStatePropertyAll(Colors.red),
                backgroundColor: WidgetStatePropertyAll(Colors.grey.shade100),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                    side: BorderSide(color: Colors.grey),
                  ),
                ),
              ),
              child: const Text('Log out all devices'),
            ),
          ],
        ),
      ),
    );
  }

  // List tile widget
  ListTile _buildListTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios),
      onTap: onTap,
    );
  }
}

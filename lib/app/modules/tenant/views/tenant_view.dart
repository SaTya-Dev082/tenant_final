import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:tenant_new/app/data/provider/api_provider.dart';
import 'package:tenant_new/app/modules/room/views/create_room_view.dart';
import 'package:tenant_new/app/modules/tenant/controllers/tenant_controller.dart';
import 'package:tenant_new/app/modules/tenant/views/create_tenant_view.dart';
import 'package:tenant_new/app/modules/tenant/views/tenant_detail_view.dart';

class TenantView extends GetView<TenantController> {
  TenantView({super.key});
  final TenantController tenantController = Get.put(TenantController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tenants'), centerTitle: true),
      body: RefreshIndicator(
        onRefresh: () async {
          return await tenantController.getTenants();
        },
        child: Obx(() {
          if (tenantController.tenants.isEmpty) {
            return const Center(child: Text("No Tenant"));
          }

          return ListView.builder(
            itemCount: tenantController.tenants.length,
            itemBuilder: (context, index) {
              final tenant = tenantController.tenants[index];

              // ✅ get first photo url safely
              final photoPath =
                  (tenant.imagePath != null && tenant.imagePath!.isNotEmpty)
                  ? tenant.imagePath
                  : "No Image";

              final imageUrl = (photoPath != null && photoPath.isNotEmpty)
                  ? "$imagePath$photoPath"
                  : "No image";

              return ListTile(
                onTap: () {
                  Get.to(
                    () => TenantDetailView(
                      tenantModel: tenant,
                      tenantId: tenant.id,
                    ),
                  );
                },
                leading: CircleAvatar(
                  radius: 30,
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    height: 130,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    placeholder: (c, _) =>
                        const Center(child: Icon(Icons.no_photography_rounded)),
                    errorWidget: (c, _, __) =>
                        Container(color: Colors.grey.shade300),
                  ),
                ),
                title: Text(
                  tenant.name ?? "",
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                subtitle: Text(
                  tenant.email!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                  maxLines: 1,
                ),
              );
            },
          );
        }),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(() => CreateTenant());
        },
        tooltip: "Add new room",
        child: CircleAvatar(child: Icon(Icons.add)),
      ),
    );
  }
}

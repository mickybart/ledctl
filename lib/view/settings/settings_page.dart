import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ledctl/controller/settings.dart';
import 'package:ledctl/services/language.dart';

class SettingsPage extends GetView<SettingsController> {
  const SettingsPage({super.key});

  void addEditServer({int index = -1}) {
    if (index > -1) {
      controller.initServerControllersForEntry(index);
    } else {
      controller.resetServerControllers();
    }

    final formKey = GlobalKey<FormState>();

    Get.defaultDialog(
      title: 'server'.tr,
      contentPadding: EdgeInsets.all(8.0),
      content: Form(
        key: formKey,
        child: Column(
          spacing: 8.0,
          children: [
            TextFormField(
              maxLines: 1,
              decoration: InputDecoration(label: Text('name'.tr)),
              controller: controller.serverNameController,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'server_name_required'.tr;
                }
                return null;
              },
            ),
            TextFormField(
              maxLines: 1,
              decoration: InputDecoration(label: Text('url'.tr)),
              controller: controller.serverUrlController,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'server_url_required'.tr;
                }
                try {
                  final uri = Uri.parse(value);
                  if (uri.scheme != 'http') {
                    return 'server_url_http_required'.tr;
                  }
                  if (uri.host.isEmpty) {
                    return 'server_url_host_invalid'.tr;
                  }
                } catch (e) {
                  return 'server_url_invalid'.tr;
                }
                return null;
              },
            ),
          ],
        ),
      ),
      onConfirm: () {
        if (formKey.currentState!.validate()) {
          if (index > -1) {
            controller.onEditServer(index);
          } else {
            controller.onAddServer();
          }

          Get.back();
        }
      },
      textCancel: 'cancel'.tr,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr)),
      body: Padding(
        padding: EdgeInsetsGeometry.all(8.0),
        child: Column(
          spacing: 8.0,
          children: [
            Row(
              spacing: 8.0,
              children: [
                Tooltip(
                  message: 'language'.tr,
                  child: const Icon(Icons.language),
                ),
                Expanded(
                  child: Obx(
                    () => DropdownButton(
                      value: controller.language,
                      items: LanguageService.supportedLangs.entries
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ),
                          )
                          .toList(),
                      onChanged: controller.onLanguageChange,
                      isExpanded: true,
                      hint: Text('language'.tr),
                      padding: const EdgeInsets.all(8.0),
                      autofocus: false,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              spacing: 8.0,
              children: [
                const Icon(Icons.computer),
                Text('servers'.tr),
                const Spacer(),
                IconButton(
                  onPressed: addEditServer,
                  icon: const Icon(Icons.add),
                  tooltip: 'add_server'.tr,
                ),
              ],
            ),
            Expanded(
              child: Obx(
                () => ListView.builder(
                  itemCount: controller.servers.length,
                  itemBuilder: (context, index) {
                    final server = controller.servers[index];

                    return Dismissible(
                      key: Key(server.hashCode.toString()),
                      direction: DismissDirection.endToStart,
                      background: Row(
                        children: [
                          const Spacer(),
                          Text(
                            'delete'.tr,
                            style: TextStyle(color: Colors.red),
                          ),
                          const Icon(
                            Icons.delete_forever_outlined,
                            color: Colors.red,
                          ),
                        ],
                      ),
                      onDismissed: (direction) =>
                          controller.onDeleteServer(index),
                      child: ListTile(
                        title: Text(server.name),
                        subtitle: Text(server.url),
                        trailing: const Icon(Icons.more_vert),
                        onTap: () => addEditServer(index: index),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

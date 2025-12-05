import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:ledctl/controller/interfaces/i_api_controller.dart';
import 'package:ledctl/models/servers.dart';
import 'package:ledctl/services/language.dart';
import 'package:ledctl/services/storage.dart';

class SettingsController extends IApiController {
  final LanguageService _lang;
  final StorageService _storage;

  late final TextEditingController serverController;

  final TextEditingController serverNameController = TextEditingController();
  final TextEditingController serverUrlController = TextEditingController();

  SettingsController(super.apiProvider, this._lang, this._storage) {
    serverController = TextEditingController(text: apiProvider.uriServerString);
  }

  String get language => _lang.language.value;
  Function(String? value) get onLanguageChange => _lang.onLanguageChange;

  RxList<Server> get servers => apiProvider.servers;

  Future<void> onSave() async {
    if (!apiProvider.isServerIdentical(serverController.text)) {
      _storage.writeServerUrl(serverController.text);
      apiProvider.uriServer = serverController.text;
      Get.back(result: true);
    }

    Get.back(result: false);
  }

  void resetServerControllers() {
    serverNameController.text = '';
    serverUrlController.text = '';
  }

  void initServerControllersForEntry(int index) {
    final server = servers[index];

    serverNameController.text = server.name;
    serverUrlController.text = server.url;
  }

  void onAddServer() {
    final server = Server(
      name: serverNameController.text,
      url: serverUrlController.text,
    );

    servers.add(server);
    _storage.writeServers(servers);
  }

  void onEditServer(int index) {
    final server = Server(
      name: serverNameController.text,
      url: serverUrlController.text,
    );

    servers[index] = server;
    _storage.writeServers(servers);
  }

  void onDeleteServer(int index) {
    servers.removeAt(index);
    _storage.writeServers(servers);
  }
}

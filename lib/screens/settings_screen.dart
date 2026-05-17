import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState
    extends State<SettingsScreen> {

  bool notificationsEnabled = true;

  String appName = ''; // Название приложения в настройках
  String version = ''; // Версия приложения в настройках

  Future<void> loadAppInfo() async {
    final info = await PackageInfo.fromPlatform();

    setState(() {
      appName = info.appName;
      version = info.version;
    });
  }

  @override
  void initState() {
    super.initState();

    loadSettings();
    loadAppInfo();
  }

  Future<void> loadSettings() async {
    notificationsEnabled =
        await SettingsService.notificationsEnabled();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
      ),

      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Уведомления'),
            subtitle: const Text('Включить напоминания о задачах'),
            value: notificationsEnabled,

            onChanged: (value) async {
              await SettingsService
                  .setNotificationsEnabled(value);

              setState(() {
                notificationsEnabled = value;
              });
            },
          ),

          const Divider(),

          AboutListTile(
            icon: const Icon(Icons.info_outline),
            applicationName: appName,
            applicationVersion: version,
            applicationLegalese: '2026 Планировщик задач',
),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/manager/file_manager.dart';
import 'package:smart_home/repository/general_repository.dart';
import 'package:smart_home/ui/app_primitives.dart';
import 'package:smart_home/ui/app_tokens.dart';
import 'package:smart_home/utils/app_locallization_shortcut.dart';

/*
Translation status: 100%
 */
class GeneralSettingsPage extends StatelessWidget {
  const GeneralSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          getAppLocalizations(context).settings_page_general_settings,
        ),
        actions: [
          IconButton(
            onPressed: () => {
              Navigator.popUntil(context, (route) => route.isFirst),
            },
            icon: const Icon(Icons.home_outlined),
          ),
        ],
      ),
      body: const _GeneralSettingsView(),
    );
  }
}

class _GeneralSettingsView extends StatelessWidget {
  const _GeneralSettingsView();

  @override
  Widget build(BuildContext context) {
    FileManager fileManager = context.read<FileManager>();
    GeneralRepository generalManager = context.read<GeneralRepository>();
    return ListView(
      padding: AppTokens.pagePadding,
      children: [
        SettingsSection(
          title: "Backup",
          children: [
            ListTile(
              leading: const AppIconBadge(icon: Icon(Icons.upload_outlined)),
              title: Text(getAppLocalizations(context).export),
              trailing: const SettingsChevron(),
              onTap: () => {fileManager.export(context)},
            ),
            ListTile(
              leading: const AppIconBadge(icon: Icon(Icons.download_outlined)),
              title: Text(getAppLocalizations(context).import),
              trailing: const SettingsChevron(),
              onTap: () => {context.read<FileManager>().import(context)},
            ),
          ],
        ),
        const SizedBox(height: AppTokens.spaceLg),
        SettingsSection(
          title: "Interface",
          children: [
            StatefulBuilder(
              builder: (_, setState) {
                return SwitchListTile(
                  value: generalManager.vibrateEnabled,
                  onChanged: (v) {
                    setState(() {
                      generalManager.updateVibrateEnabled(v);
                    });
                  },
                  title: Text(getAppLocalizations(context).vibration),
                );
              },
            ),
            StatefulBuilder(
              builder: (_, setState) {
                return SwitchListTile(
                  value: generalManager.useBottomTabBar,
                  onChanged: (value) {
                    setState(() {
                      generalManager.updateUseBottomTabBar(value);
                    });
                  },
                  title: const Text("Bottom tab bar"),
                  subtitle: const Text(
                    "Place the scrollable tab list at the bottom of the screen.",
                  ),
                );
              },
            ),
            StatefulBuilder(
              builder: (_, setState) {
                return ListTile(
                  title: const Text("Grid columns"),
                  subtitle: const Text(
                    "Override the automatic column count on screens.",
                  ),
                  trailing: DropdownButtonHideUnderline(
                    child: DropdownButton<int?>(
                      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      value: generalManager.screenColumns,
                      items: const [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text("Auto"),
                        ),
                        DropdownMenuItem<int?>(value: 1, child: Text("1")),
                        DropdownMenuItem<int?>(value: 2, child: Text("2")),
                        DropdownMenuItem<int?>(value: 3, child: Text("3")),
                        DropdownMenuItem<int?>(value: 4, child: Text("4")),
                      ],
                      onChanged: (value) {
                        setState(() {
                          generalManager.updateScreenColumns(value);
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: AppTokens.spaceLg),
        const _DeviceInfo(),
        const SizedBox(height: AppTokens.spaceLg),
        const _CustomLoggerSettings(),
      ],
    );
  }
}

class _DeviceInfo extends StatelessWidget {
  const _DeviceInfo();

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: "Device",
      showDividers: false,
      contentPadding: AppTokens.cardPadding,
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextFormField(
                initialValue: context.read<GeneralRepository>().deviceName,
                decoration: InputDecoration(
                  labelText: getAppLocalizations(context).device_name,
                ),
                onChanged: (name) {
                  context.read<GeneralRepository>().updateDeviceName(name);
                },
              ),
            ),
            const SizedBox(width: AppTokens.spaceMd),
            Expanded(
              flex: 1,
              child: TextFormField(
                enabled: false,
                initialValue: context.read<GeneralRepository>().deviceID,
                decoration: InputDecoration(
                  labelText: getAppLocalizations(context).device_id,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CustomLoggerSettings extends StatefulWidget {
  const _CustomLoggerSettings();

  @override
  State<_CustomLoggerSettings> createState() => __CustomLoggerSettingsState();
}

class __CustomLoggerSettingsState extends State<_CustomLoggerSettings> {
  @override
  Widget build(BuildContext context) {
    final generalManager = context.read<GeneralRepository>();
    return SettingsSection(
      title: "Logging",
      children: [
        SwitchListTile(
          title: const Text("Enable DebugLogs"),
          onChanged: (value) {
            generalManager.customLoggerFilter.logDebug = value;
            setState(() {
              generalManager.changeCustomLoggerFilter();
            });
          },
          value: generalManager.customLoggerFilter.logDebug,
        ),
        SwitchListTile(
          title: const Text("Enable ErrorLogs"),
          onChanged: (value) {
            generalManager.customLoggerFilter.logError = value;
            setState(() {
              generalManager.changeCustomLoggerFilter();
            });
          },
          value: generalManager.customLoggerFilter.logError,
        ),
        SwitchListTile(
          title: const Text("Enable InfoLogs"),
          onChanged: (value) {
            generalManager.customLoggerFilter.logInfo = value;
            setState(() {
              generalManager.changeCustomLoggerFilter();
            });
          },
          value: generalManager.customLoggerFilter.logInfo,
        ),
        SwitchListTile(
          title: const Text("Enable VerboseLogs"),
          onChanged: (value) {
            generalManager.customLoggerFilter.logVerbose = value;
            setState(() {
              generalManager.changeCustomLoggerFilter();
            });
          },
          value: generalManager.customLoggerFilter.logVerbose,
        ),
      ],
    );
  }
}

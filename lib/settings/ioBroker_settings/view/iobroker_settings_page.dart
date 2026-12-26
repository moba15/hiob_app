import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:smart_home/services/connection/cubit/connection_cubit.dart';

import 'package:smart_home/manager/samart_home/iobroker_manager.dart';
import 'package:smart_home/services/connection/connection_service_interface.dart';
import 'package:smart_home/services/device/device_service_interface.dart';
import 'package:smart_home/ui/app_primitives.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';
import 'package:smart_home/ui/app_tokens.dart';

class IoBrokerSettingsPage extends StatelessWidget {
  const IoBrokerSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("IoBroker Settings"),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            icon: const Icon(Icons.home_outlined),
          ),
        ],
      ),
      body: IoBrokerSettingsView(),
    );
  }
}

class IoBrokerSettingsView extends StatelessWidget {
  final TextEditingController ipController = TextEditingController();
  final TextEditingController portController = TextEditingController();

  IoBrokerSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    IoBrokerManager ioBrokerManager = context.read<IoBrokerManager>();
    ipController.value = TextEditingValue(text: ioBrokerManager.mainIp);
    portController.value = TextEditingValue(
      text: ioBrokerManager.port.toString(),
    );
    return ListView(
      padding: AppTokens.pagePadding,
      children: [
        SettingsSection(
          title: "Server",
          showDividers: false,
          contentPadding: AppTokens.cardPadding,
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    onChanged: (v) => {ioBrokerManager.changeIp(v)},
                    decoration: const InputDecoration(labelText: "IP"),
                    controller: ipController,
                  ),
                ),
                const SizedBox(width: AppTokens.spaceMd),
                Expanded(
                  flex: 1,
                  child: TextField(
                    decoration: const InputDecoration(labelText: "Port"),
                    onChanged: (v) => {
                      ioBrokerManager.changePort(int.parse(v)),
                    },
                    controller: portController,
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceMd),
            BlocBuilder<ConnectionCubit, ConnectionStatus>(
              builder: (context, state) {
                final cs = context.colorScheme;
                final semantic = context.semanticColors;
                final String label;
                final IconData icon;
                final Color bg;
                final Color fg;

                switch (state) {
                  case ConnectionStatus.error:
                    label = "Error";
                    icon = Icons.error_outline_rounded;
                    bg = cs.errorContainer;
                    fg = cs.onErrorContainer;
                    break;
                  case ConnectionStatus.disconnected:
                    label = "Disconnected";
                    icon = Icons.cloud_off_rounded;
                    bg = cs.errorContainer;
                    fg = cs.onErrorContainer;
                    break;
                  case ConnectionStatus.connecting:
                    label = "Connecting";
                    icon = Icons.sync_rounded;
                    bg = semantic.warningContainer;
                    fg = semantic.onWarningContainer;
                    break;
                  case ConnectionStatus.connected:
                    label = "Connected";
                    icon = Icons.check_circle_outline_rounded;
                    bg = semantic.successContainer;
                    fg = semantic.onSuccessContainer;
                    break;
                  case ConnectionStatus.loggingIn:
                    label = "Logging in...";
                    icon = Icons.login_rounded;
                    bg = semantic.warningContainer;
                    fg = semantic.onWarningContainer;
                    break;
                  case ConnectionStatus.loggedIn:
                    label = "Logged in";
                    icon = Icons.verified_user_outlined;
                    bg = semantic.successContainer;
                    fg = semantic.onSuccessContainer;
                    break;
                  case ConnectionStatus.loginDeclined:
                    label = "Login declined (need approval)";
                    icon = Icons.gpp_bad_outlined;
                    bg = cs.errorContainer;
                    fg = cs.onErrorContainer;
                    break;
                  case ConnectionStatus.newAesKey:
                    label = "New AES key available";
                    icon = Icons.vpn_key_outlined;
                    bg = semantic.warningContainer;
                    fg = semantic.onWarningContainer;
                    break;
                  case ConnectionStatus.emptyAES:
                    label = "Missing or wrong AES Key";
                    icon = Icons.key_off_outlined;
                    bg = cs.errorContainer;
                    fg = cs.onErrorContainer;
                    break;
                  case ConnectionStatus.tryAgain:
                    label = "Trying again...";
                    icon = Icons.refresh_rounded;
                    bg = semantic.warningContainer;
                    fg = semantic.onWarningContainer;
                    break;
                  case ConnectionStatus.wrongAdapterVersion:
                    label =
                        "Please update your adapter (find newest version on npm)";
                    icon = Icons.update_rounded;
                    bg = semantic.warningContainer;
                    fg = semantic.onWarningContainer;
                    break;
                  default:
                    label = "Unknown: ${state.name}";
                    icon = Icons.help_outline_rounded;
                    bg = semantic.neutralContainer;
                    fg = semantic.onNeutralContainer;
                }

                return StatusBanner(
                  icon: icon,
                  label: label,
                  backgroundColor: bg,
                  foregroundColor: fg,
                );
              },
              bloc: ConnectionCubit(
                status: context
                    .read<ConnectionServiceInterface>()
                    .getConnectionStatus(),
                connectionStatusStream: context
                    .read<ConnectionServiceInterface>()
                    .connectionStatusStream,
              ),
            ),
            const SizedBox(height: AppTokens.spaceMd),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: () => {
                  context.read<ConnectionServiceInterface>().reconnect(
                    delayed: false,
                    ignoreTries: true,
                  ),
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text("Reconnect"),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.spaceLg),
        StatefulBuilder(
          builder: (context, setState) {
            return SettingsSection(
              title: "Security & Authentication",
              children: [
                CheckboxListTile(
                  value: ioBrokerManager.useSecureConnection,
                  onChanged: (b) {
                    setState(
                      () => ioBrokerManager.changeUseSecureCon(b ?? true),
                    );
                  },
                  title: const Text("Use wss Connection"),
                ),
                CheckboxListTile(
                  value: ioBrokerManager.usePwd,
                  onChanged: (b) {
                    setState(() {
                      ioBrokerManager.changeUsePWD(b ?? true);
                    });
                  },
                  title: const Text("Use Password Login"),
                ),
                if (ioBrokerManager.usePwd)
                  Padding(
                    padding: AppTokens.cardPadding,
                    child: Column(
                      children: [
                        TextFormField(
                          initialValue: ioBrokerManager.user,
                          decoration: const InputDecoration(labelText: "User"),
                          onChanged: (v) => ioBrokerManager.changeUser(v),
                        ),
                        const SizedBox(height: AppTokens.spaceMd),
                        TextFormField(
                          initialValue: ioBrokerManager.password,
                          decoration: const InputDecoration(
                            labelText: "Password",
                          ),
                          obscureText: true,
                          onChanged: (v) => ioBrokerManager.changePassword(v),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SecondaryAddressSettings extends StatefulWidget {
  final IoBrokerManager ioBrokerManager;

  const _SecondaryAddressSettings({required this.ioBrokerManager});

  @override
  State<_SecondaryAddressSettings> createState() =>
      _SecondaryAddressSettingsState();
}

class _SecondaryAddressSettingsState extends State<_SecondaryAddressSettings> {
  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: const Text("Second Address"),
      children: [
        CheckboxListTile(
          title: const Text("Use Secondary IP"),
          value: widget.ioBrokerManager.useSecondaryAddress,
          onChanged: (v) async {
            if (v == true) {
              PermissionStatus status =
                  await Permission.locationWhenInUse.status;
              if (!status.isGranted && !status.isPermanentlyDenied) {
                status = await Permission.locationWhenInUse.request();
              }
              if (!status.isGranted) {
                if (!context.mounted) {
                  return;
                }
                final bool permanentlyDenied =
                    status.isPermanentlyDenied || status.isRestricted;
                await showDialog(
                  context: context,
                  builder: (dialogContext) {
                    return AlertDialog(
                      title: const Text("Missing Permissions"),
                      content: Text(
                        permanentlyDenied
                            ? "Location permission is disabled in system settings. Please enable it in Settings so the app can check your current WiFi name."
                            : "To use this feature, this app needs access to your location in order to check the current WiFi name.",
                      ),
                      actions: [
                        if (permanentlyDenied)
                          TextButton(
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                              openAppSettings();
                            },
                            child: const Text("Open Settings"),
                          ),
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const Text("Back"),
                        ),
                      ],
                    );
                  },
                );
                return;
              }
            }

            if (!mounted) {
              return;
            }
            setState(() {
              widget.ioBrokerManager.changeUseSecondaryAddress(v ?? false);
            });
          },
        ),
        Container(
          margin: const EdgeInsets.only(left: 20.0, right: 20.0),
          child: TextFormField(
            initialValue: widget.ioBrokerManager.knownNetwork,
            decoration: const InputDecoration(labelText: "Home network name"),
            enabled: widget.ioBrokerManager.useSecondaryAddress,
            onChanged: (v) => widget.ioBrokerManager.changeKnownNetwork(v),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(left: 20.0, right: 20.0),
          child: TextFormField(
            initialValue: widget.ioBrokerManager.secondaryAddress,
            decoration: const InputDecoration(labelText: "IP/URL"),
            enabled: widget.ioBrokerManager.useSecondaryAddress,
            onChanged: (v) => widget.ioBrokerManager.changeSecondaryAddress(v),
          ),
        ),
      ],
    );
  }
}

class _IobrokerObjectFilter extends StatefulWidget {
  const _IobrokerObjectFilter();

  @override
  State<_IobrokerObjectFilter> createState() => __IobrokerObjectFilterState();
}

class __IobrokerObjectFilterState extends State<_IobrokerObjectFilter> {
  List<String> allAdapaters = [];
  List<String> selectedFilters = [];
  @override
  void initState() {
    super.initState();
    context.read<DeviceServiceInterface>().getSelectableFilters().then((value) {
      setState(() {
        allAdapaters = value;
        selectedFilters.clear();
        selectedFilters.addAll(
          context.read<DeviceServiceInterface>().preDefinedFilters,
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Text("Object filter"),
      children: [
        Wrap(
          spacing: 5,
          runSpacing: 10,
          children: [
            for (String s in selectedFilters)
              FilterChip(
                label: Text(s),

                onSelected: (value) {
                  setState(() {
                    if (value) {
                      selectedFilters.add(s);
                    } else {
                      selectedFilters.remove(s);
                    }
                  });
                  context.read<DeviceServiceInterface>().updateFilters(
                    selectedFilters,
                  );
                },
                selected: true,
              ),
            for (String s in allAdapaters)
              if (!selectedFilters.contains(s))
                FilterChip(
                  label: Text(s),

                  onSelected: (value) {
                    setState(() {
                      if (value) {
                        selectedFilters.add(s);
                      } else {
                        selectedFilters.remove(s);
                      }
                    });
                    context.read<DeviceServiceInterface>().updateFilters(
                      selectedFilters,
                    );
                  },
                  selected: false,
                ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/services/impl/iobroker/settings_sync_manager.dart';
import 'package:smart_home/settings/config_settings/bloc/config_bloc.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';
import 'package:smart_home/ui/app_tokens.dart';

class ConfigSettingsPage extends StatelessWidget {
  const ConfigSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ConfigBloc>(
      create: (context) => ConfigBloc(
        settingsSyncManager: context.read<IoBrokerSettingsSyncService>(),
      )..add(ConfigReloadEvent()),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: const Text("Configs"),
              actions: [
                IconButton(
                  onPressed: () =>
                      context.read<ConfigBloc>().add(ConfigReloadEvent()),
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: "Reload",
                ),
              ],
            ),
            body: const _ConfigsListView(),
            floatingActionButton: FloatingActionButton(
              child: const Icon(Icons.add),
              onPressed: () => _onPressed(context),
            ),
          );
        },
      ),
    );
  }

  void _onAdd(BuildContext context, String name) async {
    Navigator.pop(context);

    if (name.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text("Name can't be empty"),
        ),
      );

      return;
    }
    context
        .read<IoBrokerSettingsSyncService>()
        .createNewSettingsTemplate(name)
        .then((value) {
          if (value.success) {
            context.read<ConfigBloc>().add(ConfigAddedEvent());
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                duration: Duration(milliseconds: 700),
                content: Text("Successfully added"),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                duration: Duration(milliseconds: 1000),
                content: Text("Error adding"),
              ),
            );
          }
        });
    context
        .read<IoBrokerSettingsSyncService>()
        .configAddedStreamController
        .stream
        .first
        .then((value) {
          //TODO: Fetch New list
        });
  }

  _onPressed(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return _AddSettingTemplateDialog(
          onAdd: (name, context) => _onAdd(context, name),
        );
      },
    );
  }
}

class _AddSettingTemplateDialog extends StatelessWidget {
  final void Function(String name, BuildContext context) onAdd;
  final TextEditingController textEditingController = TextEditingController();

  _AddSettingTemplateDialog({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Config"),
      content: TextFormField(
        controller: textEditingController,
        decoration: const InputDecoration(labelText: "Name"),
      ),
      actions: [
        TextButton(
          onPressed: () => {Navigator.pop(context)},
          child: const Text("Cancle"),
        ),
        FilledButton(
          onPressed: () => onAdd(textEditingController.text, context),
          child: const Text("Add"),
        ),
      ],
    );
  }
}

class _ConfigsListView extends StatefulWidget {
  const _ConfigsListView();

  @override
  State<_ConfigsListView> createState() => _ConfigsListViewState();
}

class _ConfigsListViewState extends State<_ConfigsListView> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConfigBloc, ConfigState>(
      builder: (context, state) {
        if (state.configs.isEmpty) {
          return Center(
            child: Padding(
              padding: AppTokens.cardPadding,
              child: Text(
                "It looks like you don't have any settings to sync",
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        }
        return ListView.separated(
          padding: AppTokens.pagePadding,
          itemCount: state.configs.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppTokens.spaceMd),
          itemBuilder: (context, index) {
            return _ConfigCard(
              preConfig: state.configs[index],
              selected: false,
            );
          },
        );
      },
    );
  }
}

class _ConfigCard extends StatelessWidget {
  final String preConfig;
  final bool selected;

  const _ConfigCard({required this.preConfig, required this.selected});

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    return Card(
      color: selected ? cs.primaryContainer : null,
      child: Padding(
        padding: AppTokens.cardPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(preConfig, style: context.textTheme.titleMedium),
            const SizedBox(height: AppTokens.spaceMd),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => showDialog(
                      context: context,
                      builder: (c) => _ConfigLoadingDialog(
                        preConfig: preConfig,
                        upload: true,
                      ),
                    ),
                    icon: const Icon(Icons.upload_rounded, size: 18),
                    label: const Text("Upload Settings"),
                  ),
                ),
                const SizedBox(width: AppTokens.spaceMd),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => showDialog(
                      context: context,
                      builder: (c) => _ConfigLoadingDialog(
                        preConfig: preConfig,
                        upload: false,
                      ),
                    ),
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text("Load"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void showSuccessSnackBar(context, text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 700),
        content: Text(text),
      ),
    );
  }
}

class _ConfigLoadingDialog extends StatefulWidget {
  final String preConfig;
  final bool upload;

  const _ConfigLoadingDialog({required this.preConfig, required this.upload});

  @override
  State<_ConfigLoadingDialog> createState() => _ConfigLoadingDialogState();
}

class _ConfigLoadingDialogState extends State<_ConfigLoadingDialog> {
  bool widgets = true;
  bool screens = true;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Choose what to load: ${widget.preConfig}"),
      content: Row(
        children: [
          Expanded(
            child: buildSelectionCardCard(
              name: "Screens",
              iconData: Icons.add_to_home_screen_outlined,
              selected: screens,
              onTap: () => setState(() {
                screens = !screens;
              }),
            ),
          ),
          const SizedBox(width: AppTokens.spaceMd),
          Expanded(
            child: buildSelectionCardCard(
              name: "Widgets",
              iconData: Icons.widgets_outlined,
              selected: widgets,
              onTap: () => setState(() {
                widgets = !widgets;
              }),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        FilledButton.icon(
          onPressed: widget.upload ? upload : load,
          icon: Icon(
            widget.upload ? Icons.upload_rounded : Icons.download_rounded,
            size: 18,
          ),
          label: Text(widget.upload ? "Upload" : "Load"),
        ),
      ],
    );
  }

  Card buildSelectionCardCard({
    required String name,
    bool selected = true,
    required VoidCallback onTap,
    required IconData iconData,
  }) {
    final cs = context.colorScheme;
    return Card(
      color: selected ? cs.primaryContainer.withValues(alpha: 0.55) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        side: BorderSide(
          color: selected ? cs.primary : Theme.of(context).dividerColor,
          width: selected ? 1.5 : AppTokens.borderWidth,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.spaceMd,
            vertical: AppTokens.spaceLg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                iconData,
                size: 28,
                color: selected ? cs.primary : cs.onSurfaceVariant,
              ),
              const SizedBox(height: AppTokens.spaceSm),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelLarge?.copyWith(
                        color: selected ? cs.onPrimaryContainer : cs.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTokens.spaceXs),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 18,
                    color: selected ? cs.primary : cs.onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void load() {
    final messenger = ScaffoldMessenger.of(context);
    final syncService = context.read<IoBrokerSettingsSyncService>();
    final screenRepository = context.read<ScreenRepository>();
    Navigator.pop(context);
    syncService.loadedSuccessStreamController.stream.first.then((value) {
      screenRepository.reload();
      showSuccessSnackBar(messenger, "Loaded");
    });
    syncService.getTemplateSettings(
      widget.preConfig,
      screen: screens,
      widget: widgets,
    );
  }

  void upload() {
    final messenger = ScaffoldMessenger.of(context);
    final syncService = context.read<IoBrokerSettingsSyncService>();
    Navigator.pop(context);
    syncService.uploadSuccessStreamController.stream.first.then(
      (value) => showSuccessSnackBar(messenger, "Uploaded"),
    );
    syncService.uploadSettings(
      widget.preConfig,
      screen: screens,
      widget: widgets,
    );
  }

  void showSuccessSnackBar(ScaffoldMessengerState messenger, String text) {
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 700),
        content: Text(text),
      ),
    );
  }
}

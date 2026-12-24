import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/widgets/view/settings/templates/icon_picker.dart';
import 'package:smart_home/l10n/app_localizations.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/screen/screen.dart';
import 'package:smart_home/screen/view/screen_tile.dart';
import 'package:smart_home/services/service_container.dart';
import 'package:smart_home/settings/screen_setting/screen_list/cubit/screen_list_cubit.dart';
import 'package:smart_home/ui/app_primitives.dart';
import 'package:smart_home/ui/app_tokens.dart';
import 'package:smart_home/utils/icon_data_wrapper.dart';
import '../../../../utils/list_status.dart';

class ScreenListPage extends StatelessWidget {
  const ScreenListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.screenSettingsPageTitle),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            icon: const Icon(Icons.home_outlined),
          ),
        ],
      ),
      body: BlocProvider(
        create: (_) =>
            ScreenListCubit(screenManager: context.read<ScreenRepository>())
              ..fetchList(),
        child: const ScreenListView(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (c) => ScreenAddPage(
                screenManager: context.read<ScreenRepository>(),
              ),
            ),
          );
        },
        tooltip: "Neues Gerät Hinzufügen",
        child: const Icon(Icons.add),
      ),
    );
  }
}

class ScreenListView extends StatelessWidget {
  const ScreenListView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ScreenListCubit>().state;
    switch (state.status) {
      case ListStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case ListStatus.failure:
        return const Center(child: Text("Ups da ist ein fehler aufgetreten"));
      case ListStatus.success:
        return ScreensView(screens: state.screens);
    }
  }
}

class ScreensView extends StatelessWidget {
  final List<Screen> screens;

  const ScreensView({super.key, required this.screens});

  @override
  Widget build(BuildContext context) {
    return screens.isEmpty
        ? const Center(child: Text("Es konnten keine screens gefunden werden"))
        : ReorderableListView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spaceLg,
              AppTokens.spaceMd,
              AppTokens.spaceLg,
              88,
            ),
            itemCount: screens.length,
            itemBuilder: (BuildContext c, int index) => Padding(
              key: ValueKey(screens[index]),
              padding: const EdgeInsets.only(bottom: AppTokens.spaceSm),
              child: Dismissible(
                background: DeleteSwipeBackground(
                  alignment: Alignment.centerLeft,
                  borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                ),
                secondaryBackground: DeleteSwipeBackground(
                  alignment: Alignment.centerRight,
                  borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                ),
                direction: DismissDirection.endToStart,
                onDismissed: (d) => {
                  context.read<ScreenRepository>().removeScreen(screens[index]),
                },
                key: ValueKey(screens[index]),
                child: Card(
                  child: ScreenListTile(
                    screen: screens[index],
                    screenManager: context.read<ScreenRepository>(),
                  ),
                ),
              ),
            ),
            onReorder: (oldIndex, newIndex) {
              context.read<ScreenRepository>().reorderScreen(
                oldIndex: oldIndex,
                newIndex: newIndex,
              );
            },
          );
  }
}

class ScreenAddPage extends StatefulWidget {
  final ScreenRepository screenManager;

  const ScreenAddPage({super.key, required this.screenManager});

  @override
  State<ScreenAddPage> createState() => _ScreenAddPageState();
}

class _ScreenAddPageState extends State<ScreenAddPage> {
  TextEditingController nameController = TextEditingController();

  IconWrapper? currentIconWrapper = const IconWrapper(
    iconDataType: IconDataType.flutterIcons,
    iconData: Icons.home,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.screenAddPageTitle),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: save,
        child: const Icon(Icons.save),
      ),
      body: ListView(
        padding: AppTokens.pagePadding,
        children: [
          SettingsSection(
            showDividers: false,
            contentPadding: AppTokens.cardPadding,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Name",
                  hintText: "Name",
                ),
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: AppTokens.spaceMd),
              IconPickerTemplate(
                onChange: (IconWrapper? iconWrapper) {
                  currentIconWrapper = iconWrapper;
                },
                selected:
                    currentIconWrapper ??
                    const IconWrapper(
                      iconDataType: IconDataType.flutterIcons,
                      iconData: Icons.home,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void save() {
    String name = nameController.text;

    widget.screenManager.addScreen(
      Screen(
        id: ServiceContainer.randomString(12),
        name: name,
        iconWrapper:
            currentIconWrapper ??
            const IconWrapper(
              iconDataType: IconDataType.flutterIcons,
              iconData: Icons.home,
            ),
        index: 1,
        widgetTemplates: [],
        enabled: true,
      ),
    );
    Navigator.pop(context);
  }
}

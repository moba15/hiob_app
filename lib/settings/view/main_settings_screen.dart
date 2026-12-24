import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:smart_home/changelog/view/changelog_view.dart';
import 'package:smart_home/custom_theme/settings/custom_theme_settings_page.dart';
import 'package:smart_home/l10n/app_localizations.dart' show AppLocalizations;
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/services/logging/logging_service.dart';
import 'package:smart_home/services/metadata/metadata_service.dart';
import 'package:smart_home/settings/config_settings/view/config_settings_page.dart';
import 'package:smart_home/settings/documenation/documentation_view.dart';
import 'package:smart_home/settings/general_settings/view/general_settings_page.dart';
import 'package:smart_home/settings/ioBroker_settings/view/iobroker_settings_page.dart';
import 'package:smart_home/settings/notification_settings/notification_settings_page.dart';
import 'package:smart_home/settings/view/screen_setting_screen.dart';
import 'package:smart_home/ui/app_primitives.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';
import 'package:smart_home/ui/app_tokens.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../widget_settings/widget_template_settings/view/widget_template_list_page.dart';

class MainSettingsScreen extends StatelessWidget {
  const MainSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final semantic = context.semanticColors;

    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        padding: AppTokens.pagePadding,
        children: [
          SettingsSection(
            title: "Dashboard",
            children: [
              ListTile(
                title: Text(l10n.settings_page_screen_setting),
                leading: const AppIconBadge(
                  icon: Icon(Icons.add_to_home_screen_outlined),
                ),
                trailing: const SettingsChevron(),
                onTap: () => {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ScreenListSettingsScreen(
                        screenManager: context.read<ScreenRepository>(),
                      ),
                    ),
                  ),
                },
              ),
              ListTile(
                title: Text(l10n.settings_page_widget_setting),
                leading: const AppIconBadge(icon: Icon(Icons.widgets_outlined)),
                trailing: const SettingsChevron(),
                onTap: () => {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WidgetTemplateListPage(
                        customWidgetManager: context
                            .read<CustomWidgetRepository>(),
                      ),
                    ),
                  ),
                },
              ),
              ListTile(
                title: Text(l10n.custom_theme_settings_page_title),
                leading: const AppIconBadge(icon: Icon(Icons.palette_outlined)),
                trailing: const SettingsChevron(),
                onTap: () => {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CustomThemeSettingsPage(),
                    ),
                  ),
                },
              ),
            ],
          ),
          const Gap(AppTokens.spaceLg),
          SettingsSection(
            title: "System & Sync",
            children: [
              ListTile(
                title: Text(l10n.settings_page_iobroker_settings),
                leading: const AppIconBadge(icon: Icon(Icons.stream_rounded)),
                trailing: const SettingsChevron(),
                onTap: () => {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const IoBrokerSettingsPage(),
                    ),
                  ),
                },
              ),
              ListTile(
                title: Text(l10n.settings_page_general_settings),
                leading: const AppIconBadge(
                  icon: Icon(Icons.settings_outlined),
                ),
                trailing: const SettingsChevron(),
                onTap: () => {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const GeneralSettingsPage(),
                    ),
                  ),
                },
              ),
              ListTile(
                title: Text(l10n.settings_page_config_sync),
                leading: const AppIconBadge(
                  icon: Icon(Icons.cloud_sync_outlined),
                ),
                trailing: const SettingsChevron(),
                onTap: () => {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ConfigSettingsPage(),
                    ),
                  ),
                },
              ),
              ListTile(
                title: Row(
                  children: [
                    const Text("Notifications"),
                    const Gap(AppTokens.spaceSm),
                    StatusPill(
                      label: "beta",
                      backgroundColor: semantic.successContainer,
                      foregroundColor: semantic.onSuccessContainer,
                    ),
                  ],
                ),
                leading: const AppIconBadge(
                  icon: Icon(Icons.notifications_outlined),
                ),
                trailing: const SettingsChevron(),
                onTap: () => {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationSettingsPage(),
                    ),
                  ),
                },
              ),
            ],
          ),
          const Gap(AppTokens.spaceLg),
          SettingsSection(
            title: "About",
            children: [
              ListTile(
                title: const Text("Documenation"),
                leading: const AppIconBadge(
                  icon: Icon(Icons.menu_book_outlined),
                ),
                trailing: const SettingsChevron(),
                onTap: () => {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return const DocumentationView(
                          currentPage: "README.md",
                        );
                      },
                    ),
                  ),
                },
              ),
              ListTile(
                title: const Text("Changelog"),
                leading: const AppIconBadge(icon: Icon(Icons.history_rounded)),
                trailing: const SettingsChevron(),
                onTap: () => {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return ChangeLogScreen();
                      },
                    ),
                  ),
                },
              ),
              ListTile(
                title: const Text("License Page"),
                leading: const AppIconBadge(icon: Icon(Icons.gavel_outlined)),
                trailing: const SettingsChevron(),
                onTap: () => {
                  showLicensePage(
                    context: context,
                    applicationName: "HIoB",
                    applicationVersion: context.read<MetadataService>().version,
                    applicationLegalese: "MPL-2.0 license",
                    applicationIcon: const Icon(Icons.smartphone_sharp),
                  ),
                },
              ),
              ListTile(
                title: const Text("Logs"),
                leading: const AppIconBadge(
                  icon: Icon(Icons.receipt_long_outlined),
                ),
                trailing: const SettingsChevron(),
                onTap: () => {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => TalkerScreen(
                        talker: context.read<LoggingService>().talker,
                      ),
                    ),
                  ),
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

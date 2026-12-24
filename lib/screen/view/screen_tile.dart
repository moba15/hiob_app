import 'package:flutter/material.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/settings/screen_setting/screen_list/view/screen_edit_page.dart';
import 'package:smart_home/ui/app_primitives.dart';

import '../screen.dart';

class ScreenListTile extends StatelessWidget {
  final Screen screen;
  final ScreenRepository screenManager;
  final bool selected;

  const ScreenListTile({
    super.key,
    required this.screen,
    required this.screenManager,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: ValueKey(screen.name),
      selected: selected,
      leading: AppIconBadge(icon: screen.iconWrapper.icon),
      title: Text(screen.name),
      trailing: const SettingsChevron(),
      onTap: () => {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ScreenEditPage(screen: screen, screenManager: screenManager),
          ),
        ),
      },
    );
  }
}

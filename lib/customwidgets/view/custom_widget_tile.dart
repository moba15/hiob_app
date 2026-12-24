import 'package:flutter/material.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/widgets/group/custom_group_widget.dart';
import 'package:smart_home/customwidgets/widgets/group/view/settings/custom_group_widget_settings.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/ui/app_primitives.dart';

import '../../settings/widget_settings/widget_template_settings/view/template_add_edit_page.dart';

class CustomWidgetTemplateTile extends StatelessWidget {
  final CustomWidget customWidget;
  final CustomWidgetRepository customWidgetManager;
  final Function(CustomWidget)? onSave;
  final bool selectedMode;
  final bool selected;
  //Set null if no selection should be supported
  final Function()? toggleSelect;
  const CustomWidgetTemplateTile({
    super.key,
    required this.customWidget,
    required this.customWidgetManager,
    required this.toggleSelect,
    this.selectedMode = false,
    this.selected = false,
    this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    WidgetType? type = WidgetType.values.firstWhere(
      (element) => element.name == customWidget.type?.name,
    );
    return ListTile(
      title: Text(customWidget.name),
      trailing: const SettingsChevron(),
      subtitle: Text(type.name),
      selected: selected,
      leading: selectedMode
          ? Checkbox(
              value: selected,
              onChanged: (_) {
                if (toggleSelect != null) {
                  toggleSelect!();
                }
              },
            )
          : null,
      onLongPress: toggleSelect,
      onTap: () {
        if (selectedMode) {
          if (toggleSelect != null) {
            toggleSelect!();
          }
          return;
        }
        if (customWidget is CustomGroupWidget) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (c) => CustomGroupWidgetSettingsPage(
                customGroupWidget: customWidget as CustomGroupWidget,
              ),
            ),
          );
          return;
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (c) => TemplateAddPage(
              customWidgetManager: customWidgetManager,
              preSelectedTemplate: customWidget,
              onSave: onSave,
            ),
          ),
        );
      },
    );
  }
}

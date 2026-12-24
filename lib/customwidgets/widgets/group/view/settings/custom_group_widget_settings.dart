// ignore_for_file: must_be_immutable

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/divisionline/custom_divisionline_widget.dart';
import 'package:smart_home/customwidgets/view/custom_widget_tile.dart';
import 'package:smart_home/customwidgets/widgets/group/custom_group_widget.dart';
import 'package:smart_home/customwidgets/widgets/group/view/cutsom_group_widget_tile.dart';
import 'package:smart_home/customwidgets/widgets/view/settings/templates/icon_picker.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/utils/app_locallization_shortcut.dart';
import 'package:smart_home/utils/icon_data_wrapper.dart';
import 'package:smart_home/settings/general_settings/view/template_adder.dart';

String _masterSwitchTypeLabel(GroupWidgetMasterSwitchType type) {
  return switch (type) {
    GroupWidgetMasterSwitchType.none => "Disabled",
    GroupWidgetMasterSwitchType.switchAny => "Any on",
    GroupWidgetMasterSwitchType.switchAll => "All on",
  };
}

class CustomGroupWidgetSettingsPage extends StatelessWidget {
  final CustomGroupWidget customGroupWidget;

  late CustomGroupWidget clone;
  CustomGroupWidgetSettingsPage({super.key, required this.customGroupWidget}) {
    clone = customGroupWidget.clone();
  }

  @override
  Widget build(BuildContext context) {
    final screenManager = context.read<ScreenRepository>();
    return TemplateAdder(
      title: getAppLocalizations(context).group_edit_page_title,
      name: clone.name ?? "",
      toggle: toggleWidget(context),
      isSaved: _isSaved,
      save: (n) => _save(n, screenManager: screenManager),
      addGroup: _addGroup,
      addLine: _addLine,
      addTemplates: _addTemplates,
      screenManager: context.read<ScreenRepository>(),
      reorderTemplate: _reorderTemplate,
      removeTemplate: _removeTemplate,
      templates: clone.templates,
      currentIconWrapper: clone.iconWrapper,
      iconDataChange: _iconChange,
    );
  }

  Widget toggleWidget(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CheckboxListTile(
              onChanged: (value) {
                setState(() {
                  clone.isExtended = value ?? true;
                });
              },
              value: clone.isExtended,
              title: Text(getAppLocalizations(context).expanded),
              secondary: const Icon(Icons.expand),
            ),
            ListTile(
              leading: const Icon(Icons.toggle_on),
              title: const Text("Master Switch"),
              trailing: DropdownButton<GroupWidgetMasterSwitchType>(
                value: clone.masterSwitchType,
                items: GroupWidgetMasterSwitchType.values
                    .map(
                      (type) => DropdownMenuItem<GroupWidgetMasterSwitchType>(
                        value: type,
                        child: Text(_masterSwitchTypeLabel(type)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    clone.masterSwitchType = value;
                  });
                },
              ),
            ),
          ],
        );
      },
    );
  }

  bool _isSaved() {
    if (jsonEncode(clone.toJson()) != jsonEncode(customGroupWidget.toJson())) {
      return false;
    }
    return true;
  }

  void _save(String name, {required final ScreenRepository screenManager}) {
    customGroupWidget.name = name;
    customGroupWidget.templates = clone.templates;
    customGroupWidget.isExtended = clone.isExtended;
    customGroupWidget.iconWrapper = clone.iconWrapper;
    customGroupWidget.masterSwitchType = clone.masterSwitchType;
    screenManager.update();
  }

  void _addTemplates(List<CustomWidget> templates) {
    clone.addTemplates(templates);
  }

  void _addGroup(CustomGroupWidget customGroupWidget) {
    clone.addGroup(customGroupWidget);
  }

  void _addLine(CustomDivisionlineWidget line) {
    clone.addLine(line);
  }

  void _reorderTemplate(int oldIndex, int newIndex) {
    clone.reorder(oldIndex: oldIndex, newIndex: newIndex);
  }

  void _removeTemplate(int index) {
    clone.removeTemplateAtIndex(index);
  }

  void _iconChange(IconWrapper? iconWrapper) {
    clone.iconWrapper = iconWrapper;
  }
}

class CustomGroupWidgetSettings extends CustomWidgetSettingStatefulWidget {
  final CustomGroupWidget customGroupWidget;
  final Stream? stream;
  const CustomGroupWidgetSettings({
    super.key,
    required this.customGroupWidget,
    this.stream,
  });

  @override
  State<CustomGroupWidgetSettings> createState() =>
      _CustomGroupWidgetSettingsState();

  @override
  CustomWidget get customWidget => customGroupWidget;

  @override
  bool validate() {
    return customGroupWidget.name.isNotEmpty;
  }

  @override
  List<GlobalKey<State<StatefulWidget>>> get showKeys =>
      throw UnimplementedError();
}

class _CustomGroupWidgetSettingsState extends State<CustomGroupWidgetSettings> {
  final TextEditingController _nameController = TextEditingController();
  StreamSubscription? _streamSub;
  @override
  void initState() {
    _nameController.text = widget.customGroupWidget.name;
    _streamSub = widget.stream?.listen((event) {
      setState(() {
        if (event is List<dynamic>) {
          List<dynamic> e = event;
          widget.customGroupWidget.addTemplates(List<CustomWidget>.from(e));
        } else {
          // widget.customGroupWidget.addLine(event);
        }
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    _streamSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customWidgetManager = context.read<CustomWidgetRepository>();
    return Column(
      children: [
        TextField(
          onChanged: (v) => widget.customGroupWidget.name = v,
          controller: _nameController,
          style: const TextStyle(fontSize: 16),
          decoration: const InputDecoration(labelText: "Group Name"),
        ),
        Container(height: 15),
        IconPickerTemplate(
          onChange: (d) => {
            if (d == null) widget.customGroupWidget.iconWrapper == null,
            if (d != null) widget.customGroupWidget.iconWrapper = d,
          },
          reset: true,
          selected: widget.customGroupWidget.iconWrapper ?? const IconWrapper(),
        ),
        Row(
          children: [
            const Text("Expanded: ", style: TextStyle(fontSize: 17)),
            Checkbox(
              visualDensity: VisualDensity.compact,
              onChanged: (v) {
                setState(() {
                  widget.customGroupWidget.isExtended = v ?? false;
                });
              },
              value: widget.customGroupWidget.isExtended,
            ),
          ],
        ),
        Row(
          children: [
            const Text("Master Switch: ", style: TextStyle(fontSize: 17)),
            DropdownButton<GroupWidgetMasterSwitchType>(
              value: widget.customGroupWidget.masterSwitchType,
              items: GroupWidgetMasterSwitchType.values
                  .map(
                    (type) => DropdownMenuItem<GroupWidgetMasterSwitchType>(
                      value: type,
                      child: Text(_masterSwitchTypeLabel(type)),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() {
                  widget.customGroupWidget.masterSwitchType = v;
                });
              },
            ),
          ],
        ),
        Row(
          children: [
            const Text("Templates:", style: TextStyle(fontSize: 17)),
            Container(width: 16),
          ],
        ),
        Expanded(
          child: ReorderableListView.builder(
            onReorder: (oldIndex, newIndex) {
              setState(() {
                widget.customGroupWidget.reorder(
                  oldIndex: oldIndex,
                  newIndex: newIndex,
                );
              });
            },
            itemCount: widget.customGroupWidget.templates.length,
            itemBuilder: (BuildContext context, int index) {
              final item = widget.customGroupWidget.templates[index];
              if (item is CustomGroupWidget) {
                return Dismissible(
                  onDismissed: (d) {
                    setState(() {
                      widget.customGroupWidget.removeTemplate(item);
                    });
                  },
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(left: 10.0, right: 20.0),
                      child: const Icon(Icons.delete_forever),
                    ),
                  ),
                  secondaryBackground: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(left: 10.0, right: 20.0),
                      child: const Icon(Icons.delete_forever),
                    ),
                  ),
                  direction: DismissDirection.endToStart,
                  key: ValueKey(item.id),
                  child: CustomGroupWidgetTile(customGroupWidget: item),
                );
              } else if (item is CustomDivisionlineWidget) {
                return Dismissible(
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(left: 10.0, right: 20.0),
                      child: const Icon(Icons.delete_forever),
                    ),
                  ),
                  secondaryBackground: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(left: 10.0, right: 20.0),
                      child: const Icon(Icons.delete_forever),
                    ),
                  ),
                  direction: DismissDirection.endToStart,
                  onDismissed: (d) {
                    setState(() {
                      widget.customGroupWidget.removeTemplate(item);
                    });
                  },
                  key: ValueKey(item),
                  child: ListTile(
                    title: const Text("Line"),
                    subtitle: Text("Thickness: ${item.thickness}"),
                  ),
                );
              } else if (item is CustomWidget) {
                return Dismissible(
                  onDismissed: (d) {
                    setState(() {
                      widget.customGroupWidget.removeTemplate(item);
                    });
                  },
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(left: 10.0, right: 20.0),
                      child: const Icon(Icons.delete_forever),
                    ),
                  ),
                  secondaryBackground: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(left: 10.0, right: 20.0),
                      child: const Icon(Icons.delete_forever),
                    ),
                  ),
                  direction: DismissDirection.endToStart,
                  key: ValueKey(item.id),
                  child: CustomWidgetTemplateTile(
                    toggleSelect: () => {},
                    customWidget: item,
                    customWidgetManager: customWidgetManager,
                  ),
                );
              } else {
                return SizedBox.shrink(key: ValueKey(index));
              }
            },
          ),
        ),
      ],
    );
  }
}

class AddTemplateAlertDialog extends StatefulWidget {
  final CustomGroupWidget customGroupWidget;
  final ScreenRepository screenManager;
  final Function(List<CustomWidget>) onAdded;
  const AddTemplateAlertDialog({
    super.key,
    required this.customGroupWidget,
    required this.screenManager,
    required this.onAdded,
  });

  @override
  State<AddTemplateAlertDialog> createState() => _AddTemplateAlertDialogState();
}

class _AddTemplateAlertDialogState extends State<AddTemplateAlertDialog> {
  List<CustomWidget> selected = [];

  @override
  Widget build(BuildContext context) {
    final customWidgetManager = context.read<CustomWidgetRepository>();
    List<CustomWidget> templates = List.of(customWidgetManager.templates);
    templates.removeWhere(
      (element) => widget.customGroupWidget.templates.contains(element),
    );
    return AlertDialog(
      title: const Text("Select Widget Template"),
      actions: [
        TextButton(onPressed: cancel, child: const Text("Cancel")),
        TextButton(onPressed: add, child: const Text("Add")),
      ],
      content: SizedBox(
        child: Column(
          children: [
            for (WidgetType type in WidgetType.values.where(
              (element) => element.name != WidgetType.group.name,
            ))
              if (templates.any((element) => element.type?.name == type.name))
                ExpansionTile(
                  title: Text(
                    "${type.name} (${templates.where((element) => element.type?.name == type.name).length})",
                  ),
                  children: [
                    for (CustomWidget t in templates.where(
                      (element) => element.type?.name == type.name,
                    ))
                      ListTile(
                        selected: selected.contains(t),
                        leading: Checkbox(
                          onChanged: (bool? value) {
                            setState(() {
                              if (value == true) {
                                selected.add(t);
                              } else {
                                selected.remove(t);
                              }
                            });
                          },
                          value: selected.contains(t),
                        ),
                        title: Text(t.name),
                        subtitle: Text(t.type?.name ?? "Error"),
                      ),
                  ],
                ),
          ],
        ),
      ),
      scrollable: true,
    );
  }

  void add() {
    widget.onAdded(selected);
    Navigator.pop(context);
  }

  void cancel() {
    Navigator.pop(context);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/divisionline/custom_divisionline_widget.dart';
import 'package:smart_home/customwidgets/view/custom_widget_tile.dart';
import 'package:smart_home/customwidgets/widgets/group/custom_group_widget.dart';
import 'package:smart_home/customwidgets/widgets/group/view/cutsom_group_widget_tile.dart';
import 'package:smart_home/customwidgets/widgets/view/settings/templates/icon_picker.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/services/service_container.dart';
import 'package:smart_home/settings/screen_setting/screen_list/cubit/screen_list_cubit.dart';
import 'package:smart_home/ui/app_primitives.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';
import 'package:smart_home/ui/app_tokens.dart';
import 'package:smart_home/utils/app_locallization_shortcut.dart';
import 'package:smart_home/utils/icon_data_wrapper.dart';
import 'package:smart_home/utils/widgets/template_adder/template_adder.dart';

class TemplateAdder extends StatefulWidget {
  final String title;
  final String name;
  final Widget? toggle;
  final bool Function() isSaved;
  final Function(String name) save;
  final Function(List<CustomWidget>) addTemplates;
  final IconWrapper? currentIconWrapper;
  final Function(CustomDivisionlineWidget) addLine;
  final Function(CustomGroupWidget) addGroup;
  final Function(int oldIndex, int newIndex) reorderTemplate;
  final Function(int index) removeTemplate;
  final Function(IconWrapper? newIconWrapper) iconDataChange;
  final ScreenRepository screenManager;
  //!Change to call by refernce for better performance
  final List<dynamic> templates;
  const TemplateAdder({
    super.key,
    required this.title,
    required this.name,
    required this.toggle,
    required this.isSaved,
    required this.save,
    required this.addGroup,
    required this.addLine,
    required this.addTemplates,
    required this.currentIconWrapper,
    required this.screenManager,
    required this.reorderTemplate,
    required this.removeTemplate,
    required this.templates,
    required this.iconDataChange,
  });

  @override
  State<TemplateAdder> createState() => _TemplateAdderState();
}

class _TemplateAdderState extends State<TemplateAdder> {
  TextEditingController nameController = TextEditingController();
  IconWrapper? currentIconWrapper;
  bool? enabled;

  @override
  void initState() {
    nameController.text = widget.name;
    currentIconWrapper = widget.currentIconWrapper;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          actions: [
            IconButton(
              onPressed: () {
                if (!_isSaved()) {
                  showDialog(
                    context: context,
                    builder: (_) => _SaveDialog(
                      onSave: () => {
                        _save(),
                        Navigator.popUntil(context, (route) => route.isFirst),
                      },
                      cancel: () =>
                          Navigator.popUntil(context, (route) => route.isFirst),
                    ),
                  );
                  return;
                }
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              icon: const Icon(Icons.home_outlined),
            ),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).dividerColor,
                width: AppTokens.borderWidth,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.spaceLg,
                vertical: AppTokens.spaceMd,
              ),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: addTemplate,
                    tooltip: "Add widget",
                    icon: const Icon(Icons.add_rounded),
                  ),
                  const SizedBox(width: AppTokens.spaceSm),
                  IconButton.filledTonal(
                    onPressed: addGroup,
                    tooltip: "Add group",
                    icon: const Icon(Icons.group_add_outlined),
                  ),
                  const SizedBox(width: AppTokens.spaceSm),
                  IconButton.filledTonal(
                    onPressed: addLine,
                    tooltip: "Add divider",
                    icon: const Icon(Icons.splitscreen_outlined),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: () => {_save(), Navigator.pop(context)},
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: Text(getAppLocalizations(context).save),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppTokens.spaceMd),
              Card(
                child: Padding(
                  padding: AppTokens.cardPadding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(labelText: "Name"),
                        keyboardType: TextInputType.text,
                      ),
                      const SizedBox(height: AppTokens.spaceMd),
                      IconPickerTemplate(
                        onChange: (IconWrapper? iconWrapper) {
                          widget.iconDataChange(iconWrapper);
                        },
                        selected: currentIconWrapper ?? const IconWrapper(),
                      ),
                      if (widget.toggle != null) ...[
                        const SizedBox(height: AppTokens.spaceXs),
                        widget.toggle!,
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.spaceMd),
              Expanded(
                child: BlocProvider(
                  create: (_) =>
                      ScreenListCubit(screenManager: widget.screenManager),
                  child: WidgetTemplateListPage(
                    screenManager: widget.screenManager,
                    widgetTemplates: widget.templates,
                    onReorder: widget.reorderTemplate,
                    removeTemplate: widget.removeTemplate,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      onWillPop: () async {
        if (!_isSaved()) {
          showDialog(
            context: context,
            builder: (_) => _SaveDialog(
              onSave: () => {_save(), Navigator.pop(context)},
              cancel: () => Navigator.pop(context),
            ),
          );
          return false;
        }
        return true;
      },
    );
  }

  bool _isSaved() {
    return widget.isSaved();
  }

  void _save() {
    widget.save(nameController.text);
  }

  void addTemplate() {
    //widget.screen.addWidgetTemplate(widget.screenManager, CustomWidgetTemplate(id: "id", name: "name", customWidget: CustomTextWidget(name: "", text: CustomTextAttribute(data: ""))));
    showDialog(
      context: context,
      builder: (context) => TemplateSelectionAlertDialog(
        screenManager: widget.screenManager,
        selected: widget.templates,
        onSelect: (List<CustomWidget> templates) {
          setState(() {
            widget.addTemplates(templates);
          });
        },
      ),
    );
  }

  //TODO In future: Use the Bloc pattern
  void addGroup() {
    showDialog(
      context: context,
      builder: (context) => AddGroupAlertDialog(
        onAdd: (CustomGroupWidget customGroupWidget) {
          setState(() {
            widget.addGroup(customGroupWidget);
          });
        },
      ),
    );
  }

  void addLine() {
    showDialog(
      context: context,
      builder: (context) => _AddDivisionLineTemplate(
        onAdd: (CustomDivisionlineWidget c) {
          setState(() {
            widget.addLine(c);
          });
        },
      ),
    );
  }
}

class _SaveDialog extends StatelessWidget {
  final Function onSave;
  final Function cancel;

  const _SaveDialog({required this.onSave, required this.cancel});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(getAppLocalizations(context).not_saved_alert_title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [Text(getAppLocalizations(context).want_to_exit_alert)],
      ),
      actions: [
        TextButton(
          onPressed: () => {Navigator.pop(context), cancel()},
          child: Text(getAppLocalizations(context).exit),
        ),
        TextButton(
          onPressed: () => {Navigator.pop(context), onSave()},
          child: Text(getAppLocalizations(context).save),
        ),
      ],
    );
  }
}

class AddGroupAlertDialog extends StatefulWidget {
  final Function(CustomGroupWidget) onAdd;

  const AddGroupAlertDialog({super.key, required this.onAdd});

  @override
  State<AddGroupAlertDialog> createState() => _AddGroupAlertDialogState();
}

class _AddGroupAlertDialogState extends State<AddGroupAlertDialog> {
  final TextEditingController _nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(getAppLocalizations(context).add_group_alert_title),
      actions: [
        TextButton(
          onPressed: cancel,
          child: Text(getAppLocalizations(context).cancel),
        ),
        TextButton(
          onPressed: add,
          child: Text(getAppLocalizations(context).add),
        ),
      ],
      content: TextField(
        controller: _nameController,
        decoration: InputDecoration(
          labelText: getAppLocalizations(context).group_name,
        ),
      ),
    );
  }

  void add() {
    widget.onAdd(CustomGroupWidget(name: _nameController.text));
    Navigator.pop(context);
  }

  void cancel() {
    Navigator.pop(context);
  }
}

class WidgetTemplateListPage extends StatelessWidget {
  final ScreenRepository screenManager;
  final List<dynamic> widgetTemplates;
  final Function(int oldIndex, int newIndex) onReorder;
  final Function(int index) removeTemplate;

  const WidgetTemplateListPage({
    super.key,
    required this.screenManager,
    required this.widgetTemplates,
    required this.onReorder,
    required this.removeTemplate,
  });

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      itemCount: widgetTemplates.length,
      onReorder: (int oldIndex, int newIndex) {
        onReorder(oldIndex, newIndex);
      },
      itemBuilder: (BuildContext context, int index) {
        if (widgetTemplates.length > index &&
            widgetTemplates[index] is CustomGroupWidget) {
          return Dismissible(
            key: ValueKey(widgetTemplates[index]),
            onDismissed: (d) => removeTemplate(index),
            background: const DeleteSwipeBackground(
              alignment: Alignment.centerLeft,
            ),
            secondaryBackground: const DeleteSwipeBackground(
              alignment: Alignment.centerRight,
            ),
            direction: DismissDirection.endToStart,
            child: CustomGroupWidgetTile(
              customGroupWidget: widgetTemplates[index],
            ),
          );
        } else if (widgetTemplates.length > index &&
            widgetTemplates[index] is CustomDivisionlineWidget) {
          return Dismissible(
            background: const DeleteSwipeBackground(
              alignment: Alignment.centerLeft,
            ),
            secondaryBackground: const DeleteSwipeBackground(
              alignment: Alignment.centerRight,
            ),
            direction: DismissDirection.endToStart,
            onDismissed: (d) {
              removeTemplate(index);
            },
            key: ValueKey(widgetTemplates[index]),
            child: ListTile(
              title: const Text("Line"),
              subtitle: Text(
                "Thickness: ${(widgetTemplates[index] as CustomDivisionlineWidget).thickness}",
              ),
            ),
          );
        } else if (widgetTemplates.length > index &&
            widgetTemplates[index] is CustomWidget) {
          return Dismissible(
            background: const DeleteSwipeBackground(
              alignment: Alignment.centerLeft,
            ),
            secondaryBackground: const DeleteSwipeBackground(
              alignment: Alignment.centerRight,
            ),
            direction: DismissDirection.endToStart,
            onDismissed: (d) => removeTemplate(index),
            key: ValueKey(widgetTemplates[index]),
            child: CustomWidgetTemplateTile(
              toggleSelect: null,
              customWidget: widgetTemplates[index],
              customWidgetManager: context.read<CustomWidgetRepository>(),
            ),
          );
        } else {
          return SizedBox.shrink(key: ValueKey(index));
        }
      },
    );
  }
}

class _AddDivisionLineTemplate extends StatelessWidget {
  final Function(CustomDivisionlineWidget) onAdd;
  int thickness = 2;

  _AddDivisionLineTemplate({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(getAppLocalizations(context).add_divider_alert_title),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(getAppLocalizations(context).cancel),
        ),
        TextButton(
          onPressed: () {
            onAdd(
              CustomDivisionlineWidget(
                id: ServiceContainer.randomString(12),
                thickness: thickness,
                name: 'Line (t: ' + thickness.toString() + ")",
              ),
            );
          },
          child: Text(getAppLocalizations(context).add),
        ),
      ],
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(getAppLocalizations(context).thickness),
          StatefulBuilder(
            builder: (context, setState) {
              int value = thickness;
              return Slider(
                onChanged: (v) {
                  setState(() {
                    value = v.round();
                    thickness = v.round();
                  });
                },
                max: 10,
                min: 1,
                label: value.toString(),
                divisions: 10,
                value: value.toDouble(),
              );
            },
          ),
        ],
      ),
    );
  }
}

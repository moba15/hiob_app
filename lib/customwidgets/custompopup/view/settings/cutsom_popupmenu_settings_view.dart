import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/custompopup/custom_popupmenu.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/bloc/cubit/custom_widget_bloc_cubit.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/view/custom_widget_tile.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/settings/widget_settings/widget_template_settings/view/template_add_edit_page.dart';
import 'package:smart_home/utils/theme.dart';
import 'package:smart_home/utils/widgets/template_adder/template_adder.dart';

class CustomPopupmenuSettingsView extends StatefulWidget {
  final CustomWidget customWidget;
  final CustomPopupmenu customPopupmenu;
  const CustomPopupmenuSettingsView({
    super.key,
    required this.customWidget,
    required this.customPopupmenu,
  });

  @override
  State<CustomPopupmenuSettingsView> createState() =>
      _CustomPopupmenuSettingsViewState();
}

class _CustomPopupmenuSettingsViewState
    extends State<CustomPopupmenuSettingsView> {
  late CustomWidgetBlocCubit c;
  @override
  Widget build(BuildContext context) {
    c = context.read<CustomWidgetBlocCubit>();
    final customWidgetManager = context.read<CustomWidgetRepository>();
    return Column(
      children: [
        InputFieldContainer.inputContainer(
          child: const Text("Widgets", style: TextStyle(fontSize: 15)),
        ),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          onReorder: (oldIndex, newIndex) {
            setState(() {
              widget.customPopupmenu.reorder(oldIndex, newIndex);
            });
            c.update(widget.customWidget);
          },
          children: [..._widgetList(customWidgetManager: customWidgetManager)],
        ),
        _actionButtons(customWidgetManager: customWidgetManager),
      ],
    );
  }

  List<Widget> _widgetList({
    required final CustomWidgetRepository customWidgetManager,
  }) {
    List<Widget> list = [];
    for (int i = 0; i < widget.customPopupmenu.entries.length; i++) {
      final entry = widget.customPopupmenu.entries[i];
      final key = ValueKey(
        entry.when(
          widget: (w) => 'widget_${w.id}_$i',
          reference: (ref) => 'ref_${ref}_$i',
        ),
      );
      list.add(
        Dismissible(
          key: key,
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
          onDismissed: (d) {
            setState(() {
              widget.customPopupmenu.entries.remove(entry);
              c.update(widget.customWidget);
            });
          },
          child: entry.when(
            widget: (inlineWidget) => CustomWidgetTemplateTile(
              customWidget: inlineWidget,
              customWidgetManager: customWidgetManager,
              toggleSelect: null,
              onSave: (updatedWidget) {
                setState(() {
                  final index = widget.customPopupmenu.entries.indexOf(entry);
                  if (index != -1) {
                    widget.customPopupmenu.entries[index] =
                        PopupmenuEntry.widget(updatedWidget);
                  }
                });
                c.update(widget.customWidget);
              },
            ),
            reference: (referenceId) {
              final resolvedWidget = entry.resolveWidget(customWidgetManager);
              if (resolvedWidget == null) {
                return ListTile(
                  leading: const Icon(Icons.link_off, color: Colors.orange),
                  title: const Text("Missing linked widget"),
                  subtitle: Text("ID: $referenceId"),
                );
              }
              return ListTile(
                leading: const Tooltip(
                  message: "Linked global widget",
                  child: Icon(Icons.link),
                ),
                title: Text(resolvedWidget.name),
                subtitle: Text("${resolvedWidget.type.name} • Linked"),
                trailing: const Icon(Icons.arrow_forward_ios_sharp),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (c) => TemplateAddPage(
                        customWidgetManager: customWidgetManager,
                        preSelectedTemplate: resolvedWidget,
                      ),
                    ),
                  );
                  if (mounted) {
                    setState(() {});
                  }
                },
              );
            },
          ),
        ),
      );
    }
    return list;
  }

  Widget _actionButtons({
    required final CustomWidgetRepository customWidgetManager,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          OutlinedButton.icon(
            onPressed: () =>
                _onAddPress(customWidgetManager: customWidgetManager),
            icon: const Icon(Icons.add),
            label: const Text("Add Widget"),
          ),
          OutlinedButton.icon(
            onPressed: () =>
                _onLinkExistingPress(customWidgetManager: customWidgetManager),
            icon: const Icon(Icons.link),
            label: const Text("Link Existing Widget"),
          ),
        ],
      ),
    );
  }

  void _onAddPress({
    required final CustomWidgetRepository customWidgetManager,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return TemplateAddPage(
            customWidgetManager: customWidgetManager,
            onSave: _onWidgetSave,
          );
        },
      ),
    );
  }

  void _onLinkExistingPress({
    required final CustomWidgetRepository customWidgetManager,
  }) {
    final alreadyLinkedIds = widget.customPopupmenu.entries
        .map((e) => e.when(widget: (_) => null, reference: (id) => id))
        .nonNulls
        .toSet();

    final excludedTemplates = customWidgetManager.templates
        .where(
          (t) =>
              t.id == widget.customWidget.id ||
              alreadyLinkedIds.contains(t.id),
        )
        .toList();

    final hasLinkableTemplates = customWidgetManager.templates.any(
      (t) =>
          t.type != WidgetType.group &&
          t.id != widget.customWidget.id &&
          !alreadyLinkedIds.contains(t.id),
    );

    if (!hasLinkableTemplates) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No other global widgets available to link"),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => TemplateSelectionAlertDialog(
        screenManager: customWidgetManager.screenManager,
        selected: excludedTemplates,
        filter: (t) =>
            t.id != widget.customWidget.id && !alreadyLinkedIds.contains(t.id),
        selectButton: "Link",
        onSelect: (List<CustomWidget> templates) {
          setState(() {
            for (final template in templates) {
              final entry = PopupmenuEntry.reference(template.id);
              if (!widget.customPopupmenu.entries.contains(entry)) {
                widget.customPopupmenu.entries.add(entry);
              }
            }
          });
          c.update(widget.customWidget);
        },
      ),
    );
  }

  void _onWidgetSave(CustomWidget p1) {
    setState(() {
      widget.customPopupmenu.entries.add(PopupmenuEntry.widget(p1));
    });
    c.update(widget.customWidget);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/settings/widget_settings/widget_template_settings/cubit/bloc/widget_template_list_bloc.dart';
import 'package:smart_home/settings/widget_settings/widget_template_settings/view/template_add_edit_page.dart';
import 'package:smart_home/ui/app_primitives.dart';
import 'package:smart_home/ui/app_tokens.dart';
import 'package:smart_home/utils/app_locallization_shortcut.dart';
import 'package:smart_home/utils/widgets/template_adder/template_adder.dart';

import '../../../../customwidgets/view/custom_widget_tile.dart';
import '../../../../utils/list_status.dart';

class WidgetTemplateListPage extends StatelessWidget {
  final CustomWidgetRepository customWidgetManager;

  const WidgetTemplateListPage({super.key, required this.customWidgetManager});

  @override
  Widget build(BuildContext context) {
    WidgetTemplateListBloc bloc = WidgetTemplateListBloc(
      customWidgetManager: customWidgetManager,
    )..fetchList();
    return BlocProvider(
      create: (_) => bloc,
      child: Scaffold(
        appBar: const _WidgetTemplateListAppBar(),
        body: const _WidgetTemplateListView(),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (c) =>
                    TemplateAddPage(customWidgetManager: customWidgetManager),
              ),
            );
          },
          tooltip: "Neues Template hinzufügen",
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _WidgetTemplateListAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const _WidgetTemplateListAppBar();

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<WidgetTemplateListBloc>();

    return AppBar(
      title: Text(getAppLocalizations(context).settings_page_widget_setting),
      actions: _getActions(bloc, context),
    );
  }

  List<Widget> _getActions(WidgetTemplateListBloc bloc, BuildContext context) {
    if (!bloc.state.toggleSelection) {
      return [
        IconButton(
          onPressed: () {
            Navigator.popUntil(context, (route) => route.isFirst);
          },
          icon: const Icon(Icons.home_outlined),
        ),
      ];
    }
    IconButton deleteSelected = IconButton(
      onPressed: () => _removeSelectedWidgets(bloc),
      icon: const Icon(Icons.delete_forever),
    );

    IconButton copySelected = IconButton(
      onPressed: () => _copySelectedWidgets(bloc),
      icon: const Icon(Icons.copy_all),
    );

    IconButton selectAll = IconButton(
      onPressed: () {
        bloc.add(const WidgetTemplateSelectAllEvent());
      },
      icon: const Icon(Icons.select_all),
    );

    return [selectAll, copySelected, deleteSelected];
  }

  void _removeSelectedWidgets(WidgetTemplateListBloc bloc) {
    bloc.add(WidgetTemplateDeletSelectedEvent());
  }

  void _copySelectedWidgets(WidgetTemplateListBloc bloc) {
    bloc.add(WidgetTemplateCopySelectedEvent());
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _WidgetTemplateListView extends StatelessWidget {
  const _WidgetTemplateListView();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WidgetTemplateListBloc>().state;
    switch (state.status) {
      case ListStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case ListStatus.failure:
        return const Center(child: Text("Ups da ist ein fehler aufgetreten"));
      case ListStatus.success:
        return TemplatesView(templates: state.templates);
    }
  }
}

class TemplatesView extends StatefulWidget {
  final Map<CustomWidget, bool> templates;

  const TemplatesView({super.key, required this.templates});

  @override
  State<TemplatesView> createState() => _TemplatesViewState();
}

class _TemplatesViewState extends State<TemplatesView> {
  List<WidgetType> types = [];
  bool selectionMode = false;

  @override
  void initState() {
    types.addAll(WidgetType.values);
    types.removeWhere(
      (type) => !widget.templates.keys.any(
        (template) => template.type?.name == type.name,
      ),
    );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    WidgetTemplateListBloc bloc = context.read<WidgetTemplateListBloc>();
    final sections = templates(bloc);
    return widget.templates.isEmpty
        ? Center(child: Text(getAppLocalizations(context).no_templates_found))
        : ListView.separated(
            padding: AppTokens.pagePadding,
            itemCount: sections.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppTokens.spaceMd),
            itemBuilder: (context, index) => sections[index],
          );
  }

  List<Widget> templates(WidgetTemplateListBloc bloc) {
    List<Widget> templates = [];
    for (WidgetType type in WidgetType.values) {
      List<Dismissible> children = [];
      for (CustomWidget t in widget.templates.keys.where(
        (element) => element.type?.name == type.name,
      )) {
        children.add(
          Dismissible(
            background: const DeleteSwipeBackground(
              alignment: Alignment.centerLeft,
            ),
            secondaryBackground: const DeleteSwipeBackground(
              alignment: Alignment.centerRight,
            ),
            direction: DismissDirection.endToStart,
            key: ValueKey(t),
            onDismissed: (d) => {_delete(t)},
            child: CustomWidgetTemplateTile(
              customWidget: t,
              customWidgetManager: bloc.customWidgetManager,
              selectedMode: bloc.state.toggleSelection,
              selected: bloc.state.templates[t] ?? false,
              toggleSelect: () => toogleSelect(t, bloc),
            ),
          ),
        );
      }
      final count = children.length;
      if (children.isNotEmpty) {
        templates.add(
          Card(
            child: ExpansionTile(
              title: Row(
                children: [
                  Expanded(child: Text(type.name)),
                  StatusPill(label: "$count"),
                ],
              ),
              children: children,
            ),
          ),
        );
      }
    }
    return templates;
  }

  void _delete(CustomWidget template) {
    context.read<WidgetTemplateListBloc>().customWidgetManager.removeTemplate(
      template,
    );
  }

  void toogleSelect(CustomWidget t, WidgetTemplateListBloc bloc) {
    if (!selectionMode) {
      bloc.add(const WidgetTemplateListToggleSelectionEvent(selection: true));
    }
    bloc.add(
      WidgetTemplateToggleSelectEvent(
        widget: t,
        selection: !(bloc.state.templates[t] ?? false),
      ),
    );
    widget.templates[t] = !(widget.templates[t] ?? false);
    if (!bloc.state.templates.values.contains(true)) {
      bloc.add(const WidgetTemplateListToggleSelectionEvent(selection: false));
    }
  }
}

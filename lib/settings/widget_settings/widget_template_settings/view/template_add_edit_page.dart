import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:smart_home/customwidgets/custom_theme_for_widget/widget_theme.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/custompopup/custom_popupmenu.dart';
import 'package:smart_home/customwidgets/custompopup/view/settings/cutsom_popupmenu_settings_view.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/bloc/cubit/custom_widget_bloc_cubit.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/registry/auto_settings_form.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';
import 'package:smart_home/services/service_container.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';
import 'package:smart_home/ui/app_tokens.dart';
import 'package:smart_home/utils/app_locallization_shortcut.dart';

import '../../../../repository/custom_widget_repository.dart';

class TemplateAddPage extends StatefulWidget {
  final CustomWidgetRepository customWidgetManager;
  final CustomWidget? preSelectedTemplate;
  final Function(CustomWidget)? onSave;
  final bool Function(WidgetType)? filter;

  const TemplateAddPage({
    super.key,
    required this.customWidgetManager,
    this.preSelectedTemplate,
    this.onSave,
    this.filter,
  });

  @override
  State<TemplateAddPage> createState() => _TemplateAddPageState();
}

class _TemplateAddPageState extends State<TemplateAddPage> {
  final GlobalKey _nameKey = GlobalKey();
  GlobalKey<AutoSettingsFormState> _formKey =
      GlobalKey<AutoSettingsFormState>();
  late WidgetManifest _selectedManifest;
  late CustomWidget _currentWidget;
  String? _oldJSON;
  final TextEditingController _nameController = TextEditingController();
  late CustomWidgetBlocCubit customWidgetBlocCubit;

  @override
  void initState() {
    super.initState();
    WidgetRegistry.ensureInitialized();

    final preSelected = widget.preSelectedTemplate;
    final matchedManifest = preSelected != null
        ? WidgetRegistry.getByType(preSelected.type)
        : null;

    if (preSelected != null && matchedManifest != null) {
      _selectedManifest = matchedManifest;
      _currentWidget = preSelected;
    } else {
      _selectedManifest = WidgetRegistry.getByType(WidgetType.button)!;
      _currentWidget = _selectedManifest.createDefault();
    }
    _nameController.value = TextEditingValue(text: _currentWidget.name);
    _oldJSON = jsonEncode(_currentWidget.toJson());
    customWidgetBlocCubit = CustomWidgetBlocCubit();
  }

  @override
  void dispose() {
    _nameController.dispose();
    customWidgetBlocCubit.close();
    super.dispose();
  }

  List<WidgetManifest> _availableManifests() {
    return WidgetRegistry.getAll()
        .where(
          (m) =>
              (m.widgetType != WidgetType.group &&
                  (widget.filter == null || widget.filter!(m.widgetType))) ||
              m.widgetType == _selectedManifest.widgetType,
        )
        .toList(growable: false);
  }

  Widget mainScreen(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(getAppLocalizations(context).edit_template_page_title),
        actions: [
          IconButton(
            tooltip: "Help: ${_selectedManifest.displayName}",
            onPressed: () {
              final keys = <GlobalKey>[
                _nameKey,
                ...?_formKey.currentState?.showKeys,
              ];
              if (keys.isNotEmpty) {
                ShowCaseWidget.of(context).startShowCase(keys);
              }
            },
            icon: const Icon(Icons.help_outline),
          ),
          IconButton(
            onPressed: () {
              if (!_isSaved()) {
                showDialog(
                  context: context,
                  builder: (_) => _SaveDialog(
                    onSave: () {
                      _save();
                      Navigator.popUntil(context, (route) => route.isFirst);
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
            tooltip: "Go Home",
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _save,
        child: const Icon(Icons.save),
      ),
      body: BlocProvider.value(
        value: customWidgetBlocCubit,
        child: Stack(children: [_listView()]),
      ),
    );
  }

  ListView _listView() {
    final manifests = _availableManifests();

    return ListView(
      padding: const EdgeInsets.only(top: AppTokens.spaceMd, bottom: 88),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceLg),
          child: Card(
            child: Padding(
              padding: AppTokens.cardPadding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<WidgetType>(
                    decoration: const InputDecoration(labelText: "Widget Type"),
                    items: [
                      for (final manifest in manifests)
                        DropdownMenuItem(
                          value: manifest.widgetType,
                          child: Row(
                            children: [
                              Icon(manifest.icon, size: 18),
                              const Gap(8),
                              Text(manifest.displayName),
                            ],
                          ),
                        ),
                    ],
                    initialValue: _selectedManifest.widgetType,
                    onChanged: (WidgetType? type) {
                      if (type == null) return;
                      final nextManifest = WidgetRegistry.getByType(type);
                      if (nextManifest == null) return;

                      setState(() {
                        _selectedManifest = nextManifest;
                        _formKey = GlobalKey<AutoSettingsFormState>();
                        if (widget.preSelectedTemplate != null &&
                            widget.preSelectedTemplate!.type == type) {
                          _currentWidget = widget.preSelectedTemplate!;
                        } else {
                          _currentWidget = nextManifest.createDefault()
                            ..name = _nameController.text;
                        }
                      });
                      customWidgetBlocCubit.update(_currentWidget);
                    },
                  ),
                  const Gap(AppTokens.spaceMd),
                  Showcase(
                    key: _nameKey,
                    title: "Name",
                    description: "Der Name des Templates",
                    showArrow: true,
                    child: TextField(
                      controller: _nameController,
                      onChanged: (value) {
                        _currentWidget.name = value;
                        customWidgetBlocCubit.update(_currentWidget);
                      },
                      decoration: const InputDecoration(labelText: "Name"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Gap(AppTokens.spaceMd),
        _TemplateTabBarView(
          manifest: _selectedManifest,
          customWidget: _currentWidget,
          formKey: _formKey,
        ),
        const Gap(AppTokens.spaceLg),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceLg),
          child: Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.spaceMd,
                ),
                child: Text(
                  "Preview",
                  style: context.textTheme.labelLarge?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),
        ),
        const Gap(AppTokens.spaceMd),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceLg),
          child: BlocBuilder<CustomWidgetBlocCubit, int>(
            buildWhen: (previous, current) => true,
            builder: (context, state) {
              return _preViewWidget(context);
            },
          ),
        ),
      ],
    );
  }

  Widget _preViewWidget(BuildContext context) {
    if (_selectedManifest.validateWidget(_currentWidget)) {
      return Card(
        child: _selectedManifest.buildViewWidget(_currentWidget, context),
      );
    }
    final cs = context.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spaceLg,
          vertical: AppTokens.spaceXl,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.visibility_outlined,
              size: 20,
              color: cs.onSurfaceVariant,
            ),
            const Gap(AppTokens.spaceSm),
            Flexible(
              child: Text(
                "Fill in the required fields to preview this widget",
                style: context.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (!_isSaved()) {
          showDialog(
            context: context,
            builder: (_) => _SaveDialog(
              onSave: _save,
              cancel: () => Navigator.pop(context),
            ),
          );
          return;
        }
        Navigator.pop(context);
      },
      child: ShowCaseWidget(builder: (c) => mainScreen(c)),
    );
  }

  bool _isSaved() {
    return _oldJSON == jsonEncode(_currentWidget.toJson());
  }

  void _save() {
    if (_nameController.text.isEmpty) {
      return;
    }

    if (_selectedManifest.validateWidget(_currentWidget)) {
      _currentWidget.name = _nameController.text;
      if (widget.preSelectedTemplate != null) {
        _currentWidget.id = widget.preSelectedTemplate!.id;
        if (widget.onSave == null) {
          widget.customWidgetManager.edit(template: _currentWidget);
        } else {
          widget.onSave!(_currentWidget);
        }
      } else {
        _currentWidget.id = ServiceContainer.randomString(12);
        if (widget.onSave == null) {
          widget.customWidgetManager.save(template: _currentWidget);
        } else {
          widget.onSave!(_currentWidget);
        }
      }
      Navigator.pop(context);
    }
  }
}

class _TemplateTabBarView extends StatefulWidget {
  final WidgetManifest manifest;
  final CustomWidget customWidget;
  final GlobalKey<AutoSettingsFormState> formKey;

  const _TemplateTabBarView({
    required this.manifest,
    required this.customWidget,
    required this.formKey,
  });

  @override
  State<_TemplateTabBarView> createState() => __TemplateTabBarViewState();
}

class __TemplateTabBarViewState extends State<_TemplateTabBarView>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late bool hasPopupmenu;
  late bool hasCustomTheme;
  int currentTab = 0;

  @override
  void initState() {
    super.initState();
    _initTabs();
  }

  void _initTabs() {
    hasPopupmenu = widget.customWidget.isAbleToPopupMenu;
    hasCustomTheme = widget.customWidget.hasCustomTheme;
    int length = 1;
    if (hasPopupmenu) length++;
    if (hasCustomTheme) length++;
    currentTab = 0;
    _tabController = TabController(length: length, vsync: this);
    _tabController.addListener(() {
      changeTab(_tabController.index);
    });
  }

  @override
  void didUpdateWidget(covariant _TemplateTabBarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.manifest.typeKey != widget.manifest.typeKey ||
        !identical(oldWidget.customWidget, widget.customWidget)) {
      _tabController.dispose();
      _initTabs();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [_tabBar(), _tabBody()]);
  }

  Widget _tabBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.spaceLg,
        0,
        AppTokens.spaceLg,
        AppTokens.spaceSm,
      ),
      child: TabBar(
        controller: _tabController,
        dividerColor: Colors.transparent,
        tabs: [
          const Tab(height: 40, text: "Main"),
          if (hasPopupmenu) const Tab(height: 40, text: "PopUpMenu"),
          if (hasCustomTheme) const Tab(height: 40, text: "Theme"),
        ],
      ),
    );
  }

  Widget _tabBody() {
    if (currentTab == 0) {
      return widget.manifest.buildSettingsForm(
        widget.customWidget,
        formKey: widget.formKey,
      );
    } else if (currentTab == 1 && hasPopupmenu) {
      widget.customWidget.customPopupmenu ??= CustomPopupmenu(entries: []);
      return CustomPopupmenuSettingsView(
        customWidget: widget.customWidget,
        customPopupmenu: widget.customWidget.customPopupmenu!,
      );
    } else if (currentTab == 2 || (!hasPopupmenu && currentTab == 1)) {
      if (widget.customWidget.customTheme == null) {
        final WidgetTheme customThemeForWidget =
            widget.customWidget.type.emptyTheme;
        widget.customWidget.customTheme = customThemeForWidget;
        return customThemeForWidget.settingWidget;
      } else {
        return widget.customWidget.customTheme!.settingWidget;
      }
    }

    return const Text("Error 404");
  }

  void changeTab(int index) {
    if (currentTab != index) {
      setState(() {
        currentTab = index;
      });
    }
  }
}

class _SaveDialog extends StatelessWidget {
  final VoidCallback onSave;
  final VoidCallback cancel;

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
          onPressed: () {
            Navigator.pop(context);
            cancel();
          },
          child: Text(getAppLocalizations(context).exit),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            onSave();
          },
          child: Text(getAppLocalizations(context).save),
        ),
      ],
    );
  }
}

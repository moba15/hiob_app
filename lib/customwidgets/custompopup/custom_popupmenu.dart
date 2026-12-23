import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:provider/provider.dart';
import 'package:smart_home/customwidgets/custompopup/view/cutsom_popupmenu_view.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/custom_value_widget.dart';
import 'package:smart_home/customwidgets/registry/widget_factory.dart';
import 'package:smart_home/customwidgets/widgets/group/custom_group_widget.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/services/service_container.dart';
import 'package:smart_home/utils/reorder_helper.dart';

part 'custom_popupmenu.freezed.dart';
part 'custom_popupmenu.g.dart';

@freezed
sealed class PopupmenuEntry with _$PopupmenuEntry {
  const factory PopupmenuEntry.widget(CustomWidget customWidget) =
      _WidgetPopupmenuEntry;
  const factory PopupmenuEntry.reference(String reference) =
      _ReferencePopupmenuEntry;
}

extension PopupmenuEntryExtension on PopupmenuEntry {
  CustomWidget? resolveWidget(CustomWidgetRepository? repository) {
    return when(
      widget: (customWidget) => customWidget,
      reference: (reference) {
        if (repository == null) {
          return null;
        }
        for (final customWidget in repository.templates) {
          if (customWidget.id == reference) {
            return customWidget;
          }
        }
        return null;
      },
    );
  }
}

@unfreezed
abstract class CustomPopupmenu with _$CustomPopupmenu {
  CustomPopupmenu._();

  factory CustomPopupmenu({
    @PopupmenuEntryConverter() required List<PopupmenuEntry> entries,
  }) = _CustomPopupmenu;

  factory CustomPopupmenu.fromJson(Map<String, dynamic> json) =>
      _$CustomPopupmenuFromJson(_normalizePopupmenuJson(json));

  bool tryOpen(BuildContext context) {
    CustomWidgetRepository? repo;
    try {
      repo = context.read<CustomWidgetRepository>();
    } on ProviderNotFoundException {
      repo = null;
    }
    bool canOpen = false;
    for (var entry in entries) {
      final resolvedWidget = entry.resolveWidget(repo);
      if (resolvedWidget != null) {
        canOpen = true;
        break;
      }
    }
    if (!canOpen) {
      return false;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => CutsomPopupmenuView(customPopupmenu: this),
    );

    return true;
  }

  List<String> getDependentDataPoints({
    CustomWidgetRepository? repository,
    Set<String>? visitedWidgetIds,
    Set<CustomPopupmenu>? visitedPopupmenus,
    Set<CustomGroupWidget>? visitedGroups,
  }) {
    final visitedIds = visitedWidgetIds ?? <String>{};
    final visitedPopups = visitedPopupmenus ?? Set<CustomPopupmenu>.identity();
    final visitedGroupSet = visitedGroups ?? Set<CustomGroupWidget>.identity();

    if (!visitedPopups.add(this)) {
      return [];
    }

    final List<String> dataPoints = [];

    void collectWidget(CustomWidget customWidget) {
      if (customWidget is CustomGroupWidget) {
        if (!visitedGroupSet.add(customWidget)) {
          return;
        }
        for (final child in customWidget.templates.whereType<CustomWidget>()) {
          collectWidget(child);
        }
        return;
      }

      dataPoints.addAll(customWidget.dependentDataPoints);

      if (customWidget.customPopupmenu != null) {
        dataPoints.addAll(
          customWidget.customPopupmenu!.getDependentDataPoints(
            repository: repository,
            visitedWidgetIds: visitedIds,
            visitedPopupmenus: visitedPopups,
            visitedGroups: visitedGroupSet,
          ),
        );
      }
    }

    for (final entry in entries) {
      final CustomWidget? customWidget = entry.when(
        widget: (customWidget) => customWidget,
        reference: (reference) {
          if (repository == null || !visitedIds.add(reference)) {
            return null;
          }
          return entry.resolveWidget(repository);
        },
      );

      if (customWidget == null) {
        continue;
      }

      collectWidget(customWidget);
    }

    return dataPoints;
  }

  void reorder(int oldIndex, int newIndex) {
    ReorderHelper.rorderList(entries, oldIndex: oldIndex, newIndex: newIndex);
  }

  CustomPopupmenu clone() {
    return CustomPopupmenu(
      entries: entries
          .map(
            (entry) => entry.when(
              widget: (customWidget) =>
                  PopupmenuEntry.widget(customWidget.clone()),
              reference: (reference) => PopupmenuEntry.reference(reference),
            ),
          )
          .toList(),
    );
  }
}

Map<String, dynamic> _normalizePopupmenuJson(Map<String, dynamic> json) {
  final rawEntries = json['entries'] ?? json['customWidgets'];
  final normalizedEntries = rawEntries is List
      ? rawEntries.whereType<Map<String, dynamic>>().toList()
      : const <Map<String, dynamic>>[];

  return {...json, 'entries': normalizedEntries};
}

class PopupmenuEntryConverter
    implements JsonConverter<PopupmenuEntry, Map<String, dynamic>> {
  const PopupmenuEntryConverter();
  @override
  PopupmenuEntry fromJson(Map<String, dynamic> json) {
    final reference = json['reference'];
    if (reference is String) {
      return PopupmenuEntry.reference(reference);
    }

    final customWidget = WidgetFactory.fromJson(json);
    if (customWidget != null) {
      return PopupmenuEntry.widget(customWidget);
    }

    return PopupmenuEntry.widget(
      CustomValueWidget(
        id: ServiceContainer.randomString(12),
        name: "Please only use new widgets",
        dataPoint: null,
      ),
    );
  }

  @override
  Map<String, dynamic> toJson(PopupmenuEntry object) {
    return object.when(
      widget: (customWidget) => customWidget.toJson(),
      reference: (reference) => {'reference': reference},
    );
  }
}

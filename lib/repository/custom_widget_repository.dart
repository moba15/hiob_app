import 'dart:async';
import 'dart:developer' as developer;

import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/registry/widget_factory.dart';
import 'package:smart_home/manager/file_manager.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/services/service_container.dart';

class CustomWidgetRepository {
  String templateKey = "templateKey";
  bool loaded = false;
  FileManager fileManager;
  final List<CustomWidget> templates = [];
  final StreamController<List<CustomWidget>> templatesStreamController =
      StreamController.broadcast();
  final ScreenRepository screenManager;

  CustomWidgetRepository({
    required this.fileManager,
    required this.screenManager,
  });
  Future<void> loadTemplates() async {
    //fileManager.writeJSONList(templateKey, templates);

    if (loaded) {
      templatesStreamController.add(templates);
      return;
    }

    List? listRaw = await fileManager.getList(templateKey);

    if (listRaw == null) {
      developer.log("CustomWidgetRepository | loadTemplates: listRaw is null");
      loaded = true;
      templatesStreamController.add(templates);
      return;
    }
    templates.addAll(loadTemplate(listRaw));
    developer.log(
      "CustomWidgetRepository | loadTemplates: loaded ${templates.length} of ${listRaw.length} templates",
    );

    loaded = true;
    sort();
    templatesStreamController.add(templates);
  }

  List<CustomWidget> loadTemplate(List<dynamic> listRaw) {
    final List<CustomWidget> loadedTemplates = [];
    for (final templateRaw in listRaw) {
      if (templateRaw is! Map<String, dynamic>) {
        continue;
      }
      try {
        final String? name = templateRaw["name"];
        final String? id = templateRaw["id"];
        if (name == null || id == null) {
          continue;
        }
        final customWidget = WidgetFactory.fromJson(templateRaw);
        if (customWidget != null) {
          loadedTemplates.add(customWidget);
        }
      } catch (e, stackTrace) {
        developer.log(
          "CustomWidgetRepository | loadTemplate error for ${templateRaw["name"]} (${templateRaw["id"]}): $e",
          error: e,
          stackTrace: stackTrace,
        );
      }
    }
    return loadedTemplates;
  }

  Future<void> reload() async {
    templates.clear();
    List? listRaw = await fileManager.getList(templateKey);

    if (listRaw == null) {
      developer.log("CustomWidgetRepository | loadTemplates: listRaw is null");
      loaded = true;
      templatesStreamController.add(templates);
      return;
    }
    templates.addAll(loadTemplate(listRaw));
    developer.log(
      "CustomWidgetRepository | loadTemplates: loaded ${templates.length} of ${listRaw.length} templates",
    );

    loaded = true;
    sort();
    templatesStreamController.add(templates);
  }

  void sort() {
    templates.sort((a, b) {
      if (a.type == b.type) {
        return a.name.compareTo(b.name);
      } else {
        return a.type?.index.compareTo(b.type?.index ?? 0) ?? 0;
      }
    });
  }

  List<CustomWidget> getTemplatesByType(WidgetType type) {
    List<CustomWidget> tmps = [];
    for (CustomWidget t in templates) {
      if (t.type?.name == type.name) {
        tmps.add(t);
      }
    }
    return tmps;
  }

  Future<void> save({required CustomWidget template}) async {
    //TODO Random generator
    templates.add(template);
    sort();
    templatesStreamController.add(templates);
    if (!await fileManager.writeJSONList(templateKey, templates)) {
      templates.remove(template);
      templatesStreamController.add(templates);
    }
  }

  Future<bool> edit({required CustomWidget template}) async {
    templates.removeWhere((element) => element.id == template.id);
    templates.add(template);
    sort();
    templatesStreamController.add(templates);

    if (!await fileManager.writeJSONList(templateKey, templates)) {
      templatesStreamController.add(templates);
      return false;
    }

    screenManager.templateEdited(template);

    return true;
  }

  Future<void> removeTemplate(CustomWidget template) async {
    templates.remove(template);
    templatesStreamController.add(templates);
    if (!await fileManager.writeJSONList(templateKey, templates)) {
      templates.add(template);
      templatesStreamController.add(templates);
    } else {
      screenManager.templateRemoved(template);
    }
  }

  void removeTemplates(List<CustomWidget> templatesToRemove) {
    templates.removeWhere((element) => templatesToRemove.contains(element));
    for (CustomWidget c in templatesToRemove) {
      screenManager.templateRemoved(c);
    }
    fileManager.writeJSONList(templateKey, templates);
  }

  void copyTemplates(List<CustomWidget> templatesToCopy) {
    for (final template in templatesToCopy) {
      final copy = template.clone();
      String newId = ServiceContainer.randomString(12);
      while (templates.any((t) => t.id == newId)) {
        newId = ServiceContainer.randomString(12);
      }
      copy.id = newId;
      copy.name = "${copy.name} (Copy)";
      templates.add(copy);
    }
    sort();
    templatesStreamController.add(templates);
    fileManager.writeJSONList(templateKey, templates);
  }
}

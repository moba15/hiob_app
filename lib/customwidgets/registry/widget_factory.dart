import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/divisionline/custom_divisionline_widget.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

/// Deterministic JSON deserializer for all registered [CustomWidget] types,
/// including legacy envelope unwrapping and `"line"` migration.
class WidgetFactory {
  static CustomWidget? fromJson(Map<String, dynamic> rawJson) {
    final Map<String, dynamic> json = rawJson['widget'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(rawJson['widget'] as Map<String, dynamic>)
        : Map<String, dynamic>.from(rawJson);

    json['id'] ??= rawJson['id'];
    json['name'] ??= rawJson['name'];

    final rawType = json['type'];
    if (rawType is! String || rawType.isEmpty) {
      return null;
    }

    final cleanType = rawType
        .replaceAll('CustomWidgetTypeDeprecated.', '')
        .replaceAll('WidgetType.', '')
        .replaceAll('Deprecated', '');

    if (cleanType == 'line') {
      return CustomDivisionlineWidget(
        id: (json['id'] as String?) ?? '',
        name: (json['name'] as String?) ?? '',
        thickness: json['thickness'] ?? 3,
      );
    }

    final manifest = WidgetRegistry.get(cleanType);
    if (manifest == null) {
      return null;
    }

    json['type'] = manifest.typeKey;
    return manifest.fromJson(json);
  }
}

import 'package:flutter/widgets.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/descriptors/property_descriptor.dart';
import 'package:smart_home/customwidgets/registry/auto_settings_form.dart';
import 'package:smart_home/customwidgets/registry/manifests/register_built_in_widgets.dart';

/// Declarative registration entry describing a [CustomWidget] type, its
/// serialization, view builder, and settings schema.
abstract class WidgetManifest<T extends CustomWidget> {
  /// Wire/JSON identifier stored in the `type` field (e.g. `'switchWidget'`).
  String get typeKey;

  /// Corresponding enum value for legacy interoperability.
  WidgetType get widgetType;

  /// Human-readable name displayed in the template picker.
  String get displayName;

  /// Icon representing this widget type in pickers and lists.
  IconData get icon;

  /// Ordered list of [PropertyDescriptor]s used by [AutoSettingsForm].
  List<PropertyDescriptor<T>> get properties;

  /// Validates [widget] against all descriptor rules.
  ///
  /// Subclasses may override this to add cross-field constraints (such as
  /// `min < max` on a slider).
  bool validate(T widget) =>
      properties.every((p) => p.validate(widget) == null);

  /// Creates a new default instance of [T] for the template editor.
  T createDefault();

  /// Deserializes [T] from a JSON map.
  T fromJson(Map<String, dynamic> json);

  /// Builds the dashboard view widget for [widget].
  Widget buildView(T widget, BuildContext context);

  /// Type-safe bridge to validate a base [CustomWidget] reference.
  bool validateWidget(CustomWidget widget) => validate(widget as T);

  /// Type-safe bridge to build an [AutoSettingsForm] for a base [CustomWidget].
  Widget buildSettingsForm(
    CustomWidget widget, {
    GlobalKey<AutoSettingsFormState>? formKey,
    VoidCallback? onChanged,
  }) {
    return AutoSettingsForm<T>(
      key: formKey,
      manifest: this,
      widgetModel: widget as T,
      onChanged: onChanged,
    );
  }

  /// Type-safe bridge to build the view for a base [CustomWidget].
  Widget buildViewWidget(CustomWidget widget, BuildContext context) =>
      buildView(widget as T, context);
}

/// Central lookup table of all registered [WidgetManifest] implementations.
class WidgetRegistry {
  static final Map<String, WidgetManifest> _manifests = {};
  static final Map<WidgetType, WidgetManifest> _byType = {};
  static bool _initialized = false;

  /// Registers all built-in widgets if not already initialized.
  static void ensureInitialized() {
    if (_initialized) return;
    _initialized = true;
    registerBuiltInWidgets();
  }

  /// Registers [manifest] by both [WidgetManifest.typeKey] and
  /// [WidgetManifest.widgetType].
  static void register(WidgetManifest manifest) {
    _manifests[manifest.typeKey] = manifest;
    _byType[manifest.widgetType] = manifest;
  }

  /// Looks up a manifest by its serialized [typeKey].
  static WidgetManifest? get(String typeKey) {
    ensureInitialized();
    return _manifests[typeKey];
  }

  /// Looks up a manifest by its [WidgetType].
  static WidgetManifest? getByType(WidgetType type) {
    ensureInitialized();
    return _byType[type];
  }

  /// Returns all registered manifests in registration order.
  static List<WidgetManifest> getAll() {
    ensureInitialized();
    return _manifests.values.toList(growable: false);
  }
}

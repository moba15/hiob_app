import 'package:flutter/widgets.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';

part 'boolean_descriptor.dart';
part 'color_descriptor.dart';
part 'custom_field_descriptor.dart';
part 'entity_picker_descriptor.dart';
part 'enum_descriptor.dart';
part 'key_value_map_descriptor.dart';
part 'number_descriptor.dart';
part 'row_group_descriptor.dart';
part 'string_descriptor.dart';

/// Describes a single configurable property of a [CustomWidget].
///
/// Each concrete subclass maps to a form control rendered by
/// `AutoSettingsForm`, keeping widget schemas declarative and type-safe.
sealed class PropertyDescriptor<W extends CustomWidget> {
  /// Stable unique identifier used for widget keys, Showcase help tooltips,
  /// and form controllers.
  final String key;

  /// Human-readable label shown for this field in the settings form.
  final String label;

  /// Optional description displayed when the user triggers Showcase help.
  final String? helpText;

  /// Whether a non-empty value must be provided before the widget can be saved.
  final bool required;

  /// Optional predicate that controls whether this field is currently visible.
  final bool Function(W widget)? visibleWhen;

  const PropertyDescriptor({
    required this.key,
    required this.label,
    this.helpText,
    this.required = false,
    this.visibleWhen,
  });

  /// Validates this property on [widget] and returns an error message, or
  /// `null` if valid.
  String? validate(W widget) => null;
}

part of 'property_descriptor.dart';

/// Escape hatch for specialized settings UI that does not fit a standard
/// descriptor.
///
/// Renders whatever widget [builder] returns and passes a `notifyChanged`
/// callback to trigger live preview updates after mutating the widget (for
/// example the color picker's enabled-types checkbox list).
final class CustomFieldDescriptor<W extends CustomWidget>
    extends PropertyDescriptor<W> {
  final Widget Function(
    BuildContext context,
    W widget,
    VoidCallback notifyChanged,
  )
  builder;
  final String? Function(W widget)? customValidator;

  const CustomFieldDescriptor({
    required super.key,
    required super.label,
    super.helpText,
    super.visibleWhen,
    required this.builder,
    this.customValidator,
  });

  @override
  String? validate(W widget) => customValidator?.call(widget);
}

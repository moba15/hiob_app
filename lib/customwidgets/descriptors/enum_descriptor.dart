part of 'property_descriptor.dart';

/// Describes a fixed set of choices rendered as a dropdown menu.
///
/// Lists all options in [values] and formats each choice with [itemLabel]
/// (for example slider update strategies or input send methods).
final class EnumDescriptor<W extends CustomWidget, E>
    extends PropertyDescriptor<W> {
  final E? Function(W widget) getter;
  final void Function(W widget, E? value) setter;
  final List<E> values;
  final String Function(E value) itemLabel;

  const EnumDescriptor({
    required super.key,
    required super.label,
    super.helpText,
    super.required,
    super.visibleWhen,
    required this.getter,
    required this.setter,
    required this.values,
    required this.itemLabel,
  });

  /// Type-safe bridge for reading the current value when [W] and [E] are
  /// erased (for example in `AutoSettingsForm`).
  Object? getDynamic(CustomWidget widget) => getter(widget as W);

  /// Type-safe bridge for formatting a value selected from [values] when [E]
  /// is erased (for example in `AutoSettingsForm`).
  String labelFor(Object? value) => itemLabel(value as E);

  /// Type-safe bridge for writing a value selected from [values] when [W] and
  /// [E] are erased (for example in `AutoSettingsForm`).
  void setDynamic(CustomWidget widget, Object? value) =>
      setter(widget as W, value as E?);

  @override
  String? validate(W widget) {
    if (super.required && getter(widget) == null) {
      return '$label is required';
    }
    return null;
  }
}

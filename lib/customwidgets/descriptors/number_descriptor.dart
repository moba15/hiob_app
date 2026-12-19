part of 'property_descriptor.dart';

/// Describes a numeric property rendered as a number `TextField` or `Slider`.
///
/// Set [isInt] to `false` for decimal values, [allowNegative] to `true` when
/// negative numbers are valid (such as slider min/max bounds), and [useSlider]
/// to render a slider instead of a text field when [min] and [max] are known.
final class NumberDescriptor<W extends CustomWidget>
    extends PropertyDescriptor<W> {
  final num? Function(W widget) getter;
  final void Function(W widget, num value) setter;
  final bool isInt;
  final bool allowNegative;
  final num? min;
  final num? max;
  final bool useSlider;

  const NumberDescriptor({
    required super.key,
    required super.label,
    super.helpText,
    super.required,
    super.visibleWhen,
    required this.getter,
    required this.setter,
    this.isInt = true,
    this.allowNegative = false,
    this.min,
    this.max,
    this.useSlider = false,
  });

  @override
  String? validate(W widget) {
    final value = getter(widget);
    if (super.required && value == null) {
      return '$label is required';
    }
    if (value != null) {
      if (min != null && value < min!) {
        return '$label must be >= $min';
      }
      if (max != null && value > max!) {
        return '$label must be <= $max';
      }
    }
    return null;
  }
}

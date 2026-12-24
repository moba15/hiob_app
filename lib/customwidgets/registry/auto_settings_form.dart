import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/bloc/cubit/custom_widget_bloc_cubit.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/descriptors/property_descriptor.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';
import 'package:smart_home/model/device/device_interface.dart';
import 'package:smart_home/settings/common/devices/state_search_bar.dart';
import 'package:smart_home/ui/app_primitives.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';
import 'package:smart_home/ui/app_tokens.dart';
import 'package:smart_home/utils/theme.dart';
import 'package:smart_home/utils/widgets/map/map_order_add_setting_template.dart';

/// Schema-driven settings form rendered from a [WidgetManifest]'s
/// [PropertyDescriptor] list.
class AutoSettingsForm<T extends CustomWidget> extends StatefulWidget {
  final WidgetManifest<T> manifest;
  final T widgetModel;

  /// Optional callback invoked whenever any field mutates [widgetModel].
  final VoidCallback? onChanged;

  const AutoSettingsForm({
    super.key,
    required this.manifest,
    required this.widgetModel,
    this.onChanged,
  });

  @override
  State<AutoSettingsForm<T>> createState() => AutoSettingsFormState<T>();
}

/// State for [AutoSettingsForm] managing text controllers, Showcase keys, and
/// live preview updates.
class AutoSettingsFormState<T extends CustomWidget>
    extends State<AutoSettingsForm<T>> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, GlobalKey> _showcaseKeys = {};

  /// Ordered [GlobalKey]s of currently visible fields that define help text,
  /// ready to pass to `ShowCaseWidget.of(context).startShowCase(...)`.
  List<GlobalKey> get showKeys {
    final keys = <GlobalKey>[];
    void collect(List<PropertyDescriptor<T>> descriptors) {
      for (final desc in descriptors) {
        if (!(desc.visibleWhen?.call(widget.widgetModel) ?? true)) {
          continue;
        }
        if (desc is RowGroupDescriptor<T>) {
          collect(desc.children);
        } else if (desc.helpText != null) {
          final key = _showcaseKeys[desc.key];
          if (key != null) {
            keys.add(key);
          }
        }
      }
    }

    collect(widget.manifest.properties);
    return keys;
  }

  /// Validates the current [widget.widgetModel] using its [widget.manifest].
  bool validate() => widget.manifest.validate(widget.widgetModel);

  @override
  void didUpdateWidget(covariant AutoSettingsForm<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.widgetModel, widget.widgetModel) ||
        oldWidget.manifest.typeKey != widget.manifest.typeKey) {
      _disposeControllers();
      _showcaseKeys.clear();
    }
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _disposeControllers() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
  }

  TextEditingController _controllerFor(String key, String initialText) {
    return _controllers.putIfAbsent(
      key,
      () => TextEditingController(text: initialText),
    );
  }

  GlobalKey _keyFor(String key) {
    return _showcaseKeys.putIfAbsent(key, () => GlobalKey());
  }

  void _notifyChanged() {
    context.read<CustomWidgetBlocCubit?>()?.update(widget.widgetModel);
    widget.onChanged?.call();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTokens.spaceLg),
      child: Column(
        children: [
          for (final desc in widget.manifest.properties)
            if (desc.visibleWhen?.call(widget.widgetModel) ?? true)
              _buildEntry(context, desc),
        ],
      ),
    );
  }

  Widget _buildEntry(BuildContext context, PropertyDescriptor<T> desc) {
    final field = _buildField(context, desc);
    if (desc is RowGroupDescriptor<T> || desc.helpText == null) {
      return field;
    }
    return Showcase(
      key: _keyFor(desc.key),
      title: desc.label,
      description: desc.helpText!,
      showArrow: true,
      child: field,
    );
  }

  Widget _buildField(BuildContext context, PropertyDescriptor<T> desc) {
    return switch (desc) {
      StringDescriptor<T>() => _buildStringField(desc),
      EntityPickerDescriptor<T>() => _buildEntityPicker(desc),
      NumberDescriptor<T>() => _buildNumberField(context, desc),
      BooleanDescriptor<T>() => _buildBooleanField(desc),
      final EnumDescriptor<CustomWidget, dynamic> enumDesc => _buildEnumField(
        enumDesc,
      ),
      KeyValueMapDescriptor<T>() => _buildMapField(desc),
      ColorDescriptor<T>() => _buildColorField(context, desc),
      RowGroupDescriptor<T>() => _buildRowGroup(context, desc),
      CustomFieldDescriptor<T>() => desc.builder(
        context,
        widget.widgetModel,
        _notifyChanged,
      ),
    };
  }

  Widget _buildStringField(StringDescriptor<T> desc) {
    final controller = _controllerFor(
      desc.key,
      desc.getter(widget.widgetModel) ?? '',
    );

    return InputFieldContainer.inputContainer(
      child: TextField(
        key: ValueKey('field_${desc.key}'),
        controller: controller,
        maxLines: desc.maxLines,
        decoration: InputDecoration(
          labelText: desc.label,
          hintText: desc.hintText,
        ),
        onChanged: (value) {
          final normalized = (desc.emptyAsNull && value.isEmpty) ? null : value;
          desc.setter(widget.widgetModel, normalized);
          _notifyChanged();
        },
      ),
    );
  }

  Widget _buildEntityPicker(EntityPickerDescriptor<T> desc) {
    return InputFieldContainer.inputContainer(
      child: StateSearchBar(
        key: ValueKey('entity_${desc.key}_${widget.widgetModel.id}'),
        selectedObject: desc.getter(widget.widgetModel),
        onSelected: (DeviceInterface deviceInterface) {
          desc.setter(widget.widgetModel, deviceInterface.id);
          _notifyChanged();
        },
      ),
    );
  }

  Widget _buildNumberField(BuildContext context, NumberDescriptor<T> desc) {
    if (desc.useSlider && desc.min != null && desc.max != null) {
      return _buildNumberSlider(desc);
    }

    final currentValue = desc.getter(widget.widgetModel);
    final controller = _controllerFor(desc.key, currentValue?.toString() ?? '');

    return InputFieldContainer.inputContainer(
      child: TextField(
        key: ValueKey('field_${desc.key}'),
        controller: controller,
        decoration: InputDecoration(labelText: desc.label),
        keyboardType: TextInputType.numberWithOptions(
          signed: desc.allowNegative,
          decimal: !desc.isInt,
        ),
        inputFormatters: [
          TextInputFormatter.withFunction((oldValue, newValue) {
            final text = newValue.text;
            if (text.isEmpty) return newValue;
            if (desc.allowNegative && text == '-') return newValue;
            if (!desc.isInt &&
                (text == '.' || (desc.allowNegative && text == '-.'))) {
              return newValue;
            }
            final parsed = desc.isInt
                ? int.tryParse(text)
                : double.tryParse(text.replaceAll(',', '.'));
            if (parsed == null) return oldValue;
            if (!desc.allowNegative && parsed < 0) return oldValue;
            return newValue;
          }),
        ],
        onChanged: (value) {
          final parsed = desc.isInt
              ? int.tryParse(value)
              : double.tryParse(value.replaceAll(',', '.'));
          if (parsed == null) return;
          desc.setter(widget.widgetModel, parsed);
          _notifyChanged();
        },
      ),
    );
  }

  Widget _buildNumberSlider(NumberDescriptor<T> desc) {
    final minVal = desc.min!.toDouble();
    final maxVal = desc.max!.toDouble();
    final rawVal = (desc.getter(widget.widgetModel) ?? minVal).toDouble();
    final clampedVal = rawVal.clamp(minVal, maxVal);
    final range = (maxVal - minVal).round();
    final divisions = desc.isInt && range > 0 ? range : null;

    return InputFieldContainer.inputContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(desc.label),
              StatusPill(
                label: desc.isInt
                    ? clampedVal.round().toString()
                    : clampedVal.toStringAsFixed(1),
              ),
            ],
          ),
          Row(
            children: [
              if (desc.isInt)
                IconButton(
                  icon: const Icon(Icons.remove, size: 18),
                  onPressed: clampedVal > minVal
                      ? () {
                          desc.setter(
                            widget.widgetModel,
                            (clampedVal.round() - 1).clamp(
                              minVal.round(),
                              maxVal.round(),
                            ),
                          );
                          _notifyChanged();
                        }
                      : null,
                ),
              Expanded(
                child: Slider(
                  key: ValueKey('slider_${desc.key}'),
                  value: clampedVal,
                  min: minVal,
                  max: maxVal,
                  divisions: divisions,
                  label: desc.isInt
                      ? clampedVal.round().toString()
                      : clampedVal.toStringAsFixed(1),
                  onChanged: (value) {
                    desc.setter(
                      widget.widgetModel,
                      desc.isInt ? value.round() : value,
                    );
                    _notifyChanged();
                  },
                ),
              ),
              if (desc.isInt)
                IconButton(
                  icon: const Icon(Icons.add, size: 18),
                  onPressed: clampedVal < maxVal
                      ? () {
                          desc.setter(
                            widget.widgetModel,
                            (clampedVal.round() + 1).clamp(
                              minVal.round(),
                              maxVal.round(),
                            ),
                          );
                          _notifyChanged();
                        }
                      : null,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBooleanField(BooleanDescriptor<T> desc) {
    return InputFieldContainer.inputContainer(
      child: SwitchListTile(
        key: ValueKey('bool_${desc.key}'),
        title: Text(desc.label),
        subtitle: desc.subtitle != null ? Text(desc.subtitle!) : null,
        value: desc.getter(widget.widgetModel),
        onChanged: (value) {
          desc.setter(widget.widgetModel, value);
          _notifyChanged();
        },
      ),
    );
  }

  Widget _buildEnumField(EnumDescriptor<CustomWidget, dynamic> desc) {
    final currentValue = desc.getDynamic(widget.widgetModel);
    final validInitial = desc.values.contains(currentValue)
        ? currentValue
        : null;

    return InputFieldContainer.inputContainer(
      child: DropdownButtonFormField<Object?>(
        key: ValueKey('enum_${desc.key}'),
        decoration: InputDecoration(labelText: desc.label),
        initialValue: validInitial,
        items: [
          for (final item in desc.values)
            DropdownMenuItem<Object?>(
              value: item,
              child: Text(desc.labelFor(item)),
            ),
        ],
        onChanged: (value) {
          desc.setDynamic(widget.widgetModel, value);
          _notifyChanged();
        },
      ),
    );
  }

  Widget _buildMapField(KeyValueMapDescriptor<T> desc) {
    return InputFieldContainer.inputContainer(
      child: MapOrderSettingTemplate<String>(
        key: ValueKey('map_${desc.key}_${widget.widgetModel.id}'),
        title: Text(desc.label),
        data: Map<String, String>.from(desc.getter(widget.widgetModel)),
        onChange: (updated) {
          desc.setter(widget.widgetModel, Map<String, String>.from(updated));
          _notifyChanged();
        },
        toStr: (value) => value.toString(),
        fromStr: (value) => value,
        alertTitle: Text(desc.dialogTitle),
        alertKeyText: desc.keyInputLabel,
        alertValueText: desc.valueInputLabel,
        keyTileText: desc.keyTilePrefix,
        valueTileText: desc.valueTilePrefix,
      ),
    );
  }

  Widget _buildColorField(BuildContext context, ColorDescriptor<T> desc) {
    final currentColor = desc.getter(widget.widgetModel);
    return InputFieldContainer.inputContainer(
      child: ListTile(
        key: ValueKey('color_${desc.key}'),
        title: Text(desc.label),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ColorIndicator(
              width: 32,
              height: 32,
              borderRadius: AppTokens.radiusSm,
              color: currentColor ?? Colors.transparent,
              hasBorder: true,
              borderColor: context.colorScheme.outlineVariant,
            ),
            if (currentColor != null)
              IconButton(
                icon: const Icon(Icons.clear, size: 18),
                tooltip: 'Clear color',
                onPressed: () {
                  desc.setter(widget.widgetModel, null);
                  _notifyChanged();
                },
              ),
          ],
        ),
        onTap: () async {
          Color picked = currentColor ?? Theme.of(context).colorScheme.primary;
          final confirmed = await ColorPicker(
            color: picked,
            onColorChanged: (color) => picked = color,
            pickersEnabled: const <ColorPickerType, bool>{
              ColorPickerType.primary: true,
              ColorPickerType.accent: true,
              ColorPickerType.wheel: true,
            },
          ).showPickerDialog(context);
          if (confirmed) {
            desc.setter(widget.widgetModel, picked);
            _notifyChanged();
          }
        },
      ),
    );
  }

  Widget _buildRowGroup(BuildContext context, RowGroupDescriptor<T> group) {
    final visibleChildren = group.children
        .where((child) => child.visibleWhen?.call(widget.widgetModel) ?? true)
        .toList(growable: false);

    if (visibleChildren.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < visibleChildren.length; i++) ...[
          if (i > 0) const Gap(10),
          Expanded(child: _buildEntry(context, visibleChildren[i])),
        ],
      ],
    );
  }
}

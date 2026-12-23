import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/slider/custom_slider_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/switch/custom_switch_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/custom_value_widget.dart';
import 'package:smart_home/customwidgets/descriptors/property_descriptor.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

void main() {
  setUpAll(() {
    WidgetRegistry.ensureInitialized();
  });

  group('PropertyDescriptor System (Blackbox - PLAN Phase 5.2, §5.3)', () {
    // What: Verifies EntityPicker, String, Boolean, Enum, KeyValueMap, Color,
    //       and CustomField descriptors read/write widget fields and enforce
    //       required/custom validation rules.
    // Why:  PLAN Phase 5.2 replaces hand-coded widget settings pages with
    //       schema-driven descriptors; broken getters, setters, or validators
    //       would silently drop edits or allow invalid widget configs to save.
    test(
      'ASF-01a: standard property descriptors get/set and enforce required validation',
      () {
        final sw = CustomSwitchWidget(id: 's1', name: 'Sw', dataPoint: null);

        final entityDesc = EntityPickerDescriptor<CustomSwitchWidget>(
          key: 'dataPoint',
          label: 'Device State',
          required: true,
          helpText: 'Pick a datapoint',
          getter: (w) => w.dataPoint,
          setter: (w, v) => w.dataPoint = v,
        );
        expect(entityDesc.helpText, 'Pick a datapoint');
        expect(entityDesc.validate(sw), isNotNull);
        entityDesc.setter(sw, 'light.1');
        expect(entityDesc.getter(sw), 'light.1');
        expect(entityDesc.validate(sw), isNull);

        final stringDesc = StringDescriptor<CustomSwitchWidget>(
          key: 'label',
          label: 'Label',
          required: true,
          helpText: 'Display label',
          getter: (w) => w.label,
          setter: (w, v) => w.label = v,
        );
        expect(stringDesc.validate(sw), isNotNull);
        stringDesc.setter(sw, 'Hallway');
        expect(stringDesc.validate(sw), isNull);

        var flag = false;
        final boolDesc = BooleanDescriptor<CustomSwitchWidget>(
          key: 'flag',
          label: 'Enabled',
          helpText: 'Toggle option',
          getter: (_) => flag,
          setter: (_, v) => flag = v,
        );
        boolDesc.setter(sw, true);
        expect(boolDesc.getter(sw), isTrue);
        expect(boolDesc.validate(sw), isNull);

        final sl = CustomSliderWidget(id: 'sl1', name: 'Sl', dataPoint: 'dp.1');
        final enumDesc =
            EnumDescriptor<
              CustomSliderWidget,
              CustomSliderWidgetUpdateStrategy
            >(
              key: 'strategy',
              label: 'Update Strategy',
              required: true,
              helpText: 'When to send',
              values: CustomSliderWidgetUpdateStrategy.values,
              itemLabel: (e) => e.name,
              getter: (w) => w.customSliderWidgetUpdateStrategy,
              setter: (w, v) => w.customSliderWidgetUpdateStrategy = v,
            );
        expect(enumDesc.validate(sl), isNull);
        enumDesc.setDynamic(sl, CustomSliderWidgetUpdateStrategy.onChange);
        expect(
          enumDesc.getDynamic(sl),
          CustomSliderWidgetUpdateStrategy.onChange,
        );
        expect(
          enumDesc.labelFor(CustomSliderWidgetUpdateStrategy.onChange),
          'onChange',
        );

        final val = CustomValueWidget(id: 'v1', name: 'Val', dataPoint: 'dp.v');
        final mapDesc = KeyValueMapDescriptor<CustomValueWidget>(
          key: 'valueMapper',
          label: 'Value Mapper',
          helpText: 'Map raw values',
          dialogTitle: 'Edit Map',
          keyInputLabel: 'Raw',
          valueInputLabel: 'Display',
          getter: (w) => w.valueMapper,
          setter: (w, v) => w.valueMapper = v,
        );
        mapDesc.setter(val, {'1': 'Open'});
        expect(mapDesc.getter(val), {'1': 'Open'});
        expect(mapDesc.validate(val), isNull);

        Color? chosenColor;
        final colorDesc = ColorDescriptor<CustomSwitchWidget>(
          key: 'accentColor',
          label: 'Accent Color',
          required: true,
          helpText: 'Pick a color',
          getter: (_) => chosenColor,
          setter: (_, c) => chosenColor = c,
        );
        expect(colorDesc.validate(sw), isNotNull);
        colorDesc.setter(sw, Colors.teal);
        expect(colorDesc.validate(sw), isNull);

        final customDesc = CustomFieldDescriptor<CustomSwitchWidget>(
          key: 'custom',
          label: 'Custom',
          helpText: 'Custom UI',
          builder: (_, _, _) => const SizedBox.shrink(),
          customValidator: (w) => w.name.isEmpty ? 'Name required' : null,
        );
        expect(customDesc.validate(sw), isNull);
        sw.name = '';
        expect(customDesc.validate(sw), 'Name required');
      },
    );

    // What: Verifies NumberDescriptor enforces min/max bounds and supports
    //       negative values when allowNegative is enabled.
    // Why:  PLAN §5.3 specifies min/max numeric descriptors, and README 0.0.706
    //       requires negative numeric ranges (e.g., slider min/max).
    test(
      'ASF-01b: NumberDescriptor enforces min/max bounds and negative values',
      () {
        final sl = CustomSliderWidget(id: 'sl1', name: 'Sl', dataPoint: 'dp.1');

        final stepDesc = NumberDescriptor<CustomSliderWidget>(
          key: 'step',
          label: 'Step',
          min: 1,
          max: 100,
          isInt: true,
          getter: (w) => w.step,
          setter: (w, v) => w.step = v.toInt(),
        );
        expect(stepDesc.validate(sl), isNull);

        sl.step = 0;
        expect(stepDesc.validate(sl), isNotNull);

        sl.step = 101;
        expect(stepDesc.validate(sl), isNotNull);

        stepDesc.setter(sl, 5);
        expect(sl.step, 5);
        expect(stepDesc.validate(sl), isNull);

        final minDesc = NumberDescriptor<CustomSliderWidget>(
          key: 'min',
          label: 'Min',
          allowNegative: true,
          getter: (w) => w.min,
          setter: (w, v) => w.min = v.toInt(),
        );
        minDesc.setter(sl, -30);
        expect(sl.min, -30);
        expect(minDesc.validate(sl), isNull);
      },
    );

    // What: Verifies RowGroupDescriptor propagates validation failures from any
    //       child descriptor and passes when all children are valid.
    // Why:  Settings fields laid out side-by-side inside a RowGroupDescriptor
    //       must still participate in form-level validation.
    test(
      'ASF-01c: RowGroupDescriptor delegates validation to child descriptors',
      () {
        final sw = CustomSwitchWidget(id: 's1', name: 'Sw', dataPoint: null);

        final rowGroup = RowGroupDescriptor<CustomSwitchWidget>(
          key: 'row',
          children: [
            EntityPickerDescriptor<CustomSwitchWidget>(
              key: 'dataPoint',
              label: 'Device State',
              required: true,
              getter: (w) => w.dataPoint,
              setter: (w, v) => w.dataPoint = v,
            ),
            StringDescriptor<CustomSwitchWidget>(
              key: 'label',
              label: 'Label',
              required: true,
              getter: (w) => w.label,
              setter: (w, v) => w.label = v,
            ),
          ],
        );

        expect(rowGroup.validate(sw), isNotNull);
        sw.dataPoint = 'dp.1';
        expect(rowGroup.validate(sw), isNotNull);
        sw.label = 'Kitchen';
        expect(rowGroup.validate(sw), isNull);
      },
    );

    // What: Verifies every registered WidgetManifest exposes non-empty
    //       properties with unique keys and runs validateWidget without throwing.
    // Why:  PLAN Phase 5.2/5.3 replaces broken UnimplementedError settings
    //       boilerplate with schema-driven manifests across all 11 widget types.
    test(
      'ASF-02: every registered WidgetManifest exposes valid properties without throwing UnimplementedError',
      () {
        final manifests = WidgetRegistry.getAll();
        expect(manifests, isNotEmpty);

        for (final manifest in manifests) {
          late List<PropertyDescriptor> props;
          expect(
            () => props = manifest.properties,
            returnsNormally,
            reason: '${manifest.typeKey}.properties threw unexpectedly',
          );
          expect(
            props,
            isNotEmpty,
            reason: '${manifest.typeKey} should define settings properties',
          );

          final keys = <String>[];
          void collectKeys(List<PropertyDescriptor> list) {
            for (final p in list) {
              keys.add(p.key);
              if (p is RowGroupDescriptor) {
                collectKeys(p.children);
              }
            }
          }

          collectKeys(props);
          expect(
            keys.toSet().length,
            equals(keys.length),
            reason: '${manifest.typeKey} has duplicate property keys: $keys',
          );

          final defaultWidget = manifest.createDefault();
          expect(
            () => manifest.validateWidget(defaultWidget),
            returnsNormally,
            reason:
                '${manifest.typeKey}.validateWidget threw on default widget',
          );
        }
      },
    );
  });
}

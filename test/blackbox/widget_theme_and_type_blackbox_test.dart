import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home/customwidgets/custom_theme_for_widget/common_impl/label/widget_label_theme.dart';
import 'package:smart_home/customwidgets/custom_theme_for_widget/widget_theme.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/custom_value_widget.dart';
import 'package:smart_home/customwidgets/registry/widget_factory.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

Map<String, dynamic> _roundTrip(Map<String, dynamic> input) =>
    jsonDecode(jsonEncode(input)) as Map<String, dynamic>;

void main() {
  setUpAll(() {
    WidgetRegistry.ensureInitialized();
  });

  group('Unified WidgetTheme & WidgetType (Blackbox - PLAN Phase 1.2, 1.3 & §5.1)', () {
    // What: Verifies the unified WidgetTheme deserializes legacy
    //       {"id": "...", "labelTheme": {...}} JSON and re-serializes those keys.
    // Why:  PLAN Phase 1.2 & §5.1 consolidated 7 separate theme classes into
    //       WidgetTheme with a strict requirement of 100% JSON compatibility
    //       (also supporting README 0.0.702 custom widget themes).
    test(
      'WTH-01: WidgetTheme deserializes legacy {"id", "labelTheme"} JSON and preserves keys on toJson',
      () {
        final legacyLabelJson = LabelTheme(
          'lbl-legacy',
          Colors.red,
          18.0,
          FontWeight.w600,
          FontStyle.italic,
        ).toJson();

        final legacyThemeJson = <String, dynamic>{
          'id': 'legacy-theme-id',
          'labelTheme': legacyLabelJson,
        };

        final theme = WidgetTheme.fromJson(_roundTrip(legacyThemeJson));
        expect(theme.id, 'legacy-theme-id');
        expect(theme.labelTheme, isNotNull);
        expect(theme.labelTheme!.id, 'lbl-legacy');
        expect(theme.labelTheme!.labelFonSize, 18.0);
        expect(theme.labelTheme!.labelFontWeight, FontWeight.w600);
        expect(theme.labelTheme!.labelFontStyle, FontStyle.italic);

        final reEncoded = _roundTrip(theme.toJson());
        expect(reEncoded['id'], 'legacy-theme-id');
        expect(reEncoded['labelTheme'], isA<Map<String, dynamic>>());
        expect((reEncoded['labelTheme'] as Map)['id'], 'lbl-legacy');
      },
    );

    // What: Verifies all 7 previously separately-themed widgets (Switch, Button,
    //       Slider, Input, ColorPicker, Multiselection, Value) deserialize
    //       legacy customTheme JSON into WidgetTheme and round-trip it intact.
    // Why:  Ensures removing the 7 per-widget theme classes and custom JSON
    //       converters (21 files) did not break theme loading on any widget type.
    test(
      'WTH-02: all 7 themed widgets accept legacy customTheme JSON into unified WidgetTheme',
      () {
        final legacyThemeJson = <String, dynamic>{
          'id': 'shared-theme-42',
          'labelTheme': LabelTheme(
            'lbl-42',
            Colors.green,
            15.0,
            FontWeight.bold,
            FontStyle.normal,
          ).toJson(),
        };

        final payloads = <String, Map<String, dynamic>>{
          'switchWidget': {
            'type': 'switchWidget',
            'id': 'w1',
            'name': 'Switch',
            'dataPoint': 'dp.1',
            'customTheme': legacyThemeJson,
          },
          'button': {
            'type': 'button',
            'id': 'w2',
            'name': 'Button',
            'dataPoint': 'dp.2',
            'customTheme': legacyThemeJson,
          },
          'slider': {
            'type': 'slider',
            'id': 'w3',
            'name': 'Slider',
            'dataPoint': 'dp.3',
            'customTheme': legacyThemeJson,
          },
          'input': {
            'type': 'input',
            'id': 'w4',
            'name': 'Input',
            'dataPoint': 'dp.4',
            'customTheme': legacyThemeJson,
          },
          'colorPicker': {
            'type': 'colorPicker',
            'id': 'w5',
            'name': 'ColorPicker',
            'dataPoint': 'dp.5',
            'customTheme': legacyThemeJson,
          },
          'multiselection': {
            'type': 'multiselection',
            'id': 'w6',
            'name': 'Multiselect',
            'dataPoint': 'dp.6',
            'selections': {'a': 'A'},
            'customTheme': legacyThemeJson,
          },
          'valueNew': {
            'type': 'valueNew',
            'id': 'w7',
            'name': 'Value',
            'dataPoint': 'dp.7',
            'customTheme': legacyThemeJson,
          },
        };

        for (final entry in payloads.entries) {
          final widget = WidgetFactory.fromJson(_roundTrip(entry.value));
          expect(widget, isNotNull, reason: 'Failed to load ${entry.key}');
          expect(
            widget!.hasCustomTheme,
            isTrue,
            reason: '${entry.key} hasCustomTheme',
          );
          expect(widget.customTheme, isA<WidgetTheme>());
          expect(widget.customTheme!.id, 'shared-theme-42');
          expect(widget.customTheme!.labelTheme?.labelFonSize, 15.0);

          final roundTripped = WidgetFactory.fromJson(
            _roundTrip(widget.toJson()),
          );
          expect(roundTripped?.customTheme?.id, 'shared-theme-42');
          expect(roundTripped?.customTheme?.labelTheme?.labelFonSize, 15.0);
        }
      },
    );

    // What: Verifies CustomValueWidget loads both legacy labelTheme-only theme
    //       JSON and extended JSON with optional valueTheme styling.
    // Why:  PLAN §5.1 calls out optional value style fields for CustomValueWidget
    //       on the unified WidgetTheme while preserving older configs.
    test(
      'WTH-03: CustomValueWidget supports legacy labelTheme-only JSON and optional valueTheme',
      () {
        final legacyPayload = {
          'type': 'valueNew',
          'id': 'v-legacy',
          'name': 'Legacy Value',
          'dataPoint': 'dp.temp',
          'customTheme': {
            'id': 'vt-1',
            'labelTheme': LabelTheme(
              'l1',
              Colors.black,
              14.0,
              FontWeight.normal,
              null,
            ).toJson(),
          },
        };
        final legacyWidget =
            WidgetFactory.fromJson(_roundTrip(legacyPayload))
                as CustomValueWidget?;
        expect(legacyWidget, isNotNull);
        expect(legacyWidget!.customTheme?.labelTheme?.id, 'l1');
        expect(legacyWidget.customTheme?.valueTheme, isNull);

        final extendedPayload = {
          'type': 'valueNew',
          'id': 'v-ext',
          'name': 'Styled Value',
          'dataPoint': 'dp.temp',
          'customTheme': {
            'id': 'vt-2',
            'labelTheme': LabelTheme(
              'l2',
              Colors.black,
              14.0,
              FontWeight.normal,
              null,
            ).toJson(),
            'valueTheme': LabelTheme(
              'v2',
              Colors.orange,
              22.0,
              FontWeight.bold,
              null,
            ).toJson(),
          },
        };
        final extWidget =
            WidgetFactory.fromJson(_roundTrip(extendedPayload))
                as CustomValueWidget?;
        expect(extWidget, isNotNull);
        expect(extWidget!.customTheme?.valueTheme?.id, 'v2');
        expect(extWidget.customTheme?.valueTheme?.labelFonSize, 22.0);

        final roundTripped =
            WidgetFactory.fromJson(_roundTrip(extWidget.toJson()))
                as CustomValueWidget?;
        expect(roundTripped?.customTheme?.valueTheme?.labelFonSize, 22.0);
      },
    );

    // What: Verifies WidgetType contains all 12 active widget/group enum values
    //       and excludes purged dead deprecated types.
    // Why:  PLAN Phase 1.1 & 1.3 renamed CustomWidgetTypeDeprecated -> WidgetType
    //       and purged dead enum remnants (graph, colorPallete, mediaPlayer,
    //       alertDialog, line).
    test(
      'WTH-04: WidgetType enum exposes all active widget types and excludes purged dead types',
      () {
        final names = WidgetType.values.map((e) => EnumName(e).name).toSet();

        expect(
          names,
          containsAll([
            'group',
            'switchWidget',
            'slider',
            'button',
            'valueNew',
            'input',
            'tableNew',
            'webViewNew',
            'colorPicker',
            'multiselection',
            'networkPlayer',
            'divisionLine',
          ]),
        );

        for (final purged in [
          'graph',
          'colorPallete',
          'mediaPlayer',
          'alertDialog',
          'line',
        ]) {
          expect(names, isNot(contains(purged)));
        }
      },
    );
  });
}

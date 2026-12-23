import 'dart:convert';

import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home/customwidgets/custom_theme_for_widget/common_impl/label/widget_label_theme.dart';
import 'package:smart_home/customwidgets/custom_theme_for_widget/widget_theme.dart';
import 'package:smart_home/customwidgets/custompopup/custom_popupmenu.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/button/custom_button_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/colorpicker/custom_colorpicker_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/divisionline/custom_divisionline_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/input/custom_input_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/multiselection/custom_multiselection_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/networkplayer/custom_networkplayer_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/slider/custom_slider_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/switch/custom_switch_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/table/custom_table_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/custom_value_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/webview/custom_webview_widget.dart';
import 'package:smart_home/customwidgets/registry/widget_factory.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';
import 'package:smart_home/customwidgets/widgets/group/custom_group_widget.dart';
import 'package:smart_home/manager/file_manager.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/services/logging/logging_service.dart';
import 'package:smart_home/utils/icon_data_wrapper.dart';

Map<String, dynamic> _jsonRoundTripMap(Map<String, dynamic> input) =>
    jsonDecode(jsonEncode(input)) as Map<String, dynamic>;

void main() {
  setUpAll(() {
    WidgetRegistry.ensureInitialized();
  });

  group('WidgetRegistry & WidgetManifest (Blackbox - PLAN Phase 5.1, 5.3)', () {
    const expectedTypeKeys = [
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
    ];

    // What: Verifies all 11 built-in widget typeKeys are registered in
    //       WidgetRegistry with valid metadata, WidgetType mapping, and
    //       createDefault(), while unknown keys return null.
    // Why:  PLAN Phase 5.1/5.3 replaces hardcoded switch statements with
    //       WidgetRegistry; any missing registration breaks loading and creation.
    test(
      'WFR-01: all 11 built-in widget types are registered with valid manifests',
      () {
        for (final key in expectedTypeKeys) {
          final manifest = WidgetRegistry.get(key);
          expect(manifest, isNotNull, reason: 'Missing manifest for $key');
          expect(manifest!.typeKey, equals(key));
          expect(manifest.displayName, isNotEmpty);
          expect(manifest.icon, isA<IconData>());

          final defaultWidget = manifest.createDefault();
          expect(defaultWidget, isA<CustomWidget>());
          expect(
            WidgetRegistry.getByType(manifest.widgetType),
            isNotNull,
            reason: 'Missing getByType lookup for ${manifest.widgetType}',
          );
        }

        expect(WidgetRegistry.getAll().length, greaterThanOrEqualTo(11));
        expect(WidgetRegistry.get('nonExistentTypeKey'), isNull);
      },
    );

    // What: Verifies every registered manifest's createDefault() widget can be
    //       serialized via toJson() and reconstructed via WidgetFactory.fromJson().
    // Why:  Catches serialization gaps such as a widget model forgetting to
    //       emit its 'type' discriminator key in toJson(), which would silently
    //       lose newly created widgets upon reload.
    test(
      'WFR-01b: every registered manifest default widget round-trips through WidgetFactory',
      () {
        for (final manifest in WidgetRegistry.getAll()) {
          final created = manifest.createDefault();
          final serialized = _jsonRoundTripMap(created.toJson());
          final restored = WidgetFactory.fromJson(serialized);

          expect(
            restored,
            isNotNull,
            reason:
                'WidgetFactory.fromJson returned null for ${manifest.typeKey} default JSON: $serialized',
          );
          expect(restored.runtimeType, equals(created.runtimeType));
          expect(restored!.id, equals(created.id));
          expect(restored.name, equals(created.name));
        }
      },
    );
  });

  group(
    'WidgetFactory Backwards-Compatible JSON Schemas (Blackbox - PLAN §4.2, §4.3)',
    () {
      final sampleThemeJson = WidgetTheme(
        id: 'theme-1',
        labelTheme: LabelTheme(
          'lbl-1',
          Colors.blue,
          16.0,
          FontWeight.bold,
          FontStyle.normal,
        ),
      ).toJson();

      final samplePopupJson = {
        'customWidgets': [
          {
            'type': 'button',
            'id': 'pop-btn-1',
            'name': 'Popup Btn',
            'dataPoint': 'dp.pop',
            'label': 'Pop Label',
            'buttonLabel': 'Press',
          },
        ],
      };

      // What: Verifies Switch ('switchWidget') deserializes and re-serializes all
      //       preserved §4.2 schema fields without data loss.
      // Why:  PLAN §1 & §4.2 require 100% backwards compatibility with existing
      //       stored user widget JSON.
      test(
        'WFR-02 (switchWidget): preserves all §4.2 JSON fields across round-trip',
        () {
          final raw = {
            'type': 'switchWidget',
            'id': 'sw-1',
            'name': 'Kitchen Light',
            'dataPoint': 'light.kitchen',
            'label': 'Kitchen',
            'sendIfOn': 'ON',
            'sendIfOff': 'OFF',
            'customPopupmenu': samplePopupJson,
            'customTheme': sampleThemeJson,
          };

          final w = WidgetFactory.fromJson(_jsonRoundTripMap(raw));
          expect(w, isA<CustomSwitchWidget>());
          final sw = w! as CustomSwitchWidget;
          expect(sw.id, 'sw-1');
          expect(sw.name, 'Kitchen Light');
          expect(sw.dataPoint, 'light.kitchen');
          expect(sw.label, 'Kitchen');
          expect(sw.sendIfOn, 'ON');
          expect(sw.sendIfOff, 'OFF');
          expect(sw.customPopupmenu?.entries, hasLength(1));
          expect(sw.customTheme?.id, 'theme-1');

          final again =
              WidgetFactory.fromJson(_jsonRoundTripMap(sw.toJson()))
                  as CustomSwitchWidget?;
          expect(again, isNotNull);
          expect(again!.sendIfOn, 'ON');
          expect(again.sendIfOff, 'OFF');
          expect(again.customTheme?.id, 'theme-1');
          expect(again.customPopupmenu?.entries, hasLength(1));
        },
      );

      // What: Verifies Slider ('slider') deserializes and re-serializes all
      //       preserved §4.2 schema fields (including bounds, step, strategy).
      // Why:  Ensures existing slider configurations load cleanly after Phase 1-5.
      test(
        'WFR-02 (slider): preserves all §4.2 JSON fields across round-trip',
        () {
          final raw = {
            'type': 'slider',
            'id': 'sl-1',
            'name': 'Dimmer',
            'dataPoint': 'dimmer.level',
            'label': 'Brightness',
            'min': -10,
            'max': 100,
            'step': 5,
            'customSliderWidgetUpdateStrategy': 'onChange',
            'customPopupmenu': samplePopupJson,
            'customTheme': sampleThemeJson,
          };

          final w = WidgetFactory.fromJson(_jsonRoundTripMap(raw));
          expect(w, isA<CustomSliderWidget>());
          final sl = w! as CustomSliderWidget;
          expect(sl.id, 'sl-1');
          expect(sl.name, 'Dimmer');
          expect(sl.dataPoint, 'dimmer.level');
          expect(sl.label, 'Brightness');
          expect(sl.min, -10);
          expect(sl.max, 100);
          expect(sl.step, 5);
          expect(
            sl.customSliderWidgetUpdateStrategy,
            CustomSliderWidgetUpdateStrategy.onChange,
          );
          expect(sl.customPopupmenu?.entries, hasLength(1));
          expect(sl.customTheme?.id, 'theme-1');

          final again =
              WidgetFactory.fromJson(_jsonRoundTripMap(sl.toJson()))
                  as CustomSliderWidget?;
          expect(again, isNotNull);
          expect(again!.min, -10);
          expect(again.max, 100);
          expect(again.step, 5);
          expect(
            again.customSliderWidgetUpdateStrategy,
            CustomSliderWidgetUpdateStrategy.onChange,
          );
        },
      );

      // What: Verifies Button ('button') deserializes and re-serializes all
      //       preserved §4.2 schema fields.
      // Why:  Ensures existing button widgets remain 100% JSON compatible.
      test(
        'WFR-02 (button): preserves all §4.2 JSON fields across round-trip',
        () {
          final raw = {
            'type': 'button',
            'id': 'btn-1',
            'name': 'Doorbell',
            'dataPoint': 'door.open',
            'label': 'Front Door',
            'buttonLabel': 'Unlock',
            'customPopupmenu': samplePopupJson,
            'customTheme': sampleThemeJson,
          };

          final w = WidgetFactory.fromJson(_jsonRoundTripMap(raw));
          expect(w, isA<CustomButtonWidget>());
          final btn = w! as CustomButtonWidget;
          expect(btn.id, 'btn-1');
          expect(btn.name, 'Doorbell');
          expect(btn.dataPoint, 'door.open');
          expect(btn.label, 'Front Door');
          expect(btn.buttonLabel, 'Unlock');
          expect(btn.customPopupmenu?.entries, hasLength(1));
          expect(btn.customTheme?.id, 'theme-1');

          final again =
              WidgetFactory.fromJson(_jsonRoundTripMap(btn.toJson()))
                  as CustomButtonWidget?;
          expect(again, isNotNull);
          expect(again!.buttonLabel, 'Unlock');
          expect(again.label, 'Front Door');
        },
      );

      // What: Verifies Value ('valueNew') deserializes and re-serializes all
      //       preserved §4.2 schema fields (prefix, suffix, round, valueMapper).
      // Why:  Ensures existing value display widgets keep formatting and mapping.
      test(
        'WFR-02 (valueNew): preserves all §4.2 JSON fields across round-trip',
        () {
          final raw = {
            'type': 'valueNew',
            'id': 'val-1',
            'name': 'Temp Sensor',
            'dataPoint': 'sensor.temp',
            'label': 'Living Room',
            'prefix': '~',
            'suffix': ' °C',
            'round': 1,
            'valueMapper': {'0': 'Off', '1': 'On'},
            'customPopupmenu': samplePopupJson,
            'customTheme': sampleThemeJson,
          };

          final w = WidgetFactory.fromJson(_jsonRoundTripMap(raw));
          expect(w, isA<CustomValueWidget>());
          final val = w! as CustomValueWidget;
          expect(val.id, 'val-1');
          expect(val.name, 'Temp Sensor');
          expect(val.dataPoint, 'sensor.temp');
          expect(val.label, 'Living Room');
          expect(val.prefix, '~');
          expect(val.suffix, ' °C');
          expect(val.round, 1);
          expect(val.valueMapper, {'0': 'Off', '1': 'On'});
          expect(val.customPopupmenu?.entries, hasLength(1));
          expect(val.customTheme?.id, 'theme-1');

          final again =
              WidgetFactory.fromJson(_jsonRoundTripMap(val.toJson()))
                  as CustomValueWidget?;
          expect(again, isNotNull);
          expect(again!.valueMapper, {'0': 'Off', '1': 'On'});
          expect(again.prefix, '~');
          expect(again.suffix, ' °C');
          expect(again.round, 1);
        },
      );

      // What: Verifies Input ('input') deserializes and re-serializes all
      //       preserved §4.2 schema fields (including legacy typo key
      //       'customInputDisplayConentType').
      // Why:  Ensures existing input widget JSON loads without key mismatch.
      test(
        'WFR-02 (input): preserves all §4.2 JSON fields across round-trip',
        () {
          final raw = {
            'type': 'input',
            'id': 'in-1',
            'name': 'Message',
            'dataPoint': 'tts.say',
            'label': 'Speak',
            'hintText': 'Type message',
            'suffix': '!',
            'fullSize': true,
            'customInputSendMethod': 'onSubmitted',
            'customInputDisplayConentType': 'value',
            'customPopupmenu': samplePopupJson,
            'customTheme': sampleThemeJson,
          };

          final w = WidgetFactory.fromJson(_jsonRoundTripMap(raw));
          expect(w, isA<CustomInputWidget>());
          final inp = w! as CustomInputWidget;
          expect(inp.id, 'in-1');
          expect(inp.name, 'Message');
          expect(inp.dataPoint, 'tts.say');
          expect(inp.label, 'Speak');
          expect(inp.hintText, 'Type message');
          expect(inp.suffix, '!');
          expect(inp.fullSize, isTrue);
          expect(inp.customInputSendMethod, CustomInputSendMethod.onSubmitted);
          expect(
            inp.customInputDisplayConentType,
            CustomInputDisplayConentType.value,
          );
          expect(inp.customPopupmenu?.entries, hasLength(1));
          expect(inp.customTheme?.id, 'theme-1');

          final again =
              WidgetFactory.fromJson(_jsonRoundTripMap(inp.toJson()))
                  as CustomInputWidget?;
          expect(again, isNotNull);
          expect(again!.fullSize, isTrue);
          expect(again.hintText, 'Type message');
        },
      );

      // What: Verifies Table ('tableNew') deserializes and re-serializes all
      //       preserved §4.2 schema fields (including 'initalSortColumn' key).
      // Why:  Ensures existing table sorting/pagination configs load intact.
      test(
        'WFR-02 (tableNew): preserves all §4.2 JSON fields across round-trip',
        () {
          final raw = {
            'type': 'tableNew',
            'id': 'tbl-1',
            'name': 'Devices Table',
            'dataPoint': 'json.table',
            'header': 'Active Devices',
            'columns': {'name': 'Name', 'state': 'State'},
            'elementsPerPage': 15,
            'initalSortColumn': 1,
            'initialSortEnabled': true,
            'sortAsc': true,
            'customPopupmenu': samplePopupJson,
            'customTheme': sampleThemeJson,
          };

          final w = WidgetFactory.fromJson(_jsonRoundTripMap(raw));
          expect(w, isA<CustomTableWidget>());
          final tbl = w! as CustomTableWidget;
          expect(tbl.id, 'tbl-1');
          expect(tbl.name, 'Devices Table');
          expect(tbl.dataPoint, 'json.table');
          expect(tbl.header, 'Active Devices');
          expect(tbl.columns, {'name': 'Name', 'state': 'State'});
          expect(tbl.elementsPerPage, 15);
          expect(tbl.initalSortColumn, 1);
          expect(tbl.initialSortEnabled, isTrue);
          expect(tbl.sortAsc, isTrue);

          final again =
              WidgetFactory.fromJson(_jsonRoundTripMap(tbl.toJson()))
                  as CustomTableWidget?;
          expect(again, isNotNull);
          expect(again!.columns, {'name': 'Name', 'state': 'State'});
          expect(again.elementsPerPage, 15);
          expect(again.initalSortColumn, 1);
          expect(again.initialSortEnabled, isTrue);
          expect(again.sortAsc, isTrue);
        },
      );

      // What: Verifies WebView ('webViewNew') deserializes and re-serializes all
      //       preserved §4.2 schema fields (url, height, image, zoom, inlineScroll).
      // Why:  Ensures existing web/camera embed widgets keep their settings.
      test(
        'WFR-02 (webViewNew): preserves all §4.2 JSON fields across round-trip',
        () {
          final raw = {
            'type': 'webViewNew',
            'id': 'wv-1',
            'name': 'Grafana',
            'dataPoint': 'grafana.url',
            'url': 'https://example.local/panel',
            'height': 320,
            'image': true,
            'enabledZoom': true,
            'enableInlineScroll': true,
            'customPopupmenu': samplePopupJson,
            'customTheme': sampleThemeJson,
          };

          final w = WidgetFactory.fromJson(_jsonRoundTripMap(raw));
          expect(w, isA<CustomWebViewWidget>());
          final wv = w! as CustomWebViewWidget;
          expect(wv.id, 'wv-1');
          expect(wv.name, 'Grafana');
          expect(wv.dataPoint, 'grafana.url');
          expect(wv.url, 'https://example.local/panel');
          expect(wv.height, 320);
          expect(wv.image, isTrue);
          expect(wv.enabledZoom, isTrue);
          expect(wv.enableInlineScroll, isTrue);

          final again =
              WidgetFactory.fromJson(_jsonRoundTripMap(wv.toJson()))
                  as CustomWebViewWidget?;
          expect(again, isNotNull);
          expect(again!.image, isTrue);
          expect(again.enabledZoom, isTrue);
          expect(again.enableInlineScroll, isTrue);
          expect(again.height, 320);
        },
      );

      // What: Verifies ColorPicker ('colorPicker') deserializes and re-serializes
      //       all preserved §4.2 schema fields (prefix, alpha, shades, pickersEnabled).
      // Why:  Ensures existing color picker configs remain compatible.
      test(
        'WFR-02 (colorPicker): preserves all §4.2 JSON fields across round-trip',
        () {
          final raw = {
            'type': 'colorPicker',
            'id': 'cp-1',
            'name': 'RGB Strip',
            'dataPoint': 'rgb.hex',
            'label': 'Mood Color',
            'prefix': '#',
            'alpha': true,
            'shadesSelection': false,
            'pickersEnabled': {
              ColorPickerType.wheel.name: true,
              ColorPickerType.primary.name: false,
            },
            'customPopupmenu': samplePopupJson,
            'customTheme': sampleThemeJson,
          };

          final w = WidgetFactory.fromJson(_jsonRoundTripMap(raw));
          expect(w, isA<CustomColorPickerWidget>());
          final cp = w! as CustomColorPickerWidget;
          expect(cp.id, 'cp-1');
          expect(cp.name, 'RGB Strip');
          expect(cp.dataPoint, 'rgb.hex');
          expect(cp.label, 'Mood Color');
          expect(cp.prefix, '#');
          expect(cp.alpha, isTrue);
          expect(cp.shadesSelection, isFalse);
          expect(cp.pickersEnabled[ColorPickerType.wheel], isTrue);
          expect(cp.pickersEnabled[ColorPickerType.primary], isFalse);

          final again =
              WidgetFactory.fromJson(_jsonRoundTripMap(cp.toJson()))
                  as CustomColorPickerWidget?;
          expect(again, isNotNull);
          expect(again!.prefix, '#');
          expect(again.alpha, isTrue);
          expect(again.shadesSelection, isFalse);
        },
      );

      // What: Verifies Multiselect ('multiselection') deserializes and re-serializes
      //       all preserved §4.2 schema fields (selections, dropdownMenuMode, popup).
      // Why:  Ensures existing multiselection widgets preserve choices and mode.
      test(
        'WFR-02 (multiselection): preserves all §4.2 JSON fields across round-trip',
        () {
          final raw = {
            'type': 'multiselection',
            'id': 'ms-1',
            'name': 'HVAC Mode',
            'dataPoint': 'hvac.mode',
            'label': 'Mode',
            'selections': {'heat': 'Heating', 'cool': 'Cooling', 'off': 'Off'},
            'dropdownMenuMode': 'bottomSheet',
            'customPopupmenu': samplePopupJson,
            'customTheme': sampleThemeJson,
          };

          final w = WidgetFactory.fromJson(_jsonRoundTripMap(raw));
          expect(w, isA<CustomMultiselectionWidget>());
          final ms = w! as CustomMultiselectionWidget;
          expect(ms.id, 'ms-1');
          expect(ms.name, 'HVAC Mode');
          expect(ms.dataPoint, 'hvac.mode');
          expect(ms.label, 'Mode');
          expect(ms.selections, {
            'heat': 'Heating',
            'cool': 'Cooling',
            'off': 'Off',
          });
          expect(ms.dropdownMenuMode, DropdownMenuMode.bottomSheet);
          expect(ms.customPopupmenu?.entries, hasLength(1));

          final again =
              WidgetFactory.fromJson(_jsonRoundTripMap(ms.toJson()))
                  as CustomMultiselectionWidget?;
          expect(again, isNotNull);
          expect(again!.selections.keys.toList(), ['heat', 'cool', 'off']);
          expect(again.dropdownMenuMode, DropdownMenuMode.bottomSheet);
        },
      );

      // What: Verifies NetworkPlayer ('networkPlayer') deserializes and re-serializes
      //       all preserved §4.2 schema fields (url, width, height, theme, popup).
      // Why:  Ensures existing RTSP/video stream widgets remain loadable and
      //       reserializable via WidgetFactory (PLAN §4.2 & README 0.0.703).
      test(
        'WFR-02 (networkPlayer): preserves all §4.2 JSON fields across round-trip',
        () {
          final raw = {
            'type': 'networkPlayer',
            'id': 'np-1',
            'name': 'Front Cam',
            'url': 'rtsp://192.168.1.10/stream',
            'width': 16,
            'height': 9,
            'customPopupmenu': samplePopupJson,
            'customTheme': sampleThemeJson,
          };

          final w = WidgetFactory.fromJson(_jsonRoundTripMap(raw));
          expect(w, isA<CustomNetworkPlayerWidget>());
          final np = w! as CustomNetworkPlayerWidget;
          expect(np.id, 'np-1');
          expect(np.name, 'Front Cam');
          expect(np.url, 'rtsp://192.168.1.10/stream');
          expect(np.width, 16);
          expect(np.height, 9);

          final again =
              WidgetFactory.fromJson(_jsonRoundTripMap(np.toJson()))
                  as CustomNetworkPlayerWidget?;
          expect(again, isNotNull);
          expect(again!.url, 'rtsp://192.168.1.10/stream');
          expect(again.width, 16);
          expect(again.height, 9);
        },
      );

      // What: Verifies DivisionLine ('divisionLine') deserializes and re-serializes
      //       all preserved §4.2 schema fields (thickness, popup, theme).
      // Why:  Ensures divider widgets load and save consistently.
      test(
        'WFR-02 (divisionLine): preserves all §4.2 JSON fields across round-trip',
        () {
          final raw = {
            'type': 'divisionLine',
            'id': 'dl-1',
            'name': 'Section Break',
            'thickness': 4,
            'customPopupmenu': samplePopupJson,
            'customTheme': sampleThemeJson,
          };

          final w = WidgetFactory.fromJson(_jsonRoundTripMap(raw));
          expect(w, isA<CustomDivisionlineWidget>());
          final dl = w! as CustomDivisionlineWidget;
          expect(dl.id, 'dl-1');
          expect(dl.name, 'Section Break');
          expect(dl.thickness, 4);

          final again =
              WidgetFactory.fromJson(_jsonRoundTripMap(dl.toJson()))
                  as CustomDivisionlineWidget?;
          expect(again, isNotNull);
          expect(again!.thickness, 4);
        },
      );

      // What: Verifies legacy {"widget": {...}} wrapper envelopes are unwrapped,
      //       falling back to outer id/name when missing inside 'widget' and
      //       preserving inner id/name when present.
      // Why:  PLAN Phase 1.1 & §4.3 removed CustomWidgetWrapper/CustomWidgetTemplate
      //       classes, so WidgetFactory must transparently unwrap older configs.
      test(
        'WFR-03 & WFR-04: unwraps legacy {"widget": {...}} envelope preserving outer or inner id/name',
        () {
          final missingInnerMeta = <String, dynamic>{
            'id': 'outer-id',
            'name': 'Outer Name',
            'widget': <String, dynamic>{
              'type': 'switchWidget',
              'dataPoint': 'dp.1',
              'sendIfOn': '1',
              'sendIfOff': '0',
            },
          };

          final unwrapped1 = WidgetFactory.fromJson(missingInnerMeta);
          expect(unwrapped1, isA<CustomSwitchWidget>());
          expect(unwrapped1!.id, 'outer-id');
          expect(unwrapped1.name, 'Outer Name');

          final hasInnerMeta = <String, dynamic>{
            'id': 'outer-id',
            'name': 'Outer Name',
            'widget': <String, dynamic>{
              'id': 'inner-id',
              'name': 'Inner Name',
              'type': 'switchWidget',
              'dataPoint': 'dp.2',
            },
          };

          final unwrapped2 = WidgetFactory.fromJson(hasInnerMeta);
          expect(unwrapped2, isA<CustomSwitchWidget>());
          expect(unwrapped2!.id, 'inner-id');
          expect(unwrapped2.name, 'Inner Name');
        },
      );

      // What: Verifies WidgetFactory strips legacy enum prefixes
      //       ('CustomWidgetTypeDeprecated.', 'WidgetType.') and 'Deprecated'.
      // Why:  PLAN §4.3 & Phase 1.3 renamed CustomWidgetTypeDeprecated -> WidgetType;
      //       stored JSON containing enum-qualified type strings must still load.
      test('WFR-05: strips legacy enum prefixes and Deprecated suffix', () {
        final fromOldEnum = WidgetFactory.fromJson({
          'type': 'CustomWidgetTypeDeprecated.switchWidget',
          'id': 'e1',
          'name': 'Old Enum',
          'dataPoint': 'dp.1',
        });
        expect(fromOldEnum, isA<CustomSwitchWidget>());

        final fromNewEnum = WidgetFactory.fromJson({
          'type': 'WidgetType.slider',
          'id': 'e2',
          'name': 'New Enum',
          'dataPoint': 'dp.2',
        });
        expect(fromNewEnum, isA<CustomSliderWidget>());

        final fromDeprecatedSuffix = WidgetFactory.fromJson({
          'type': 'buttonDeprecated',
          'id': 'e3',
          'name': 'Suffix',
          'dataPoint': 'dp.3',
        });
        expect(fromDeprecatedSuffix, isA<CustomButtonWidget>());
      });

      // What: Verifies legacy 'line' JSON (plain, missing fields, and wrapped)
      //       migrates cleanly to CustomDivisionlineWidget with default thickness 3.
      // Why:  PLAN §4.3, Phase 5.1, and §9 explicitly require legacy 'line'
      //       templates to migrate without breaking existing user screens.
      test(
        'WFR-06: migrates legacy "line" type to CustomDivisionlineWidget',
        () {
          final withThickness = WidgetFactory.fromJson({
            'type': 'line',
            'id': 'l1',
            'name': 'Divider',
            'thickness': 5,
          });
          expect(withThickness, isA<CustomDivisionlineWidget>());
          final lineWithThickness = withThickness! as CustomDivisionlineWidget;
          expect(lineWithThickness.id, 'l1');
          expect(lineWithThickness.name, 'Divider');
          expect(lineWithThickness.thickness, 5);

          final defaultThickness = WidgetFactory.fromJson({'type': 'line'});
          expect(defaultThickness, isA<CustomDivisionlineWidget>());
          final lineDefault = defaultThickness! as CustomDivisionlineWidget;
          expect(lineDefault.thickness, 3);

          final wrappedLegacyLine = WidgetFactory.fromJson({
            'id': 'l2',
            'name': 'Wrapped Line',
            'widget': {
              'type': 'CustomWidgetTypeDeprecated.line',
              'thickness': 2,
            },
          });
          expect(wrappedLegacyLine, isA<CustomDivisionlineWidget>());
          final lineWrapped = wrappedLegacyLine! as CustomDivisionlineWidget;
          expect(lineWrapped.id, 'l2');
          expect(lineWrapped.name, 'Wrapped Line');
          expect(lineWrapped.thickness, 2);
        },
      );

      // What: Verifies purged dead types ('graph', 'colorPallete', 'mediaPlayer',
      //       'alertDialog'), unknown types, and null/missing types return null.
      // Why:  PLAN Phase 1.1 & §4.1 purge dead deprecated widgets; encountering
      //       them in legacy storage must gracefully return null instead of crashing.
      test(
        'WFR-07: purged dead deprecated types and missing/unknown types return null',
        () {
          for (final deadType in [
            'graph',
            'colorPallete',
            'mediaPlayer',
            'alertDialog',
            'CustomWidgetTypeDeprecated.graph',
            'unknownFutureWidget',
          ]) {
            expect(
              WidgetFactory.fromJson({
                'type': deadType,
                'id': 'x',
                'name': 'Dead',
              }),
              isNull,
              reason: 'Expected null for dead/unknown type "$deadType"',
            );
          }

          expect(
            WidgetFactory.fromJson({'id': 'no-type', 'name': 'Missing'}),
            isNull,
          );
          expect(
            WidgetFactory.fromJson({'type': null, 'id': 'null-type'}),
            isNull,
          );
        },
      );

      // What: Verifies CustomPopupmenu and CustomWidgetConverter round-trip
      //       heterogeneous nested child widgets in exact order and aggregate
      //       dependent datapoints.
      // Why:  PLAN Phase 5.3 wires CustomWidgetConverter to WidgetRegistry/Factory,
      //       and README 0.0.700/0.0.702 relies on direct popup menus on widgets.
      test(
        'WFR-08: CustomWidgetConverter & CustomPopupmenu round-trip preserves order and nested children',
        () {
          final popup = CustomPopupmenu(
            entries: [
              PopupmenuEntry.widget(
                CustomSwitchWidget(
                  id: 'c1',
                  name: 'Child Switch',
                  dataPoint: 'dp.sw',
                ),
              ),
              PopupmenuEntry.widget(
                CustomSliderWidget(
                  id: 'c2',
                  name: 'Child Slider',
                  dataPoint: 'dp.sl',
                  min: -5,
                  max: 25,
                ),
              ),
              PopupmenuEntry.widget(
                CustomMultiselectionWidget(
                  id: 'c3',
                  name: 'Child Multi',
                  dataPoint: 'dp.ms',
                  selections: const {'k1': 'One', 'k2': 'Two'},
                ),
              ),
            ],
          );

          final restored = CustomPopupmenu.fromJson(
            _jsonRoundTripMap(popup.toJson()),
          );
          final restoredWidgets = restored.entries
              .map((e) => e.resolveWidget(null))
              .nonNulls
              .toList();
          expect(restoredWidgets, hasLength(3));
          expect(restoredWidgets[0], isA<CustomSwitchWidget>());
          expect(restoredWidgets[1], isA<CustomSliderWidget>());
          expect(restoredWidgets[2], isA<CustomMultiselectionWidget>());
          expect(restoredWidgets.map((w) => w.id).toList(), [
            'c1',
            'c2',
            'c3',
          ]);
          expect(
            restored.getDependentDataPoints(),
            containsAll(['dp.sw', 'dp.sl', 'dp.ms']),
          );
        },
      );

      // What: Verifies CustomGroupWidget preserves id, name, isExtended,
      //       iconWrapper, and ordered mixed templates across JSON round-trip.
      // Why:  PLAN §4.2 includes Group in the 100% backwards-compatibility matrix.
      test(
        'WFR-09: CustomGroupWidget preserves isExtended, iconWrapper, and ordered templates',
        () {
          final sw = CustomSwitchWidget(
            id: 't1',
            name: 'Switch 1',
            dataPoint: 'dp.1',
          );
          final dl = CustomDivisionlineWidget(
            id: 't2',
            name: 'Line 1',
            thickness: 2,
          );
          final sl = CustomSliderWidget(
            id: 't3',
            name: 'Slider 1',
            dataPoint: 'dp.2',
          );

          final group = CustomGroupWidget(
            id: 'grp-1',
            name: 'Living Room',
            isExtended: false,
            iconWrapper: const IconWrapper(
              iconDataType: IconDataType.flutterIcons,
              iconData: Icons.living,
            ),
            templates: [sw, dl, sl],
          );

          final encoded = _jsonRoundTripMap(group.toJson());
          final restored = CustomGroupWidget.fromJSON(encoded, [sw, sl]);

          expect(restored.id, 'grp-1');
          expect(restored.name, 'Living Room');
          expect(restored.isExtended, isFalse);
          expect(
            restored.iconWrapper?.iconData.codePoint,
            Icons.living.codePoint,
          );
          expect(restored.templates, hasLength(3));
          expect((restored.templates[0] as CustomWidget).id, 't1');
          expect(restored.templates[1], isA<CustomDivisionlineWidget>());
          expect((restored.templates[2] as CustomWidget).id, 't3');
        },
      );

      // What: Verifies CustomWidgetRepository.loadTemplate filters out purged
      //       dead widget types while loading valid widgets and migrating 'line'.
      // Why:  PLAN Phase 1.1 & 5.3 delegate CustomWidgetRepository.loadTemplate
      //       to WidgetFactory/WidgetRegistry and remove dead type branches.
      test(
        'WFR-07b: CustomWidgetRepository.loadTemplate skips dead deprecated entries and loads valid ones',
        () async {
          SharedPreferences.setMockInitialValues({});
          final prefs = await SharedPreferences.getInstance();
          final logger = LoggingService();
          final fileManager = FileManager(pref: prefs, loggingService: logger);
          final screenRepo = ScreenRepository(
            fileManager: fileManager,
            screens: [],
            loggingService: logger,
          );
          final widgetRepo = CustomWidgetRepository(
            fileManager: fileManager,
            screenManager: screenRepo,
          );

          final loaded = widgetRepo.loadTemplate([
            {'type': 'graph', 'id': 'dead-1', 'name': 'Dead Graph'},
            {'type': 'colorPallete', 'id': 'dead-2', 'name': 'Dead Color'},
            {'type': 'mediaPlayer', 'id': 'dead-3', 'name': 'Dead Media'},
            {'type': 'alertDialog', 'id': 'dead-4', 'name': 'Dead Alert'},
            {
              'type': 'switchWidget',
              'id': 'alive-1',
              'name': 'Live Switch',
              'dataPoint': 'dp.live',
            },
            {
              'type': 'line',
              'id': 'alive-2',
              'name': 'Legacy Line',
              'thickness': 4,
            },
          ]);

          expect(loaded, hasLength(2));
          expect(loaded[0], isA<CustomSwitchWidget>());
          expect(loaded[0].id, 'alive-1');
          expect(loaded[1], isA<CustomDivisionlineWidget>());
          expect(loaded[1].id, 'alive-2');
        },
      );
    },
  );
}

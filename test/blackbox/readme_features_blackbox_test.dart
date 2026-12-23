import 'dart:convert';

import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home/customwidgets/custompopup/custom_popupmenu.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/button/custom_button_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/colorpicker/custom_colorpicker_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/divisionline/custom_divisionline_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/input/custom_input_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/multiselection/custom_multiselection_widget.dart';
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
import 'package:smart_home/screen/screen.dart';
import 'package:smart_home/services/logging/logging_service.dart';
import 'package:smart_home/utils/icon_data_wrapper.dart';

Map<String, dynamic> _roundTrip(Map<String, dynamic> input) =>
    jsonDecode(jsonEncode(input)) as Map<String, dynamic>;

void main() {
  setUpAll(() {
    WidgetRegistry.ensureInitialized();
  });

  group('README Changelog Features (Blackbox - hiob_app/README.md)', () {
    group(
      'RDM-01: Template & Widget Copying Independence (0.0.602, 0.0.703, 0.0.704)',
      () {
        // What: Verifies cloning CustomValueWidget deep-copies its valueMapper map
        //       so mutating the clone never mutates the original.
        // Why:  README 0.0.602, 0.0.703, and 0.0.704 fixed template copying; a
        //       shallow copy shares the mutable map reference across copies.
        test(
          'cloning CustomValueWidget produces an independent valueMapper',
          () {
            final origValue = CustomValueWidget(
              id: 'v-1',
              name: 'Value',
              dataPoint: 'dp.v',
              valueMapper: {'0': 'Off'},
            );
            final clonedValue = origValue.clone() as CustomValueWidget;
            clonedValue.name = 'Value Copy';
            clonedValue.valueMapper['1'] = 'On';
            expect(origValue.name, 'Value');
            expect(
              origValue.valueMapper.containsKey('1'),
              isFalse,
              reason: 'Mutating cloned valueMapper must not mutate original',
            );
          },
        );

        // What: Verifies cloning CustomMultiselectionWidget deep-copies both its
        //       selections map and its nested customPopupmenu widget list.
        // Why:  README 0.0.703/0.0.704 fixed copying new templates; editing a
        //       copied multiselection's options or popup must not alter the original.
        test(
          'cloning CustomMultiselectionWidget produces independent selections and popupmenu',
          () {
            final origMulti = CustomMultiselectionWidget(
              id: 'm-1',
              name: 'Multi',
              dataPoint: 'dp.m',
              selections: {'a': 'A'},
              customPopupmenu: CustomPopupmenu(
                entries: [
                  PopupmenuEntry.widget(
                    CustomButtonWidget(
                      id: 'pb1',
                      name: 'Pop',
                      dataPoint: 'dp.p',
                    ),
                  ),
                ],
              ),
            );
            final clonedMulti = origMulti.clone() as CustomMultiselectionWidget;
            clonedMulti.selections['b'] = 'B';
            clonedMulti.customPopupmenu?.entries.add(
              PopupmenuEntry.widget(
                CustomButtonWidget(
                  id: 'pb2',
                  name: 'Pop2',
                  dataPoint: 'dp.p2',
                ),
              ),
            );
            expect(
              origMulti.selections.containsKey('b'),
              isFalse,
              reason: 'Mutating cloned selections must not mutate original',
            );
            expect(
              origMulti.customPopupmenu?.entries.length,
              1,
              reason:
                  'Mutating cloned customPopupmenu must not mutate original',
            );
          },
        );

        // What: Verifies cloning CustomTableWidget deep-copies its columns map.
        // Why:  README 0.0.703/0.0.704 fixed copying templates; adding/editing
        //       columns on a cloned table must not modify the original table.
        test('cloning CustomTableWidget produces independent columns', () {
          final origTable = CustomTableWidget(
            id: 't-1',
            name: 'Table',
            dataPoint: 'dp.t',
            columns: {'col1': 'Col 1'},
          );
          final clonedTable = origTable.clone() as CustomTableWidget;
          clonedTable.columns['col2'] = 'Col 2';
          expect(
            origTable.columns.containsKey('col2'),
            isFalse,
            reason: 'Mutating cloned table columns must not mutate original',
          );
        });

        // What: Verifies cloning CustomColorPickerWidget deep-copies pickersEnabled.
        // Why:  README 0.0.703/0.0.704 fixed copying templates; toggling pickers
        //       on a cloned color picker must not modify the original widget.
        test(
          'cloning CustomColorPickerWidget produces independent pickersEnabled',
          () {
            final origColor = CustomColorPickerWidget(
              id: 'c-1',
              name: 'Color',
              dataPoint: 'dp.c',
              pickersEnabled: {ColorPickerType.wheel: true},
            );
            final clonedColor = origColor.clone() as CustomColorPickerWidget;
            clonedColor.pickersEnabled[ColorPickerType.primary] = true;
            expect(
              origColor.pickersEnabled.containsKey(ColorPickerType.primary),
              isFalse,
              reason: 'Mutating cloned pickersEnabled must not mutate original',
            );
          },
        );

        // What: Verifies CustomWidgetRepository.copyTemplates appends a duplicate
        //       with a distinct widget ID so both original and copy coexist.
        // Why:  README 0.0.602/0.0.703/0.0.704 supports copying templates; reusing
        //       the same ID breaks ValueKey(widget.id) (PLAN Phase 3.3) and causes
        //       edits/deletions to collide with the original template.
        test(
          'CustomWidgetRepository.copyTemplates duplicates templates with distinct IDs',
          () async {
            SharedPreferences.setMockInitialValues({});
            final prefs = await SharedPreferences.getInstance();
            final logger = LoggingService();
            final fileManager = FileManager(
              pref: prefs,
              loggingService: logger,
            );
            final screenRepo = ScreenRepository(
              fileManager: fileManager,
              screens: [],
              loggingService: logger,
            );
            final widgetRepo = CustomWidgetRepository(
              fileManager: fileManager,
              screenManager: screenRepo,
            );

            final original = CustomSwitchWidget(
              id: 'orig-sw-1',
              name: 'Hallway Light',
              dataPoint: 'light.hall',
              sendIfOn: '1',
              sendIfOff: '0',
            );
            await widgetRepo.save(template: original);
            expect(widgetRepo.templates, hasLength(1));

            widgetRepo.copyTemplates([original]);
            expect(widgetRepo.templates, hasLength(2));

            final ids = widgetRepo.templates.map((t) => t.id).toSet();
            expect(
              ids,
              hasLength(2),
              reason:
                  'Copied template must receive a unique ID distinct from original',
            );
          },
        );
      },
    );

    group(
      'RDM-02: Slider Negative Values, Label & Update Strategies (0.0.701, 0.0.704, 0.0.706)',
      () {
        // What: Verifies sliders with fully negative bounds (-50..-10) and
        //       crossing-zero bounds (-20..20) serialize cleanly, preserve label
        //       and both onChange/onFinish strategies, and pass manifest validation.
        // Why:  README 0.0.701 (slider label), 0.0.704 (update strategy), and
        //       0.0.706 (negative slider values) must work end-to-end across both
        //       serialization and Phase 5 manifest validation.
        test(
          'supports fully negative and crossing-zero min/max ranges and validates via manifest',
          () {
            final sliderManifest = WidgetRegistry.get('slider')!;

            final negativeRange = CustomSliderWidget(
              id: 'sl-neg',
              name: 'Freezer',
              label: 'Freezer Target',
              dataPoint: 'freezer.temp',
              min: -50,
              max: -10,
              step: 2,
              customSliderWidgetUpdateStrategy:
                  CustomSliderWidgetUpdateStrategy.onChange,
            );

            expect(
              sliderManifest.validateWidget(negativeRange),
              isTrue,
              reason:
                  'Slider manifest must allow valid negative min/max bounds (README 0.0.706)',
            );

            final restoredNeg =
                WidgetFactory.fromJson(_roundTrip(negativeRange.toJson()))
                    as CustomSliderWidget?;
            expect(restoredNeg, isNotNull);
            expect(restoredNeg!.min, -50);
            expect(restoredNeg.max, -10);
            expect(restoredNeg.label, 'Freezer Target');
            expect(
              restoredNeg.customSliderWidgetUpdateStrategy,
              CustomSliderWidgetUpdateStrategy.onChange,
            );

            final crossingZero = CustomSliderWidget(
              id: 'sl-zero',
              name: 'Offset',
              dataPoint: 'temp.offset',
              min: -20,
              max: 20,
              step: 1,
              customSliderWidgetUpdateStrategy:
                  CustomSliderWidgetUpdateStrategy.onFinish,
            );
            expect(sliderManifest.validateWidget(crossingZero), isTrue);

            final restoredZero =
                WidgetFactory.fromJson(_roundTrip(crossingZero.toJson()))
                    as CustomSliderWidget?;
            expect(restoredZero, isNotNull);
            expect(restoredZero!.min, -20);
            expect(restoredZero.max, 20);
            expect(
              restoredZero.customSliderWidgetUpdateStrategy,
              CustomSliderWidgetUpdateStrategy.onFinish,
            );
          },
        );
      },
    );

    group('RDM-03: Value Widget Mapping, Units & Rounding (0.0.702, 0.0.703)', () {
      // What: Verifies Value widget preserves valueMapper entries, prefix/suffix
      //       units, and edge-case round=0 across JSON round-trip.
      // Why:  README 0.0.702/0.0.703 fixed value mapping, units, and rounding;
      //       round=0 is a key edge case where default fallback (round=2) must
      //       not overwrite explicit zero decimal places.
      test('preserves valueMapper, prefix, suffix, and round=0', () {
        final w0 = CustomValueWidget(
          id: 'v-0',
          name: 'Power',
          dataPoint: 'power.w',
          prefix: 'Load: ',
          suffix: ' W',
          round: 0,
          valueMapper: {'0': 'Idle', '1000': 'Peak'},
        );

        final r0 =
            WidgetFactory.fromJson(_roundTrip(w0.toJson()))
                as CustomValueWidget?;
        expect(r0, isNotNull);
        expect(r0!.prefix, 'Load: ');
        expect(r0.suffix, ' W');
        expect(r0.round, 0);
        expect(r0.valueMapper, {'0': 'Idle', '1000': 'Peak'});
      });
    });

    group(
      'RDM-04: Multiselection Reorder & PopupMenu (0.0.603, 0.0.702, 0.0.703)',
      () {
        // What: Verifies reordering selections in CustomMultiselectionWidget
        //       preserves exact non-alphabetical key order and attached
        //       customPopupmenu across JSON serialization/deserialization.
        // Why:  README 0.0.603, 0.0.702, and 0.0.703 specifically called out
        //       editing/reordering selections and popup menus on Multiselection.
        test(
          'preserves exact custom key order after reorder and round-trip with popupmenu',
          () {
            final ms = CustomMultiselectionWidget(
              id: 'ms-order',
              name: 'Scene',
              dataPoint: 'scene.active',
              selections: {'z': 'Night', 'a': 'Morning', 'm': 'Evening'},
              customPopupmenu: CustomPopupmenu(
                entries: [
                  PopupmenuEntry.widget(
                    CustomSwitchWidget(
                      id: 'p1',
                      name: 'Override',
                      dataPoint: 'scene.override',
                    ),
                  ),
                ],
              ),
            );

            final entries = ms.selections.entries.toList();
            final moved = entries.removeAt(2);
            entries.insert(0, moved);
            ms.selections = Map<String, String>.fromEntries(entries);

            final restored =
                WidgetFactory.fromJson(_roundTrip(ms.toJson()))
                    as CustomMultiselectionWidget?;
            expect(restored, isNotNull);
            expect(restored!.selections.keys.toList(), ['m', 'z', 'a']);
            expect(restored.selections.values.toList(), [
              'Evening',
              'Night',
              'Morning',
            ]);
            expect(restored.customPopupmenu?.entries, hasLength(1));
          },
        );
      },
    );

    group('RDM-05: Input Widget Datatype & Send Methods (0.0.704, PLAN Phase 4.5)', () {
      // What: Verifies every combination of CustomInputDisplayConentType and
      //       CustomInputSendMethod round-trips through JSON intact.
      // Why:  README 0.0.704 fixed Inputfield datatype/config issues and PLAN
      //       §4.2 preserves both enum fields in stored JSON.
      test(
        'round-trips all CustomInputDisplayConentType and CustomInputSendMethod values',
        () {
          for (final displayType in CustomInputDisplayConentType.values) {
            for (final sendMethod in CustomInputSendMethod.values) {
              final inp = CustomInputWidget(
                id: 'in-${displayType.name}-${sendMethod.name}',
                name: 'Input',
                dataPoint: 'dp.in',
                hintText: 'Enter value',
                suffix: 'unit',
                fullSize: true,
                customInputDisplayConentType: displayType,
                customInputSendMethod: sendMethod,
              );
              final restored =
                  WidgetFactory.fromJson(_roundTrip(inp.toJson()))
                      as CustomInputWidget?;
              expect(restored, isNotNull);
              expect(restored!.customInputDisplayConentType, displayType);
              expect(restored.customInputSendMethod, sendMethod);
            }
          }
        },
      );

      // What: Verifies CustomInputSendMethod exposes an 'onChanged' strategy.
      // Why:  PLAN Phase 4.5 is marked [x] for "wiring CustomInputSendMethod.onChanged";
      //       if the enum omits onChanged, live-change input sending cannot be configured.
      test(
        'PLAN 4.5 check: CustomInputSendMethod includes onChanged send method',
        () {
          final methodNames = CustomInputSendMethod.values
              .map((e) => EnumName(e).name)
              .toList();
          expect(
            methodNames,
            contains('onChanged'),
            reason:
                'PLAN Phase 4.5 [x] specifies wiring CustomInputSendMethod.onChanged',
          );
        },
      );
    });

    group(
      'RDM-06: WebView Image Flag & Settings (0.0.708-0.0.710, PLAN Phase 4.6)',
      () {
        // What: Verifies WebView image mode flag (true/false) along with zoom and
        //       inline scroll flags survive JSON round-trip.
        // Why:  README 0.0.708 added the image loading checkbox option and PLAN
        //       Phase 4.6 restored the image mode flag on CustomWebViewWidget.
        test(
          'round-trips image mode flag both true and false alongside zoom/scroll flags',
          () {
            for (final isImage in [false, true]) {
              final wv = CustomWebViewWidget(
                id: 'wv-$isImage',
                name: 'Cam/Web',
                dataPoint: 'cam.url',
                url: 'http://192.168.1.50/snap.jpg',
                height: 400,
                image: isImage,
                enabledZoom: !isImage,
                enableInlineScroll: isImage,
              );
              final restored =
                  WidgetFactory.fromJson(_roundTrip(wv.toJson()))
                      as CustomWebViewWidget?;
              expect(restored, isNotNull);
              expect(restored!.image, isImage);
              expect(restored.enabledZoom, !isImage);
              expect(restored.enableInlineScroll, isImage);
              expect(restored.url, 'http://192.168.1.50/snap.jpg');
            }
          },
        );
      },
    );

    group('RDM-07: Widget Ordering in Group, PopupMenu & Screen (0.0.603, 0.0.702)', () {
      // What: Verifies CustomGroupWidget.reorder moves templates downward
      //       (oldIndex < newIndex) and upward (oldIndex > newIndex) accurately.
      // Why:  Guards against off-by-one ReorderableListView index bugs when
      //       reordering widgets inside a group.
      test(
        'CustomGroupWidget.reorder moves templates cleanly in both directions',
        () {
          final w1 = CustomSwitchWidget(
            id: 'w1',
            name: 'First',
            dataPoint: 'dp.1',
          );
          final w2 = CustomSwitchWidget(
            id: 'w2',
            name: 'Second',
            dataPoint: 'dp.2',
          );
          final w3 = CustomSwitchWidget(
            id: 'w3',
            name: 'Third',
            dataPoint: 'dp.3',
          );
          final group = CustomGroupWidget(
            id: 'g-order',
            name: 'Room',
            templates: [w1, w2, w3],
          );

          group.reorder(oldIndex: 0, newIndex: 3);
          expect(group.templates.map((w) => (w as CustomWidget).id).toList(), [
            'w2',
            'w3',
            'w1',
          ]);

          group.reorder(oldIndex: 2, newIndex: 0);
          expect(group.templates.map((w) => (w as CustomWidget).id).toList(), [
            'w1',
            'w2',
            'w3',
          ]);
        },
      );

      // What: Verifies CustomPopupmenu.reorder updates child widget order in
      //       both directions.
      // Why:  README 0.0.702 specifically fixed a reorder bug inside PopUp settings.
      test('CustomPopupmenu.reorder reorders popup widgets accurately', () {
        final p1 = CustomButtonWidget(id: 'p1', name: 'P1', dataPoint: 'dp.1');
        final p2 = CustomButtonWidget(id: 'p2', name: 'P2', dataPoint: 'dp.2');
        final p3 = CustomButtonWidget(id: 'p3', name: 'P3', dataPoint: 'dp.3');
        final popup = CustomPopupmenu(
          entries: [
            PopupmenuEntry.widget(p1),
            PopupmenuEntry.widget(p2),
            PopupmenuEntry.widget(p3),
          ],
        );

        popup.reorder(0, 3);
        expect(
          popup.entries.map((e) => e.resolveWidget(null)?.id).toList(),
          ['p2', 'p3', 'p1'],
        );

        popup.reorder(2, 0);
        expect(
          popup.entries.map((e) => e.resolveWidget(null)?.id).toList(),
          ['p1', 'p2', 'p3'],
        );
      });

      // What: Verifies Screen.reorderWidgetTemplates updates widget order and
      //       persists that exact order through Screen.toJson() / Screen.fromJSON().
      // Why:  README 0.0.603 fixed an ordering bug of widgets inside Screen
      //       settings; ensures reordered dashboard layouts survive app restarts.
      test(
        'Screen preserves widget order across reorderWidgetTemplates and JSON round-trip',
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
          screenRepo.customWidgetManager = widgetRepo;

          final w1 = CustomSwitchWidget(
            id: 's-w1',
            name: 'One',
            dataPoint: 'dp.1',
          );
          final w2 = CustomDivisionlineWidget(
            id: 's-w2',
            name: 'Line',
            thickness: 2,
          );
          final w3 = CustomSliderWidget(
            id: 's-w3',
            name: 'Three',
            dataPoint: 'dp.3',
          );
          widgetRepo.templates.addAll([w1, w3]);

          final screen = Screen(
            id: 'scr-1',
            name: 'Home',
            iconWrapper: const IconWrapper(),
            index: 0,
            widgetTemplates: [w1, w2, w3],
            enabled: true,
          );
          screenRepo.screens.add(screen);

          screen.reorderWidgetTemplates(
            oldIndex: 0,
            newIndex: 3,
            screenManager: screenRepo,
          );
          expect(
            screen.widgetTemplates.map((w) => (w as CustomWidget).id).toList(),
            ['s-w2', 's-w3', 's-w1'],
          );

          final encoded = _roundTrip(screen.toJson());
          final restored = Screen.fromJSON(
            encoded,
            customWidgetManager: widgetRepo,
          );
          expect(
            restored.widgetTemplates
                .map((w) => (w as CustomWidget).id)
                .toList(),
            ['s-w2', 's-w3', 's-w1'],
          );
        },
      );
    });
  });
}

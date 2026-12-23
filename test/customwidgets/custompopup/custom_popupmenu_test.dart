import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home/customwidgets/custompopup/custom_popupmenu.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/slider/custom_slider_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/switch/custom_switch_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/custom_value_widget.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';
import 'package:smart_home/customwidgets/widgets/group/custom_group_widget.dart';
import 'package:smart_home/manager/file_manager.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/screen/screen.dart';
import 'package:smart_home/services/logging/logging_service.dart';
import 'package:smart_home/utils/icon_data_wrapper.dart';

void main() {
  late ScreenRepository screenRepository;
  late CustomWidgetRepository customWidgetRepository;

  setUpAll(() {
    WidgetRegistry.ensureInitialized();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final logger = LoggingService();
    final fileManager = FileManager(pref: prefs, loggingService: logger);
    screenRepository = ScreenRepository(
      fileManager: fileManager,
      screens: [],
      loggingService: logger,
    );
    customWidgetRepository = CustomWidgetRepository(
      fileManager: fileManager,
      screenManager: screenRepository,
    );
    screenRepository.customWidgetManager = customWidgetRepository;
  });

  Screen createScreen(String id, List<dynamic> widgetTemplates) {
    return Screen(
      id: id,
      name: 'Screen $id',
      iconWrapper: const IconWrapper(
        iconData: Icons.home,
        iconDataType: IconDataType.flutterIcons,
      ),
      index: 0,
      widgetTemplates: widgetTemplates,
      enabled: true,
    );
  }

  group('PopupmenuEntry.resolveWidget', () {
    test('returns inline widget directly', () {
      final inlineWidget = CustomSwitchWidget(
        id: 'inline-1',
        name: 'Inline Switch',
        dataPoint: 'dp.inline',
      );
      final entry = PopupmenuEntry.widget(inlineWidget);

      expect(entry.resolveWidget(customWidgetRepository), same(inlineWidget));
    });

    test('resolves global reference by id and returns null if missing', () {
      final globalWidget = CustomValueWidget(
        id: 'global-1',
        name: 'Global Value',
        dataPoint: 'dp.global',
      );
      customWidgetRepository.templates.add(globalWidget);

      expect(
        const PopupmenuEntry.reference(
          'global-1',
        ).resolveWidget(customWidgetRepository),
        same(globalWidget),
      );
      expect(
        const PopupmenuEntry.reference(
          'missing-id',
        ).resolveWidget(customWidgetRepository),
        isNull,
      );
    });
  });

  group('CustomPopupmenu.getDependentDataPoints', () {
    test('collects data points from inline widgets without repository', () {
      final popup = CustomPopupmenu(
        entries: [
          PopupmenuEntry.widget(
            CustomSwitchWidget(id: 's1', name: 'Switch', dataPoint: 'dp.sw'),
          ),
          PopupmenuEntry.widget(
            CustomSliderWidget(
              id: 'sl1',
              name: 'Slider',
              dataPoint: 'dp.sl',
              min: 0,
              max: 100,
            ),
          ),
        ],
      );

      expect(popup.getDependentDataPoints(), equals(['dp.sw', 'dp.sl']));
    });

    test('skips reference entries safely when repository is null', () {
      final popup = CustomPopupmenu(
        entries: [
          PopupmenuEntry.widget(
            CustomSwitchWidget(id: 's1', name: 'Switch', dataPoint: 'dp.sw'),
          ),
          const PopupmenuEntry.reference('global-1'),
        ],
      );

      expect(popup.getDependentDataPoints(), equals(['dp.sw']));
    });

    test(
      'collects data points from mixed inline and global reference entries',
      () {
        final globalWidget = CustomValueWidget(
          id: 'global-1',
          name: 'Global Temp',
          dataPoint: 'dp.temp',
        );
        customWidgetRepository.templates.add(globalWidget);

        final popup = CustomPopupmenu(
          entries: [
            PopupmenuEntry.widget(
              CustomSwitchWidget(id: 's1', name: 'Switch', dataPoint: 'dp.sw'),
            ),
            const PopupmenuEntry.reference('global-1'),
            const PopupmenuEntry.reference('deleted-widget'),
          ],
        );

        expect(
          popup.getDependentDataPoints(repository: customWidgetRepository),
          equals(['dp.sw', 'dp.temp']),
        );
      },
    );

    test(
      'recursively collects data points from nested inline and referenced popups',
      () {
        final deepGlobal = CustomValueWidget(
          id: 'deep-global',
          name: 'Deep Global',
          dataPoint: 'dp.deep',
        );
        final midGlobal = CustomSwitchWidget(
          id: 'mid-global',
          name: 'Mid Global',
          dataPoint: 'dp.mid',
          customPopupmenu: CustomPopupmenu(
            entries: [
              const PopupmenuEntry.reference('deep-global'),
              PopupmenuEntry.widget(
                CustomValueWidget(
                  id: 'deep-inline',
                  name: 'Deep Inline',
                  dataPoint: 'dp.deep.inline',
                ),
              ),
            ],
          ),
        );
        customWidgetRepository.templates.addAll([deepGlobal, midGlobal]);

        final rootPopup = CustomPopupmenu(
          entries: [
            PopupmenuEntry.widget(
              CustomSwitchWidget(
                id: 'inline-parent',
                name: 'Inline Parent',
                dataPoint: 'dp.inline.parent',
                customPopupmenu: CustomPopupmenu(
                  entries: [const PopupmenuEntry.reference('mid-global')],
                ),
              ),
            ),
          ],
        );

        expect(
          rootPopup.getDependentDataPoints(repository: customWidgetRepository),
          equals(['dp.inline.parent', 'dp.mid', 'dp.deep', 'dp.deep.inline']),
        );
      },
    );

    test(
      'handles diamond shared references without duplicating traversal',
      () {
        final shared = CustomValueWidget(
          id: 'shared',
          name: 'Shared',
          dataPoint: 'dp.shared',
        );
        final branchA = CustomSwitchWidget(
          id: 'branch-a',
          name: 'Branch A',
          dataPoint: 'dp.a',
          customPopupmenu: CustomPopupmenu(
            entries: [const PopupmenuEntry.reference('shared')],
          ),
        );
        final branchB = CustomSwitchWidget(
          id: 'branch-b',
          name: 'Branch B',
          dataPoint: 'dp.b',
          customPopupmenu: CustomPopupmenu(
            entries: [const PopupmenuEntry.reference('shared')],
          ),
        );
        customWidgetRepository.templates.addAll([shared, branchA, branchB]);

        final popup = CustomPopupmenu(
          entries: [
            const PopupmenuEntry.reference('branch-a'),
            const PopupmenuEntry.reference('branch-b'),
          ],
        );

        expect(
          popup.getDependentDataPoints(repository: customWidgetRepository),
          equals(['dp.a', 'dp.shared', 'dp.b']),
        );
      },
    );
  });

  group('Cycle protection', () {
    test('terminates on direct self-reference cycle (A -> A)', () {
      final widgetA = CustomSwitchWidget(
        id: 'widget-a',
        name: 'Widget A',
        dataPoint: 'dp.a',
        customPopupmenu: CustomPopupmenu(
          entries: [const PopupmenuEntry.reference('widget-a')],
        ),
      );
      customWidgetRepository.templates.add(widgetA);

      expect(
        widgetA.customPopupmenu!.getDependentDataPoints(
          repository: customWidgetRepository,
        ),
        equals(['dp.a']),
      );
    });

    test('terminates on mutual 2-widget cycle (A -> B -> A)', () {
      final widgetA = CustomSwitchWidget(
        id: 'widget-a',
        name: 'Widget A',
        dataPoint: 'dp.a',
        customPopupmenu: CustomPopupmenu(
          entries: [const PopupmenuEntry.reference('widget-b')],
        ),
      );
      final widgetB = CustomValueWidget(
        id: 'widget-b',
        name: 'Widget B',
        dataPoint: 'dp.b',
        customPopupmenu: CustomPopupmenu(
          entries: [const PopupmenuEntry.reference('widget-a')],
        ),
      );
      customWidgetRepository.templates.addAll([widgetA, widgetB]);

      expect(
        widgetA.customPopupmenu!.getDependentDataPoints(
          repository: customWidgetRepository,
        ),
        equals(['dp.b', 'dp.a']),
      );
    });

    test('terminates on multi-hop mixed inline + reference cycle', () {
      final widgetA = CustomSwitchWidget(
        id: 'widget-a',
        name: 'Widget A',
        dataPoint: 'dp.a',
        customPopupmenu: CustomPopupmenu(
          entries: [
            PopupmenuEntry.widget(
              CustomValueWidget(
                id: 'inline-x',
                name: 'Inline X',
                dataPoint: 'dp.x',
                customPopupmenu: CustomPopupmenu(
                  entries: [const PopupmenuEntry.reference('widget-b')],
                ),
              ),
            ),
          ],
        ),
      );
      final widgetB = CustomSwitchWidget(
        id: 'widget-b',
        name: 'Widget B',
        dataPoint: 'dp.b',
        customPopupmenu: CustomPopupmenu(
          entries: [const PopupmenuEntry.reference('widget-c')],
        ),
      );
      final widgetC = CustomValueWidget(
        id: 'widget-c',
        name: 'Widget C',
        dataPoint: 'dp.c',
        customPopupmenu: CustomPopupmenu(
          entries: [const PopupmenuEntry.reference('widget-a')],
        ),
      );
      customWidgetRepository.templates.addAll([widgetA, widgetB, widgetC]);

      expect(
        widgetA.customPopupmenu!.getDependentDataPoints(
          repository: customWidgetRepository,
        ),
        equals(['dp.x', 'dp.b', 'dp.c', 'dp.a']),
      );
    });

    test('terminates on direct object-graph popup cycle', () {
      final popup = CustomPopupmenu(entries: []);
      final inlineWidget = CustomSwitchWidget(
        id: 'inline-loop',
        name: 'Loop',
        dataPoint: 'dp.loop',
        customPopupmenu: popup,
      );
      popup.entries.add(PopupmenuEntry.widget(inlineWidget));

      expect(popup.getDependentDataPoints(), equals(['dp.loop']));
    });
  });

  group('ScreenRepository & Screen getDependentDataPoints', () {
    test(
      'collects data points from popup references whose global widgets are not on any screen',
      () {
        final offScreenGlobal = CustomValueWidget(
          id: 'off-screen',
          name: 'Off Screen',
          dataPoint: 'dp.offscreen',
          customPopupmenu: CustomPopupmenu(
            entries: [
              PopupmenuEntry.widget(
                CustomSwitchWidget(
                  id: 'nested-inline',
                  name: 'Nested Inline',
                  dataPoint: 'dp.nested.inline',
                ),
              ),
            ],
          ),
        );
        final onScreenWidget = CustomSwitchWidget(
          id: 'on-screen',
          name: 'On Screen',
          dataPoint: 'dp.onscreen',
          customPopupmenu: CustomPopupmenu(
            entries: [const PopupmenuEntry.reference('off-screen')],
          ),
        );
        customWidgetRepository.templates.addAll([
          offScreenGlobal,
          onScreenWidget,
        ]);

        final screen = createScreen('s1', [onScreenWidget]);
        screenRepository.screens = [screen];

        expect(
          screenRepository.getDependentDataPoints(),
          equals(['dp.onscreen', 'dp.offscreen', 'dp.nested.inline']),
        );
        expect(
          screen.getDependentDataPoints(repository: customWidgetRepository),
          equals(['dp.onscreen', 'dp.offscreen', 'dp.nested.inline']),
        );
      },
    );

    test(
      'collects popup data points inside nested groups and handles cyclic references',
      () {
        final globalA = CustomSwitchWidget(
          id: 'global-a',
          name: 'Global A',
          dataPoint: 'dp.a',
          customPopupmenu: CustomPopupmenu(
            entries: [const PopupmenuEntry.reference('global-b')],
          ),
        );
        final globalB = CustomValueWidget(
          id: 'global-b',
          name: 'Global B',
          dataPoint: 'dp.b',
          customPopupmenu: CustomPopupmenu(
            entries: [const PopupmenuEntry.reference('global-a')],
          ),
        );
        customWidgetRepository.templates.addAll([globalA, globalB]);

        final innerGroup = CustomGroupWidget(
          id: 'grp-inner',
          name: 'Inner',
          templates: [globalA],
        );
        final outerGroup = CustomGroupWidget(
          id: 'grp-outer',
          name: 'Outer',
          templates: [innerGroup],
        );
        final screen = createScreen('s1', [outerGroup]);
        screenRepository.screens = [screen];

        expect(
          screenRepository.getDependentDataPoints(),
          equals(['dp.a', 'dp.b']),
        );
        expect(
          screen.getDependentDataPoints(repository: customWidgetRepository),
          equals(['dp.a', 'dp.b']),
        );
      },
    );

    test('terminates on cyclic CustomGroupWidget hierarchy', () {
      final widget = CustomSwitchWidget(
        id: 'w1',
        name: 'W1',
        dataPoint: 'dp.w1',
      );
      final group = CustomGroupWidget(
        id: 'grp-loop',
        name: 'Loop Group',
        templates: [widget],
      );
      group.templates.add(group);

      final screen = createScreen('s1', [group]);
      screenRepository.screens = [screen];

      expect(screenRepository.getDependentDataPoints(), equals(['dp.w1']));
      expect(
        screen.getDependentDataPoints(repository: customWidgetRepository),
        equals(['dp.w1']),
      );
    });
  });

  group('CustomPopupmenu reorder, clone, and JSON', () {
    test('reorder reorders mixed inline and reference entries', () {
      final inlineA = CustomSwitchWidget(
        id: 'a',
        name: 'A',
        dataPoint: 'dp.a',
      );
      final popup = CustomPopupmenu(
        entries: [
          PopupmenuEntry.widget(inlineA),
          const PopupmenuEntry.reference('ref-1'),
          const PopupmenuEntry.reference('ref-2'),
        ],
      );

      popup.reorder(0, 3);

      expect(popup.entries, [
        const PopupmenuEntry.reference('ref-1'),
        const PopupmenuEntry.reference('ref-2'),
        PopupmenuEntry.widget(inlineA),
      ]);
    });

    test('clone deep-clones inline widgets and preserves reference ids', () {
      final inlineWidget = CustomSwitchWidget(
        id: 'inline-1',
        name: 'Original',
        dataPoint: 'dp.orig',
      );
      final original = CustomPopupmenu(
        entries: [
          PopupmenuEntry.widget(inlineWidget),
          const PopupmenuEntry.reference('global-ref'),
        ],
      );

      final cloned = original.clone();
      expect(cloned.entries, hasLength(2));

      final clonedInline = cloned.entries[0].when(
        widget: (w) => w,
        reference: (_) => null,
      );
      expect(clonedInline, isNotNull);
      expect(identical(clonedInline, inlineWidget), isFalse);

      clonedInline!.name = 'Mutated';
      expect(inlineWidget.name, equals('Original'));

      expect(cloned.entries[1], equals(const PopupmenuEntry.reference('global-ref')));
    });

    test('JSON round-trip preserves order of inline and reference entries', () {
      final popup = CustomPopupmenu(
        entries: [
          PopupmenuEntry.widget(
            CustomSwitchWidget(id: 's1', name: 'Switch', dataPoint: 'dp.sw'),
          ),
          const PopupmenuEntry.reference('global-1'),
          PopupmenuEntry.widget(
            CustomValueWidget(id: 'v1', name: 'Value', dataPoint: 'dp.val'),
          ),
        ],
      );

      final decoded = jsonDecode(jsonEncode(popup.toJson()))
          as Map<String, dynamic>;
      final restored = CustomPopupmenu.fromJson(decoded);

      expect(restored.entries, hasLength(3));
      expect(
        restored.entries[0].when(widget: (w) => w.id, reference: (_) => null),
        equals('s1'),
      );
      expect(
        restored.entries[1],
        equals(const PopupmenuEntry.reference('global-1')),
      );
      expect(
        restored.entries[2].when(widget: (w) => w.id, reference: (_) => null),
        equals('v1'),
      );
    });

    test('fromJson supports legacy customWidgets key and missing entries', () {
      final legacyJson =
          jsonDecode(
                jsonEncode({
                  'customWidgets': [
                    CustomSwitchWidget(
                      id: 'legacy-sw',
                      name: 'Legacy Switch',
                      dataPoint: 'dp.legacy.sw',
                    ).toJson(),
                    CustomValueWidget(
                      id: 'legacy-val',
                      name: 'Legacy Value',
                      dataPoint: 'dp.legacy.val',
                      customPopupmenu: CustomPopupmenu(
                        entries: [
                          PopupmenuEntry.widget(
                            CustomSwitchWidget(
                              id: 'nested-legacy',
                              name: 'Nested',
                              dataPoint: 'dp.nested',
                            ),
                          ),
                        ],
                      ),
                    ).toJson(),
                  ],
                }),
              )
              as Map<String, dynamic>;

      // Simulate legacy nested popup key as well
      final secondWidgetJson =
          (legacyJson['customWidgets'] as List<dynamic>)[1]
              as Map<String, dynamic>;
      final nestedPopupJson =
          secondWidgetJson['customPopupmenu'] as Map<String, dynamic>;
      nestedPopupJson['customWidgets'] = nestedPopupJson.remove('entries');

      final restored = CustomPopupmenu.fromJson(legacyJson);
      expect(restored.entries, hasLength(2));
      expect(
        restored.getDependentDataPoints(),
        equals(['dp.legacy.sw', 'dp.legacy.val', 'dp.nested']),
      );

      final emptyRestored = CustomPopupmenu.fromJson(<String, dynamic>{});
      expect(emptyRestored.entries, isEmpty);

      final unknownLegacyRestored = CustomPopupmenu.fromJson(<String, dynamic>{
        'customWidgets': [
          {'type': 'legacyUnknownWidget', 'id': 'old-1', 'name': 'Old'},
        ],
      });
      expect(unknownLegacyRestored.entries, hasLength(1));
      expect(
        unknownLegacyRestored.entries.first.when(
          widget: (w) => w.name,
          reference: (_) => null,
        ),
        equals('Please only use new widgets'),
      );
    });
  });
}

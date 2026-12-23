import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/custompopup/custom_popupmenu.dart';
import 'package:smart_home/customwidgets/custompopup/view/settings/cutsom_popupmenu_settings_view.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/bloc/cubit/custom_widget_bloc_cubit.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/switch/custom_switch_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/custom_value_widget.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';
import 'package:smart_home/l10n/app_localizations.dart';
import 'package:smart_home/manager/file_manager.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/services/logging/logging_service.dart';

void main() {
  late ScreenRepository screenRepository;
  late CustomWidgetRepository customWidgetRepository;
  late CustomWidgetBlocCubit cubit;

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
    cubit = CustomWidgetBlocCubit();
  });

  tearDown(() async {
    await cubit.close();
  });

  Widget buildTestApp({
    required CustomWidget parentWidget,
    required CustomPopupmenu popupmenu,
  }) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ScreenRepository>.value(value: screenRepository),
        RepositoryProvider<CustomWidgetRepository>.value(
          value: customWidgetRepository,
        ),
      ],
      child: BlocProvider<CustomWidgetBlocCubit>.value(
        value: cubit,
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CustomPopupmenuSettingsView(
                customWidget: parentWidget,
                customPopupmenu: popupmenu,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'links an existing global widget via dialog, excludes parent widget, and displays linked tile',
    (tester) async {
      final parentWidget = CustomSwitchWidget(
        id: 'parent-1',
        name: 'Parent Switch',
        dataPoint: 'dp.parent',
      );
      final globalValue = CustomValueWidget(
        id: 'global-val-1',
        name: 'Living Room Temp',
        dataPoint: 'dp.temp',
      );
      customWidgetRepository.templates.addAll([parentWidget, globalValue]);

      final popup = CustomPopupmenu(entries: []);

      await tester.pumpWidget(
        buildTestApp(parentWidget: parentWidget, popupmenu: popup),
      );

      expect(find.text('Add Widget'), findsOneWidget);
      expect(find.text('Link Existing Widget'), findsOneWidget);

      await tester.tap(find.text('Link Existing Widget'));
      await tester.pumpAndSettle();

      // Parent widget's type should not appear because parent itself is excluded
      expect(find.text('Parent Switch'), findsNothing);

      // Expand the value category and select Living Room Temp
      await tester.tap(find.text('${WidgetType.valueNew.name} (1)'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Living Room Temp'),
          matching: find.byType(Checkbox),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Link'));
      await tester.pumpAndSettle();

      expect(
        popup.entries,
        equals([const PopupmenuEntry.reference('global-val-1')]),
      );
      expect(find.text('Living Room Temp'), findsOneWidget);
      expect(
        find.text('${WidgetType.valueNew.name} • Linked'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.link), findsNWidgets(2));

      // Tapping Link Existing Widget again should report no other widgets left
      await tester.tap(find.text('Link Existing Widget'));
      await tester.pump();
      expect(
        find.text('No other global widgets available to link'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'shows snackbar when no other global widgets are available to link',
    (tester) async {
      final parentWidget = CustomSwitchWidget(
        id: 'parent-1',
        name: 'Parent Switch',
        dataPoint: 'dp.parent',
      );
      customWidgetRepository.templates.add(parentWidget);

      final popup = CustomPopupmenu(entries: []);

      await tester.pumpWidget(
        buildTestApp(parentWidget: parentWidget, popupmenu: popup),
      );

      await tester.tap(find.text('Link Existing Widget'));
      await tester.pump();

      expect(
        find.text('No other global widgets available to link'),
        findsOneWidget,
      );
      expect(popup.entries, isEmpty);
    },
  );

  testWidgets(
    'displays missing linked widget tile and allows dismissing it without modifying repository',
    (tester) async {
      final parentWidget = CustomSwitchWidget(
        id: 'parent-1',
        name: 'Parent Switch',
        dataPoint: 'dp.parent',
      );
      final globalValue = CustomValueWidget(
        id: 'global-val-1',
        name: 'Bedroom Temp',
        dataPoint: 'dp.bed.temp',
      );
      customWidgetRepository.templates.addAll([parentWidget, globalValue]);

      final popup = CustomPopupmenu(
        entries: [
          const PopupmenuEntry.reference('global-val-1'),
          const PopupmenuEntry.reference('deleted-id-99'),
        ],
      );

      await tester.pumpWidget(
        buildTestApp(parentWidget: parentWidget, popupmenu: popup),
      );

      expect(find.text('Bedroom Temp'), findsOneWidget);
      expect(find.text('Missing linked widget'), findsOneWidget);
      expect(find.text('ID: deleted-id-99'), findsOneWidget);
      expect(find.byIcon(Icons.link_off), findsOneWidget);

      // Dismiss the linked widget entry
      await tester.drag(
        find.widgetWithText(ListTile, 'Bedroom Temp'),
        const Offset(500, 0),
      );
      await tester.pumpAndSettle();

      expect(
        popup.entries,
        equals([const PopupmenuEntry.reference('deleted-id-99')]),
      );
      // Global template itself must remain untouched in repository
      expect(customWidgetRepository.templates, contains(globalValue));
    },
  );
}

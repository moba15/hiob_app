import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/divisionline/custom_divisionline_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/switch/custom_switch_widget.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';
import 'package:smart_home/customwidgets/view/custom_widget_tile.dart';
import 'package:smart_home/customwidgets/widgets/group/custom_group_widget.dart';
import 'package:smart_home/customwidgets/widgets/group/view/cutsom_group_widget_tile.dart';
import 'package:smart_home/customwidgets/widgets/group/view/settings/custom_group_widget_settings.dart';
import 'package:smart_home/di/injection.dart';
import 'package:smart_home/l10n/app_localizations.dart';
import 'package:smart_home/manager/file_manager.dart';
import 'package:smart_home/model/device/device_interface.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/services/device/device_service_interface.dart';
import 'package:smart_home/services/logging/logging_service.dart';
import 'package:smart_home/settings/general_settings/view/template_adder.dart';
import 'package:smart_home/settings/widget_settings/widget_template_settings/view/template_add_edit_page.dart';
import 'package:smart_home/utils/widgets/dropdown_search/cubit/cubit/async_search_cubit_factory.dart';

import '../integration/test_harness.dart';

void main() {
  late ScreenRepository screenRepository;
  late CustomWidgetRepository customWidgetRepository;
  late FakeIntegrationDeviceService deviceService;

  setUpAll(() {
    WidgetRegistry.ensureInitialized();
    if (!getIt.isRegistered<AsyncSearchCubitFactory>()) {
      getIt.registerLazySingleton<AsyncSearchCubitFactory>(
        () => AsyncSearchCubitFactory(logger: LoggingService()),
      );
    }
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'HioB Test',
      packageName: 'de.bachmaier.smart_home',
      version: '0.1.0',
      buildNumber: '1',
      buildSignature: '',
    );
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
    deviceService = FakeIntegrationDeviceService();
  });

  tearDown(() async {
    await deviceService.dispose();
  });

  Widget wrapApp(Widget child) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ScreenRepository>.value(value: screenRepository),
        RepositoryProvider<CustomWidgetRepository>.value(
          value: customWidgetRepository,
        ),
        RepositoryProvider<DeviceServiceInterface<DeviceInterface>>.value(
          value: deviceService,
        ),
        RepositoryProvider<DeviceServiceInterface>.value(value: deviceService),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  testWidgets(
    'WidgetTemplateListPage renders distinct tiles for group, division line, and regular widget and opens CustomGroupWidgetSettingsPage on tap',
    (tester) async {
      final sw = CustomSwitchWidget(
        id: 'sw-1',
        name: 'Kitchen Light',
        dataPoint: 'dp.sw',
      );
      final group = CustomGroupWidget(
        id: 'grp-1',
        name: 'Living Room',
        templates: [sw],
      );
      final line = CustomDivisionlineWidget(
        id: 'line-1',
        name: 'Line (t: 3)',
        thickness: 3,
      );

      await tester.pumpWidget(
        wrapApp(
          Scaffold(
            body: WidgetTemplateListPage(
              screenManager: screenRepository,
              widgetTemplates: [group, line, sw],
              onReorder: (_, __) {},
              removeTemplate: (_) {},
            ),
          ),
        ),
      );

      expect(find.byType(CustomGroupWidgetTile), findsOneWidget);
      expect(find.byType(CustomWidgetTemplateTile), findsOneWidget);
      expect(find.text('Line'), findsOneWidget);
      expect(find.text('Thickness: 3'), findsOneWidget);

      await tester.tap(find.byType(CustomGroupWidgetTile));
      await tester.pumpAndSettle();

      expect(find.byType(CustomGroupWidgetSettingsPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'CustomWidgetTemplateTile routes CustomGroupWidget to CustomGroupWidgetSettingsPage',
    (tester) async {
      final group = CustomGroupWidget(id: 'grp-2', name: 'Office');

      await tester.pumpWidget(
        wrapApp(
          Scaffold(
            body: CustomWidgetTemplateTile(
              customWidget: group,
              customWidgetManager: customWidgetRepository,
              toggleSelect: null,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CustomWidgetTemplateTile));
      await tester.pumpAndSettle();

      expect(find.byType(CustomGroupWidgetSettingsPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'TemplateAddPage does not throw TypeError if passed a CustomGroupWidget',
    (tester) async {
      final group = CustomGroupWidget(id: 'grp-3', name: 'Bedroom');

      await tester.pumpWidget(
        wrapApp(
          TemplateAddPage(
            customWidgetManager: customWidgetRepository,
            preSelectedTemplate: group,
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
    },
  );

  test('CustomGroupWidget.name setter updates name', () {
    final group = CustomGroupWidget(id: 'grp-4', name: 'Old Name');
    group.name = 'New Name';
    expect(group.name, 'New Name');
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/input/custom_input_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/switch/custom_switch_widget.dart';
import 'package:smart_home/customwidgets/registry/auto_settings_form.dart';
import 'package:smart_home/customwidgets/registry/manifests/input_widget_manifest.dart';
import 'package:smart_home/customwidgets/registry/manifests/switch_widget_manifest.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/di/injection.dart';
import 'package:smart_home/model/device/device_interface.dart';
import 'package:smart_home/services/logging/logging_service.dart';
import 'package:smart_home/utils/widgets/dropdown_search/cubit/cubit/async_search_cubit_factory.dart';

import 'test_harness.dart';

void main() {
  setUpAll(() {
    WidgetRegistry.ensureInitialized();
    if (!getIt.isRegistered<AsyncSearchCubitFactory>()) {
      getIt.registerLazySingleton<AsyncSearchCubitFactory>(
        () => AsyncSearchCubitFactory(logger: LoggingService()),
      );
    }
  });

  group('AutoSettingsForm & Showcase Integration (PLAN Phases 1.4 & 5.2-5.3)', () {
    // What: Verifies AutoSettingsForm renders schema fields for SwitchWidgetManifest
    //       (including backend-agnostic StateSearchBar without IobrokerObject cast),
    //       writes user text edits back to the model, notifies onChanged, validates,
    //       and exposes non-empty Showcase showKeys without throwing UnimplementedError.
    // Why:  PLAN Phase 1.4 removed the IobrokerObject cast in StateSearchBar, and
    //       Phase 5.2 & §9 require AutoSettingsForm to replace broken UnimplementedError
    //       showKeys so Showcase help works in TemplateAddPage.
    testWidgets(
      'INT-11: AutoSettingsForm edits Switch model, validates, and exposes Showcase keys cleanly',
      (tester) async {
        final service = FakeIntegrationDeviceService(
          devices: [
            DeviceInterface(
              id: 'light.bedroom',
              name: 'Bedroom Light',
              stateType: 'boolean',
              read: true,
              write: true,
            ),
          ],
        );
        final bloc = DeviceStateBloc(deviceService: service);
        addTearDown(() async {
          await bloc.close();
          await service.dispose();
        });
        final generalRepo = await createTestGeneralRepository();

        final manifest = SwitchWidgetManifest();
        final model = manifest.createDefault();
        final formKey = GlobalKey<AutoSettingsFormState<CustomSwitchWidget>>();
        var changeCount = 0;

        await pumpHiobTestApp(
          tester,
          child: ShowCaseWidget(
            builder: (context) => SingleChildScrollView(
              child: AutoSettingsForm<CustomSwitchWidget>(
                key: formKey,
                manifest: manifest,
                widgetModel: model,
                onChanged: () => changeCount++,
              ),
            ),
          ),
          deviceStateBloc: bloc,
          deviceService: service,
          generalRepository: generalRepo,
          surfaceSize: const Size(800, 1200),
        );
        await tester.pumpAndSettle();

        // Showcase keys must be generated without throwing UnimplementedError
        final showKeys = formKey.currentState!.showKeys;
        expect(showKeys, isNotEmpty);

        // Default Switch has no dataPoint -> validation fails until assigned
        expect(formKey.currentState!.validate(), isFalse);

        // Edit the 'Label (optional)' text field and verify live model mutation
        final labelField = find.widgetWithText(TextField, 'Label (optional)');
        expect(labelField, findsOneWidget);
        await tester.enterText(labelField, 'Bedroom Lamp');
        await tester.pump();

        expect(model.label, 'Bedroom Lamp');
        expect(changeCount, greaterThan(0));

        // Assigning dataPoint makes manifest validation pass
        model.dataPoint = 'light.bedroom';
        expect(formKey.currentState!.validate(), isTrue);
      },
    );

    // What: Verifies AutoSettingsForm for InputWidgetManifest renders the
    //       CustomInputSendMethod dropdown with both 'On enter' and 'On change'
    //       options and updates the model when 'On change' is selected.
    // Why:  Confirms end-to-end settings configurability for PLAN Phase 4.5
    //       (CustomInputSendMethod.onChanged) through Phase 5's AutoSettingsForm.
    testWidgets(
      'INT-12: AutoSettingsForm for Input widget allows selecting CustomInputSendMethod.onChanged',
      (tester) async {
        final service = FakeIntegrationDeviceService();
        final bloc = DeviceStateBloc(deviceService: service);
        addTearDown(() async {
          await bloc.close();
          await service.dispose();
        });
        final generalRepo = await createTestGeneralRepository();

        final manifest = InputWidgetManifest();
        final model = manifest.createDefault();
        model.customInputSendMethod = CustomInputSendMethod.onSubmitted;

        await pumpHiobTestApp(
          tester,
          child: ShowCaseWidget(
            builder: (context) => SingleChildScrollView(
              child: AutoSettingsForm<CustomInputWidget>(
                manifest: manifest,
                widgetModel: model,
              ),
            ),
          ),
          deviceStateBloc: bloc,
          deviceService: service,
          generalRepository: generalRepo,
          surfaceSize: const Size(800, 1200),
        );
        await tester.pumpAndSettle();

        // Scroll into view if needed, open dropdown, and select 'On change'
        await tester.ensureVisible(find.text('On enter'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('On enter'));
        await tester.pumpAndSettle();

        expect(find.text('On change'), findsWidgets);
        await tester.tap(find.text('On change').last);
        await tester.pumpAndSettle();

        expect(model.customInputSendMethod, CustomInputSendMethod.onChanged);
      },
    );
  });
}

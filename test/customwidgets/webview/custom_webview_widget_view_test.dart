import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/webview/custom_webview_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/webview/view/custom_webview_widget_view.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';

import '../../integration/test_harness.dart';

class _FakeWebViewController extends PlatformInAppWebViewController {
  _FakeWebViewController(super.params) : super.implementation();

  final List<String> loadedUrls = [];
  int reloadCount = 0;
  InAppWebViewSettings? lastSettings;

  @override
  Future<void> loadUrl({
    required URLRequest urlRequest,
    Uri? iosAllowingReadAccessTo,
    WebUri? allowingReadAccessTo,
  }) async {
    loadedUrls.add(urlRequest.url.toString());
  }

  @override
  Future<void> reload() async {
    reloadCount++;
  }

  @override
  Future<void> setSettings({required InAppWebViewSettings settings}) async {
    lastSettings = settings;
  }
}

class _FakePlatformSurface extends StatefulWidget {
  const _FakePlatformSurface({required this.params, required this.onCreated});

  final PlatformInAppWebViewWidgetCreationParams params;
  final void Function(_FakeWebViewController controller) onCreated;

  @override
  State<_FakePlatformSurface> createState() => _FakePlatformSurfaceState();
}

class _FakePlatformSurfaceState extends State<_FakePlatformSurface> {
  @override
  void initState() {
    super.initState();
    final controller = _FakeWebViewController(
      PlatformInAppWebViewControllerCreationParams(
        id: 1,
        webviewParams: widget.params,
      ),
    );
    widget.onCreated(controller);
    widget.params.onWebViewCreated?.call(
      widget.params.controllerFromPlatform?.call(controller) ?? controller,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand(
      child: ColoredBox(
        key: ValueKey('fake-inappwebview'),
        color: Colors.transparent,
      ),
    );
  }
}

class _FakeWebViewWidget extends PlatformInAppWebViewWidget {
  _FakeWebViewWidget(super.params, this.onCreated) : super.implementation();

  final void Function(_FakeWebViewController controller) onCreated;

  @override
  Widget build(BuildContext context) {
    return _FakePlatformSurface(params: params, onCreated: onCreated);
  }

  @override
  void dispose() {}

  @override
  T controllerFromPlatform<T>(PlatformInAppWebViewController controller) {
    throw UnimplementedError();
  }
}

class _FakeInAppWebViewPlatform extends InAppWebViewPlatform {
  final List<PlatformInAppWebViewWidgetCreationParams> createdParams = [];
  _FakeWebViewController? lastController;

  @override
  PlatformInAppWebViewWidget createPlatformInAppWebViewWidget(
    PlatformInAppWebViewWidgetCreationParams params,
  ) {
    createdParams.add(params);
    return _FakeWebViewWidget(params, (controller) {
      lastController = controller;
    });
  }

  @override
  PlatformInAppWebViewController createPlatformInAppWebViewController(
    PlatformInAppWebViewControllerCreationParams params,
  ) {
    return _FakeWebViewController(params);
  }
}

void main() {
  late _FakeInAppWebViewPlatform fakePlatform;

  setUp(() {
    fakePlatform = _FakeInAppWebViewPlatform();
    InAppWebViewPlatform.instance = fakePlatform;
  });

  group('CustomWebViewWidgetView', () {
    testWidgets('renders InAppWebView on Linux and resolves static URL', (
      tester,
    ) async {
      final widget = CustomWebViewWidget(
        id: 'wv-1',
        name: 'Dashboard',
        dataPoint: null,
        url: 'example.com/status',
        height: 320,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomWebViewWidgetView(customWebViewWidget: widget),
          ),
        ),
      );

      expect(find.textContaining('not supported'), findsNothing);
      expect(find.byKey(const ValueKey('fake-inappwebview')), findsOneWidget);
      expect(fakePlatform.createdParams, hasLength(1));
      expect(
        fakePlatform.createdParams.first.initialUrlRequest?.url.toString(),
        'https://example.com/status',
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('fake-inappwebview'))).height,
        320,
      );
    });

    testWidgets(
      'handles null static url with dataPoint and reacts to updates',
      (tester) async {
        final deviceService = FakeIntegrationDeviceService(
          initialValues: {'cam.url': 'http://192.168.1.50:8080'},
        );
        final bloc = DeviceStateBloc(deviceService: deviceService);
        addTearDown(() async {
          await bloc.close();
          await deviceService.dispose();
        });

        final widget = CustomWebViewWidget(
          id: 'wv-dp',
          name: 'Dynamic WebView',
          dataPoint: 'cam.url',
          url: null,
          height: 400,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider.value(
              value: bloc,
              child: Scaffold(
                body: CustomWebViewWidgetView(customWebViewWidget: widget),
              ),
            ),
          ),
        );

        expect(find.byKey(const ValueKey('fake-inappwebview')), findsOneWidget);
        expect(
          fakePlatform.createdParams.first.initialUrlRequest?.url.toString(),
          'http://192.168.1.50:8080',
        );

        deviceService.pushBatch({'cam.url': 'home.local/view'});
        await tester.pumpAndSettle();

        expect(fakePlatform.lastController?.loadedUrls, [
          'https://home.local/view',
        ]);
      },
    );

    testWidgets('reloads WebView on long press', (tester) async {
      final widget = CustomWebViewWidget(
        id: 'wv-reload',
        name: 'Reloadable',
        dataPoint: null,
        url: 'https://example.com',
        height: 300,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomWebViewWidgetView(customWebViewWidget: widget),
          ),
        ),
      );

      await tester.longPress(find.byKey(const ValueKey('fake-inappwebview')));
      await tester.pump();

      expect(fakePlatform.lastController?.reloadCount, 1);
    });

    testWidgets('renders Image.network when image mode is enabled', (
      tester,
    ) async {
      final widget = CustomWebViewWidget(
        id: 'wv-img',
        name: 'Camera Snapshot',
        dataPoint: null,
        url: 'https://example.com/cam.jpg',
        image: true,
        height: 250,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomWebViewWidgetView(customWebViewWidget: widget),
          ),
        ),
      );

      expect(find.byType(Image), findsOneWidget);
      expect(find.byKey(const ValueKey('fake-inappwebview')), findsNothing);
    });
  });
}

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/webview/custom_webview_widget.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/ui/app_tokens.dart';

class CustomWebViewWidgetView extends StatefulWidget {
  final CustomWebViewWidget customWebViewWidget;
  const CustomWebViewWidgetView({super.key, required this.customWebViewWidget});

  @override
  State<CustomWebViewWidgetView> createState() =>
      _CustomWebViewWidgetViewState();
}

class _CustomWebViewWidgetViewState extends State<CustomWebViewWidgetView> {
  static const String _defaultUrl = 'https://google.de';

  InAppWebViewController? _webViewController;
  late String _url;
  late InAppWebViewSettings _webViewSettings;

  static String _resolveUrl(String? rawUrl, {String? fallbackUrl}) {
    final trimmed = rawUrl?.trim() ?? '';
    if (trimmed.isEmpty) {
      if (fallbackUrl != null && fallbackUrl.trim().isNotEmpty) {
        return _resolveUrl(fallbackUrl);
      }
      return _defaultUrl;
    }
    if (trimmed.startsWith('https://') || trimmed.startsWith('http://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  InAppWebViewSettings _buildSettings() {
    return InAppWebViewSettings(
      javaScriptEnabled: true,
      supportZoom: widget.customWebViewWidget.enabledZoom,
      builtInZoomControls: widget.customWebViewWidget.enabledZoom,
      verticalScrollBarEnabled: true,
      verticalScrollbarTrackColor: Colors.grey,
      disableVerticalScroll: !widget.customWebViewWidget.enableInlineScroll,
      disableHorizontalScroll: !widget.customWebViewWidget.enableInlineScroll,
      mediaPlaybackRequiresUserGesture: false,
    );
  }

  @override
  void initState() {
    super.initState();
    _url = _resolveUrl(widget.customWebViewWidget.url);
    _webViewSettings = _buildSettings();
  }

  @override
  void didUpdateWidget(covariant CustomWebViewWidgetView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldUrl = _url;
    _url = _resolveUrl(widget.customWebViewWidget.url);
    _webViewSettings = _buildSettings();

    final settingsChanged =
        oldWidget.customWebViewWidget.enabledZoom !=
            widget.customWebViewWidget.enabledZoom ||
        oldWidget.customWebViewWidget.enableInlineScroll !=
            widget.customWebViewWidget.enableInlineScroll;

    if (settingsChanged) {
      _webViewController?.setSettings(settings: _webViewSettings);
    }

    if (widget.customWebViewWidget.dataPoint == null && _url != oldUrl) {
      _webViewController?.loadUrl(urlRequest: URLRequest(url: WebUri(_url)));
    }
  }

  Widget _buildImage(String targetUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
      child: SizedBox(
        height: widget.customWebViewWidget.height.toDouble(),
        child: Image.network(
          targetUrl,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => Center(
            child: Padding(
              padding: AppTokens.cardPadding,
              child: Text(
                'Failed to load image: $error',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWebView(String initialUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
      child: GestureDetector(
        onLongPress: () {
          _webViewController?.reload();
        },
        child: SizedBox(
          height: widget.customWebViewWidget.height.toDouble(),
          child: InAppWebView(
            gestureRecognizers: {
              Factory<VerticalDragGestureRecognizer>(
                () => VerticalDragGestureRecognizer(),
              ),
              Factory<HorizontalDragGestureRecognizer>(
                () => HorizontalDragGestureRecognizer(),
              ),
            },
            initialUrlRequest: URLRequest(url: WebUri(initialUrl)),
            onReceivedError: (controller, request, error) =>
                debugPrint('WebView error: $error'),
            initialSettings: _webViewSettings,
            onWebViewCreated: (controller) => _webViewController = controller,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dataPoint = widget.customWebViewWidget.dataPoint;

    if (widget.customWebViewWidget.image) {
      if (dataPoint != null) {
        return BlocBuilder<DeviceStateBloc, DeviceState>(
          buildWhen: (previous, current) =>
              previous.getValue(dataPoint) != current.getValue(dataPoint),
          builder: (context, state) {
            final value = state.getValue(dataPoint);
            final resolvedUrl = _resolveUrl(
              value?.toString(),
              fallbackUrl: widget.customWebViewWidget.url,
            );
            return _buildImage(resolvedUrl);
          },
        );
      }
      return _buildImage(_url);
    }

    if (dataPoint != null) {
      final initialValue = context.read<DeviceStateBloc>().state.getValue(
        dataPoint,
      );
      final initialUrl = _resolveUrl(
        initialValue?.toString(),
        fallbackUrl: widget.customWebViewWidget.url,
      );
      return BlocListener<DeviceStateBloc, DeviceState>(
        listenWhen: (previous, current) =>
            previous.getValue(dataPoint) != current.getValue(dataPoint),
        listener: (context, state) {
          final value = state.getValue(dataPoint);
          final resolvedUrl = _resolveUrl(
            value?.toString(),
            fallbackUrl: widget.customWebViewWidget.url,
          );
          _webViewController?.loadUrl(
            urlRequest: URLRequest(url: WebUri(resolvedUrl)),
          );
        },
        child: _buildWebView(initialUrl),
      );
    }
    return _buildWebView(_url);
  }
}

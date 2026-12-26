import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_vlc_player/flutter_vlc_player.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/networkplayer/custom_networkplayer_widget.dart';
import 'package:smart_home/ui/app_tokens.dart';

class CustomNetworkPlayerWidgetView extends StatefulWidget {
  final CustomNetworkPlayerWidget customNetworkPlayer;
  const CustomNetworkPlayerWidgetView({
    super.key,
    required this.customNetworkPlayer,
  });

  @override
  State<CustomNetworkPlayerWidgetView> createState() =>
      _CustomNetworkPlayerWidgetViewState();
}

class _CustomNetworkPlayerWidgetViewState
    extends State<CustomNetworkPlayerWidgetView> {
  VlcPlayerController? _vlcPlayerController;

  bool get _isSupportedPlatform => Platform.isAndroid || Platform.isIOS;

  @override
  void initState() {
    super.initState();
    final url = widget.customNetworkPlayer.url;
    if (_isSupportedPlatform && url != null && url.isNotEmpty) {
      _vlcPlayerController = VlcPlayerController.network(url);
    }
  }

  @override
  void dispose() {
    _vlcPlayerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isSupportedPlatform) {
      return const Padding(
        padding: AppTokens.cardPadding,
        child: Center(child: Text("Only supported on Android and iOS")),
      );
    }
    if (widget.customNetworkPlayer.url == null ||
        widget.customNetworkPlayer.url!.isEmpty ||
        _vlcPlayerController == null) {
      return const Padding(
        padding: AppTokens.cardPadding,
        child: Text("Empty url"),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
      child: VlcPlayer(
        controller: _vlcPlayerController!,
        aspectRatio:
            widget.customNetworkPlayer.width *
            1.0 /
            widget.customNetworkPlayer.height,
        placeholder: const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

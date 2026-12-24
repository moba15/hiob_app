import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_home/customwidgets/custompopup/custom_popupmenu.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/ui/app_tokens.dart';

class CutsomPopupmenuView extends StatelessWidget {
  final CustomPopupmenu customPopupmenu;
  const CutsomPopupmenuView({super.key, required this.customPopupmenu});

  @override
  Widget build(BuildContext context) {
    CustomWidgetRepository? customWidgetRepository;
    try {
      customWidgetRepository = context.read<CustomWidgetRepository>();
    } on ProviderNotFoundException {
      customWidgetRepository = null;
    }
    final resolvedWidgets = customPopupmenu.entries
        .map((entry) => entry.resolveWidget(customWidgetRepository))
        .nonNulls
        .toList(growable: false);

    return DraggableScrollableSheet(
      expand: false,
      maxChildSize: 0.9,
      minChildSize: 0.1,
      initialChildSize: 0.35,
      builder: (context, scrollController) => ListView.separated(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spaceLg,
          AppTokens.spaceXs,
          AppTokens.spaceLg,
          AppTokens.spaceXl,
        ),
        itemCount: resolvedWidgets.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppTokens.spaceMd),
        itemBuilder: (context, index) =>
            Card(child: resolvedWidgets[index].widget),
      ),
    );
  }
}

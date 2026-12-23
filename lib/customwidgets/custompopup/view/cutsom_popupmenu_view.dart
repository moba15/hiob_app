import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_home/customwidgets/custompopup/custom_popupmenu.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';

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
      initialChildSize: 0.3,
      builder: (context, scrollController) => SingleChildScrollView(
        controller: scrollController,
        child: Stack(
          alignment: AlignmentDirectional.topCenter,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -15,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                ),
                width: 70,
                height: 7,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: resolvedWidgets
                  .map((e) => Card(child: e.widget))
                  .toList(growable: false),
            ),
          ],
        ),
      ),
    );
  }
}

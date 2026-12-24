import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/widgets/group/custom_group_widget.dart';
import 'package:smart_home/repository/general_repository.dart';
import 'package:smart_home/screen/screen.dart';
import 'package:smart_home/ui/app_tokens.dart';

class ScreenView extends StatelessWidget {
  final Screen screen;
  final int numberOfRows;
  const ScreenView({super.key, required this.screen, this.numberOfRows = 1});

  Widget _buildTemplateCard(dynamic template) {
    if (template is CustomWidget) {
      return Card(key: ValueKey(template.id), child: template.widget);
    } else if (template is CustomGroupWidget) {
      return Card(key: ValueKey(template.id), child: template.widget);
    } else {
      return const Card(
        child: Padding(
          padding: AppTokens.cardPadding,
          child: Text("Error 404"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final templates = screen.widgetTemplates;
    final columnOverride = context.read<GeneralRepository>().screenColumns;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: AppTokens.gridPadding,
          sliver: columnOverride != null && columnOverride > 0
              ? SliverMasonryGrid.count(
                  crossAxisCount: columnOverride,
                  mainAxisSpacing: AppTokens.spaceMd,
                  crossAxisSpacing: AppTokens.spaceMd,
                  itemBuilder: (context, index) =>
                      _buildTemplateCard(templates[index]),
                  childCount: templates.length,
                )
              : SliverMasonryGrid.extent(
                  maxCrossAxisExtent: 400,
                  mainAxisSpacing: AppTokens.spaceMd,
                  crossAxisSpacing: AppTokens.spaceMd,
                  itemBuilder: (context, index) =>
                      _buildTemplateCard(templates[index]),
                  childCount: templates.length,
                ),
        ),
      ],
    );
  }
}

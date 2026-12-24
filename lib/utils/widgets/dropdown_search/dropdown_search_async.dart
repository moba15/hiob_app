import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';
import 'package:smart_home/ui/app_tokens.dart';
import 'package:smart_home/utils/widgets/dropdown_search/cubit/cubit/async_search_cubit.dart';

class GroupedItems {}

class DropdownSearchAsync<T> extends StatefulWidget {
  final void Function(String) onSearch;
  final Widget Function(T, String) toWidget;
  final Widget? selectedObject;
  final Widget? chipList;
  final String title;
  final String subtitle;
  const DropdownSearchAsync({
    super.key,
    required this.title,
    this.subtitle = "Tap to search",
    required this.onSearch,
    required this.toWidget,
    this.selectedObject,
    this.chipList,
  });

  @override
  State<DropdownSearchAsync<T>> createState() => _DropdownSearchAsyncState<T>();
}

class _DropdownSearchAsyncState<T> extends State<DropdownSearchAsync<T>> {
  List<T> items = [];
  final _controller = StreamController<List<T>>.broadcast();
  String currentSearch = "";

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var cubit = context.read<AsyncSearchCubit<T>>();
    if (cubit.state is InitalAsyncSearchState<T>) {
      cubit.loadInitialValues();
    }
    return InkWell(
      onTap: () => _onTap(cubit),
      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      child: InputDecorator(
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(
            horizontal: AppTokens.spaceMd,
            vertical: AppTokens.spaceXs,
          ),
        ),
        child:
            widget.selectedObject ??
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppTokens.spaceXs,
              ),
              title: Text(widget.title),
              subtitle: Text(widget.subtitle),
              trailing: const Icon(Icons.expand_more_rounded),
            ),
      ),
    );
  }

  void _onTap(AsyncSearchCubit<T> cubit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      showDragHandle: true,
      enableDrag: true,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.92,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.spaceLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    initialValue: currentSearch,
                    onChanged: (value) async {
                      currentSearch = value;
                      setState(() {});
                      widget.onSearch(value);
                    },
                    onSaved: (newValue) {},
                    onEditingComplete: () {},
                    onFieldSubmitted: (a) {},
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded),
                      label: Text("Search"),
                      hint: Text("Try searching with regex or wildcard"),
                    ),
                  ),
                  const Gap(AppTokens.spaceSm),
                  widget.chipList ?? const SizedBox.shrink(),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppTokens.spaceSm,
                      horizontal: AppTokens.spaceXs,
                    ),
                    child: Text(
                      "Result",
                      style: context.textTheme.labelLarge?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(
                    child: BlocBuilder<AsyncSearchCubit<T>, AsyncSearchState<T>>(
                      bloc: cubit,
                      builder: (context, state) {
                        if (state is LoadingAsyncSearchState<T> ||
                            state is InitalAsyncSearchState<T>) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (state is ErrorAsyncSearchState<T>) {
                          return Center(
                            child: Text("Error: ${state.errorMsg}"),
                          );
                        } else if (state is LoadedAsyncSearchState<T>) {
                          items = state.objects;
                          if (items.isEmpty) {
                            return Center(
                              child: Text(
                                "No results found",
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: context.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            );
                          }
                          return ListView.separated(
                            controller: scrollController,
                            padding: const EdgeInsets.only(
                              bottom: AppTokens.spaceXl,
                            ),
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (_, index) {
                              final item = items[index];
                              return widget.toWidget(item, currentSearch);
                            },
                          );
                        }
                        return const Center(child: Text("Error: Unknown state"));
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

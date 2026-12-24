import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/custom_theme/cubit/custom_theme_cubit.dart';
import 'package:smart_home/custom_theme/custom_theme.dart';
import 'package:smart_home/custom_theme/theme_repository.dart';
import 'package:smart_home/ui/app_primitives.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';
import 'package:smart_home/ui/app_tokens.dart';
import 'package:smart_home/utils/app_locallization_shortcut.dart';
import 'package:flex_color_picker/flex_color_picker.dart';

class CustomThemeSettingsPage extends StatelessWidget {
  const CustomThemeSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          getAppLocalizations(context).custom_theme_settings_page_title,
        ),
      ),
      body: const _CustomThemeSettingsBody(),
    );
  }
}

class _CustomThemeSettingsBody extends StatelessWidget {
  const _CustomThemeSettingsBody();

  @override
  Widget build(BuildContext context) {
    final themeRepository = context.read<ThemeRepository>();
    /*
      TODO: Bloc Pattern etc.
     */
    return ListView(
      padding: AppTokens.pagePadding,
      children: [
        SettingsSection(
          title: "Appearance",
          children: [
            Padding(
              padding: AppTokens.cardPadding,
              child: _selectBrightnessMode(context, themeRepository),
            ),
            _seedColorPicker(),
          ],
        ),
        const SizedBox(height: AppTokens.spaceLg),
        SettingsSection(
          title: "Layout & Typography",
          children: [
            _appBarElevationSlider(context, themeRepository),
            _scaleSlider(context, themeRepository),
          ],
        ),
      ],
    );
  }

  Widget _selectBrightnessMode(
    BuildContext context,
    ThemeRepository themeRepository,
  ) {
    return DropdownButtonFormField<CustomThemeBrightness>(
      decoration: const InputDecoration(labelText: "Brightness"),
      initialValue: themeRepository.loadedCustomTheme.customThemeBrightness,
      items: const [
        DropdownMenuItem(
          value: CustomThemeBrightness.light,
          child: Row(
            children: [
              Icon(Icons.light_mode_outlined, size: 20),
              SizedBox(width: 10),
              Text("Light"),
            ],
          ),
        ),
        DropdownMenuItem(
          value: CustomThemeBrightness.dark,
          child: Row(
            children: [
              Icon(Icons.dark_mode_outlined, size: 20),
              SizedBox(width: 10),
              Text("Dark"),
            ],
          ),
        ),
        DropdownMenuItem(
          value: CustomThemeBrightness.system,
          child: Row(
            children: [
              Icon(Icons.brightness_auto_outlined, size: 20),
              SizedBox(width: 10),
              Text("System"),
            ],
          ),
        ),
      ],
      onChanged: (bri) {
        if (bri == null) {
        } else {
          themeRepository.changeTheme(
            customTheme: themeRepository.loadedCustomTheme.copyOf(
              customThemeBrightness: bri,
            ),
          );
        }
      },
    );
  }

  Widget _appBarElevationSlider(
    BuildContext context,
    ThemeRepository themeRepository,
  ) {
    return StatefulBuilder(
      builder: (context, setState) {
        final elevation = themeRepository.loadedCustomTheme.appBarElevation;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.spaceLg,
            AppTokens.spaceMd,
            AppTokens.spaceLg,
            AppTokens.spaceSm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "App Bar Elevation",
                    style: context.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  StatusPill(label: elevation.round().toString()),
                ],
              ),
              Slider(
                value: elevation,
                min: 0,
                max: 100,
                label: elevation.round().toString(),
                divisions: 20,
                onChanged: (d) {
                  setState(() {
                    themeRepository.changeTheme(
                      customTheme: themeRepository.loadedCustomTheme.copyOf(
                        appBarElevation: d,
                      ),
                    );
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _scaleSlider(BuildContext context, ThemeRepository themeRepository) {
    return StatefulBuilder(
      builder: (context, setState) {
        final semantic = context.semanticColors;
        final textScale = themeRepository.loadedCustomTheme.textScale;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.spaceLg,
            AppTokens.spaceMd,
            AppTokens.spaceLg,
            AppTokens.spaceSm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    "Textscale",
                    style: context.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: AppTokens.spaceSm),
                  StatusPill(
                    label: "beta",
                    backgroundColor: semantic.successContainer,
                    foregroundColor: semantic.onSuccessContainer,
                  ),
                  const Spacer(),
                  StatusPill(label: "${textScale.toStringAsFixed(1)}x"),
                ],
              ),
              Slider(
                value: textScale,
                min: 0.5,
                max: 1.9,
                label: textScale.toStringAsFixed(1),
                divisions: 14,
                onChanged: (d) {
                  setState(() {
                    themeRepository.changeTheme(
                      customTheme: themeRepository.loadedCustomTheme.copyOf(
                        textScale: d,
                      ),
                    );
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _seedColorPicker() {
    return const _ColorPickerListTile();
  }
}

class _ColorPickerListTile extends StatefulWidget {
  const _ColorPickerListTile();

  @override
  State<_ColorPickerListTile> createState() => _ColorPickerListTileState();
}

class _ColorPickerListTileState extends State<_ColorPickerListTile> {
  @override
  Widget build(BuildContext context) {
    final themeRepository = context.read<ThemeRepository>();
    return ListTile(
      leading: const AppIconBadge(icon: Icon(Icons.color_lens_outlined)),
      title: const Text("Seed color"),
      trailing: BlocBuilder<CustomThemeCubit, CustomThemeState>(
        bloc: CustomThemeCubit(themeRepository: themeRepository)..loadTheme(),
        builder: (context, state) {
          return ColorIndicator(
            width: 32,
            height: 32,
            borderRadius: AppTokens.radiusSm,
            hasBorder: true,
            borderColor: context.colorScheme.outlineVariant,
            color: state.customTheme.customColorScheme.color,
            onSelect: () => _colorPicker(
              context,
              themeRepository,
              state.customTheme.customColorScheme.color,
            ),
          );
        },
      ),
    );
  }

  void _colorPicker(
    BuildContext context,
    ThemeRepository themeRepository,
    Color color,
  ) {
    ColorPicker(
      color: color,
      title: const Text("Seed color"),
      showColorName: true,
      pickersEnabled: const {
        ColorPickerType.primary: true,
        ColorPickerType.accent: false,
        ColorPickerType.both: false,
        ColorPickerType.bw: false,
        ColorPickerType.custom: false,
        ColorPickerType.wheel: false,
      },
      onColorChanged: (value) {
        themeRepository.changeTheme(
          customTheme: themeRepository.loadedCustomTheme.copyOf(
            customColorScheme: CustomColorScheme(
              customColorSchemeMode: CustomColorSchemeMode.fromSeed,
              color: value,
            ),
          ),
        );
      },
    ).showPickerDialog(context);
  }
}

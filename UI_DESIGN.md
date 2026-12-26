# HIoB UI Design Philosophy

Use this document as a reference in future feature prompts (e.g. *"Follow `UI_DESIGN.md` for all new UI"*) to keep the Flutter app minimal, modern, and visually consistent across every screen and widget.

---

## 1. Core Philosophy: Refined Material 3 Tonal Minimalism

- **Simple & calm first**: Smart home controls should be scannable at a glance. Prefer clean whitespace, subtle tonal separation, and crisp typography over heavy shadows, gradients, or decorative clutter.
- **Theme-driven consistency**: Let centralized `ThemeData` ([app_theme.dart](lib/custom_theme/app_theme.dart)) do the heavy lifting. Individual screens and widgets should inherit component themes instead of restyling controls inline.
- **Dynamic user theming**: Users choose their own brightness (`light` / `dark` / `system`), seed color, text scale, and AppBar elevation via [custom_theme.dart](lib/custom_theme/custom_theme.dart). Every new component must adapt cleanly to any seed color in both Light and Dark modes.
- **Minimal, refactorable footprint**: Reuse shared tokens and primitives from `lib/ui/` rather than duplicating margins, borders, or status containers.

---

## 2. Surfaces, Depth & Borders

Depth is communicated through **tonal surface contrast + subtle hairline borders**, not heavy drop shadows.

| Surface | Light Mode | Dark Mode | Elevation / Border |
|---|---|---|---|
| **Scaffold canvas** | `colorScheme.surfaceContainerLow` (slightly recessed) | `colorScheme.surface` | Flat |
| **Cards & groups** | `colorScheme.surfaceContainerLowest` | `colorScheme.surfaceContainerLow` | `elevation: 0`, `16px` radius (`AppTokens.radiusLg`), `1px` `outlineVariant` hairline border, `Clip.antiAlias` |
| **AppBar** | Matches scaffold canvas | Matches scaffold canvas | Flat (`elevation: 0`) at rest; subtle `scrolledUnderElevation` (mapped from user's `appBarElevation`, clamped `0–6`) |
| **Dialogs** | `colorScheme.surfaceContainerHigh` | `colorScheme.surfaceContainerHigh` | `elevation: 0`, `20px` radius (`AppTokens.radiusXl`), `1px` hairline border |
| **Bottom sheets** | `colorScheme.surfaceContainerLow` | `colorScheme.surfaceContainerLow` | `24px` top radius (`AppTokens.radiusSheet`), native M3 `showDragHandle: true` |
| **Bottom bar / Footer** | `colorScheme.surface` | `colorScheme.surface` | Flat with `1px` top hairline border (`Theme.of(context).dividerColor`) |

**Rules:**
- Never hardcode `elevation: 8` on bars or stack nested `Card` borders inside `Card`s (for `PaginatedDataTable`, strip its inner `CardThemeData` when placed inside a dashboard card).
- Always let `Card` clip its child (`Clip.antiAlias`) and clip embedded platform/media views (`WebView`, `VlcPlayer`, images) to `AppTokens.radiusLg`.

---

## 3. Spacing, Radii & Layout Density

Always use constants from [app_tokens.dart](lib/ui/app_tokens.dart) instead of ad-hoc pixel numbers:

- **Spacing scale**: `spaceXs = 4`, `spaceSm = 8`, `spaceMd = 12`, `spaceLg = 16`, `spaceXl = 24`.
- **Corner radii**: `radiusSm = 10`, `radiusMd = 12`, `radiusLg = 16`, `radiusXl = 20`, `radiusSheet = 24`, `radiusPill = 999`.
- **Standard paddings**:
  - `AppTokens.pagePadding`: `EdgeInsets.symmetric(horizontal: 16, vertical: 12)` for settings & list screens.
  - `AppTokens.gridPadding`: `EdgeInsets.all(12)` with `12px` (`spaceMd`) gaps for dashboard `SliverMasonryGrid`.
  - `AppTokens.cardPadding`: `EdgeInsets.all(16)` for form cards and empty/error fallbacks inside cards.
  - `AppTokens.tilePadding`: `EdgeInsets.symmetric(horizontal: 16, vertical: 4)` for list rows.
- **Density**: Keep balanced, uniform row heights across dashboard widgets (avoid mixing `VisualDensity.compact` on some tiles and default density on sibling tiles).

---

## 4. Typography

- **Platform system fonts**: Use default platform fonts (Roboto / SF Pro) with no extra font dependencies.
- **Use `context.textTheme`** (from [app_semantic_colors.dart](lib/ui/app_semantic_colors.dart)) rather than hardcoded `TextStyle(fontSize: ...)`:
  - Screen / AppBar titles: `titleLarge` (`w600`, tight tracking `-0.2`)
  - Group card headers / config card titles: `titleMedium` (`w600`, ~18px)
  - Section headers (above `SettingsSection`): `labelLarge` in `colorScheme.onSurfaceVariant`
  - Row titles: `bodyLarge` (`w500`, inherited from `ListTileThemeData`)
  - Helper text / subtitles: `bodySmall` in `colorScheme.onSurfaceVariant`
- **Tabular numerals**: Use `FontFeature.tabularFigures()` for live sensor values, measurements, and timestamps so numbers don't jitter when updating.
- **Respect custom widget themes**: Dashboard widgets with `customTheme?.labelTheme?.textStyle` must continue passing that style to their label `Text`.
- **Rich text**: Always use `Text.rich(...)` (never bare `RichText(...)`) so text inherits `DefaultTextStyle` and stays readable in both Light and Dark modes.

---

## 5. Color & Semantic Status Tokens

Never hardcode raw Material colors (`Colors.green`, `Colors.orange`, `Colors.yellow`, `Colors.red`, `Colors.white`, `Colors.grey`, or light-only ARGB pastels) for UI chrome or status indicators.

Use `context.colorScheme` and `context.semanticColors` from [app_semantic_colors.dart](lib/ui/app_semantic_colors.dart):

- **Error / Destructive**: `colorScheme.error`, `colorScheme.errorContainer`, `colorScheme.onErrorContainer`
- **Success / Connected / Beta**: `semanticColors.success`, `semanticColors.successContainer`, `semanticColors.onSuccessContainer`
- **Warning / Connecting / Update**: `semanticColors.warning`, `semanticColors.warningContainer`, `semanticColors.onWarningContainer`
- **Info**: `semanticColors.info`, `semanticColors.infoContainer`, `semanticColors.onInfoContainer`
- **Neutral / Idle / Logged out**: `semanticColors.neutral`, `semanticColors.neutralContainer`, `semanticColors.onNeutralContainer`

---

## 6. Shared UI Primitives & Component Patterns

Import reusable primitives from [app_primitives.dart](lib/ui/app_primitives.dart):

| Primitive | When to Use |
|---|---|
| `SettingsSection` | Group related settings tiles or form inputs under a subtle section title inside a single rounded tonal card with indented dividers. |
| `SettingsChevron` | Consistent muted `chevron_right_rounded` (`20px`) trailing icon for navigable settings rows. |
| `AppIconBadge` | Subtle `36x36` tonal rounded square behind leading icons on settings rows, notifications, and group headers. |
| `StatusPill` | Compact pill badge (`radiusPill`) for read-only dashboard values, `"beta"` tags, slider live values, and item counts. |
| `StatusBanner` | Full-width rounded tonal container with icon + label for connection/auth/startup status messages. |
| `DeleteSwipeBackground` | Theme-aware `errorContainer` / `onErrorContainer` background for swipe-to-delete `Dismissible` rows. |

### Control & Navigation Conventions
- **Icons**: Prefer outlined/rounded Material icons (`*_outlined`, `*_rounded`) for modern visual weight.
- **Buttons**:
  - Primary CTA (Save, Login, Add, Confirm): `FilledButton` / `FilledButton.icon`
  - Secondary action / dashboard trigger: `FilledButton.tonal` / `FilledButton.tonalIcon`
  - Neutral alternative (Upload alongside Load): `OutlinedButton`
  - Low-emphasis / Dialog cancel: `TextButton`
- **Tabs (`MainView` / `ScreenTab`)**: Compact `40px` horizontal pill tabs (`icon` + `6px` gap + `label`) with `secondaryContainer` pill indicator, working cleanly in both top and bottom scrollable tab bar modes.
- **Dashboard Groups (`CustomGroupWidgetView`)**: Leading `AppIconBadge`, `titleMedium` header, subtle divider above children. When a master `Switch` is enabled, render an animated expand/collapse chevron alongside the switch so expandability remains visible.
- **Inline Controls (`Input`, `Multiselection`)**: Inside `ListTile.trailing`, use `isDense: true`, compact vertical padding (`10px`), and do not duplicate the `ListTile.title` as an inline `labelText`.
- **Multi-action Footers**: Avoid overlapping `FloatingActionButton`s in a `Stack`. Use a clean `bottomNavigationBar` row with `IconButton.filledTonal` secondary actions on the left and a primary `FilledButton.icon` on the right.

---

## 7. Checklist for Future Feature Prompts

When adding a new screen, dialog, or dashboard widget:

1. **No raw colors**: Use `context.colorScheme` and `context.semanticColors` only; verify contrast in both Light and Dark mode.
2. **No ad-hoc spacing/radii**: Use `AppTokens.*` constants.
3. **Group settings in `SettingsSection`**: Avoid long ungrouped flat lists of `ListTile`s.
4. **Let `ThemeData` style inputs, cards, dialogs, sheets, and SnackBars**: Avoid overriding `border`, `elevation`, or `behavior` inline unless needed for inline dense fields.
5. **Keep dashboard widgets visually uniform**: Match standard `ListTile` density, pad error/empty fallbacks inside `ListTile` or `AppTokens.cardPadding`, and preserve `customTheme?.labelTheme?.textStyle`.
6. **Keep UI and logic strictly separated**: Style widgets cleanly without mixing unrelated state/business-logic changes into UI updates.

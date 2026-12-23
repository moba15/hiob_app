# What's New?

## Performance & Responsiveness
- **Faster, smoother live updates:** Device state changes are now batched and only update the affected widgets, significantly reducing CPU/memory usage and improving responsiveness on large dashboards.
- **Instant feedback with automatic rollback:** Toggling switches, buttons, sliders, and other controls now updates immediately in the UI and automatically reverts if sending the command fails.
- **Smoother scrolling & preserved tabs:** Switching tabs or changing app settings no longer resets your dashboard scroll position or reloads all screens.

## Dashboard & Widgets
- **Adaptive masonry layout:** Dashboards now use a responsive masonry grid that adapts smoothly to phones, tablets, and desktop screens, handling variable-height widgets such as expandable groups, tables, and web views without clipping or awkward gaps.
- **Redesigned widget settings editor:** Creating and editing widget templates is now cleaner and more consistent across all widget types, with working interactive `?` help tooltips.
- **Link existing widgets in popup menus:** Popup menus can now link directly to existing global widget templates alongside inline widgets—edits to a linked widget automatically apply everywhere it is used, while remaining fully backwards compatible with existing popup menus.
- **Reliable widget template cloning:** Copying existing widget templates now creates independent copies cleanly.
- **Unified widget theming:** Widget styling has been consolidated into a consistent theme system while keeping full backwards compatibility with your existing widgets, screens, and backups.
- **Multi-backend foundation:** Improved internal device handling and search to prepare HioB for additional smart home backends alongside ioBroker.

## Bug Fixes
- **Switch widget:** Fixed toggling off sending the wrong value when custom off-values are configured, and safely handles switches without an assigned datapoint.
- **Value widget:** Fixed crashes when a datapoint has no value yet (`null`) or holds non-numeric values (such as booleans), and fixed opening the detail dialog for numeric/boolean values.
- **Input widget:** Fixed cursor position resets while typing and enabled live "on change" sending.
- **WebView widget:** Dynamic URLs from datapoints now update smoothly without recreating the web view, image mode works again, and Linux WebView compatibility has been improved.
- **Button & Network Player widgets:** Fixed memory and player resource leaks.
- **Backups & Config Sync:** Restored full compatibility when loading older widget/screen backups and syncing configs from the adapter.

## Note
- **Alpha Notice:** This is still an alpha version intended for testing and feedback. Some features are still under active development.

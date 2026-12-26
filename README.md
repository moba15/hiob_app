# smart_home

Please note this [repository](https://github.com/moba15/ioBroker.hiob) and releases for changes and explainations

## Download
[![image](batches/playstore/en.svg)](https://play.google.com/store/apps/details?id=de.bachmaier.smart_home)

## iOS Release & CI Setup
See [docs/IOS_RELEASE_SETUP.md](docs/IOS_RELEASE_SETUP.md) for instructions on configuring Apple code signing, GitHub Secrets, and TestFlight uploads from Linux.

## 0.1.000-alpha.3
- Added first gRPC support
- Added support for client side states database
- And many more optimizations
- IMPORTANT This is only an alpha version, it should only be used for testing and feedback. Many features are not implemented yet
- Name of device can be changed

## 0.1.000-alpha.2
- Added first gRPC support
- Added support for client side states database
- And many more optimizations
- IMPORTANT This is only an alpha version, it should only be used for testing and feedback. Many features are not implemented yet


## 0.0.710
- WebView: Improved WebView settings #124
- WebView: A long press on a WebView will reload it

## 0.0.709
- WebView: Using InAppWebView - possibly fixing #123

## 0.0.708
- WebView: Added a checkbox option to resolve image loading issues in WebView. Enabling this should fix problems with most images (#123)

## 0.0.707
- Update android compileSdk, minSdk, targetSdk to fulfill googles new guidelines
- Update flutter version

## 0.0.706
- Slider can now have negative values

## 0.0.705
- Possible fix for crashed 
- Added more logging

### 0.1.000-alpha.0 (2025-06-28)
- Added first gRPC support 
- Added support for client side states database
- And many more optimizations 
- **IMPORTANT** This is only an alpha version, it should only be used for testing and feedback. Many features **are not** implemented yet

## 0.0.704
- Integrating new workflow
- Fixed copy of the new templates
- Fixed Inputfield datatype issues
- Added background reconnection, if the app loses connection in the background
- Muted connection Notification
- Add option for slider update strategy: onChange or onFinish


## 0.0.703
# Templates
- Fixed Networkplayer migration
- Fixed Value migration for units and rounding
- Fixed copying new widgets/templates
- Fixed Multiselection reorder
- Fixed Multiselection reorder
- Fixed Multiselection reorder


## 0.0.702
### Templates
- Fixed reorder and scrolling bug inside the PopUp settings
- Fixed PopUp Menu for Multiselection
- Fixed value mapping for value widget
### Experimental
- Added customthemes for widgets
### Other
- Updated background runner
- Updated minSdk version 
- Updated Flutter version

## 0.0.701

### Templates 
- fixed some bugs
- added label for slider

## 0.0.700

### Templates

- **Important:** The new features are all highly experimental
- I completly rewrote the way templates/widgtes work
- You now can find two (new) widgets one of them a new input widget
- With the new types of widgtes you can directly add a popupmenu, so you don't have to use a advanced widget for this
- The idea is that the advanced widget is no longer needed, with these kind of widgets
- Fixed some bugs
- You **can now migrate** all older widgtes to new types: Simply go to the **Template Settings** and press **Start**

### Other

- You can now view the Documentation inside the app


## 0.0.612

- Fixed Tabbar alignment
- Fixed #46
- Fixed some notifications bugs

## 0.0.604

- Fixed bug in #16

## 0.0.603

- You can now edit selections
- Fixed ordering bug of Widgets inside Screensettings

## 0.0.602

- You can now copy Templates

# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## 0.1.0

### Added

- **Native Controls (`DeusNative*`)**: `DeusNativeButton` (`filled`, `bordered`, `tinted`, `plain`, `borderless`, `destructive`), `DeusNativeChipGroup` (single/multi-select, SF Symbols, tinted iOS 26+ Liquid Glass capsule, optional delete), `DeusNativeSwitch`, `DeusNativeCheckbox`, `DeusNativeSlider` (with `onEditingChanged` & native iOS haptics), `DeusNativeStepper`, `DeusNativeColorPicker`, `DeusNativeGauge` (iOS 16+ with `ProgressView` fallback on iOS 15), `DeusNativeSegmentedControl`, `DeusNativePicker`, `DeusNativeDatePicker`, `DeusNativeMultiDatePicker` (iOS 16+), `DeusNativeTextField`, `DeusNativeTextEditor`, `DeusNativeInput` (`pill`, `search`, `textField`, `password`, `textArea`), `DeusNativeAIComposer` (auto-growing 1→4 lines, optional Light/Dark upgrade banner, optional mode `Menu`, mic & send), `DeusNativeActivityIndicator`, `DeusNativeSymbolImage`, `DeusNativeAnimatedSymbol` (iOS 17+ `.symbolEffect`).
- **Menus & Lists**: `DeusNativePopupMenu` and `DeusNativeContextMenu` (with recursive nested submenus and `LongPressGestureRecognizer` arena support), `DeusNativeList`, `DeusNativeCard`, `DeusNativeGlassCard` (Liquid Glass backing container for arbitrary Flutter children on iOS 26+).
- **Navigation & Liquid Glass Chrome**:
  - `DeusNativeScaffold` with floating transparent bars, scroll-driven top Scroll Edge Effect (`UIVisualEffectView` + `CAGradientLayer` mask), and automatic scroll-to-minimize tab bar accessory behavior.
  - `DeusNativeNavigationBar` (real `UINavigationBar` with grouped Liquid Glass leading/trailing actions).
  - `DeusNativeTabBar` with 5 selectable styles: `standard`, `withSearchButton`, `withAccessory`, `withAccessoryAndSearch`, and `compactPill`, plus scroll-to-minimize mini-player (`goforward.15` shown at rest only), optional inline input mode (`isInput`), and optional circular artwork (`imageBytes`) on `DeusNativeTabAccessory`.
  - `DeusNativeScrollNavigationView` (collapsible Large Title, live `.searchable`, `.scrollEdgeEffectStyle`).
  - `DeusNativeSymbolGroup` (grouped SF Symbol capsule).
  - `DeusNativeNavigationStack` (isolated native master-detail stack).
- **Quick Actions Launcher**: `DeusNativeQuickActionOverlay` (3×3 Liquid Glass grid, long-press edit mode with `Annuler`/`Enregistrer`, removal badges, horizontal `Ajouter des actions` tray, optional prompt bar, and custom `imageBytes` support).
- **Presentations**: `DeusNativeAlertDialog`, `DeusNativeActionSheet`, `DeusNativeSheet`, `DeusNativePopover`, and `DeusNativePageSheet` (`showNative` real UIKit `.pageSheet` with iOS 26+ `38pt` corner radius, detents `.medium`/`.large`, grabber, and multi-sheet stacking; plus `push` helper using `CupertinoSheetRoute`).
- **Automatic Dark/Light Mode Synchronization**: `colorScheme` propagated automatically from Flutter's `CupertinoTheme` / `MediaQuery` to every SwiftUI/UIKit platform view and modal presentation (including iOS 17+ `traitOverrides`).
- **Non-iOS Fallbacks**: Explicit `cupertino_ui` fallbacks for Android, web, desktop, and unit tests.
- **Interactive Catalog Example**: Organized 5-tab showcase app with live component previews, French explanations, Dark/Light toggle, and copyable Dart snippets.

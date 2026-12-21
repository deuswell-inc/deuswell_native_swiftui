# deuswell_native_swiftui

Genuine **native iOS SwiftUI & UIKit components** for Flutter — with **iOS 26+ Liquid Glass** (`.glassEffect`, `.buttonStyle(.glass)`), native **Scroll Edge Effects**, **haptic feedback**, automatic **Dark/Light synchronization**, and clean **iOS 15–25 native fallbacks**.

Zero dependency on `cupertino_native_ui` or any third-party native UI package.

- **Prefix:** `DeusNative*`
- **Minimum iOS:** `15.0` (supports Swift Package Manager & CocoaPods)
- **Non-iOS Platforms:** Explicit `cupertino_ui` fallbacks for Android, web, desktop, and unit tests.

---

## Features

- **Real SwiftUI / UIKit rendering** via `UIHostingController`, `UiKitView`, and dedicated per-instance `MethodChannel`s.
- **Automatic iOS version adaptation**:
  - **iOS 26+:** Real Liquid Glass (`.glassEffect(.regular.interactive())`, `.buttonStyle(.glass)` / `.glassProminent`, `.scrollEdgeEffectStyle`, `38pt` continuous sheet corner radius).
  - **iOS 15–25:** Clean native filled/material fallbacks (`secondarySystemGroupedBackground`, `.bordered` / `.borderedProminent`, `ProgressView` for `Gauge`, `NavigationView` for `NavigationStack`).
- **Automatic Dark / Light mode sync** propagated from Flutter's `CupertinoTheme` / `MediaQuery` to every native view and modal presentation (`overrideUserInterfaceStyle`, iOS 17+ `traitOverrides`, and SwiftUI `.preferredColorScheme`).
- **Native iOS haptics** (`UIImpactFeedbackGenerator` & `UISelectionFeedbackGenerator`) on buttons, checkboxes, sliders (drag start, step ticks, boundaries), steppers, segmented controls, symbol groups, and tab bars.
- **Scroll Edge Effect & collapsible chrome** built right into `DeusNativeScaffold` (`UIVisualEffectView` + `CAGradientLayer` mask fading in on scroll) and `DeusNativeScrollNavigationView`.
- **Flexible Tab Bar styles** (`standard`, `withSearchButton`, `withAccessory`, `withAccessoryAndSearch`, `compactPill`) with automatic scroll-to-minimize mini-player support (shows `+15s` `goforward.15` at rest only, hides it while minimized), optional inline input mode (`isInput`), and optional circular artwork (`imageBytes`).
- **AI Chat Composer** (`DeusNativeAIComposer`) with Liquid Glass card, auto-growing 1→4 line input, optional Light/Dark-adaptive upgrade banner, optional native `Adaptatif` mode `Menu`, circular mic pill, and send button.
- **Standalone Liquid Glass Inputs** (`DeusNativeInput`) supporting `pill`, `search`, `textField`, `password`, and `textArea` variants.
- **Liquid Glass Filter Chips** (`DeusNativeChipGroup`) with single/multi-select, SF Symbols, tinted iOS 26+ `.glassEffect(.regular.tint(...).interactive(), in: Capsule())`, and optional delete (`×`).
- **Interactive 3×3 Quick Action Launcher** (`DeusNativeQuickActionOverlay`) with long-press edit mode, `Annuler`/`Enregistrer`, removal badges, horizontal `Ajouter des actions` tray, optional prompt bar, and custom image support (`imageBytes`).
- **Stacked native Page Sheets** (`DeusNativePageSheet.showNative`) with true iOS `UISheetPresentationController` corner radius, detents (`medium` / `large`), grabber, and recursive multi-sheet stacking.

---

## Installation

### Option 1 — From pub.dev (public)

```bash
flutter pub add deuswell_native_swiftui
```

### Option 2 — Private local path (monorepo / existing app)

Copy `deuswell_native_swiftui/` into your project (e.g. `packages/deuswell_native_swiftui`) and reference it in `pubspec.yaml`:

```yaml
dependencies:
  deuswell_native_swiftui:
    path: packages/deuswell_native_swiftui
```

### Option 3 — Private Git repository

```yaml
dependencies:
  deuswell_native_swiftui:
    git:
      url: git@github.com:deuswell-inc/deuswell_native_swiftui.git
      ref: v0.1.0
```

Then run:

```bash
flutter pub get
```

### iOS Setup

**Swift Package Manager (recommended, default):**

This plugin ships with `Package.swift` and is automatically resolved by Flutter via Swift Package Manager — no `Podfile` is required. Simply ensure your Xcode project's minimum deployment target is set to **iOS 15.0 or higher** (`IPHONEOS_DEPLOYMENT_TARGET = 15.0`).

**CocoaPods (fallback for older projects):**

If your project has Swift Package Manager disabled and still uses CocoaPods, set the minimum platform version in `ios/Podfile`:

```ruby
platform :ios, '15.0'
```

### Import

```dart
import 'package:deuswell_native_swiftui/deuswell_native_swiftui.dart';
```

---

## Quick Start

```dart
DeusNativeScaffold(
  navigationBar: DeusNativeNavigationBar(
    title: 'Controls',
    leadingActions: const [
      DeusNativeBarAction(id: 'theme', systemImage: 'sun.max.fill'),
    ],
    trailingActions: const [
      DeusNativeBarAction(id: 'share', systemImage: 'square.and.arrow.up'),
      DeusNativeBarAction(id: 'info', systemImage: 'info.circle'),
    ],
    onAction: (id) {
      // Handle 'theme', 'share', or 'info'
    },
  ),
  tabBar: DeusNativeTabBar(
    style: DeusNativeTabBarStyle.withAccessoryAndSearch,
    selectedIndex: tabIndex,
    accessory: const DeusNativeTabAccessory(
      title: 'Now Playing',
      subtitle: 'Deep Focus — Track 3',
      trailingSystemImage: 'play.fill',
    ),
    items: const [
      DeusNativeTabItem(id: 'home', title: 'Home', systemImage: 'house.fill'),
      DeusNativeTabItem(id: 'search', title: 'Search', systemImage: 'magnifyingglass'),
      DeusNativeTabItem(id: 'profile', title: 'Profile', systemImage: 'person.fill'),
    ],
    onSearchTap: () {},
    onSelected: (index, id) => setState(() => tabIndex = index),
  ),
  body: Builder(
    builder: (context) {
      final insets = MediaQuery.paddingOf(context);
      return ListView(
        padding: EdgeInsets.fromLTRB(16, insets.top + 12, 16, insets.bottom + 16),
        children: [
          DeusNativeButton(
            label: 'Continue',
            systemImage: 'arrow.right.circle.fill',
            style: DeusNativeButtonStyle.filled,
            onPressed: () {},
          ),
          DeusNativeSwitch(
            label: 'Notifications',
            value: enabled,
            onChanged: (v) => setState(() => enabled = v),
          ),
          DeusNativeSlider(
            value: volume,
            step: 0.1,
            onEditingChanged: (dragging) {},
            onChanged: (v) => setState(() => volume = v),
          ),
        ],
      );
    },
  ),
);
```

---

## Component Reference

### Controls

| Widget | Native iOS API | Min iOS | iOS 26+ Liquid Glass | Notes |
| :--- | :--- | :---: | :---: | :--- |
| `DeusNativeButton` | SwiftUI `Button` | 15.0 | `.glass` / `.glassProminent` | Variants: `filled`, `bordered`, `tinted`, `plain`, `borderless`, `destructive`; haptic impact & SF Symbols |
| `DeusNativeChipGroup` | SwiftUI `ScrollView` + `Capsule` | 15.0 | `.glassEffect(.regular.tint(...).interactive())` | Single/multi-select, SF Symbols, optional `deletable` (`×`), tinted selected glass |
| `DeusNativeSwitch` | SwiftUI `Toggle` | 15.0 | Native | Optional label & tint |
| `DeusNativeCheckbox` | SwiftUI `Button` + SF Symbol | 15.0 | Native | VoiceOver traits + selection haptic |
| `DeusNativeSlider` | SwiftUI `Slider` | 15.0 | Native | `onEditingChanged`, step/boundary haptics |
| `DeusNativeStepper` | SwiftUI `Stepper` | 15.0 | Native | Selection haptic on change |
| `DeusNativeColorPicker` | SwiftUI `ColorPicker` | 15.0 | Native | ARGB 32-bit codec (`DeusNativeColorCodec`) |
| `DeusNativeGauge` | SwiftUI `Gauge` | 16.0 | Native | Fallback `ProgressView` on iOS 15 |
| `DeusNativeSegmentedControl` | SwiftUI `Picker(.segmented)` | 15.0 | Native | Selection haptic, labels & SF Symbols |
| `DeusNativePicker` | SwiftUI `Picker` | 15.0 | Native | `menu`, `wheel`, `inline`, `segmented` |
| `DeusNativeDatePicker` | SwiftUI `DatePicker` | 15.0 | Native | `compact`, `wheel`, `graphical` / `date`, `time`, `dateAndTime` |
| `DeusNativeMultiDatePicker` | SwiftUI `MultiDatePicker` | 16.0 | Native | Local `yyyy-MM-dd` codec (no TZ shift) |
| `DeusNativeTextField` | SwiftUI `TextField` / `SecureField` | 15.0 | Native | Imperative `focus()` / `unfocus()` |
| `DeusNativeTextEditor` | SwiftUI `TextEditor` | 15.0 | Native | Multiline, `readOnly` |
| `DeusNativeInput` | SwiftUI `TextField` / `SecureField` | 15.0 | `deusGlass` | Variants: `pill`, `search`, `textField`, `password`, `textArea` |
| `DeusNativeAIComposer` | SwiftUI composer card | 15.0 | `deusGlass` | Auto-growing 1→4 lines, optional Light/Dark upgrade banner, optional `modeOptions` `Menu`, mic & send |
| `DeusNativeActivityIndicator` | SwiftUI `ProgressView` | 15.0 | Native | Finite default width to prevent `inf` frame |
| `DeusNativeSymbolImage` | SwiftUI `Image(systemName:)` | 15.0 | Native | SF Symbol rendering modes |
| `DeusNativeAnimatedSymbol` | SwiftUI `.symbolEffect` | 17.0 | Native | Static symbol fallback on iOS 15–16 |

### Menus, Lists & Containers

| Widget | Native iOS API | Min iOS | iOS 26+ Liquid Glass | Notes |
| :--- | :--- | :---: | :---: | :--- |
| `DeusNativePopupMenu` | SwiftUI `Menu` | 15.0 | `deusGlass(in: Capsule())` | Supports recursive `children` submenus |
| `DeusNativeContextMenu` | SwiftUI `.contextMenu` | 15.0 | `deusGlass(in: RoundedRectangle)` | Nested submenus + long-press arena guard |
| `DeusNativeList` | SwiftUI `List` | 15.0 | Native | `insetGrouped`, `grouped`, `plain`, `inset` |
| `DeusNativeCard` | SwiftUI composition | 15.0 | `deusGlass(in: RoundedRectangle)` | Filled material fallback on iOS 15–25 |
| `DeusNativeGlassCard` | SwiftUI backing surface | 15.0 | `deusGlass(in: RoundedRectangle)` | Wraps any Flutter `child` (text, code blocks, controls) in real iOS 26+ Liquid Glass |
| `DeusNativeSymbolGroup` | SwiftUI `HStack` capsule | 15.0 | `deusGlass(in: Capsule())` | Icon-only or compact labeled clusters |
| `DeusNativeQuickActionOverlay` | SwiftUI `LazyVGrid` | 15.0 | `deusGlass` | 3×3 grid, edit mode, tray, prompt, `imageBytes` |

### Navigation & Structure

| Widget | Native iOS API | Min iOS | Notes |
| :--- | :--- | :---: | :--- |
| `DeusNativeScaffold` | Flutter `Stack` + native bars + `UIVisualEffectView` | 15.0 | Scroll-behind bars, scroll-driven top edge fade, auto-minimizing tab bar |
| `DeusNativeNavigationBar` | UIKit `UINavigationBar` | 15.0 | Transparent appearance, grouped Liquid Glass leading/trailing buttons |
| `DeusNativeTabBar` | UIKit `UITabBar` / SwiftUI | 15.0 / 26.0 | 5 styles: `standard`, `withSearchButton`, `withAccessory`, `withAccessoryAndSearch`, `compactPill` |
| `DeusNativeScrollNavigationView` | SwiftUI `NavigationStack` + `.searchable` | 16.0 / 26.0 | Collapsing Large Title, live search, `.scrollEdgeEffectStyle` |
| `DeusNativeNavigationStack` | SwiftUI `NavigationStack` / `NavigationView` | 16.0 / 15.0 | Self-contained native master-detail stack |

### Presentations

| API | Native iOS API | Min iOS | Notes |
| :--- | :--- | :---: | :--- |
| `DeusNativeAlertDialog.show` | `UIAlertController(.alert)` | 15.0 | Dark/Light synced |
| `DeusNativeActionSheet.show` | `UIAlertController(.actionSheet)` | 15.0 | iPad popover anchor included |
| `DeusNativeSheet.show` | `UISheetPresentationController` | 15.0 | Configurable `detents` & `showGrabber` |
| `DeusNativePopover.show` | `UIModalPresentationStyle.popover` | 15.0 | True popover even on iPhone |
| `DeusNativePageSheet.showNative` | `UIHostingController` (`.pageSheet`) | 15.0 | `38pt` continuous corner radius (iOS 26+), stackable |
| `DeusNativePageSheet.push` | `CupertinoSheetRoute` | All | Stacked sheet route for arbitrary Flutter pages |

---

## Common Patterns

### Nested submenus (`DeusNativePopupMenu` / `DeusNativeContextMenu`)

```dart
DeusNativePopupMenu(
  label: 'Options',
  items: const [
    DeusNativeMenuItem(id: 'edit', title: 'Edit', systemImage: 'pencil'),
    DeusNativeMenuItem(
      id: 'export',
      title: 'Export As...',
      systemImage: 'square.and.arrow.up',
      children: [
        DeusNativeMenuItem(id: 'pdf', title: 'PDF'),
        DeusNativeMenuItem(id: 'png', title: 'PNG'),
      ],
    ),
  ],
  onSelected: (id) {},
);
```

### Fixed 50% vs. resizable Sheet

```dart
// Fixed at 50% height (cannot drag to top)
await DeusNativeSheet.show(
  context,
  title: 'Quick Info',
  detents: const [DeusNativeSheetDetent.medium],
  showGrabber: true,
  actions: const [DeusNativeMenuItem(id: 'ok', title: 'OK')],
);

// Opens at 50% and drags up to full height
await DeusNativeSheet.show(
  context,
  title: 'Details',
  detents: const [DeusNativeSheetDetent.medium, DeusNativeSheetDetent.large],
  showGrabber: true,
  actions: const [DeusNativeMenuItem(id: 'ok', title: 'OK')],
);
```

### Checking runtime capabilities

```dart
final caps = await DeusNativePlatformInfo.getCapabilities();
debugPrint('${caps.systemVersion} | Gauge: ${caps.supportsGauge}');
```

---

## Architecture

```text
Flutter Widget (controlled DeusNative* API)
   └── DeusNativeViewHost (UiKitView + bounded LayoutBuilder guard)
          ├── Dedicated MethodChannel: deuswell_native_swiftui/<type>_<viewId>
          ├── Dart → Swift: creationParams + incremental "update" + colorScheme
          └── Swift → Dart: typed events (onPressed, onChanged, onSelected...)
                 └── NativeHostingPlatformView<Model, Content>
                        ├── NativeViewModel (ObservableObject + anti-loop guard)
                        └── UIHostingController<Content>
```

Imperative modals (`DeusNativeAlertDialog`, `DeusNativeActionSheet`, `DeusNativeSheet`, `DeusNativePopover`, `DeusNativePageSheet.showNative`) share the global channel `deuswell_native_swiftui/presentations`.

---

## Example App

A complete 5-tab interactive catalog app with Dark/Light mode toggle, live tab bar style switcher, explanations, and copyable code snippets lives in [`example/`](example/):

```bash
cd example
flutter run
```

---

## Testing & Verification

```bash
flutter analyze
flutter test
dart pub publish --dry-run
```

---

## Performance & Troubleshooting

- **Platform View budget:** Each `UiKitView` hosts a real UIKit/SwiftUI view. Avoid placing dozens of platform views inside large scrolling `ListView.builder` lists.
- **Bounded layout constraints:** `DeusNativeViewHost` guards against unbounded `Row`/`Wrap` constraints via `LayoutBuilder`, preventing `CALayerInvalidGeometry` crashes.
- **Scroll-behind bars:** Inside `DeusNativeScaffold`, wrap your scrollable `body` in a `Builder` to read the injected `MediaQuery.paddingOf(context)` insets.
- **License:** [MIT](LICENSE)

import Flutter
import SwiftUI
import UIKit

public class DeuswellNativeSwiftuiPlugin: NSObject, FlutterPlugin, DeuswellNativeSwiftuiPluginApi {
  private let presentationsHandler = NativePresentationsHandler()
  private var presentationsChannel: FlutterMethodChannel?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = DeuswellNativeSwiftuiPlugin()
    let messenger = registrar.messenger()

    // Keep template Pigeon setup for backwards compatibility with generated tests
    DeuswellNativeSwiftuiPluginApiSetup.setUp(binaryMessenger: messenger, api: instance)

    // Register global presentations channel
    let presChannel = FlutterMethodChannel(
      name: "deuswell_native_swiftui/presentations",
      binaryMessenger: messenger
    )
    instance.presentationsChannel = presChannel
    presChannel.setMethodCallHandler { call, result in
      instance.presentationsHandler.handle(call, result: result)
    }

    // Controls
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/button",
      model: { NativeButtonModel() },
      content: { NativeButtonSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/switch",
      model: { NativeSwitchModel() },
      content: { NativeSwitchSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/checkbox",
      model: { NativeCheckboxModel() },
      content: { NativeCheckboxSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/slider",
      model: { NativeSliderModel() },
      content: { NativeSliderSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/stepper",
      model: { NativeStepperModel() },
      content: { NativeStepperSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/color_picker",
      model: { NativeColorPickerModel() },
      content: { NativeColorPickerSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/gauge",
      model: { NativeGaugeModel() },
      content: { NativeGaugeSwiftUIView(model: $0) }
    )

    // Pickers
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/segmented_control",
      model: { NativeSegmentedControlModel() },
      content: { NativeSegmentedControlSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/picker",
      model: { NativePickerModel() },
      content: { NativePickerSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/date_picker",
      model: { NativeDatePickerModel() },
      content: { NativeDatePickerSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/multi_date_picker",
      model: { NativeMultiDatePickerModel() },
      content: { NativeMultiDatePickerSwiftUIView(model: $0) }
    )

    // Text & Media
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/text_field",
      model: { NativeTextFieldModel() },
      content: { NativeTextFieldSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/text_editor",
      model: { NativeTextEditorModel() },
      content: { NativeTextEditorSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/activity_indicator",
      model: { NativeActivityIndicatorModel() },
      content: { NativeActivityIndicatorSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/symbol_image",
      model: { NativeSymbolImageModel() },
      content: { NativeSymbolImageSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/animated_symbol",
      model: { NativeAnimatedSymbolModel() },
      content: { NativeAnimatedSymbolSwiftUIView(model: $0) }
    )

    // Menus & Lists
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/popup_menu",
      model: { NativePopupMenuModel() },
      content: { NativePopupMenuSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/context_menu",
      model: { NativeContextMenuModel() },
      content: { NativeContextMenuSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/list",
      model: { NativeListModel() },
      content: { NativeListSwiftUIView(model: $0) }
    )

    // Structure & Navigation
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/card",
      model: { NativeCardModel() },
      content: { NativeCardSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/glass_surface",
      model: { DeusGlassSurfaceModel() },
      content: { DeusGlassSurfaceSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/navigation_stack",
      model: { NativeNavigationStackModel() },
      content: { NativeNavigationStackSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/symbol_group",
      model: { NativeSymbolGroupModel() },
      content: { NativeSymbolGroupSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/scroll_navigation_view",
      model: { NativeScrollNavigationModel() },
      content: { NativeScrollNavigationSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/liquid_tab_bar",
      model: { NativeLiquidTabBarModel() },
      content: { NativeLiquidTabBarSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/quick_action_overlay",
      model: { DeusQuickActionModel() },
      content: { DeusQuickActionSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/ai_composer",
      model: { DeusAIComposerModel() },
      content: { DeusAIComposerSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/input",
      model: { DeusInputModel() },
      content: { DeusInputSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/chip_group",
      model: { DeusChipGroupModel() },
      content: { DeusChipGroupSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/sidebar",
      model: { DeusSidebarModel() },
      content: { DeusSidebarSwiftUIView(model: $0) }
    )
    register(
      registrar: registrar,
      viewType: "deuswell_native_swiftui/toast",
      model: { DeusToastModel() },
      content: { DeusToastSwiftUIView(model: $0) }
    )
    registrar.register(
      NativeNavigationBarFactory(messenger: messenger),
      withId: "deuswell_native_swiftui/navigation_bar"
    )
    registrar.register(
      NativeTabBarFactory(messenger: messenger),
      withId: "deuswell_native_swiftui/tab_bar"
    )
    registrar.register(
      DeusScrollEdgeFactory(messenger: messenger),
      withId: "deuswell_native_swiftui/scroll_edge"
    )
  }

  private static func register<Model: NativeViewModel, Content: View>(
    registrar: FlutterPluginRegistrar,
    viewType: String,
    model: @escaping () -> Model,
    content: @escaping (Model) -> Content
  ) {
    let factory = NativeSwiftUIViewFactory(
      viewType: viewType,
      messenger: registrar.messenger(),
      modelBuilder: model,
      contentBuilder: content
    )
    registrar.register(factory, withId: viewType)
  }

  public func getPlatformVersion() throws -> String {
    return "iOS " + UIDevice.current.systemVersion
  }
}

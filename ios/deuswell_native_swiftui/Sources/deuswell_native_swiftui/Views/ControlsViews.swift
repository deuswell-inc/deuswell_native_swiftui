import SwiftUI
import UIKit

// MARK: - Button

final class NativeButtonModel: NativeViewModel {
  @Published var label: String = "Button"
  @Published var systemImage: String?
  @Published var style: String = "filled"
  @Published var controlSize: ControlSize = .regular
  @Published var enabled: Bool = true
  @Published var tint: Color?

  override func apply(params: [String: Any]) {
    if let v = params["label"] as? String { label = v }
    systemImage = params["systemImage"] as? String
    if let v = params["style"] as? String { style = v }
    controlSize = NativeSerialization.controlSize(from: params["controlSize"] as? String)
    if let v = params["enabled"] as? Bool { enabled = v }
    tint = NativeSerialization.color(from: params["tint"])
  }
}

struct NativeButtonSwiftUIView: View {
  @ObservedObject var model: NativeButtonModel

  var body: some View {
    buttonContent
      .controlSize(model.controlSize)
      .disabled(!model.enabled)
      .tint(model.tint)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  @ViewBuilder
  private var labelView: some View {
    if let icon = model.systemImage, !icon.isEmpty {
      Label(model.label, systemImage: icon)
    } else {
      Text(model.label)
    }
  }

  @ViewBuilder
  private var buttonContent: some View {
    let action = {
      NativeHaptics.impact(.light)
      model.emit("onPressed")
    }
    switch model.style {
    case "plain":
      Button(action: action) { labelView }.buttonStyle(.plain)
    case "bordered":
      if #available(iOS 26.0, *) {
        Button(action: action) { labelView }.buttonStyle(.glass)
      } else {
        Button(action: action) { labelView }.buttonStyle(.bordered)
      }
    case "tinted":
      if #available(iOS 26.0, *) {
        Button(action: action) { labelView }.buttonStyle(.glass)
      } else {
        Button(action: action) { labelView }.buttonStyle(.bordered)
      }
    case "destructive":
      if #available(iOS 26.0, *) {
        Button(role: .destructive, action: action) { labelView }.buttonStyle(.glassProminent)
      } else {
        Button(role: .destructive, action: action) { labelView }.buttonStyle(.borderedProminent)
      }
    case "borderless":
      Button(action: action) { labelView }.buttonStyle(.borderless)
    default:
      if #available(iOS 26.0, *) {
        Button(action: action) { labelView }.buttonStyle(.glassProminent)
      } else {
        Button(action: action) { labelView }.buttonStyle(.borderedProminent)
      }
    }
  }
}

// MARK: - Switch

final class NativeSwitchModel: NativeViewModel {
  @Published var value: Bool = false
  @Published var label: String?
  @Published var enabled: Bool = true
  @Published var tint: Color?

  override func apply(params: [String: Any]) {
    if let v = params["value"] as? Bool { value = v }
    label = params["label"] as? String
    if let v = params["enabled"] as? Bool { enabled = v }
    tint = NativeSerialization.color(from: params["tint"])
  }
}

struct NativeSwitchSwiftUIView: View {
  @ObservedObject var model: NativeSwitchModel

  var body: some View {
    let binding = Binding<Bool>(
      get: { model.value },
      set: { newValue in
        if model.value != newValue {
          model.value = newValue
          model.emit("onChanged", newValue)
        }
      }
    )
    Toggle(isOn: binding) {
      if let label = model.label, !label.isEmpty {
        Text(label)
      } else {
        EmptyView()
      }
    }
    .labelsHidden(if: model.label == nil || model.label!.isEmpty)
    .disabled(!model.enabled)
    .tint(model.tint)
    .padding(.horizontal, 4)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

private extension View {
  @ViewBuilder
  func labelsHidden(if condition: Bool) -> some View {
    if condition {
      self.labelsHidden()
    } else {
      self
    }
  }
}

// MARK: - Checkbox

final class NativeCheckboxModel: NativeViewModel {
  @Published var value: Bool = false
  @Published var label: String = ""
  @Published var enabled: Bool = true
  @Published var tint: Color?

  override func apply(params: [String: Any]) {
    if let v = params["value"] as? Bool { value = v }
    if let v = params["label"] as? String { label = v }
    if let v = params["enabled"] as? Bool { enabled = v }
    tint = NativeSerialization.color(from: params["tint"])
  }
}

struct NativeCheckboxSwiftUIView: View {
  @ObservedObject var model: NativeCheckboxModel

  var body: some View {
    Button {
      let next = !model.value
      model.value = next
      NativeHaptics.selection()
      model.emit("onChanged", next)
    } label: {
      HStack(spacing: 10) {
        Image(systemName: model.value ? "checkmark.square.fill" : "square")
          .font(.system(size: 22))
          .foregroundColor(model.value ? (model.tint ?? .accentColor) : .secondary)
        if !model.label.isEmpty {
          Text(model.label)
            .foregroundColor(.primary)
        }
        Spacer(minLength: 0)
      }
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .disabled(!model.enabled)
    .accessibilityAddTraits(model.value ? [.isButton, .isSelected] : .isButton)
    .accessibilityLabel(model.label.isEmpty ? "Checkbox" : model.label)
    .accessibilityValue(model.value ? "Checked" : "Unchecked")
    .padding(.horizontal, 4)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

// MARK: - Slider

final class NativeSliderModel: NativeViewModel {
  @Published var value: Double = 0
  @Published var min: Double = 0
  @Published var max: Double = 1
  @Published var step: Double?
  @Published var enabled: Bool = true
  @Published var tint: Color?

  override func apply(params: [String: Any]) {
    if let v = params["min"] as? NSNumber { min = v.doubleValue }
    if let v = params["max"] as? NSNumber { max = Swift.max(min + 0.0001, v.doubleValue) }
    if let v = params["value"] as? NSNumber { value = v.doubleValue }
    step = (params["step"] as? NSNumber)?.doubleValue
    if let v = params["enabled"] as? Bool { enabled = v }
    tint = NativeSerialization.color(from: params["tint"])
  }
}

struct NativeSliderSwiftUIView: View {
  @ObservedObject var model: NativeSliderModel
  @State private var lastStepBucket: Int = -1
  @State private var wasAtBoundary: Bool = false

  var body: some View {
    let binding = Binding<Double>(
      get: { model.value },
      set: { newValue in
        if abs(model.value - newValue) > 0.00001 {
          model.value = newValue
          let atBoundary = newValue <= model.min + 0.0001 || newValue >= model.max - 0.0001
          if atBoundary && !wasAtBoundary {
            NativeHaptics.impact(.rigid)
          } else if let step = model.step, step > 0 {
            let bucket = Int(round((newValue - model.min) / step))
            if bucket != lastStepBucket {
              lastStepBucket = bucket
              NativeHaptics.selection()
            }
          }
          wasAtBoundary = atBoundary
          model.emit("onChanged", newValue)
        }
      }
    )
    Group {
      if let step = model.step, step > 0 {
        Slider(value: binding, in: model.min...model.max, step: step) { editing in
          if editing { NativeHaptics.impact(.soft) }
          model.emit("onEditingChanged", editing)
        }
      } else {
        Slider(value: binding, in: model.min...model.max) { editing in
          if editing { NativeHaptics.impact(.soft) }
          model.emit("onEditingChanged", editing)
        }
      }
    }
    .disabled(!model.enabled)
    .tint(model.tint)
    .padding(.horizontal, 8)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

// MARK: - Stepper

final class NativeStepperModel: NativeViewModel {
  @Published var value: Double = 0
  @Published var min: Double = 0
  @Published var max: Double = 100
  @Published var step: Double = 1
  @Published var label: String = ""
  @Published var enabled: Bool = true

  override func apply(params: [String: Any]) {
    if let v = params["min"] as? NSNumber { min = v.doubleValue }
    if let v = params["max"] as? NSNumber { max = Swift.max(min, v.doubleValue) }
    if let v = params["step"] as? NSNumber { step = Swift.max(0.0001, v.doubleValue) }
    if let v = params["value"] as? NSNumber { value = v.doubleValue }
    if let v = params["label"] as? String { label = v }
    if let v = params["enabled"] as? Bool { enabled = v }
  }
}

struct NativeStepperSwiftUIView: View {
  @ObservedObject var model: NativeStepperModel

  var body: some View {
    let binding = Binding<Double>(
      get: { model.value },
      set: { newValue in
        if model.value != newValue {
          model.value = newValue
          NativeHaptics.selection()
          model.emit("onChanged", newValue)
        }
      }
    )
    Stepper(value: binding, in: model.min...model.max, step: model.step) {
      Text(model.label)
    }
    .disabled(!model.enabled)
    .padding(.horizontal, 4)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

// MARK: - ColorPicker

final class NativeColorPickerModel: NativeViewModel {
  @Published var color: Color = .accentColor
  @Published var label: String = "Color"
  @Published var supportsOpacity: Bool = true
  @Published var enabled: Bool = true

  override func apply(params: [String: Any]) {
    if let c = NativeSerialization.color(from: params["color"]) {
      color = c
    }
    if let v = params["label"] as? String { label = v }
    if let v = params["supportsOpacity"] as? Bool { supportsOpacity = v }
    if let v = params["enabled"] as? Bool { enabled = v }
  }
}

struct NativeColorPickerSwiftUIView: View {
  @ObservedObject var model: NativeColorPickerModel

  var body: some View {
    let binding = Binding<Color>(
      get: { model.color },
      set: { newColor in
        model.color = newColor
        let argb = NativeSerialization.argbInt(from: UIColor(newColor))
        model.emit("onChanged", argb)
      }
    )
    ColorPicker(model.label, selection: binding, supportsOpacity: model.supportsOpacity)
      .disabled(!model.enabled)
      .padding(.horizontal, 4)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

// MARK: - Gauge

final class NativeGaugeModel: NativeViewModel {
  @Published var value: Double = 0
  @Published var min: Double = 0
  @Published var max: Double = 1
  @Published var label: String = ""
  @Published var currentValueLabel: String?
  @Published var style: String = "linearCapacity"
  @Published var tint: Color?

  override func apply(params: [String: Any]) {
    if let v = params["min"] as? NSNumber { min = v.doubleValue }
    if let v = params["max"] as? NSNumber { max = Swift.max(min + 0.0001, v.doubleValue) }
    if let v = params["value"] as? NSNumber { value = v.doubleValue }
    if let v = params["label"] as? String { label = v }
    currentValueLabel = params["currentValueLabel"] as? String
    if let v = params["style"] as? String { style = v }
    tint = NativeSerialization.color(from: params["tint"])
  }
}

struct NativeGaugeSwiftUIView: View {
  @ObservedObject var model: NativeGaugeModel

  var body: some View {
    Group {
      if #available(iOS 16.0, *) {
        gaugeView
      } else {
        // Native iOS 15 fallback using SwiftUI ProgressView
        ProgressView(value: Swift.min(Swift.max(model.value, model.min), model.max), total: model.max) {
          if !model.label.isEmpty { Text(model.label) }
        }
      }
    }
    .tint(model.tint)
    .padding(.horizontal, 4)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  @available(iOS 16.0, *)
  @ViewBuilder
  private var gaugeView: some View {
    let gauge = Gauge(value: model.value, in: model.min...model.max) {
      Text(model.label)
    } currentValueLabel: {
      if let current = model.currentValueLabel {
        Text(current)
      }
    }
    switch model.style {
    case "circularCapacity":
      gauge.gaugeStyle(.accessoryCircularCapacity)
    case "circular":
      gauge.gaugeStyle(.accessoryCircular)
    case "linear":
      gauge.gaugeStyle(.accessoryLinear)
    default:
      gauge.gaugeStyle(.linearCapacity)
    }
  }
}

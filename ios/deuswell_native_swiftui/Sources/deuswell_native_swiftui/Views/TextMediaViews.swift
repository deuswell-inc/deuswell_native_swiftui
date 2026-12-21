import Flutter
import SwiftUI
import UIKit

// MARK: - TextField

final class NativeTextFieldModel: NativeViewModel {
  @Published var text: String = ""
  @Published var placeholder: String = ""
  @Published var style: String = "roundedBorder"
  @Published var isSecure: Bool = false
  @Published var enabled: Bool = true
  @Published var autocorrection: Bool = true
  @Published var keyboardType: UIKeyboardType = .default
  @Published var submitLabel: SubmitLabel = .done
  @Published var focusRequestToken: Int = 0
  @Published var shouldFocus: Bool = false

  override func apply(params: [String: Any]) {
    if let v = params["text"] as? String, v != text { text = v }
    if let v = params["placeholder"] as? String { placeholder = v }
    if let v = params["style"] as? String { style = v }
    if let v = params["isSecure"] as? Bool { isSecure = v }
    if let v = params["enabled"] as? Bool { enabled = v }
    if let v = params["autocorrection"] as? Bool { autocorrection = v }
    keyboardType = NativeSerialization.keyboardType(from: params["keyboardType"] as? String)
    submitLabel = NativeSerialization.submitLabel(from: params["submitLabel"] as? String)
    if let autofocus = params["autofocus"] as? Bool, autofocus, focusRequestToken == 0 {
      shouldFocus = true
      focusRequestToken += 1
    }
  }

  override func handleCommand(method: String, arguments: Any?, result: @escaping FlutterResult) {
    switch method {
    case "focus":
      shouldFocus = true
      focusRequestToken += 1
      result(nil)
    case "unfocus":
      shouldFocus = false
      focusRequestToken += 1
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}

struct NativeTextFieldSwiftUIView: View {
  @ObservedObject var model: NativeTextFieldModel
  @FocusState private var isFocused: Bool

  var body: some View {
    let binding = Binding<String>(
      get: { model.text },
      set: { newValue in
        if model.text != newValue {
          model.text = newValue
          model.emit("onChanged", newValue)
        }
      }
    )
    fieldView(binding: binding)
      .focused($isFocused)
      .keyboardType(model.keyboardType)
      .submitLabel(model.submitLabel)
      .disableAutocorrection(!model.autocorrection)
      .disabled(!model.enabled)
      .onSubmit {
        model.emit("onSubmitted", model.text)
      }
      .onChange(of: model.focusRequestToken) { _ in
        isFocused = model.shouldFocus
      }
      .onChange(of: isFocused) { focused in
        model.emit("onFocusChanged", focused)
      }
      .padding(.horizontal, 4)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  @ViewBuilder
  private func fieldView(binding: Binding<String>) -> some View {
    if model.isSecure {
      if model.style == "plain" {
        SecureField(model.placeholder, text: binding).textFieldStyle(.plain)
      } else {
        SecureField(model.placeholder, text: binding).textFieldStyle(.roundedBorder)
      }
    } else {
      if model.style == "plain" {
        TextField(model.placeholder, text: binding).textFieldStyle(.plain)
      } else {
        TextField(model.placeholder, text: binding).textFieldStyle(.roundedBorder)
      }
    }
  }
}

// MARK: - TextEditor

final class NativeTextEditorModel: NativeViewModel {
  @Published var text: String = ""
  @Published var enabled: Bool = true
  @Published var readOnly: Bool = false

  override func apply(params: [String: Any]) {
    if let v = params["text"] as? String, v != text { text = v }
    if let v = params["enabled"] as? Bool { enabled = v }
    if let v = params["readOnly"] as? Bool { readOnly = v }
  }
}

struct NativeTextEditorSwiftUIView: View {
  @ObservedObject var model: NativeTextEditorModel

  var body: some View {
    let binding = Binding<String>(
      get: { model.text },
      set: { newValue in
        guard !model.readOnly else { return }
        if model.text != newValue {
          model.text = newValue
          model.emit("onChanged", newValue)
        }
      }
    )
    TextEditor(text: binding)
      .disabled(!model.enabled || model.readOnly)
      .overlay(
        RoundedRectangle(cornerRadius: 8)
          .stroke(Color.secondary.opacity(0.25), lineWidth: 1)
      )
      .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

// MARK: - ActivityIndicator

final class NativeActivityIndicatorModel: NativeViewModel {
  @Published var label: String?
  @Published var controlSize: ControlSize = .regular
  @Published var tint: Color?
  @Published var animating: Bool = true

  override func apply(params: [String: Any]) {
    label = params["label"] as? String
    controlSize = NativeSerialization.controlSize(from: params["controlSize"] as? String)
    tint = NativeSerialization.color(from: params["tint"])
    if let v = params["animating"] as? Bool { animating = v }
  }
}

struct NativeActivityIndicatorSwiftUIView: View {
  @ObservedObject var model: NativeActivityIndicatorModel

  var body: some View {
    Group {
      if model.animating {
        if let label = model.label, !label.isEmpty {
          ProgressView(label)
        } else {
          ProgressView()
        }
      } else {
        EmptyView()
      }
    }
    .progressViewStyle(.circular)
    .controlSize(model.controlSize)
    .tint(model.tint)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

// MARK: - SymbolImage

final class NativeSymbolImageModel: NativeViewModel {
  @Published var systemName: String = "star.fill"
  @Published var size: CGFloat = 24
  @Published var color: Color?
  @Published var renderingMode: SymbolRenderingMode = .monochrome

  override func apply(params: [String: Any]) {
    if let v = params["systemName"] as? String { systemName = v }
    if let v = params["size"] as? NSNumber { size = CGFloat(v.doubleValue) }
    color = NativeSerialization.color(from: params["color"])
    renderingMode = NativeSerialization.symbolRenderingMode(from: params["renderingMode"] as? String)
  }
}

struct NativeSymbolImageSwiftUIView: View {
  @ObservedObject var model: NativeSymbolImageModel

  var body: some View {
    Image(systemName: model.systemName)
      .symbolRenderingMode(model.renderingMode)
      .font(.system(size: model.size))
      .foregroundColor(model.color)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

// MARK: - AnimatedSymbol (iOS 17+ symbolEffect)

final class NativeAnimatedSymbolModel: NativeViewModel {
  @Published var systemName: String = "bell.badge.fill"
  @Published var size: CGFloat = 28
  @Published var color: Color?
  @Published var effect: String = "bounce"
  @Published var trigger: Int = 0
  @Published var active: Bool = true

  override func apply(params: [String: Any]) {
    if let v = params["systemName"] as? String { systemName = v }
    if let v = params["size"] as? NSNumber { size = CGFloat(v.doubleValue) }
    color = NativeSerialization.color(from: params["color"])
    if let v = params["effect"] as? String { effect = v }
    if let v = params["trigger"] as? Int { trigger = v }
    if let v = params["active"] as? Bool { active = v }
  }
}

struct NativeAnimatedSymbolSwiftUIView: View {
  @ObservedObject var model: NativeAnimatedSymbolModel

  var body: some View {
    let base = Image(systemName: model.systemName)
      .font(.system(size: model.size))
      .foregroundColor(model.color)
    Group {
      if #available(iOS 17.0, *) {
        switch model.effect {
        case "pulse":
          base.symbolEffect(.pulse, isActive: model.active)
        case "variableColor":
          base.symbolEffect(.variableColor.iterative, isActive: model.active)
        case "scale":
          base.symbolEffect(.scale.up, isActive: model.active)
        default:
          base.symbolEffect(.bounce, value: model.trigger)
        }
      } else {
        base
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

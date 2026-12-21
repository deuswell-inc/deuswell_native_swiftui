import SwiftUI
import UIKit

// MARK: - Standalone DeusNativeInput (pill, search, textField, textArea, password)

final class DeusInputModel: NativeViewModel {
  @Published var value: String = ""
  @Published var variant: String = "pill"
  @Published var placeholder: String = "Écrire un message..."
  @Published var leadingSystemImage: String?
  @Published var trailingSystemImage: String?
  @Published var enabled: Bool = true

  override func apply(params: [String: Any]) {
    if let v = params["value"] as? String, v != value { value = v }
    if let v = params["variant"] as? String { variant = v }
    if let v = params["placeholder"] as? String { placeholder = v }
    leadingSystemImage = params["leadingSystemImage"] as? String
    trailingSystemImage = params["trailingSystemImage"] as? String
    if let v = params["enabled"] as? Bool { enabled = v }
  }
}

struct DeusInputSwiftUIView: View {
  @ObservedObject var model: DeusInputModel
  @State private var revealPassword: Bool = false

  var body: some View {
    let binding = Binding<String>(
      get: { model.value },
      set: { next in
        if model.value != next {
          model.value = next
          model.emit("onChanged", next)
        }
      }
    )

    Group {
      switch model.variant {
      case "search":
        searchView(binding: binding)
      case "textArea":
        textAreaView(binding: binding)
      case "password":
        passwordView(binding: binding)
      case "textField":
        textFieldView(binding: binding)
      default:
        pillView(binding: binding)
      }
    }
    .disabled(!model.enabled)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private func pillView(binding: Binding<String>) -> some View {
    HStack(spacing: 10) {
      if let symbol = model.leadingSystemImage, !symbol.isEmpty {
        Image(systemName: symbol)
          .font(.system(size: 16, weight: .medium))
          .foregroundColor(.secondary)
      }
      TextField(model.placeholder, text: binding)
        .font(.system(size: 15))
        .submitLabel(.send)
        .onSubmit {
          NativeHaptics.impact(.light)
          model.emit("onSubmitted", model.value)
        }
      if let trailing = model.trailingSystemImage, !trailing.isEmpty {
        Button {
          NativeHaptics.impact(.light)
          model.emit("onSubmitted", model.value)
        } label: {
          Image(systemName: trailing)
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(model.value.isEmpty ? .secondary : .accentColor)
        }
        .buttonStyle(.plain)
      }
    }
    .padding(.horizontal, 14)
    .frame(height: 44)
    .deusGlass(in: Capsule())
  }

  private func searchView(binding: Binding<String>) -> some View {
    HStack(spacing: 8) {
      Image(systemName: "magnifyingglass")
        .font(.system(size: 15, weight: .medium))
        .foregroundColor(.secondary)
      TextField(model.placeholder, text: binding)
        .font(.system(size: 15))
        .submitLabel(.search)
        .onSubmit {
          model.emit("onSubmitted", model.value)
        }
      if !model.value.isEmpty {
        Button {
          NativeHaptics.selection()
          model.value = ""
          model.emit("onChanged", "")
        } label: {
          Image(systemName: "xmark.circle.fill")
            .font(.system(size: 15))
            .foregroundColor(.secondary)
        }
        .buttonStyle(.plain)
      }
    }
    .padding(.horizontal, 14)
    .frame(height: 44)
    .deusGlass(in: Capsule())
  }

  private func textFieldView(binding: Binding<String>) -> some View {
    HStack(spacing: 8) {
      if let symbol = model.leadingSystemImage, !symbol.isEmpty {
        Image(systemName: symbol)
          .font(.system(size: 15))
          .foregroundColor(.secondary)
      }
      TextField(model.placeholder, text: binding)
        .font(.system(size: 15))
        .submitLabel(.done)
        .onSubmit {
          model.emit("onSubmitted", model.value)
        }
    }
    .padding(.horizontal, 12)
    .frame(height: 44)
    .deusGlass(in: RoundedRectangle(cornerRadius: 12, style: .continuous))
  }

  private func textAreaView(binding: Binding<String>) -> some View {
    ZStack(alignment: .topLeading) {
      if model.value.isEmpty {
        Text(model.placeholder)
          .font(.system(size: 15))
          .foregroundColor(.secondary.opacity(0.75))
          .padding(.horizontal, 14)
          .padding(.vertical, 12)
          .allowsHitTesting(false)
      }
      if #available(iOS 16.0, *) {
        TextEditor(text: binding)
          .font(.system(size: 15))
          .scrollContentBackground(.hidden)
          .padding(.horizontal, 10)
          .padding(.vertical, 6)
      } else {
        TextEditor(text: binding)
          .font(.system(size: 15))
          .padding(.horizontal, 10)
          .padding(.vertical, 6)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .deusGlass(in: RoundedRectangle(cornerRadius: 16, style: .continuous))
  }

  private func passwordView(binding: Binding<String>) -> some View {
    HStack(spacing: 8) {
      Image(systemName: "lock.fill")
        .font(.system(size: 14))
        .foregroundColor(.secondary)
      Group {
        if revealPassword {
          TextField(model.placeholder, text: binding)
        } else {
          SecureField(model.placeholder, text: binding)
        }
      }
      .font(.system(size: 15))
      .submitLabel(.done)
      .onSubmit {
        model.emit("onSubmitted", model.value)
      }
      Button {
        NativeHaptics.selection()
        revealPassword.toggle()
      } label: {
        Image(systemName: revealPassword ? "eye.slash.fill" : "eye.fill")
          .font(.system(size: 15))
          .foregroundColor(.secondary)
      }
      .buttonStyle(.plain)
    }
    .padding(.horizontal, 12)
    .frame(height: 44)
    .deusGlass(in: RoundedRectangle(cornerRadius: 12, style: .continuous))
  }
}

import SwiftUI
import UIKit

// MARK: - AI Chat Composer (Optional Pro Banner + Liquid Glass Input Card)

final class DeusAIComposerModel: NativeViewModel {
  @Published var text: String = ""
  @Published var placeholder: String = "Posez votre question..."
  @Published var modeLabel: String = "Adaptatif"
  @Published var modeOptions: [NativeMenuItemModel] = []
  @Published var showUpgradeBanner: Bool = false
  @Published var bannerTitle: String = "Poursuivez la conversation"
  @Published var bannerActionLabel: String = "Découvrir Pro"
  @Published var enabled: Bool = true

  override func apply(params: [String: Any]) {
    if let v = params["placeholder"] as? String { placeholder = v }
    if let v = params["modeLabel"] as? String { modeLabel = v }
    modeOptions = NativeSerialization.menuItems(from: params["modeOptions"])
    if let v = params["showUpgradeBanner"] as? Bool { showUpgradeBanner = v }
    if let v = params["bannerTitle"] as? String { bannerTitle = v }
    if let v = params["bannerActionLabel"] as? String { bannerActionLabel = v }
    if let v = params["enabled"] as? Bool { enabled = v }
  }
}

struct DeusAIComposerSwiftUIView: View {
  @ObservedObject var model: DeusAIComposerModel
  @Environment(\.colorScheme) private var colorScheme

  private var isDark: Bool { colorScheme == .dark }

  private var canSend: Bool {
    model.enabled && !model.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }

  var body: some View {
    VStack(spacing: 0) {
      if model.showUpgradeBanner {
        upgradeBanner
      }
      composerCard
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    .animation(.spring(response: 0.28, dampingFraction: 0.85), value: model.showUpgradeBanner)
  }

  private var upgradeBanner: some View {
    Button {
      NativeHaptics.impact(.light)
      model.emit("onBannerAction")
    } label: {
      HStack {
        Text(model.bannerTitle)
          .font(.system(size: 13.5, weight: .medium))
          .foregroundColor(isDark ? .white.opacity(0.92) : Color(red: 0.16, green: 0.14, blue: 0.28))
        Spacer()
        HStack(spacing: 4) {
          Text(model.bannerActionLabel)
            .font(.system(size: 13.5, weight: .semibold))
          Image(systemName: "arrow.right")
            .font(.system(size: 12, weight: .semibold))
        }
        .foregroundColor(isDark ? .white : Color(red: 0.28, green: 0.22, blue: 0.62))
      }
      .padding(.horizontal, 16)
      .padding(.top, 12)
      .padding(.bottom, 22)
      .background(
        LinearGradient(
          colors: isDark
            ? [
                Color(red: 0.34, green: 0.30, blue: 0.50),
                Color(red: 0.12, green: 0.11, blue: 0.17),
                Color.black.opacity(0.92),
              ]
            : [
                Color(red: 0.86, green: 0.83, blue: 0.96),
                Color(red: 0.93, green: 0.92, blue: 0.98),
                Color.white.opacity(0.95),
              ],
          startPoint: .top,
          endPoint: .bottom
        )
      )
      .applyTopRoundedCorners(radius: 22)
    }
    .buttonStyle(.plain)
    .padding(.bottom, -14)
    .transition(.move(edge: .bottom).combined(with: .opacity))
  }

  private var composerCard: some View {
    VStack(alignment: .leading, spacing: 12) {
      Group {
        if #available(iOS 16.0, *) {
          TextField(model.placeholder, text: $model.text, axis: .vertical)
            .lineLimit(1...4)
            .onChange(of: model.text) { _ in
              let newlines = model.text.filter { $0 == "\n" }.count + 1
              let estimated = max(newlines, Int(ceil(Double(model.text.count) / 34.0)))
              let clamped = max(1, min(4, estimated))
              model.emit("onLineCountChanged", clamped)
            }
        } else {
          TextField(model.placeholder, text: $model.text)
        }
      }
      .font(.system(size: 16))
      .disabled(!model.enabled)
      .submitLabel(.send)
      .onSubmit(sendIfReady)

      HStack(spacing: 10) {
        Button {
          NativeHaptics.impact(.light)
          model.emit("onAttachTap")
        } label: {
          Image(systemName: "plus")
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.primary)
            .frame(width: 34, height: 34)
            .background(Color.primary.opacity(0.10), in: Circle())
        }
        .buttonStyle(.plain)

        modeButton

        Spacer()

        Button {
          NativeHaptics.impact(.light)
          model.emit("onMicTap")
        } label: {
          Image(systemName: "mic")
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(.primary.opacity(0.85))
            .frame(width: 34, height: 34)
            .background(Color.primary.opacity(0.10), in: Circle())
        }
        .buttonStyle(.plain)

        Button(action: sendIfReady) {
          Image(systemName: "arrow.up")
            .font(.system(size: 15, weight: .bold))
            .foregroundColor(canSend ? .white : .primary.opacity(0.4))
            .frame(width: 34, height: 34)
            .background(
              canSend ? Color.accentColor : Color.primary.opacity(0.12),
              in: Circle()
            )
        }
        .buttonStyle(.plain)
        .disabled(!canSend)
      }
    }
    .padding(.horizontal, 16)
    .padding(.top, 14)
    .padding(.bottom, 12)
    .deusGlass(in: RoundedRectangle(cornerRadius: 24, style: .continuous))
  }

  @ViewBuilder
  private var modeButton: some View {
    let pillLabel = Text(model.modeLabel)
      .font(.system(size: 13.5, weight: .medium))
      .foregroundColor(.primary.opacity(0.85))
      .padding(.horizontal, 12)
      .padding(.vertical, 7)
      .background(Color.primary.opacity(0.10), in: Capsule())

    if !model.modeOptions.isEmpty {
      Menu {
        ForEach(model.modeOptions) { item in
          Button(role: item.role == "destructive" ? .destructive : nil) {
            NativeHaptics.selection()
            model.modeLabel = item.title
            model.emit("onModeSelected", item.id)
          } label: {
            if let symbol = item.systemImage, !symbol.isEmpty {
              Label(item.title, systemImage: symbol)
            } else {
              Text(item.title)
            }
          }
          .disabled(!item.enabled)
        }
      } label: {
        pillLabel
      }
    } else {
      Button {
        NativeHaptics.selection()
        model.emit("onModeTap")
      } label: {
        pillLabel
      }
      .buttonStyle(.plain)
    }
  }

  private func sendIfReady() {
    let trimmed = model.text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty, model.enabled else { return }
    NativeHaptics.impact(.light)
    model.emit("onSend", trimmed)
    model.text = ""
    model.emit("onLineCountChanged", 1)
  }
}

private extension View {
  @ViewBuilder
  func applyTopRoundedCorners(radius: CGFloat) -> some View {
    if #available(iOS 16.0, *) {
      self.clipShape(
        UnevenRoundedRectangle(
          topLeadingRadius: radius,
          bottomLeadingRadius: 0,
          bottomTrailingRadius: 0,
          topTrailingRadius: radius,
          style: .continuous
        )
      )
    } else {
      self.clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
  }
}

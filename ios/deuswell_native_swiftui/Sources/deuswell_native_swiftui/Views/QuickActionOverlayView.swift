import Flutter
import SwiftUI
import UIKit

// MARK: - Quick Action Launcher Overlay (Bevel-style iOS 26+ Liquid Glass 3×3 grid + Edit Mode)

final class DeusQuickActionModel: NativeViewModel {
  @Published var items: [DeusQuickActionItemModel] = []
  @Published var availableItems: [DeusQuickActionItemModel] = []
  @Published var draftItems: [DeusQuickActionItemModel] = []
  @Published var maxItems: Int = 9
  @Published var hintText: String = "Maintenez appuyé pour modifier"
  @Published var showHint: Bool = true
  @Published var promptPlaceholder: String = "Posez votre question..."
  @Published var isEditing: Bool = false
  @Published var promptText: String = ""

  override func apply(params: [String: Any]) {
    if let raw = params["items"] as? [[String: Any]] {
      items = Self.parseItems(raw)
      if !isEditing { draftItems = items }
    }
    if let rawAvail = params["availableItems"] as? [[String: Any]] {
      availableItems = Self.parseItems(rawAvail)
    }
    if let m = params["maxItems"] as? Int { maxItems = max(1, m) }
    if let v = params["hintText"] as? String { hintText = v }
    if let v = params["showHint"] as? Bool { showHint = v }
    if let v = params["promptPlaceholder"] as? String { promptPlaceholder = v }
  }

  private static func parseItems(_ raw: [[String: Any]]) -> [DeusQuickActionItemModel] {
    raw.compactMap { dict in
      guard let id = dict["id"] as? String,
            let title = dict["title"] as? String else { return nil }
      let symbol = dict["systemImage"] as? String ?? "sparkles"
      let uiImage: UIImage?
      if let typed = dict["imageBytes"] as? FlutterStandardTypedData {
        uiImage = UIImage(data: typed.data)
      } else {
        uiImage = nil
      }
      return DeusQuickActionItemModel(
        id: id,
        title: title,
        systemImage: symbol,
        image: uiImage,
        highlighted: dict["highlighted"] as? Bool ?? false
      )
    }
  }

  var remainingSlots: Int {
    max(0, maxItems - draftItems.count)
  }

  var trayItems: [DeusQuickActionItemModel] {
    let activeIds = Set(draftItems.map { $0.id })
    var seen = Set<String>()
    return (availableItems + items).filter { item in
      guard !activeIds.contains(item.id), !seen.contains(item.id) else { return false }
      seen.insert(item.id)
      return true
    }
  }
}

struct DeusQuickActionItemModel: Identifiable, Equatable {
  let id: String
  let title: String
  let systemImage: String
  let image: UIImage?
  let highlighted: Bool
}

struct DeusQuickActionSwiftUIView: View {
  @ObservedObject var model: DeusQuickActionModel
  @State private var appeared: Bool = false

  private let columns = [
    GridItem(.flexible(), spacing: 12),
    GridItem(.flexible(), spacing: 12),
    GridItem(.flexible(), spacing: 12),
  ]

  var body: some View {
    VStack(spacing: 8) {
      Color.clear
        .contentShape(Rectangle())
        .onTapGesture {
          NativeHaptics.impact(.light)
          withAnimation(.spring(response: 0.26, dampingFraction: 0.86)) {
            appeared = false
          }
          DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            model.emit("onDismiss")
          }
        }

      if !model.isEditing && model.showHint && !model.hintText.isEmpty {
        HStack(spacing: 8) {
          Text(model.hintText)
            .font(.system(size: 13, weight: .medium))
            .foregroundColor(.primary.opacity(0.9))
          Button {
            NativeHaptics.impact(.light)
            withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
              model.showHint = false
            }
          } label: {
            Image(systemName: "xmark")
              .font(.system(size: 12, weight: .semibold))
              .foregroundColor(.secondary)
          }
          .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .deusGlass(in: Capsule())
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 18)
        .scaleEffect(appeared ? 1 : 0.92)
        .transition(.move(edge: .bottom).combined(with: .opacity))
      }

      VStack(spacing: 14) {
        if model.isEditing {
          editHeader
        }

        LazyVGrid(columns: columns, spacing: 14) {
          ForEach(model.isEditing ? model.draftItems : model.items) { item in
            tileView(item)
          }
        }

        if model.isEditing {
          addActionsTray
        }
      }
      .padding(.horizontal, 16)
      .padding(.vertical, 16)
      .deusGlass(in: RoundedRectangle(cornerRadius: 30, style: .continuous))
      .padding(.horizontal, 20)
      .opacity(appeared ? 1 : 0)
      .offset(y: appeared ? 0 : 32)
      .scaleEffect(appeared ? 1 : 0.90, anchor: .bottomTrailing)

      if !model.promptPlaceholder.isEmpty {
        HStack(spacing: 10) {
          Circle()
            .fill(
              LinearGradient(
                colors: [Color.indigo.opacity(0.85), Color.blue.opacity(0.55)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
              )
            )
            .frame(width: 30, height: 30)
            .overlay(
              Image(systemName: "sparkles")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
            )

          TextField(model.promptPlaceholder, text: $model.promptText)
            .font(.system(size: 15))
            .submitLabel(.send)
            .onSubmit {
              let trimmed = model.promptText.trimmingCharacters(in: .whitespacesAndNewlines)
              guard !trimmed.isEmpty else { return }
              NativeHaptics.impact(.light)
              model.emit("onPromptSubmit", trimmed)
              model.promptText = ""
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .deusGlass(in: Capsule())
        .padding(.horizontal, 14)
      }
    }
    .padding(.bottom, 0)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    .animation(.spring(response: 0.30, dampingFraction: 0.85), value: model.isEditing)
    .animation(.spring(response: 0.32, dampingFraction: 0.82), value: appeared)
    .onAppear {
      appeared = true
    }
  }

  private var editHeader: some View {
    HStack {
      Button {
        NativeHaptics.impact(.light)
        withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
          model.draftItems = model.items
          model.isEditing = false
        }
      } label: {
        Text("Annuler")
          .font(.system(size: 14, weight: .semibold))
          .foregroundColor(.primary)
          .padding(.horizontal, 16)
          .padding(.vertical, 8)
          .deusGlass(in: Capsule())
      }
      .buttonStyle(.plain)

      Spacer()

      Button {
        NativeHaptics.impact(.light)
        withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
          model.items = model.draftItems
          model.isEditing = false
        }
        model.emit("onItemsSaved", model.items.map { $0.id })
      } label: {
        Text("Enregistrer")
          .font(.system(size: 14, weight: .semibold))
          .foregroundColor(.primary)
          .padding(.horizontal, 16)
          .padding(.vertical, 8)
          .deusGlass(in: Capsule())
      }
      .buttonStyle(.plain)
    }
  }

  private var addActionsTray: some View {
    VStack(alignment: .leading, spacing: 12) {
      Divider()
        .opacity(0.35)

      HStack {
        Text("Ajouter des actions")
          .font(.system(size: 15, weight: .semibold))
          .foregroundColor(.secondary)
        Spacer()
        Text(
          model.remainingSlots <= 1
            ? "\(model.remainingSlots) espace restant"
            : "\(model.remainingSlots) espaces restants"
        )
        .font(.system(size: 13, weight: .medium))
        .foregroundColor(.secondary.opacity(0.85))
      }

      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 14) {
          ForEach(model.trayItems) { item in
            let canAdd = model.remainingSlots > 0
            Button {
              guard canAdd else { return }
              NativeHaptics.selection()
              withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
                model.draftItems.append(item)
              }
            } label: {
              VStack(spacing: 6) {
                if let uiImage = item.image {
                  Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 54, height: 54)
                    .clipShape(Circle())
                } else {
                  Circle()
                    .fill(Color.primary.opacity(0.10))
                    .frame(width: 54, height: 54)
                    .overlay(
                      Image(systemName: item.systemImage)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.primary)
                    )
                }
                Text(item.title)
                  .font(.system(size: 11.5, weight: .medium))
                  .foregroundColor(.primary)
                  .multilineTextAlignment(.center)
                  .lineLimit(2)
                  .frame(width: 72)
              }
              .opacity(canAdd ? 1.0 : 0.42)
            }
            .buttonStyle(.plain)
            .disabled(!canAdd)
          }
        }
        .padding(.vertical, 2)
      }
    }
  }

  private func tileView(_ item: DeusQuickActionItemModel) -> some View {
    VStack(spacing: 8) {
      ZStack(alignment: .topLeading) {
        Group {
          if let uiImage = item.image {
            Image(uiImage: uiImage)
              .resizable()
              .scaledToFill()
              .clipShape(Circle())
          } else if item.highlighted {
            Circle()
              .fill(
                LinearGradient(
                  colors: [Color.blue.opacity(0.65), Color.indigo.opacity(0.9)],
                  startPoint: .topLeading,
                  endPoint: .bottomTrailing
                )
              )
              .overlay(
                Image(systemName: item.systemImage)
                  .font(.system(size: 24, weight: .semibold))
                  .foregroundColor(.white)
              )
          } else {
            Circle()
              .fill(Color.primary.opacity(0.11))
              .overlay(
                Image(systemName: item.systemImage)
                  .font(.system(size: 22, weight: .medium))
                  .foregroundColor(.primary)
              )
          }
        }
        .frame(width: 60, height: 60)

        if model.isEditing {
          Button {
            NativeHaptics.selection()
            withAnimation(.spring(response: 0.26, dampingFraction: 0.85)) {
              model.draftItems.removeAll { $0.id == item.id }
            }
          } label: {
            Circle()
              .fill(Color.primary.opacity(0.26))
              .frame(width: 24, height: 24)
              .overlay(
                Rectangle()
                  .fill(Color.white)
                  .frame(width: 10, height: 2.2)
                  .cornerRadius(1)
              )
          }
          .buttonStyle(.plain)
          .offset(x: -4, y: -4)
        }
      }

      Text(item.title)
        .font(.system(size: 12.5, weight: .medium))
        .foregroundColor(.primary)
        .multilineTextAlignment(.center)
        .lineLimit(2)
        .fixedSize(horizontal: false, vertical: true)
    }
    .contentShape(Rectangle())
    .onTapGesture {
      guard !model.isEditing else { return }
      NativeHaptics.impact(.light)
      model.emit("onItemTap", item.id)
    }
    .onLongPressGesture(minimumDuration: 0.45) {
      NativeHaptics.impact(.medium)
      withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
        model.draftItems = model.items
        model.isEditing = true
      }
    }
  }
}

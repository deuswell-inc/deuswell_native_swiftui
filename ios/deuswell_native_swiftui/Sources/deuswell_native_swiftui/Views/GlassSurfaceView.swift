import SwiftUI

// MARK: - Native Liquid Glass Surface (backing card for Flutter content)

final class DeusGlassSurfaceModel: NativeViewModel {
  @Published var cornerRadius: CGFloat = 18
  @Published var tint: Color?
  @Published var interactive: Bool = false

  override func apply(params: [String: Any]) {
    if let r = params["cornerRadius"] as? NSNumber {
      cornerRadius = CGFloat(r.doubleValue)
    }
    tint = NativeSerialization.color(from: params["tint"])
    if let i = params["interactive"] as? Bool {
      interactive = i
    }
  }
}

struct DeusGlassSurfaceSwiftUIView: View {
  @ObservedObject var model: DeusGlassSurfaceModel

  var body: some View {
    let shape = RoundedRectangle(cornerRadius: model.cornerRadius, style: .continuous)
    Color.clear
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .deusGlass(in: shape, tint: model.tint, interactive: model.interactive)
      .padding(2)
  }
}

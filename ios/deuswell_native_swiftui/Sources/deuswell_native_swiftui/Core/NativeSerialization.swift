import SwiftUI
import UIKit

enum NativeSerialization {
  static func uiColor(from value: Any?) -> UIColor? {
    guard let number = value as? NSNumber else { return nil }
    let argb = UInt32(truncatingIfNeeded: number.int64Value)
    let a = CGFloat((argb >> 24) & 0xFF) / 255.0
    let r = CGFloat((argb >> 16) & 0xFF) / 255.0
    let g = CGFloat((argb >> 8) & 0xFF) / 255.0
    let b = CGFloat(argb & 0xFF) / 255.0
    return UIColor(red: r, green: g, blue: b, alpha: a)
  }

  static func color(from value: Any?) -> Color? {
    guard let uiColor = uiColor(from: value) else { return nil }
    return Color(uiColor)
  }

  static func argbInt(from uiColor: UIColor) -> Int {
    var r: CGFloat = 0
    var g: CGFloat = 0
    var b: CGFloat = 0
    var a: CGFloat = 0
    uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
    let ai = Int(round(max(0, min(1, a)) * 255))
    let ri = Int(round(max(0, min(1, r)) * 255))
    let gi = Int(round(max(0, min(1, g)) * 255))
    let bi = Int(round(max(0, min(1, b)) * 255))
    return (ai << 24) | (ri << 16) | (gi << 8) | bi
  }

  static func date(fromTimestamp value: Any?) -> Date? {
    guard let number = value as? NSNumber else { return nil }
    return Date(timeIntervalSince1970: number.doubleValue / 1000.0)
  }

  static func timestamp(from date: Date) -> Int64 {
    return Int64(round(date.timeIntervalSince1970 * 1000.0))
  }

  private static let dayFormatter: DateFormatter = {
    let f = DateFormatter()
    f.calendar = Calendar(identifier: .gregorian)
    f.locale = Locale(identifier: "en_US_POSIX")
    f.timeZone = TimeZone.current
    f.dateFormat = "yyyy-MM-dd"
    return f
  }()

  static func dateComponents(fromDay value: String) -> DateComponents? {
    let parts = value.split(separator: "-")
    guard parts.count == 3,
          let year = Int(parts[0]),
          let month = Int(parts[1]),
          let day = Int(parts[2]) else { return nil }
    return DateComponents(calendar: Calendar(identifier: .gregorian), year: year, month: month, day: day)
  }

  static func dayString(from components: DateComponents) -> String? {
    guard let year = components.year, let month = components.month, let day = components.day else {
      return nil
    }
    return String(format: "%04d-%02d-%02d", year, month, day)
  }

  static func dayString(from date: Date) -> String {
    return dayFormatter.string(from: date)
  }

  static func menuItems(from value: Any?) -> [NativeMenuItemModel] {
    guard let rawList = value as? [[String: Any]] else { return [] }
    return rawList.compactMap { dict in
      guard let id = dict["id"] as? String,
            let title = dict["title"] as? String else { return nil }
      return NativeMenuItemModel(
        id: id,
        title: title,
        systemImage: dict["systemImage"] as? String,
        role: dict["role"] as? String ?? "defaultStyle",
        enabled: dict["enabled"] as? Bool ?? true,
        children: menuItems(from: dict["children"])
      )
    }
  }

  static func pickerOptions(from value: Any?) -> [NativePickerOptionModel] {
    guard let rawList = value as? [[String: Any]] else { return [] }
    return rawList.compactMap { dict in
      guard let id = dict["id"] as? String,
            let label = dict["label"] as? String else { return nil }
      return NativePickerOptionModel(
        id: id,
        label: label,
        systemImage: dict["systemImage"] as? String
      )
    }
  }

  static func listItems(from value: Any?) -> [NativeListItemModel] {
    guard let rawList = value as? [[String: Any]] else { return [] }
    return rawList.compactMap { dict in
      guard let id = dict["id"] as? String,
            let title = dict["title"] as? String else { return nil }
      return NativeListItemModel(
        id: id,
        title: title,
        subtitle: dict["subtitle"] as? String,
        trailingText: dict["trailingText"] as? String,
        systemImage: dict["systemImage"] as? String,
        showDisclosure: dict["showDisclosure"] as? Bool ?? true
      )
    }
  }

  static func tabItems(from value: Any?) -> [NativeTabItemModel] {
    guard let rawList = value as? [[String: Any]] else { return [] }
    return rawList.compactMap { dict in
      guard let id = dict["id"] as? String,
            let title = dict["title"] as? String,
            let systemImage = dict["systemImage"] as? String else { return nil }
      return NativeTabItemModel(
        id: id,
        title: title,
        systemImage: systemImage,
        badge: dict["badge"] as? String
      )
    }
  }

  static func barActions(from value: Any?) -> [NativeBarActionModel] {
    guard let rawList = value as? [[String: Any]] else { return [] }
    return rawList.compactMap { dict in
      guard let id = dict["id"] as? String else { return nil }
      return NativeBarActionModel(
        id: id,
        title: dict["title"] as? String,
        systemImage: dict["systemImage"] as? String,
        enabled: dict["enabled"] as? Bool ?? true
      )
    }
  }

  static func symbolGroupItems(from value: Any?) -> [NativeSymbolGroupItemModel] {
    guard let rawList = value as? [[String: Any]] else { return [] }
    return rawList.compactMap { dict in
      guard let id = dict["id"] as? String,
            let systemImage = dict["systemImage"] as? String else { return nil }
      return NativeSymbolGroupItemModel(
        id: id,
        systemImage: systemImage,
        label: dict["label"] as? String,
        role: dict["role"] as? String ?? "defaultStyle",
        selected: dict["selected"] as? Bool ?? false,
        enabled: dict["enabled"] as? Bool ?? true
      )
    }
  }

  static func userInterfaceStyle(from value: String?) -> UIUserInterfaceStyle {
    switch value {
    case "dark": return .dark
    case "light": return .light
    default: return .unspecified
    }
  }

  static func controlSize(from value: String?) -> ControlSize {
    switch value {
    case "mini": return .mini
    case "small": return .small
    case "large": return .large
    default: return .regular
    }
  }

  static func keyboardType(from value: String?) -> UIKeyboardType {
    switch value {
    case "emailAddress": return .emailAddress
    case "numberPad": return .numberPad
    case "decimalPad": return .decimalPad
    case "phonePad": return .phonePad
    case "url": return .URL
    default: return .default
    }
  }

  static func submitLabel(from value: String?) -> SubmitLabel {
    switch value {
    case "done": return .done
    case "go": return .go
    case "next": return .next
    case "search": return .search
    case "send": return .send
    default: return .return
    }
  }

  static func symbolRenderingMode(from value: String?) -> SymbolRenderingMode {
    switch value {
    case "hierarchical": return .hierarchical
    case "palette": return .palette
    case "multicolor": return .multicolor
    default: return .monochrome
    }
  }

  static func colorScheme(from value: String?) -> ColorScheme? {
    switch value {
    case "dark": return .dark
    case "light": return .light
    default: return nil
    }
  }
}

struct NativeMenuItemModel: Identifiable, Equatable {
  let id: String
  let title: String
  let systemImage: String?
  let role: String
  let enabled: Bool
  var children: [NativeMenuItemModel] = []
}

struct NativePickerOptionModel: Identifiable, Equatable {
  let id: String
  let label: String
  let systemImage: String?
}

struct NativeListItemModel: Identifiable, Equatable {
  let id: String
  let title: String
  let subtitle: String?
  let trailingText: String?
  let systemImage: String?
  let showDisclosure: Bool
}

struct NativeTabItemModel: Identifiable, Equatable {
  let id: String
  let title: String
  let systemImage: String
  let badge: String?
}

struct NativeBarActionModel: Identifiable, Equatable {
  let id: String
  let title: String?
  let systemImage: String?
  let enabled: Bool
}

struct NativeSymbolGroupItemModel: Identifiable, Equatable {
  let id: String
  let systemImage: String
  let label: String?
  let role: String
  let selected: Bool
  let enabled: Bool
}

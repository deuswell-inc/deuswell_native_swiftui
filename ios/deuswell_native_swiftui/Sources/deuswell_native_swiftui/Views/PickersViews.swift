import SwiftUI
import UIKit

// MARK: - SegmentedControl

final class NativeSegmentedControlModel: NativeViewModel {
  @Published var options: [NativePickerOptionModel] = []
  @Published var selectedId: String = ""
  @Published var enabled: Bool = true
  @Published var tint: Color?

  override func apply(params: [String: Any]) {
    options = NativeSerialization.pickerOptions(from: params["options"])
    if let v = params["selectedId"] as? String {
      selectedId = v
    } else if selectedId.isEmpty, let first = options.first {
      selectedId = first.id
    }
    if let v = params["enabled"] as? Bool { enabled = v }
    tint = NativeSerialization.color(from: params["tint"])
  }
}

struct NativeSegmentedControlSwiftUIView: View {
  @ObservedObject var model: NativeSegmentedControlModel

  var body: some View {
    let binding = Binding<String>(
      get: { model.selectedId },
      set: { newId in
        if model.selectedId != newId {
          model.selectedId = newId
          NativeHaptics.selection()
          model.emit("onChanged", newId)
        }
      }
    )
    Picker("", selection: binding) {
      ForEach(model.options) { option in
        if let symbol = option.systemImage, !symbol.isEmpty {
          Label(option.label, systemImage: symbol).tag(option.id)
        } else {
          Text(option.label).tag(option.id)
        }
      }
    }
    .pickerStyle(.segmented)
    .labelsHidden()
    .disabled(!model.enabled)
    .tint(model.tint)
    .padding(.horizontal, 4)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

// MARK: - Picker

final class NativePickerModel: NativeViewModel {
  @Published var options: [NativePickerOptionModel] = []
  @Published var selectedId: String = ""
  @Published var label: String = ""
  @Published var style: String = "menu"
  @Published var enabled: Bool = true
  @Published var tint: Color?

  override func apply(params: [String: Any]) {
    options = NativeSerialization.pickerOptions(from: params["options"])
    if let v = params["selectedId"] as? String {
      selectedId = v
    } else if selectedId.isEmpty, let first = options.first {
      selectedId = first.id
    }
    if let v = params["label"] as? String { label = v }
    if let v = params["style"] as? String { style = v }
    if let v = params["enabled"] as? Bool { enabled = v }
    tint = NativeSerialization.color(from: params["tint"])
  }
}

struct NativePickerSwiftUIView: View {
  @ObservedObject var model: NativePickerModel

  var body: some View {
    let binding = Binding<String>(
      get: { model.selectedId },
      set: { newId in
        if model.selectedId != newId {
          model.selectedId = newId
          model.emit("onChanged", newId)
        }
      }
    )
    pickerBody(selection: binding)
      .disabled(!model.enabled)
      .tint(model.tint)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  @ViewBuilder
  private func pickerBody(selection: Binding<String>) -> some View {
    let content = Picker(model.label, selection: selection) {
      ForEach(model.options) { option in
        if let symbol = option.systemImage, !symbol.isEmpty {
          Label(option.label, systemImage: symbol).tag(option.id)
        } else {
          Text(option.label).tag(option.id)
        }
      }
    }
    switch model.style {
    case "wheel":
      content.pickerStyle(.wheel)
    case "inline":
      content.pickerStyle(.inline)
    case "segmented":
      content.pickerStyle(.segmented)
    default:
      content.pickerStyle(.menu)
    }
  }
}

// MARK: - DatePicker

final class NativeDatePickerModel: NativeViewModel {
  @Published var selectedDate: Date = Date()
  @Published var minDate: Date?
  @Published var maxDate: Date?
  @Published var label: String = ""
  @Published var mode: String = "date"
  @Published var style: String = "compact"
  @Published var enabled: Bool = true
  @Published var tint: Color?

  override func apply(params: [String: Any]) {
    if let d = NativeSerialization.date(fromTimestamp: params["selectedDate"]) {
      selectedDate = d
    }
    minDate = NativeSerialization.date(fromTimestamp: params["minDate"])
    maxDate = NativeSerialization.date(fromTimestamp: params["maxDate"])
    if let v = params["label"] as? String { label = v }
    if let v = params["mode"] as? String { mode = v }
    if let v = params["style"] as? String { style = v }
    if let v = params["enabled"] as? Bool { enabled = v }
    tint = NativeSerialization.color(from: params["tint"])
  }
}

struct NativeDatePickerSwiftUIView: View {
  @ObservedObject var model: NativeDatePickerModel

  private var displayedComponents: DatePicker.Components {
    switch model.mode {
    case "time": return [.hourAndMinute]
    case "dateAndTime": return [.date, .hourAndMinute]
    default: return [.date]
    }
  }

  var body: some View {
    let binding = Binding<Date>(
      get: { model.selectedDate },
      set: { newDate in
        if abs(model.selectedDate.timeIntervalSince(newDate)) > 0.5 {
          model.selectedDate = newDate
          model.emit("onChanged", NativeSerialization.timestamp(from: newDate))
        }
      }
    )
    styledPicker(binding: binding)
      .disabled(!model.enabled)
      .tint(model.tint)
      .padding(.horizontal, 4)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  @ViewBuilder
  private func basePicker(binding: Binding<Date>) -> some View {
    if let minDate = model.minDate, let maxDate = model.maxDate {
      DatePicker(model.label, selection: binding, in: minDate...maxDate, displayedComponents: displayedComponents)
    } else if let minDate = model.minDate {
      DatePicker(model.label, selection: binding, in: minDate..., displayedComponents: displayedComponents)
    } else if let maxDate = model.maxDate {
      DatePicker(model.label, selection: binding, in: ...maxDate, displayedComponents: displayedComponents)
    } else {
      DatePicker(model.label, selection: binding, displayedComponents: displayedComponents)
    }
  }

  @ViewBuilder
  private func styledPicker(binding: Binding<Date>) -> some View {
    switch model.style {
    case "wheel":
      basePicker(binding: binding).datePickerStyle(.wheel)
    case "graphical":
      basePicker(binding: binding).datePickerStyle(.graphical)
    default:
      basePicker(binding: binding).datePickerStyle(.compact)
    }
  }
}

// MARK: - MultiDatePicker (iOS 16+)

final class NativeMultiDatePickerModel: NativeViewModel {
  @Published var selectedDates: Set<DateComponents> = []
  @Published var label: String = "Select dates"
  @Published var enabled: Bool = true
  @Published var tint: Color?

  override func apply(params: [String: Any]) {
    if let rawDates = params["selectedDates"] as? [String] {
      let parsed = rawDates.compactMap { NativeSerialization.dateComponents(fromDay: $0) }
      selectedDates = Set(parsed)
    }
    if let v = params["label"] as? String { label = v }
    if let v = params["enabled"] as? Bool { enabled = v }
    tint = NativeSerialization.color(from: params["tint"])
  }
}

struct NativeMultiDatePickerSwiftUIView: View {
  @ObservedObject var model: NativeMultiDatePickerModel

  var body: some View {
    if #available(iOS 16.0, *) {
      let binding = Binding<Set<DateComponents>>(
        get: { model.selectedDates },
        set: { newSet in
          if model.selectedDates != newSet {
            model.selectedDates = newSet
            let encoded = newSet.compactMap { NativeSerialization.dayString(from: $0) }.sorted()
            model.emit("onChanged", encoded)
          }
        }
      )
      MultiDatePicker(model.label, selection: binding)
        .disabled(!model.enabled)
        .tint(model.tint)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    } else {
      Text("MultiDatePicker requires iOS 16+")
        .font(.footnote)
        .foregroundColor(.secondary)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
  }
}

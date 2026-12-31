import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settings: IslandSettings
    @EnvironmentObject var model: IslandModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Island") {
                    slider("Width", value: $settings.pillWidth, range: 170...300, unit: "")
                    slider("Height", value: $settings.pillHeight, range: 32...48, unit: "")
                    slider("From top", value: $settings.pillTop, range: 0...12, unit: "")
                    Picker("Pill style", selection: Binding(get: { settings.pillStyle }, set: { settings.pillStyle = $0 })) {
                        ForEach(PillStyle.allCases) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Notification box") {
                    Toggle("Clear glass", isOn: $settings.boxGlassClear)
                    Button("Show a sample notification") { dismiss(); model.showNotification() }
                }

                Section {
                    slider("Width", value: $settings.boxWidth, range: 200...500, unit: "")
                    slider("Height", value: $settings.boxHeight, range: 90...240, unit: "")
                    slider("Corners", value: $settings.boxCorners, range: 0...60, unit: "")
                    slider("From camera", value: $settings.boxFromCamera, range: 0...200, unit: "")
                    slider("From top", value: $settings.boxFromTop, range: 0...120, unit: "")
                } header: {
                    Text("Popup box (landscape)")
                } footer: {
                    Text("Same units as the Android Top Island. iPhone doesn't let apps see which games are open, so there's no games list here.")
                }

                Section("Animation") {
                    slider("Speed", value: $settings.speed, range: 0...1, unit: "%", percent: true)
                    slider("Bounce", value: $settings.bounce, range: 0...1, unit: "%", percent: true)
                    slider("3D swing", value: $settings.swing, range: 0...90, unit: "°")
                }

                Section {
                    Button("Reset to the sample values", role: .destructive) { settings.resetAll() }
                }
            }
            .navigationTitle("Top Island")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .tint(.orange)
    }

    private func slider(_ title: String, value: Binding<Double>, range: ClosedRange<Double>,
                        unit: String, percent: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                Spacer()
                Text(percent ? "\(Int(value.wrappedValue * 100))%" : "\(Int(value.wrappedValue))\(unit)")
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Slider(value: value, in: range)
                .accessibilityLabel(title)
        }
    }
}

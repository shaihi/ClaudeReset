import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SchedulerViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Settings")
                    .font(.headline)
                Spacer()
                Button("Done") {
                    viewModel.showingSettings = false
                }
                .keyboardShortcut(.defaultAction)
            }

            Divider()

            VStack(alignment: .leading, spacing: 12) {
                Text("Schedule")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                HStack {
                    Text("Run command daily at:")
                    Spacer()
                    Picker("", selection: $viewModel.scheduledHour) {
                        ForEach(0..<24, id: \.self) { hour in
                            Text(formatHour(hour)).tag(hour)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 100)
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 12) {
                Text("Startup")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Toggle("Launch at login", isOn: $viewModel.launchAtLogin)
                    .toggleStyle(.checkbox)

                Text("The app will start automatically when you log in to your Mac.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding()
        .frame(width: 300, height: 250)
    }

    private func formatHour(_ hour: Int) -> String {
        let hour12 = hour % 12 == 0 ? 12 : hour % 12
        let ampm = hour < 12 ? "AM" : "PM"
        return String(format: "%d:00 %@", hour12, ampm)
    }
}

#Preview {
    SettingsView(viewModel: SchedulerViewModel())
}

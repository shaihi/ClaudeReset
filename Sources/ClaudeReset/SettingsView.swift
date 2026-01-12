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
                .buttonStyle(.borderless)
            }

            Divider()

            VStack(alignment: .leading, spacing: 12) {
                Text("Base Time")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                HStack {
                    Text("Start running from:")
                    Spacer()
                    DatePicker(
                        "",
                        selection: $viewModel.baseTime,
                        displayedComponents: .hourAndMinute
                    )
                    .labelsHidden()
                    .datePickerStyle(.field)
                }

                Text("Command will run every 5 hours from this time.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Divider()

            VStack(alignment: .leading, spacing: 12) {
                Text("Time Windows")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Text("Select which time windows to run:")
                    .font(.caption)
                    .foregroundColor(.secondary)

                ForEach(viewModel.timeWindows) { window in
                    Toggle(isOn: Binding(
                        get: { viewModel.enabledWindows.contains(window.id) },
                        set: { _ in viewModel.toggleWindow(window.id) }
                    )) {
                        Text(window.formattedTime)
                            .font(.system(.body, design: .monospaced))
                    }
                    .toggleStyle(.checkbox)
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 12) {
                Text("Startup")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Toggle("Launch at login", isOn: $viewModel.launchAtLogin)
                    .toggleStyle(.checkbox)
            }

            Spacer()
        }
        .padding()
        .frame(width: 300, height: 380)
    }
}

#Preview {
    SettingsView(viewModel: SchedulerViewModel())
}

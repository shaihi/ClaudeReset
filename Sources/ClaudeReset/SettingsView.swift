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
                    DatePicker(
                        "",
                        selection: $viewModel.scheduledTime,
                        displayedComponents: .hourAndMinute
                    )
                    .labelsHidden()
                    .datePickerStyle(.field)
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
        .frame(width: 300, height: 220)
    }
}

#Preview {
    SettingsView(viewModel: SchedulerViewModel())
}

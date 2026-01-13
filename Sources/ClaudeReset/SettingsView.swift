import SwiftUI

struct CheckboxView: View {
    let label: String
    let isChecked: Bool
    let action: () -> Void

    var body: some View {
        HStack {
            Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                .foregroundColor(isChecked ? .accentColor : .secondary)
            Text(label)
                .font(.system(.body, design: .monospaced))
            Spacer()
        }
        .contentShape(Rectangle())
        .highPriorityGesture(
            TapGesture()
                .onEnded { _ in
                    action()
                }
        )
    }
}

struct SettingsView: View {
    @ObservedObject var viewModel: SchedulerViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header with back button
            HStack {
                Image(systemName: "chevron.left")
                    .foregroundColor(.accentColor)
                    .highPriorityGesture(
                        TapGesture()
                            .onEnded { _ in
                                viewModel.showingSettings = false
                            }
                    )
                Text("Settings")
                    .font(.headline)
                Spacer()
            }
            .padding(.bottom, 12)

            Divider()

            // Scrollable content
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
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

                        Text("Command will run every 5 hours from this time (same day only).")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 12)

                    Divider()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Time Windows")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        Text("Select which time windows to run:")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        ForEach(viewModel.timeWindows) { window in
                            CheckboxView(
                                label: window.formattedTime,
                                isChecked: viewModel.isWindowEnabled(window.id),
                                action: { viewModel.toggleWindow(window.id) }
                            )
                        }
                    }

                    Divider()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Startup")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        CheckboxView(
                            label: "Launch at login",
                            isChecked: viewModel.launchAtLogin,
                            action: { viewModel.launchAtLogin.toggle() }
                        )
                    }
                }
            }
        }
        .padding()
        .frame(width: 300, height: 350)
    }
}

#Preview {
    SettingsView(viewModel: SchedulerViewModel())
}

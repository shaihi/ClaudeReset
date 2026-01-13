import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: SchedulerViewModel
    @State private var showingOutput = false

    var body: some View {
        VStack(spacing: 12) {
            Text("Scheduled Command")
                .font(.headline)

            Divider()

            if viewModel.isEditing {
                editingView
            } else {
                displayView
            }

            Divider()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
        }
        .padding()
        .frame(minWidth: 300)
        .sheet(isPresented: $showingOutput) {
            outputSheet
        }
        .sheet(isPresented: $viewModel.showingSettings) {
            SettingsView(viewModel: viewModel)
        }
    }

    private var displayView: some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: "clock")
                    .foregroundColor(.secondary)
                Text("Next run:")
                    .foregroundColor(.secondary)
                Spacer()
            }

            Text(viewModel.formattedNextRunTime)
                .font(.system(.body, design: .monospaced))
                .frame(maxWidth: .infinity, alignment: .leading)

            if !viewModel.command.isEmpty {
                HStack {
                    Image(systemName: "terminal")
                        .foregroundColor(.secondary)
                    Text("Command:")
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(.top, 4)

                Text(viewModel.command)
                    .font(.system(.caption, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(2)
            } else {
                Text("No command set")
                    .foregroundColor(.secondary)
                    .italic()
            }

            if let result = viewModel.lastResult {
                lastRunResultView(result: result)
            }

            HStack {
                Button("Edit") {
                    viewModel.isEditing = true
                }
                .buttonStyle(.bordered)

                Spacer()

                Button {
                    viewModel.showingSettings = true
                } label: {
                    Image(systemName: "gear")
                }
                .buttonStyle(.bordered)
            }
            .padding(.top, 8)
        }
    }

    private func lastRunResultView(result: ExecutionResult) -> some View {
        VStack(spacing: 6) {
            HStack {
                if result.succeeded {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("Success")
                        .foregroundColor(.green)
                        .fontWeight(.medium)
                } else {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                    Text("Failed (exit code: \(result.exitCode))")
                        .foregroundColor(.red)
                        .fontWeight(.medium)
                }
                Spacer()
            }
            .padding(.top, 8)

            HStack {
                Text("Last run: \(formatDate(result.date))")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()

                Button("View Output") {
                    showingOutput = true
                }
                .font(.caption)
                .buttonStyle(.borderless)
            }
        }
    }

    private var outputSheet: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Command Output")
                    .font(.headline)
                Spacer()
                Button("Close") {
                    showingOutput = false
                }
            }

            if let result = viewModel.lastResult {
                HStack {
                    if result.succeeded {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Exit code: 0 (Success)")
                    } else {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.red)
                        Text("Exit code: \(result.exitCode) (Failed)")
                    }
                    Spacer()
                }
                .font(.subheadline)

                Text("Run at: \(formatDate(result.date))")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Divider()

                if !result.output.isEmpty {
                    Text("Standard Output:")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    ScrollView {
                        Text(result.output)
                            .font(.system(.caption, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                    }
                    .frame(maxHeight: 150)
                    .background(Color(nsColor: .textBackgroundColor))
                    .cornerRadius(4)
                }

                if !result.errorOutput.isEmpty {
                    Text("Standard Error:")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.red)

                    ScrollView {
                        Text(result.errorOutput)
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                    }
                    .frame(maxHeight: 150)
                    .background(Color(nsColor: .textBackgroundColor))
                    .cornerRadius(4)
                }

                if result.output.isEmpty && result.errorOutput.isEmpty {
                    Text("No output produced")
                        .foregroundColor(.secondary)
                        .italic()
                }
            }

            Spacer()
        }
        .padding()
        .frame(minWidth: 400, minHeight: 300)
    }

    private var editingView: some View {
        VStack(spacing: 10) {
            Text("Enter terminal command (runs every 5 hours from \(viewModel.formattedBaseTime)):")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            TextField("e.g., echo 'Hello World'", text: $viewModel.command, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .font(.system(.body, design: .monospaced))
                .lineLimit(3...5)

            HStack {
                Button("Cancel") {
                    viewModel.isEditing = false
                }
                .buttonStyle(.bordered)

                Spacer()

                Button("Test") {
                    viewModel.testCommand()
                }
                .buttonStyle(.bordered)

                Button("Save") {
                    viewModel.isEditing = false
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.top, 4)
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    ContentView(viewModel: SchedulerViewModel())
}

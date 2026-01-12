import Foundation
import SwiftUI
import ServiceManagement

struct ExecutionResult: Codable {
    let date: Date
    let exitCode: Int32
    let output: String
    let errorOutput: String

    var succeeded: Bool {
        exitCode == 0
    }
}

@MainActor
final class SchedulerViewModel: ObservableObject {
    @Published var command: String {
        didSet {
            UserDefaults.standard.set(command, forKey: "scheduledCommand")
        }
    }
    @Published var isEditing: Bool = false
    @Published var showingSettings: Bool = false
    @Published var lastResult: ExecutionResult?

    @Published var scheduledHour: Int {
        didSet {
            UserDefaults.standard.set(scheduledHour, forKey: "scheduledHour")
            startScheduler()
        }
    }

    @Published var launchAtLogin: Bool {
        didSet {
            setLaunchAtLogin(launchAtLogin)
        }
    }

    private var schedulerTask: Task<Void, Never>?
    let scheduledMinute: Int = 0

    init() {
        let savedHour = UserDefaults.standard.object(forKey: "scheduledHour") as? Int
        self.scheduledHour = savedHour ?? 7

        self.command = UserDefaults.standard.string(forKey: "scheduledCommand") ?? ""
        self.lastResult = Self.loadLastResult()
        self.launchAtLogin = SMAppService.mainApp.status == .enabled

        startScheduler()
    }

    deinit {
        schedulerTask?.cancel()
    }

    private static func loadLastResult() -> ExecutionResult? {
        guard let data = UserDefaults.standard.data(forKey: "lastResult") else {
            return nil
        }
        return try? JSONDecoder().decode(ExecutionResult.self, from: data)
    }

    private func saveLastResult(_ result: ExecutionResult) {
        if let data = try? JSONEncoder().encode(result) {
            UserDefaults.standard.set(data, forKey: "lastResult")
        }
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print("Failed to update login item: \(error)")
        }
    }

    var nextRunTime: Date {
        let calendar = Calendar.current
        let now = Date()

        var components = calendar.dateComponents([.year, .month, .day], from: now)
        components.hour = scheduledHour
        components.minute = scheduledMinute
        components.second = 0

        guard let todayScheduledTime = calendar.date(from: components) else {
            return now
        }

        if todayScheduledTime > now {
            return todayScheduledTime
        } else {
            return calendar.date(byAdding: .day, value: 1, to: todayScheduledTime) ?? now
        }
    }

    var formattedNextRunTime: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: nextRunTime)
    }

    var formattedScheduledTime: String {
        let hour12 = scheduledHour % 12 == 0 ? 12 : scheduledHour % 12
        let ampm = scheduledHour < 12 ? "AM" : "PM"
        return "\(hour12):00 \(ampm)"
    }

    func startScheduler() {
        schedulerTask?.cancel()

        schedulerTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self = self else { return }

                let now = Date()
                let next = self.nextRunTime
                let interval = next.timeIntervalSince(now)

                if interval > 0 {
                    try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
                }

                if !Task.isCancelled {
                    await self.executeCommand()
                    // Sleep a bit to avoid multiple executions
                    try? await Task.sleep(nanoseconds: 60_000_000_000) // 1 minute
                }
            }
        }
    }

    func executeCommand() async {
        guard !command.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/zsh")
        process.arguments = ["-l", "-c", command]

        let outputPipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = errorPipe

        do {
            try process.run()
            process.waitUntilExit()

            let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
            let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()

            let output = String(data: outputData, encoding: .utf8) ?? ""
            let errorOutput = String(data: errorData, encoding: .utf8) ?? ""

            let result = ExecutionResult(
                date: Date(),
                exitCode: process.terminationStatus,
                output: output,
                errorOutput: errorOutput
            )

            lastResult = result
            saveLastResult(result)
        } catch {
            let result = ExecutionResult(
                date: Date(),
                exitCode: -1,
                output: "",
                errorOutput: "Failed to start process: \(error.localizedDescription)"
            )
            lastResult = result
            saveLastResult(result)
        }
    }

    func testCommand() {
        Task {
            await executeCommand()
        }
    }
}

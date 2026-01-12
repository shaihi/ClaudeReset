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

struct TimeWindow: Identifiable {
    let id: Int
    let hour: Int  // Hour in 24-hour format (0-23)
    let minute: Int
    var isEnabled: Bool

    var formattedTime: String {
        let hour12 = hour % 12 == 0 ? 12 : hour % 12
        let ampm = hour < 12 ? "AM" : "PM"
        return String(format: "%d:%02d %@", hour12, minute, ampm)
    }
}

@MainActor
final class SchedulerViewModel: ObservableObject {
    static let intervalHours = 5

    @Published var command: String {
        didSet {
            UserDefaults.standard.set(command, forKey: "scheduledCommand")
        }
    }
    @Published var isEditing: Bool = false
    @Published var showingSettings: Bool = false
    @Published var lastResult: ExecutionResult?

    @Published var baseTime: Date {
        didSet {
            saveBaseTime()
            recalculateTimeWindows()
            startScheduler()
        }
    }

    @Published var enabledWindows: Set<Int> {
        didSet {
            saveEnabledWindows()
            startScheduler()
        }
    }

    @Published var launchAtLogin: Bool {
        didSet {
            setLaunchAtLogin(launchAtLogin)
        }
    }

    private var schedulerTask: Task<Void, Never>?

    init() {
        self.baseTime = Self.loadBaseTime()
        self.enabledWindows = Self.loadEnabledWindows()
        self.command = UserDefaults.standard.string(forKey: "scheduledCommand") ?? ""
        self.lastResult = Self.loadLastResult()
        self.launchAtLogin = SMAppService.mainApp.status == .enabled

        startScheduler()
    }

    deinit {
        schedulerTask?.cancel()
    }

    // MARK: - Time Windows

    var baseHour: Int {
        Calendar.current.component(.hour, from: baseTime)
    }

    var baseMinute: Int {
        Calendar.current.component(.minute, from: baseTime)
    }

    /// Returns time windows that fall within the same day (00:00-23:59)
    var timeWindows: [TimeWindow] {
        var windows: [TimeWindow] = []
        var windowIndex = 0

        for i in 0..<5 {  // Check up to 5 potential windows
            let hoursFromBase = i * Self.intervalHours
            let windowHour = baseHour + hoursFromBase

            // Only include if within the same day (hour < 24)
            if windowHour < 24 {
                windows.append(TimeWindow(
                    id: windowIndex,
                    hour: windowHour,
                    minute: baseMinute,
                    isEnabled: enabledWindows.contains(windowIndex)
                ))
                windowIndex += 1
            }
        }

        return windows
    }

    /// Number of valid windows for the current base time
    var windowCount: Int {
        timeWindows.count
    }

    func toggleWindow(_ index: Int) {
        if enabledWindows.contains(index) {
            // Don't allow disabling all windows
            let enabledInCurrentWindows = enabledWindows.filter { $0 < windowCount }
            if enabledInCurrentWindows.count > 1 {
                enabledWindows.remove(index)
            }
        } else {
            enabledWindows.insert(index)
        }
    }

    func isWindowEnabled(_ index: Int) -> Bool {
        enabledWindows.contains(index)
    }

    private func recalculateTimeWindows() {
        // Clean up enabled windows that are no longer valid
        let validIndices = Set(0..<windowCount)
        enabledWindows = enabledWindows.intersection(validIndices)

        // Ensure at least one window is enabled
        if enabledWindows.isEmpty && windowCount > 0 {
            enabledWindows.insert(0)
        }

        objectWillChange.send()
    }

    // MARK: - Persistence

    private static func loadBaseTime() -> Date {
        let calendar = Calendar.current
        let savedHour = UserDefaults.standard.object(forKey: "scheduledHour") as? Int ?? 7
        let savedMinute = UserDefaults.standard.object(forKey: "scheduledMinute") as? Int ?? 0

        var components = calendar.dateComponents([.year, .month, .day], from: Date())
        components.hour = savedHour
        components.minute = savedMinute
        components.second = 0

        return calendar.date(from: components) ?? Date()
    }

    private func saveBaseTime() {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: baseTime)
        UserDefaults.standard.set(components.hour ?? 7, forKey: "scheduledHour")
        UserDefaults.standard.set(components.minute ?? 0, forKey: "scheduledMinute")
    }

    private static func loadEnabledWindows() -> Set<Int> {
        if let saved = UserDefaults.standard.array(forKey: "enabledWindows") as? [Int] {
            return Set(saved)
        }
        // Default: all windows enabled (indices 0-4)
        return Set(0..<5)
    }

    private func saveEnabledWindows() {
        UserDefaults.standard.set(Array(enabledWindows), forKey: "enabledWindows")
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

    // MARK: - Scheduling

    var nextRunTime: Date? {
        let calendar = Calendar.current
        let now = Date()

        // Generate all possible run times for today and tomorrow
        var allRunTimes: [Date] = []

        for dayOffset in 0...1 {
            guard let dayStart = calendar.date(byAdding: .day, value: dayOffset, to: calendar.startOfDay(for: now)) else {
                continue
            }

            for window in timeWindows {
                if enabledWindows.contains(window.id) {
                    var components = calendar.dateComponents([.year, .month, .day], from: dayStart)
                    components.hour = window.hour
                    components.minute = window.minute
                    components.second = 0

                    if let runTime = calendar.date(from: components), runTime > now {
                        allRunTimes.append(runTime)
                    }
                }
            }
        }

        return allRunTimes.min()
    }

    var formattedNextRunTime: String {
        guard let next = nextRunTime else {
            return "No windows enabled"
        }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: next)
    }

    var formattedBaseTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: baseTime)
    }

    func startScheduler() {
        schedulerTask?.cancel()

        schedulerTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self = self else { return }

                guard let next = self.nextRunTime else {
                    // No enabled windows, check again in a minute
                    try? await Task.sleep(nanoseconds: 60_000_000_000)
                    continue
                }

                let now = Date()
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

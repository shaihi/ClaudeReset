# ClaudeReset - Project Memory

## Project Overview
macOS menu bar app that schedules and runs terminal commands every 5 hours from a user-defined base time, with toggleable time windows.

## Architecture Decisions

### UI Framework
- **SwiftUI** with **AppKit NSStatusItem** for menu bar integration
- **MVVM pattern**: `SchedulerViewModel` manages state and logic
- `NSPopover` with `NSHostingController` for SwiftUI content
- `AppDelegate` owns the viewModel and passes it to ContentView
- Right-click context menu via NSMenu (Launch at Login, Quit)
- `.highPriorityGesture(TapGesture())` on interactive elements to prevent popover dismissal

### Menu Bar Icon
- Custom icon: `MenuBarIcon.png` (18x18)
- Loaded from bundle Resources using `NSImage(contentsOfFile:)`
- Uses `.renderingMode(.template)` for proper light/dark mode adaptation
- Falls back to `clock.fill` SF Symbol if custom icon fails to load

### App Icon
- Custom icon in `Resources/Assets.xcassets/AppIcon.appiconset/`
- All sizes generated from user-provided 1024x1024 and 256x256 PNGs
- Converted to `.icns` using `iconutil` during build

### Shell Execution
- Uses `/bin/zsh -l -c "command"` (login shell)
- The `-l` flag is required to source user's `.zprofile`/`.zshrc` for proper PATH (including `/opt/homebrew/bin`)

### Scheduling
- **5-hour intervals** from user-defined base time (same day only)
- Time windows limited to hours 0-23 (no next-day wraparound)
- Example: base time 6:00 AM → runs at 6am, 11am, 4pm, 9pm (4 windows)
- Example: base time 8:00 PM → runs at 8pm only (1 window)
- Each window can be toggled on/off via checkboxes
- At least one window must remain enabled
- Default: all windows enabled
- `TimeWindow` struct holds id, hour, minute, and enabled status
- Scheduler finds next enabled window across today/tomorrow

### Launch at Login
- Uses `SMAppService.mainApp` (ServiceManagement framework)
- Toggle in Settings view
- Registers/unregisters app as Login Item

### Persistence
- `UserDefaults` for:
  - `scheduledCommand` - the terminal command string
  - `scheduledHour` - base hour (0-23)
  - `scheduledMinute` - base minute (0-59)
  - `enabledWindows` - array of enabled window indices [0-4]
  - `lastResult` - JSON-encoded `ExecutionResult` (date, exitCode, output, errorOutput)

### Execution Results
- Captures: exit code, stdout, stderr, execution timestamp
- `succeeded` = exit code 0
- UI shows green checkmark (success) or red X (failure)
- "View Output" sheet displays full stdout/stderr

## Build & Distribution

### Standalone App Bundle
- `build-app.sh` creates `ClaudeReset.app`
- Uses `swift build -c release`
- Creates proper `.app` bundle structure with `Info.plist`
- Converts iconset to `.icns` using `iconutil`
- Copies menu bar icon PNG to Resources folder
- Ad-hoc code signing for local use

### Info.plist Key Settings
- `LSUIElement: true` - runs as menu bar app (no dock icon)
- `CFBundleIdentifier: com.shaihi.claudereset`
- `CFBundleIconFile: AppIcon`
- `LSMinimumSystemVersion: 13.0`

## Constraints
- Local-only execution (no network)
- No telemetry/analytics
- macOS 13+ required
- App must be running for scheduled execution

## File Structure
```
Sources/ClaudeReset/
  - ClaudeResetApp.swift      # App entry point, AppDelegate with NSStatusItem, right-click menu
  - ContentView.swift         # Main UI (display/edit modes, output sheet)
  - SettingsView.swift        # Settings UI (base time, window toggles, login, back button)
  - SchedulerViewModel.swift  # State, 5-hour scheduling, command execution

Tests/ClaudeResetTests/
  - ClaudeResetTests.swift    # 6 tests for command execution

Resources/
  - Info.plist                # App bundle configuration
  - Assets.xcassets/
    - Contents.json
    - AppIcon.appiconset/     # App icon (all sizes + Contents.json)
    - MenuBarIcon.imageset/   # Menu bar icon (18x18 + Contents.json)

build-app.sh                  # Builds standalone .app bundle
```

## Tests
6 passing tests covering:
- Successful command execution (exit 0, output capture)
- Failed command execution (non-zero exit)
- Command not found (exit 127)
- Stderr capture
- PATH availability (login shell)
- Environment variables (HOME set)

## UI Features
- **Main View**: Shows next run time, current command, last result status
- **Edit View**: Text field for command, Test/Save/Cancel buttons
- **Settings View**:
  - Back button (chevron.left) in header
  - DatePicker for base time
  - Checkboxes for time windows (same-day only, shows calculated times)
  - Launch at login toggle
  - ScrollView for content overflow
- **Output Sheet**: Full stdout/stderr with exit code, scrollable and selectable
- **Right-Click Menu**: Launch at Login toggle, Quit option

## Important Notes
- Changing bundle identifier resets Login Item registration
- App must be restarted after rebuild to pick up changes
- Login shell (`-l` flag) is essential for PATH to include Homebrew
- Menu bar icon must be loaded from bundle (not asset catalog) due to SPM limitations
- Use `.highPriorityGesture(TapGesture())` on interactive elements to prevent popover dismissal
- At least one time window must remain enabled (UI prevents disabling all)
- NSStatusItem used instead of MenuBarExtra for right-click menu support
- AppDelegate is `@MainActor` to properly access SchedulerViewModel

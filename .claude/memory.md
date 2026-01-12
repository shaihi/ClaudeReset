# ClaudeReset - Project Memory

## Project Overview
macOS menu bar app that schedules and runs terminal commands every 5 hours from a user-defined base time, with toggleable time windows.

## Architecture Decisions

### UI Framework
- **SwiftUI** with `MenuBarExtra` for menu bar integration
- **MVVM pattern**: `SchedulerViewModel` manages state and logic
- `.menuBarExtraStyle(.window)` for popover-style UI
- `.buttonStyle(.borderless)` on buttons to prevent popover dismissal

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
- **5-hour intervals** from user-defined base time
- 5 time windows generated (0, 5, 10, 15, 20 hours from base)
- Example: base time 6:00 AM → runs at 6am, 11am, 4pm, 9pm, 2am
- Each window can be toggled on/off via checkboxes
- At least one window must remain enabled
- Default: all windows enabled
- `TimeWindow` struct holds id, date, and enabled status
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
  - ClaudeResetApp.swift      # App entry point, loads menu bar icon from bundle
  - ContentView.swift         # Main UI (display/edit modes, output sheet)
  - SettingsView.swift        # Settings UI (base time, window toggles, login)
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
  - DatePicker for base time
  - 5 checkboxes for time windows (shows calculated times)
  - Launch at login toggle
- **Output Sheet**: Full stdout/stderr with exit code, scrollable and selectable

## Important Notes
- Changing bundle identifier resets Login Item registration
- App must be restarted after rebuild to pick up changes
- Login shell (`-l` flag) is essential for PATH to include Homebrew
- Menu bar icon must be loaded from bundle (not asset catalog) due to SPM limitations
- Use `.buttonStyle(.borderless)` to prevent MenuBarExtra popover from dismissing on button clicks
- At least one time window must remain enabled (UI prevents disabling all)

## Pending UI Fixes (2026-01-12)

### 1. Settings Screen Overflow
- **Problem:** Settings content spills outside the visible popover layout
- **Fix:** Add explicit frame constraints to SettingsView and make content scrollable if needed
- **File:** `Sources/ClaudeReset/SettingsView.swift`

### 2. Missing Back Button in Settings
- **Problem:** No visible back button to return from Settings to main view
- **Fix:** Add a `chevron.left` SF Symbol button on the left side of the Settings header
- **File:** `Sources/ClaudeReset/SettingsView.swift`

### 3. Checkbox Clicks Close Popover
- **Problem:** Clicking time window checkboxes dismisses the MenuBarExtra popover
- **Fix:** Custom `CheckboxView` exists but may not be working; ensure `.onTapGesture` is used on non-interactive container views, possibly with `.highPriorityGesture()`
- **File:** `Sources/ClaudeReset/SettingsView.swift`

### 4. Add Right-Click Context Menu
- **Problem:** No context menu when right-clicking the menu bar icon
- **Fix:** Add a second `MenuBarExtra` with `.menuBarExtraStyle(.menu)` providing:
  - "Launch at Login" toggle
  - "Quit" option
- **File:** `Sources/ClaudeReset/ClaudeResetApp.swift`

### Implementation Order
1. Fix checkbox dismissal (most critical UX issue)
2. Add right-click context menu (new functionality)
3. Fix settings overflow (layout)
4. Add back button (minor UX)

## Recent Changes (Uncommitted)
- `TimeWindow` struct now uses `hour`/`minute` instead of `Date`
- Time windows limited to same day only (hour < 24)
- Added custom `CheckboxView` component to replace system Toggle
- Changed "Done" button to Text with onTapGesture

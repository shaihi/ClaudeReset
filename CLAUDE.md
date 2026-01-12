# CLAUDE.md — macOS Menu Bar App Lore

## Project Overview
This is a **macOS menu bar application** (status bar / task bar style, similar to ChatGPT for Mac).

- Runs **entirely locally** on the user’s Mac
- No backend servers
- No cloud dependencies
- No network calls unless explicitly approved
- Designed for macOS only (not iOS/iPadOS)

---

## Platform & Technology (Strict)
- Language: **Swift**
- UI Framework: **SwiftUI**
- App Lifecycle: **SwiftUI App**
- Minimum macOS Target: **macOS 13+**
- Menu Bar Integration: **MenuBarExtra**
- Architecture: **MVVM**
- Concurrency: **Swift Concurrency (async/await)** — no GCD
- Persistence (if needed): **UserDefaults or local file system only**

❌ Do NOT use:
- Electron
- React Native
- Flutter
- WebViews for core UI
- AppKit unless absolutely required (must justify)

---

## App Behavior Rules
- App lives in the **macOS menu bar**
- No Dock icon unless explicitly requested
- Opens lightweight popovers or windows
- Fast launch, minimal memory footprint
- No background daemons or launch agents

---

## UI / UX Rules (Apple HIG Enforcement)
- Follow **Apple Human Interface Guidelines**
- Use **system colors**, materials, and vibrancy
- Support **Light & Dark Mode**
- Respect **Dynamic Type**
- Accessibility required (VoiceOver, keyboard navigation)
- No custom window chrome
- Avoid unnecessary animations

---

## Security & Privacy (Hard Constraints)
- Local-only execution
- No telemetry
- No analytics
- No tracking
- No network permissions by default
- No data leaves the device

If any networking is suggested, STOP and ask for explicit approval.

---

## Commands
### Build
```bash
xcodebuild -scheme <AppName> \
  -destination 'platform=macOS' build

------

## Persistent Memory Rules

- Use `.claude/memory.md` as long-term project memory.
- Write to it only when explicitly instructed.
- Store:
  - Architectural decisions
  - Constraints
  - Assumptions
  - Approved decisions
- Do NOT store:
  - Raw conversation logs
  - Debug output
  - Temporary thoughts

- After `/clear` or new sessions:
  - Read `.claude/memory.md`
  - Summarize the current project state
  - Continue from the last unresolved item

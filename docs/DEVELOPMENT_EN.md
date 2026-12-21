# Sticky Development Process

## 1. Product goal

Sticky is a macOS menu bar countdown timer inspired by the visible-time idea of a Time Timer. The goal is to make time passing easy to notice while leaving the user’s main work on screen. The menu bar uses a horizontal bar; clicking it opens the timer controls.

The name **Sticky** describes sticking with a task and keeping attention on it.

## 2. Design decisions and evolution

| Stage | Decision |
| --- | --- |
| Initial concept | Build a Mac menu bar timer with a visual countdown instead of a separate desktop window. |
| Menu bar form | Use a horizontal progress bar because the menu bar is horizontal. Hide the numeric countdown there to keep the status item compact. |
| Popover | Show the exact remaining time, duration controls, color choices, and timer actions in a click-open popover. |
| Time scale | Use a continuous bar with one-minute tick marks. Keep larger labeled ticks configurable, starting at five-minute intervals. |
| Label layout | Put scale numbers below the main popover bar and center each label on its major tick. Inset the left endpoint more than the right to keep labels legible and the scale visually balanced. |
| Menu bar labels | Keep them optional because of limited menu bar space. If enabled, use the selected interval and draw labels inside the compact status bar. |
| Visual style | Use a dark graphite popover, a slightly rounded horizontal bar, and a user-selectable accent color. |
| Timer controls | Add common presets, custom minutes, pause/resume, and reset. |
| Completion | Play the macOS Glass sound and request a system notification when the countdown ends. |

## 3. Current behavior

- Presets: 5, 15, 25, 45, and 60 minutes.
- Custom durations: 1–1,080 minutes.
- Fine ticks: one per minute. Major ticks and their labels use a configurable interval from 5 to 60 minutes in steps of 5; the initial interval is 5 minutes.
- Menu bar: progress bar only by default. A Settings toggle can show interval labels there.
- Popover: large `MM:SS` or `H:MM:SS` countdown, progress fill, minute ticks, scale labels below the bar, presets, custom duration, color palette, start/pause/resume, reset, and Settings.
- Persistence: timer deadline, duration, selected color, scale-label visibility, and scale interval are stored locally with `UserDefaults`. A running timer is restored against its saved deadline after relaunch.
- Completion: a Glass sound is played locally. The app also posts a macOS notification after requesting alert and sound permission on launch. If notification permission is denied, macOS may suppress the banner; sound playback is separate.
- Scope: one countdown can run at a time. A custom in-app completion popup is not implemented.

## 4. Code map

| File | Responsibility |
| --- | --- |
| `Sticky/StickyApp.swift` | SwiftUI app entry point, accessory activation policy, status item lifetime, and notification permission request. |
| `Sticky/StatusBarController.swift` | AppKit `NSStatusItem`, bar drawing, menu bar label option, and `NSPopover` presentation. |
| `Sticky/TimerPopoverView.swift` | SwiftUI timer interface, scale/tick drawing, presets, custom duration input, color controls, and Settings. |
| `Sticky/TimerModel.swift` | Countdown state, deadline-based timing, persistence, scale values, palette, and completion feedback. |
| `Sticky/Info.plist` | App bundle metadata and `LSUIElement` menu bar-only configuration. |
| `Sticky.xcodeproj/project.pbxproj` | Xcode target and build settings. |

## 5. Build and run

Requirements: Xcode with the macOS SDK and macOS 13 or newer for the resulting app.

Open `Sticky.xcodeproj`, select the **Sticky** scheme and **My Mac**, then choose **Run**. No standard window is expected; look for the progress bar in the menu bar and click it to open the popover.

Build a local unsigned app from Terminal:

```sh
xcodebuild -project Sticky.xcodeproj \
  -scheme Sticky \
  -configuration Debug \
  -destination 'platform=macOS' \
  CODE_SIGNING_ALLOWED=NO build
```

Xcode may log CoreSimulator/CoreDevice warnings in this environment. Those simulator warnings do not prevent the macOS target from building. The latest local build completed successfully; interactive UI behavior still needs a normal Xcode launch check on the Mac.

## 6. Development workflow

1. Open the Xcode project and make a focused change in the relevant Swift file.
2. Build the macOS target with the command above.
3. Run the app and check the menu bar item, popover, Settings, timer controls, and completion behavior affected by the change.
4. Update this document and the Korean counterpart whenever product behavior, architecture, build instructions, or known limitations change.
5. Commit related source and documentation changes together with a descriptive message.

No automated test target is currently included.

## 7. Repository setup

The intended GitHub repository name is `Sticky` and visibility is private. After authenticating GitHub CLI on the development Mac, create and push the repository from this project directory:

```sh
gh auth login --web
gh repo create Sticky --private --source=. --remote=origin --push
```

If the repository has already been created, add its URL as `origin` and push the current branch instead.

## 8. Known follow-up items

- Confirm the app launches and the status item is visible on the target Mac; it intentionally has no Dock icon or standard window.
- Check scale-label legibility for long custom durations and dense one-minute ticks at the 1,080-minute limit.
- Consider an optional in-app completion popup in addition to the system notification and sound.
- Add signing, archive, and distribution instructions when preparing a distributable build.

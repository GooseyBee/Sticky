import AppKit
import Combine
import Foundation
import SwiftUI
import UserNotifications

@MainActor
final class TimerModel: ObservableObject {
    static let presets: [Int] = [5, 15, 25, 45, 60]
    static let palette: [TimerColor] = [
        TimerColor(name: "Lime", hex: 0xD7FF35),
        TimerColor(name: "Blue", hex: 0x4788FF),
        TimerColor(name: "Orange", hex: 0xFF8A31),
        TimerColor(name: "Rose", hex: 0xFF648D),
        TimerColor(name: "Violet", hex: 0xA977FF)
    ]

    @Published private(set) var remainingSeconds: TimeInterval
    @Published private(set) var durationSeconds: TimeInterval
    @Published private(set) var isRunning = false
    @Published var showsMenuBarScale: Bool {
        didSet { UserDefaults.standard.set(showsMenuBarScale, forKey: Keys.showScale) }
    }
    @Published var scaleIntervalMinutes: Int {
        didSet { UserDefaults.standard.set(scaleIntervalMinutes, forKey: Keys.scaleInterval) }
    }
    @Published var selectedColorName: String {
        didSet { UserDefaults.standard.set(selectedColorName, forKey: Keys.colorName) }
    }
    @Published var showsSettings = false
    @Published var customMinutes = ""

    private var deadline: Date?
    private var ticker: Timer?

    private enum Keys {
        static let showScale = "sticky.showMenuBarScale"
        static let scaleInterval = "sticky.scaleIntervalMinutes"
        static let colorName = "sticky.timerColor"
        static let remaining = "sticky.remainingSeconds"
        static let duration = "sticky.durationSeconds"
        static let deadline = "sticky.deadline"
    }

    init() {
        let savedDuration = UserDefaults.standard.double(forKey: Keys.duration)
        let savedRemaining = UserDefaults.standard.double(forKey: Keys.remaining)
        let initialDuration = savedDuration > 0 ? savedDuration : 25 * 60
        durationSeconds = initialDuration
        remainingSeconds = savedRemaining > 0 ? savedRemaining : initialDuration
        showsMenuBarScale = UserDefaults.standard.bool(forKey: Keys.showScale)
        let savedInterval = UserDefaults.standard.integer(forKey: Keys.scaleInterval)
        scaleIntervalMinutes = savedInterval > 0 ? min(max(savedInterval, 5), 60) : 5
        selectedColorName = UserDefaults.standard.string(forKey: Keys.colorName) ?? Self.palette[0].name

        if let storedDeadline = UserDefaults.standard.object(forKey: Keys.deadline) as? Date {
            deadline = storedDeadline
            if storedDeadline > Date() {
                isRunning = true
                remainingSeconds = storedDeadline.timeIntervalSinceNow
            } else {
                deadline = nil
                remainingSeconds = 0
                UserDefaults.standard.removeObject(forKey: Keys.deadline)
            }
        }

        ticker = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refreshCountdown()
            }
        }
        saveTimerState()
    }

    var progress: CGFloat {
        guard durationSeconds > 0 else { return 0 }
        return CGFloat(min(max(remainingSeconds / durationSeconds, 0), 1))
    }

    var selectedColor: NSColor {
        (Self.palette.first { $0.name == selectedColorName } ?? Self.palette[0]).color
    }

    var scaleValues: [Int] {
        let totalMinutes = max(1, Int(ceil(durationSeconds / 60)))
        let interval = min(max(scaleIntervalMinutes, 5), 60)
        var values = stride(from: totalMinutes, through: 0, by: -interval).map { $0 }
        if values.last != 0 { values.append(0) }
        return values
    }

    func selectPreset(minutes: Int) {
        setDuration(TimeInterval(minutes * 60))
    }

    func setCustomMinutes(_ minutes: Int) {
        guard (1...1080).contains(minutes) else { return }
        setDuration(TimeInterval(minutes * 60))
    }

    func toggleRunning() {
        if isRunning {
            refreshCountdown()
            isRunning = false
            deadline = nil
            UserDefaults.standard.removeObject(forKey: Keys.deadline)
            saveTimerState()
        } else {
            if remainingSeconds <= 0 { remainingSeconds = durationSeconds }
            isRunning = true
            deadline = Date().addingTimeInterval(remainingSeconds)
            saveTimerState()
        }
    }

    func reset() {
        isRunning = false
        deadline = nil
        remainingSeconds = durationSeconds
        UserDefaults.standard.removeObject(forKey: Keys.deadline)
        saveTimerState()
    }

    func formattedRemainingTime() -> String {
        let seconds = max(0, Int(ceil(remainingSeconds)))
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let remainder = seconds % 60
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, remainder)
            : String(format: "%02d:%02d", minutes, remainder)
    }

    private func setDuration(_ duration: TimeInterval) {
        isRunning = false
        deadline = nil
        durationSeconds = duration
        remainingSeconds = duration
        UserDefaults.standard.removeObject(forKey: Keys.deadline)
        saveTimerState()
    }

    private func refreshCountdown() {
        guard isRunning, let deadline else { return }
        let newRemaining = deadline.timeIntervalSinceNow
        if newRemaining <= 0 {
            remainingSeconds = 0
            isRunning = false
            self.deadline = nil
            UserDefaults.standard.removeObject(forKey: Keys.deadline)
            saveTimerState()
            finishTimer()
        } else {
            remainingSeconds = newRemaining
        }
    }

    private func finishTimer() {
        NSSound(named: NSSound.Name("Glass"))?.play()
        let content = UNMutableNotificationContent()
        content.title = "Sticky timer finished"
        content.body = "Your focus time is up."
        content.sound = .default
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }

    private func saveTimerState() {
        UserDefaults.standard.set(durationSeconds, forKey: Keys.duration)
        UserDefaults.standard.set(remainingSeconds, forKey: Keys.remaining)
    }
}

struct TimerColor: Identifiable {
    let name: String
    let hex: UInt32
    var id: String { name }
    var color: NSColor {
        NSColor(
            calibratedRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
    var swiftUIColor: Color { Color(nsColor: color) }
}

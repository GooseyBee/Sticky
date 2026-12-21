import AppKit
import Combine
import SwiftUI

@MainActor
final class StatusBarController: NSObject {
    private let model: TimerModel
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let popover = NSPopover()
    private var subscriptions = Set<AnyCancellable>()

    init(model: TimerModel) {
        self.model = model
        super.init()

        if let button = statusItem.button {
            button.target = self
            button.action = #selector(togglePopover)
            button.imagePosition = .imageOnly
            button.toolTip = "Sticky timer"
        }

        popover.behavior = .transient
        popover.animates = true
        popover.contentSize = NSSize(width: 330, height: 435)
        popover.contentViewController = NSHostingController(rootView: TimerPopoverView(model: model))

        model.objectWillChange
            .sink { [weak self] _ in
                DispatchQueue.main.async { self?.updateStatusItem() }
            }
            .store(in: &subscriptions)
        updateStatusItem()
    }

    @objc private func togglePopover() {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    private func updateStatusItem() {
        guard let button = statusItem.button else { return }
        let labelsVisible = model.showsMenuBarScale
        let imageWidth: CGFloat = labelsVisible ? 168 : 112
        let imageHeight: CGFloat = 20
        let barRect = NSRect(x: 0, y: 2, width: imageWidth, height: 16)
        let progress = model.progress
        let color = model.selectedColor

        let image = NSImage(size: NSSize(width: imageWidth, height: imageHeight), flipped: false) { _ in
            NSColor(calibratedWhite: 0.22, alpha: 1).setFill()
            NSBezierPath(roundedRect: barRect, xRadius: 2, yRadius: 2).fill()

            let fillRect = NSRect(x: barRect.minX, y: barRect.minY, width: barRect.width * progress, height: barRect.height)
            color.setFill()
            NSBezierPath(roundedRect: fillRect, xRadius: 2, yRadius: 2).fill()

            if labelsVisible {
                let values = self.model.scaleValues
                let total = CGFloat(max(values.first ?? 1, 1))
                let rightInset: CGFloat = 18
                let scaleWidth = max(1, barRect.width - rightInset - 2)
                let totalMinutes = max(values.first ?? 1, 1)
                for elapsedMinute in 0...totalMinutes {
                    let fraction = CGFloat(elapsedMinute) / total
                    let x = barRect.minX + 2 + scaleWidth * fraction
                    let isMajor = elapsedMinute % self.model.scaleIntervalMinutes == 0 || elapsedMinute == totalMinutes
                    let tickHeight: CGFloat = isMajor ? 12 : 6
                    let tickColor = fraction <= progress
                        ? NSColor(calibratedWhite: 0.05, alpha: isMajor ? 0.56 : 0.38)
                        : NSColor(calibratedWhite: 0.95, alpha: isMajor ? 0.78 : 0.5)
                    tickColor.setFill()
                    NSBezierPath(rect: NSRect(x: x - (isMajor ? 0.7 : 0.5), y: barRect.midY - tickHeight / 2, width: isMajor ? 1.4 : 1, height: tickHeight)).fill()
                }
                for value in values {
                    let fraction = CGFloat((values.first ?? 0) - value) / total
                    let x = barRect.minX + 2 + scaleWidth * fraction
                    let isOnFill = fraction <= progress
                    let attributes: [NSAttributedString.Key: Any] = [
                        .font: NSFont.monospacedDigitSystemFont(ofSize: 7.5, weight: .semibold),
                        .foregroundColor: isOnFill ? NSColor(calibratedWhite: 0.08, alpha: 1) : NSColor(calibratedWhite: 0.88, alpha: 1)
                    ]
                    let label = NSAttributedString(string: "\(value)", attributes: attributes)
                    let labelX = min(max(x, barRect.minX + 2), barRect.maxX - label.size().width - 2)
                    label.draw(at: NSPoint(x: labelX, y: barRect.minY + 3))
                }
            } else {
                let totalMinutes = max(1, Int(ceil(self.model.durationSeconds / 60)))
                for elapsedMinute in 0...totalMinutes {
                    let x = barRect.minX + barRect.width * CGFloat(elapsedMinute) / CGFloat(totalMinutes)
                    let isMajor = elapsedMinute % self.model.scaleIntervalMinutes == 0 || elapsedMinute == totalMinutes
                    let tickHeight: CGFloat = isMajor ? 12 : 6
                    let tickColor = CGFloat(elapsedMinute) / CGFloat(totalMinutes) <= progress
                        ? NSColor(calibratedWhite: 0.05, alpha: isMajor ? 0.56 : 0.38)
                        : NSColor(calibratedWhite: 0.95, alpha: isMajor ? 0.78 : 0.5)
                    tickColor.setFill()
                    NSBezierPath(rect: NSRect(x: x - (isMajor ? 0.7 : 0.5), y: barRect.midY - tickHeight / 2, width: isMajor ? 1.4 : 1, height: tickHeight)).fill()
                }
            }
            return true
        }
        image.isTemplate = false
        button.image = image
        statusItem.length = imageWidth + 8
    }
}

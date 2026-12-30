import AppKit
import SwiftUI

/// The see-through window holding the map. Clicks and typing pass straight through it.
@MainActor
final class PadMapPanel {
    /// Long enough that shortcuts typed with the key do not flash the map.
    private static let delay = Duration.milliseconds(200)
    private static let fadeSeconds = 0.12

    private let panel: NSPanel
    private var pendingShow: Task<Void, Error>?
    private var isShown = false

    init(model: PadMapModel) {
        let content = NSHostingView(rootView: PadMapView(model: model))
        let size = content.fittingSize
        panel = NSPanel(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.ignoresMouseEvents = true
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.alphaValue = 0

        let glass = NSVisualEffectView(frame: NSRect(origin: .zero, size: size))
        glass.material = .hudWindow
        glass.state = .active
        glass.maskImage = Self.roundedMask(radius: 32)
        content.frame = glass.bounds
        glass.addSubview(content)
        panel.contentView = glass
    }

    func showSoon() {
        guard !isShown, pendingShow == nil else { return }
        pendingShow = Task {
            try await Task.sleep(for: Self.delay)
            show()
        }
    }

    func show() {
        cancelPendingShow()
        guard !isShown else { return }
        isShown = true
        centerOnPointerScreen()
        panel.orderFrontRegardless()
        fade(to: 1)
    }

    func hide() {
        cancelPendingShow()
        guard isShown else { return }
        isShown = false
        fade(to: 0)
    }

    private func cancelPendingShow() {
        pendingShow?.cancel()
        pendingShow = nil
    }

    private func fade(to alpha: CGFloat) {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = Self.fadeSeconds
            panel.animator().alphaValue = alpha
        }
    }

    private func centerOnPointerScreen() {
        let pointer = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(pointer) }) ?? NSScreen.main else { return }
        let area = screen.visibleFrame
        panel.setFrameOrigin(NSPoint(x: area.midX - panel.frame.width / 2, y: area.midY - panel.frame.height / 2))
    }

    private static func roundedMask(radius: CGFloat) -> NSImage {
        let side = radius * 2 + 1
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { rect in
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        return image
    }
}

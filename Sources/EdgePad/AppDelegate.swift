import AppKit
import SliderCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private static let volumeSteps = 16

    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let message = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let input = InputTap()
    private let mapModel = PadMapModel()
    private lazy var map = PadMapPanel(model: mapModel)
    private var slider = EdgeSlider()
    /// The volume during a slide, or nil between slides.
    private var level: Double?

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildMenu()
        Trackpad.onFrame = { [weak self] in self?.handle($0) }
        input.onKeyChange = { [weak self] in self?.keyChanged(isHeld: $0) }
        guard Trackpad.start() else {
            message.title = "Could not read a trackpad on this Mac"
            return
        }
        let prompt = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        if AXIsProcessTrustedWithOptions(prompt) {
            startInput()
        } else {
            message.title = "Waiting for the Accessibility permission"
            waitForPermission()
        }
    }

    private func buildMenu() {
        statusItem.button?.image = NSImage(systemSymbolName: "hand.draw", accessibilityDescription: "EdgePad")
        statusItem.button?.imagePosition = .imageLeading
        let menu = NSMenu()
        menu.addItem(message)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit EdgePad", action: #selector(NSApplication.terminate), keyEquivalent: "q")
        statusItem.menu = menu
    }

    private func waitForPermission() {
        Task {
            while !AXIsProcessTrusted() { try await Task.sleep(for: .seconds(1)) }
            startInput()
        }
    }

    private func startInput() {
        message.title = input.start()
            ? "Hold right ⌘ and slide the right edge"
            : "macOS refused access. Quit and open the app again."
    }

    private func keyChanged(isHeld: Bool) {
        guard isHeld else {
            map.hide()
            return
        }
        mapModel.volume = SystemVolume.read()
        mapModel.finger = nil
        map.showSoon()
    }

    private func handle(_ touches: [Touch]) {
        let change = slider.update(touches: touches, keyHeld: input.isKeyHeld)
        input.holdsPointer = slider.isEngaged
        if change != 0 { moveVolume(by: change) }
        if input.isKeyHeld {
            mapModel.finger = touches.count == 1 ? touches.first : nil
            mapModel.isSliding = slider.isEngaged
            if slider.isEngaged { map.show() }
        }
        if !slider.isEngaged, level != nil {
            level = nil
            statusItem.button?.title = ""
        }
    }

    private func moveVolume(by change: Double) {
        guard let old = level ?? SystemVolume.read() else {
            message.title = "This sound output has no volume control"
            return
        }
        let new = min(max(old + change, 0), 1)
        guard SystemVolume.write(new) else {
            message.title = "This sound output has no volume control"
            return
        }
        level = new
        mapModel.volume = new
        statusItem.button?.title = " \(Int((new * 100).rounded()))%"
        if step(of: new, steps: Self.volumeSteps) != step(of: old, steps: Self.volumeSteps) {
            NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
        }
    }
}

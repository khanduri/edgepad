import AppKit
import SliderCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private static let steps = 16
    /// Longer than macOS waits before it turns a tap into a click.
    private static let clickBlock = 0.4

    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let message = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let input = InputTap()
    private let mapModel = PadMapModel()
    private lazy var map = PadMapPanel(model: mapModel)
    private var slider = EdgeSlider()
    private var buttons = TopButtons()
    /// The level during a slide, or nil between slides.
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
            ? "Hold right ⌘, then slide a side or tap the top"
            : "macOS refused access. Quit and open the app again."
    }

    private func keyChanged(isHeld: Bool) {
        guard isHeld else {
            map.hide()
            return
        }
        for edge in PadEdge.allCases { mapModel.levels[edge] = EdgeControl.on(edge).read() }
        mapModel.finger = nil
        mapModel.slidingEdge = nil
        mapModel.pressedButton = nil
        map.showSoon()
    }

    private func handle(_ touches: [Touch]) {
        let change = slider.update(touches: touches, keyHeld: input.isKeyHeld)
        let tapped = buttons.update(
            touches: touches, keyHeld: input.isKeyHeld, time: ProcessInfo.processInfo.systemUptime)
        let isPressing = buttons.pressedButton != nil
        input.holdsPointer = slider.isEngaged || isPressing
        if isPressing || tapped != nil { input.blockClicks(for: Self.clickBlock) }
        if let tapped { press(tapped) }
        if change != 0, let edge = slider.engagedEdge { move(edge, by: change) }
        if input.isKeyHeld {
            mapModel.finger = touches.count == 1 ? touches.first : nil
            mapModel.slidingEdge = slider.engagedEdge
            mapModel.pressedButton = buttons.pressedButton
            if slider.isEngaged || isPressing { map.show() }
        }
        if !slider.isEngaged, level != nil {
            level = nil
            statusItem.button?.title = ""
        }
    }

    private func press(_ button: Int) {
        ButtonControl.row[button].press()
        NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
    }

    private func move(_ edge: PadEdge, by change: Double) {
        let control = EdgeControl.on(edge)
        guard let old = level ?? control.read() else {
            mapModel.levels[edge] = nil
            return
        }
        let new = min(max(old + change, control.lowest), 1)
        guard control.write(new) else {
            mapModel.levels[edge] = nil
            return
        }
        level = new
        mapModel.levels[edge] = new
        statusItem.button?.title = " \(Int((new * 100).rounded()))%"
        if step(of: new, steps: Self.steps) != step(of: old, steps: Self.steps) {
            NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
        }
    }
}

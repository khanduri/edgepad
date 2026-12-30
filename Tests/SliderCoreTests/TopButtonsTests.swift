import Testing
@testable import SliderCore

private func finger(_ x: Double, y: Double = 0.95, id: Int32 = 1) -> Touch { Touch(id: id, x: x, y: y) }

/// Puts a finger down at `x`, lifts it after `seconds`, and returns the button that was tapped.
private func tap(_ x: Double, y: Double = 0.95, seconds: Double = 0.1, keyHeld: Bool = true) -> Int? {
    var buttons = TopButtons()
    _ = buttons.update(touches: [finger(x, y: y)], keyHeld: keyHeld, time: 0)
    return buttons.update(touches: [], keyHeld: keyHeld, time: seconds)
}

@Test func tappingTheTopRowPressesTheButtonUnderTheFinger() {
    #expect(tap(0.2) == 0)
    #expect(tap(0.5) == 1)
    #expect(tap(0.8) == 2)
}

@Test func tapsOutsideTheRowDoNothing() {
    #expect(tap(0.5, y: 0.5) == nil)
    #expect(tap(0.05) == nil)
    #expect(tap(0.95) == nil)
}

@Test func tapsNeedTheKey() {
    #expect(tap(0.5, keyHeld: false) == nil)
}

@Test func aLongTouchIsNotATap() {
    #expect(tap(0.5, seconds: 1) == nil)
}

@Test func aFingerThatMovesIsNotATap() {
    var buttons = TopButtons()
    _ = buttons.update(touches: [finger(0.5)], keyHeld: true, time: 0)
    #expect(buttons.pressedButton == 1)
    _ = buttons.update(touches: [finger(0.6)], keyHeld: true, time: 0.05)
    #expect(buttons.pressedButton == nil)
    #expect(buttons.update(touches: [], keyHeld: true, time: 0.1) == nil)
}

@Test func aSecondFingerCancelsTheTap() {
    var buttons = TopButtons()
    _ = buttons.update(touches: [finger(0.5)], keyHeld: true, time: 0)
    _ = buttons.update(touches: [finger(0.5), finger(0.3, id: 2)], keyHeld: true, time: 0.05)
    _ = buttons.update(touches: [finger(0.5)], keyHeld: true, time: 0.08)
    #expect(buttons.update(touches: [], keyHeld: true, time: 0.1) == nil)
}

@Test func lettingGoOfTheKeyCancelsTheTap() {
    var buttons = TopButtons()
    _ = buttons.update(touches: [finger(0.5)], keyHeld: true, time: 0)
    #expect(buttons.update(touches: [], keyHeld: false, time: 0.1) == nil)
}

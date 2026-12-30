import Testing
@testable import SliderCore

private func finger(_ y: Double, x: Double = 0.95, id: Int32 = 1) -> Touch { Touch(id: id, x: x, y: y) }

/// Runs frames through a slider with the key held and returns the total change.
private func slide(_ frames: [[Touch]], in slider: inout EdgeSlider) -> Double {
    frames.reduce(0) { $0 + slider.update(touches: $1, keyHeld: true) }
}

private func isClose(_ a: Double, _ b: Double) -> Bool { abs(a - b) < 0.0001 }

@Test func slidingUpTheEdgeRaisesTheLevel() {
    var slider = EdgeSlider()
    let change = slide([[finger(0.3)], [finger(0.4)], [finger(0.6)]], in: &slider)
    #expect(isClose(change, 0.3 - EdgeSlider.startDistance))
    #expect(slider.isEngaged)
}

@Test func slidingDownLowersTheLevel() {
    var slider = EdgeSlider()
    #expect(isClose(slide([[finger(0.6)], [finger(0.4)]], in: &slider), -0.2 + EdgeSlider.startDistance))
}

@Test func nothingHappensWithoutTheKey() {
    var slider = EdgeSlider()
    #expect(slider.update(touches: [finger(0.3)], keyHeld: false) == 0)
    #expect(slider.update(touches: [finger(0.6)], keyHeld: false) == 0)
    #expect(!slider.isEngaged)
}

@Test func aFingerAlreadyDownBeforeTheKeyIsIgnored() {
    var slider = EdgeSlider()
    _ = slider.update(touches: [finger(0.3)], keyHeld: false)
    #expect(slide([[finger(0.4)], [finger(0.8)]], in: &slider) == 0)
}

@Test func aFingerThatStartsAwayFromTheEdgeIsIgnored() {
    var slider = EdgeSlider()
    #expect(slide([[finger(0.3, x: 0.5)], [finger(0.5, x: 0.95)], [finger(0.8)]], in: &slider) == 0)
}

@Test func driftingOffTheEdgeKeepsSliding() {
    var slider = EdgeSlider()
    #expect(slide([[finger(0.3)], [finger(0.4)], [finger(0.6, x: 0.7)]], in: &slider) > 0.25)
}

@Test func aSecondFingerCancelsUntilEveryFingerLifts() {
    var slider = EdgeSlider()
    _ = slide([[finger(0.3)], [finger(0.4)]], in: &slider)
    #expect(slide([[finger(0.5), finger(0.5, x: 0.5, id: 2)], [finger(0.9)]], in: &slider) == 0)
    #expect(!slider.isEngaged)
    #expect(slide([[], [finger(0.3, id: 3)], [finger(0.5, id: 3)]], in: &slider) > 0)
}

@Test func lettingGoOfTheKeyEndsTheSlide() {
    var slider = EdgeSlider()
    _ = slide([[finger(0.3)], [finger(0.4)]], in: &slider)
    #expect(slider.update(touches: [finger(0.6)], keyHeld: false) == 0)
    #expect(!slider.isEngaged)
    #expect(slide([[finger(0.9)]], in: &slider) == 0)
}

@Test func restingOrTappingOnTheEdgeChangesNothing() {
    var slider = EdgeSlider()
    #expect(slide([[finger(0.3)], [finger(0.31)], [finger(0.295)], []], in: &slider) == 0)
}

@Test func levelsMapToSteps() {
    #expect(step(of: 0, steps: 16) == 0)
    #expect(step(of: 0.5, steps: 16) == 8)
    #expect(step(of: 1, steps: 16) == 16)
}

@Test func eachEdgeReportsItself() {
    var slider = EdgeSlider()
    #expect(slide([[finger(0.3, x: 0.05)], [finger(0.5, x: 0.05)]], in: &slider) > 0)
    #expect(slider.engagedEdge == .left)
    _ = slide([[], [finger(0.3)]], in: &slider)
    #expect(slider.engagedEdge == .right)
    _ = slide([[]], in: &slider)
    #expect(slider.engagedEdge == nil)
}

@Test func driftingAcrossThePadKeepsTheEdgeItStartedOn() {
    var slider = EdgeSlider()
    _ = slide([[finger(0.3, x: 0.05)], [finger(0.5, x: 0.95)]], in: &slider)
    #expect(slider.engagedEdge == .left)
}

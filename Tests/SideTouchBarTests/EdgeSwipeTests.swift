import AppKit
import Testing
@testable import SideTouchBar

/// Touch screens deliver touches as mouse events, so these swipes are what a
/// finger on the bar produces.
struct EdgeSwipeTests {
    /// A right-edge bar on a 1512 pt wide screen, 6 pt from the edge, vertically centered.
    private let bar = NSRect(x: 1512 - 6 - 56, y: 291, width: 56, height: 400)
    private let start = Date(timeIntervalSinceReferenceDate: 0)

    private func swipe(
        side: BarSide = .right,
        from: NSPoint,
        to: NSPoint,
        after seconds: TimeInterval = 0.15,
        isExpanded: Bool = true,
        isInteracting: Bool = false,
        bar: NSRect? = nil
    ) -> EdgeSwipeRecognizer.Result {
        var recognizer = EdgeSwipeRecognizer(side: side)
        let bar = bar ?? self.bar
        _ = recognizer.handle(.leftMouseDown, at: from, time: start, bar: bar,
                              isExpanded: isExpanded, isInteracting: isInteracting)
        return recognizer.handle(.leftMouseDragged, at: to, time: start.addingTimeInterval(seconds),
                                 bar: bar, isExpanded: isExpanded, isInteracting: isInteracting)
    }

    @Test func swipingOutAcrossTheBarHidesIt() {
        #expect(swipe(from: NSPoint(x: 1455, y: 490), to: NSPoint(x: 1510, y: 495)) == .hide)
    }

    @Test func swipingOutIsIgnoredWhileDraggingAControl() {
        #expect(swipe(from: NSPoint(x: 1455, y: 490), to: NSPoint(x: 1510, y: 495), isInteracting: true) == .none)
    }

    @Test func shortSlowOrVerticalMovesAreIgnored() {
        #expect(swipe(from: NSPoint(x: 1455, y: 490), to: NSPoint(x: 1480, y: 490)) == .none)
        #expect(swipe(from: NSPoint(x: 1455, y: 490), to: NSPoint(x: 1510, y: 490), after: 1) == .none)
        #expect(swipe(from: NSPoint(x: 1455, y: 490), to: NSPoint(x: 1510, y: 600)) == .none)
    }

    @Test func swipesStartingOffTheBarAreIgnored() {
        #expect(swipe(from: NSPoint(x: 1300, y: 490), to: NSPoint(x: 1400, y: 490)) == .none)
    }

    @Test func swipingInwardOnAnOpenBarDoesNothing() {
        #expect(swipe(from: NSPoint(x: 1505, y: 490), to: NSPoint(x: 1440, y: 490)) == .none)
    }

    @Test func swipingInFromTheEdgeNoLongerRevealsTheBar() {
        #expect(swipe(from: NSPoint(x: 1510, y: 490), to: NSPoint(x: 1450, y: 495), isExpanded: false) == .none)
        #expect(swipe(from: NSPoint(x: 1455, y: 490), to: NSPoint(x: 1510, y: 495), isExpanded: false) == .none)
    }

    @Test func aSwipeFiresOnce() {
        var recognizer = EdgeSwipeRecognizer(side: .right)
        _ = recognizer.handle(.leftMouseDown, at: NSPoint(x: 1455, y: 490), time: start, bar: bar,
                              isExpanded: true, isInteracting: false)
        let first = recognizer.handle(.leftMouseDragged, at: NSPoint(x: 1510, y: 490), time: start,
                                      bar: bar, isExpanded: true, isInteracting: false)
        let second = recognizer.handle(.leftMouseDragged, at: NSPoint(x: 1511, y: 490), time: start,
                                       bar: bar, isExpanded: true, isInteracting: false)
        #expect(first == .hide)
        #expect(second == .none)
    }

    @Test func leftEdgeIsMirrored() {
        let leftBar = NSRect(x: 6, y: 291, width: 56, height: 400)
        #expect(swipe(side: .left, from: NSPoint(x: 55, y: 490), to: NSPoint(x: 2, y: 490), bar: leftBar) == .hide)
        #expect(swipe(side: .left, from: NSPoint(x: 10, y: 490), to: NSPoint(x: 60, y: 490), bar: leftBar) == .none)
    }
}

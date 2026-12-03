import AppKit

/// Recognizes a swipe out across the open bar toward the screen edge, which
/// hides it. Touch screens deliver touches as mouse events, so this works for
/// a finger as well as a mouse drag.
///
/// There is no swipe in from the edge to reveal the bar: on a touch MacBook
/// Pro, macOS keeps touches at the very edge of the screen for itself, so
/// they never reach the app.
struct EdgeSwipeRecognizer {
    enum Result: Equatable {
        case none, hide
    }

    static let hideDistance: CGFloat = 50
    static let maxDuration: TimeInterval = 0.8

    let side: BarSide
    private var origin: (point: NSPoint, time: Date)?

    init(side: BarSide) {
        self.side = side
    }

    /// Feeds one mouse event. `bar` is the visible bar's frame in the same
    /// coordinates as `point`.
    mutating func handle(
        _ type: NSEvent.EventType,
        at point: NSPoint,
        time: Date = Date(),
        bar: NSRect,
        isExpanded: Bool,
        isInteracting: Bool
    ) -> Result {
        switch type {
        case .leftMouseDown:
            origin = isExpanded && bar.contains(point) ? (point, time) : nil
        case .leftMouseDragged:
            guard isExpanded, !isInteracting, let origin,
                  time.timeIntervalSince(origin.time) < Self.maxDuration else { return .none }
            let outward = side == .right ? point.x - origin.point.x : origin.point.x - point.x
            let vertical = abs(point.y - origin.point.y)
            if outward >= Self.hideDistance, outward > vertical * 2 {
                self.origin = nil
                return .hide
            }
        case .leftMouseUp:
            origin = nil
        default:
            break
        }
        return .none
    }
}

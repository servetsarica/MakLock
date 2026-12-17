import AppKit

/// Compact floating panel that prompts for authentication without blocking other apps.
/// Uses NSPanel with .nonactivatingPanel so MakLock does NOT become the active app
/// when the overlay is shown — this lets the system Touch ID dialog keep focus.
final class LockOverlayWindow: NSPanel {
    static let windowSize = NSSize(width: 420, height: 360)

    init(for screen: NSScreen) {
        let frame = Self.centeredFrame(on: screen)
        super.init(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        self.level = .floating
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        self.isOpaque = false
        self.backgroundColor = .clear
        self.ignoresMouseEvents = false
        self.hasShadow = true
        self.isReleasedWhenClosed = false
        self.animationBehavior = .none
        self.hidesOnDeactivate = false
        self.becomesKeyOnlyIfNeeded = true
    }

    /// Reposition the lock panel centered on the given screen.
    func reposition(to screen: NSScreen) {
        setFrame(Self.centeredFrame(on: screen), display: true)
    }

    private static func centeredFrame(on screen: NSScreen) -> NSRect {
        let visible = screen.visibleFrame
        let x = visible.midX - windowSize.width / 2
        let y = visible.midY - windowSize.height / 2
        return NSRect(x: x, y: y, width: windowSize.width, height: windowSize.height)
    }

    /// Whether the window should accept key status.
    /// Disabled during Touch ID (system dialog needs focus), enabled for password input.
    var allowKeyStatus = false

    override var canBecomeKey: Bool { allowKeyStatus }
    override var canBecomeMain: Bool { false }
}

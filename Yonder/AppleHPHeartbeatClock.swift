import Foundation

/// 48 kHz RTP timestamps for one session's heartbeat. RTP headers travel
/// unencrypted, so only the time since the session started goes on the wire,
/// counted from a random offset. The device's uptime must never be sent.
nonisolated struct AppleHPHeartbeatClock {
    private let start: Double
    private let offset: UInt32

    init(start: Double, offset: UInt32 = .random(in: .min ... .max)) {
        self.start = start
        self.offset = offset
    }

    /// `now` and `start` use the same monotonic clock. Wraps like any RTP timestamp.
    func timestamp(now: Double) -> UInt32 {
        offset &+ UInt32(truncatingIfNeeded: UInt64(max(0, now - start) * 48_000))
    }
}

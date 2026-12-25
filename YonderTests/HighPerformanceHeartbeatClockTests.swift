import Testing
@testable import Yonder

struct HighPerformanceHeartbeatClockTests {
    @Test func sessionsStartedAtTheSameUptimeBeginAtDifferentTimestamps() {
        let first = Set((0..<8).map { _ in AppleHPHeartbeatClock(start: 5_000).timestamp(now: 5_000) })
        #expect(first.count > 1)
    }

    @Test func timestampGrowsBy48000PerElapsedSecond() {
        let clock = AppleHPHeartbeatClock(start: 5_000, offset: 1_234)
        #expect(clock.timestamp(now: 5_000) == 1_234)
        #expect(clock.timestamp(now: 5_001) == 49_234)
        #expect(clock.timestamp(now: 5_060) == 2_881_234)
    }

    @Test func timestampDoesNotDependOnUptime() {
        // Same offset and elapsed time, very different uptimes: same value on the wire.
        for uptime in [0.0, 5_000, 1_000_000] {
            let clock = AppleHPHeartbeatClock(start: uptime, offset: 1_234)
            #expect(clock.timestamp(now: uptime + 2) == 97_234)
            #expect(clock.timestamp(now: uptime + 2) != UInt32(truncatingIfNeeded: UInt64((uptime + 2) * 48_000)))
        }
    }

    @Test func timestampWrapsAndNeverRunsBackwardsPastTheStart() {
        let clock = AppleHPHeartbeatClock(start: 5_000, offset: .max)
        #expect(clock.timestamp(now: 5_001) == 47_999)
        #expect(clock.timestamp(now: 4_999) == .max)
    }
}

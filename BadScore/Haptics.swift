import ScoreKit
import WatchKit

/// Une vibration reconnaissable par action, pour ne pas avoir à regarder.
@MainActor
enum Haptics {
    static func play(pointFor side: Side, events: [MatchEvent]) {
        for event in events {
            switch event {
            case .matchWon(let winner), .setWon(let winner):
                play(winner == .me ? .success : .failure)
                return
            case .interval:
                play(.notification)
                return
            case .changeEnds, .setPoint:
                continue
            }
        }
        play(side == .me ? .directionUp : .click)
    }

    static func playMinusOne() { play(.directionDown) }

    static func playServe() { play(.start) }

    private static func play(_ type: WKHapticType) {
        WKInterfaceDevice.current().play(type)
    }
}

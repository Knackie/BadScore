public enum Side: String, Codable, Sendable, CaseIterable {
    case me, opponent

    public var other: Side { self == .me ? .opponent : .me }
}

public enum ServiceCourt: Sendable {
    case left, right
}

public struct Rules: Codable, Equatable, Sendable {
    /// Points à atteindre pour gagner un set.
    public let target: Int
    /// Score auquel le set s'arrête même sans deux points d'écart.
    public let cap: Int
    /// Score de la pause, et du changement de côté au set décisif.
    public let interval: Int
    public let setsToWin: Int

    /// Format FFBaD depuis septembre 2026.
    public static let fifteen = Rules(target: 15, cap: 21, interval: 8, setsToWin: 2)
    /// Ancien format.
    public static let twentyOne = Rules(target: 21, cap: 30, interval: 11, setsToWin: 2)

    func isWon(_ score: Int, against other: Int) -> Bool {
        score >= cap || (score >= target && score - other >= 2)
    }
}

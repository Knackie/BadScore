public enum MatchPhase: Equatable, Sendable {
    case playing
    case setOver(winner: Side)
    case matchOver(winner: Side)
}

public enum MatchEvent: Equatable, Sendable {
    case interval
    case changeEnds
    case setPoint(Side)
    case setWon(Side)
    case matchWon(Side)
}

public struct SetScore: Codable, Equatable, Hashable, Sendable {
    public let me: Int
    public let opponent: Int

    public init(me: Int, opponent: Int) {
        self.me = me
        self.opponent = opponent
    }

    public var winner: Side { me > opponent ? .me : .opponent }
}

/// Un set est la liste de ses échanges : le score et le service s'en
/// déduisent, ce qui permet de retirer un point sans rien désynchroniser.
struct SetRecord: Codable, Equatable, Sendable {
    var firstServer: Side
    var rallies: [Side] = []
    /// Service imposé à la main (appui long), valable jusqu'au point suivant.
    var serverOverride: Side?
    var intervalReached = false

    func score(_ side: Side) -> Int {
        rallies.count { $0 == side }
    }

    var server: Side {
        serverOverride ?? rallies.last ?? firstServer
    }

    var total: SetScore {
        SetScore(me: score(.me), opponent: score(.opponent))
    }

    func winner(under rules: Rules) -> Side? {
        Side.allCases.first { rules.isWon(score($0), against: score($0.other)) }
    }
}

public struct Match: Codable, Equatable, Sendable {
    public let rules: Rules
    private var previousSets: [SetRecord] = []
    private var current: SetRecord

    public init(rules: Rules, firstServer: Side) {
        self.rules = rules
        self.current = SetRecord(firstServer: firstServer)
    }

    // MARK: Lecture

    public func score(_ side: Side) -> Int { current.score(side) }

    public var server: Side { current.server }

    /// Droite si le score du serveur est pair, gauche sinon.
    public var serviceCourt: ServiceCourt {
        score(server).isMultiple(of: 2) ? .right : .left
    }

    public func setsWon(_ side: Side) -> Int {
        finishedSets.count { $0.winner == side }
    }

    /// Sets terminés, y compris celui qui vient de finir.
    public var finishedSets: [SetScore] {
        previousSets.map(\.total) + (current.winner(under: rules) == nil ? [] : [current.total])
    }

    public var setNumber: Int { previousSets.count + 1 }

    public var phase: MatchPhase {
        guard let winner = current.winner(under: rules) else { return .playing }
        return setsWon(winner) >= rules.setsToWin
            ? .matchOver(winner: winner)
            : .setOver(winner: winner)
    }

    public var hasStarted: Bool {
        !previousSets.isEmpty || !current.rallies.isEmpty
    }

    private var isDecidingSet: Bool {
        setNumber == rules.setsToWin * 2 - 1
    }

    // MARK: Actions

    /// Ajoute un point. Ignoré si le set est terminé.
    @discardableResult
    public mutating func addPoint(_ side: Side) -> [MatchEvent] {
        guard phase == .playing else { return [] }
        current.rallies.append(side)
        current.serverOverride = nil

        switch phase {
        case .matchOver(let winner): return [.matchWon(winner)]
        case .setOver(let winner): return [.setWon(winner)]
        case .playing: break
        }

        var events: [MatchEvent] = []
        if !current.intervalReached, score(side) == rules.interval {
            current.intervalReached = true
            events.append(.interval)
            if isDecidingSet { events.append(.changeEnds) }
        }
        if rules.isWon(score(side) + 1, against: score(side.other)) {
            events.append(.setPoint(side))
        }
        return events
    }

    /// Retire le point le plus récent de ce joueur dans le set affiché.
    @discardableResult
    public mutating func removePoint(_ side: Side) -> Bool {
        guard let index = current.rallies.lastIndex(of: side) else { return false }
        current.rallies.remove(at: index)
        current.serverOverride = nil
        return true
    }

    public mutating func giveServe(to side: Side) {
        guard phase == .playing else { return }
        current.serverOverride = side
    }

    /// Lance le set suivant. Le gagnant du set sert en premier.
    @discardableResult
    public mutating func startNextSet() -> Bool {
        guard case .setOver(let winner) = phase else { return false }
        previousSets.append(current)
        current = SetRecord(firstServer: winner)
        return true
    }
}

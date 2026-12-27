import Foundation
import Observation
import ScoreKit

struct MatchResult: Codable, Identifiable, Hashable {
    let id: UUID
    let startedAt: Date
    let endedAt: Date
    let sets: [SetScore]
    /// Score du set en cours si le match a été arrêté avant la fin.
    let unfinishedSet: SetScore?

    var setsWonByMe: Int { sets.count { $0.winner == .me } }
    var setsWonByOpponent: Int { sets.count { $0.winner == .opponent } }
}

/// Match en cours et historique. Tout est écrit sur la montre à chaque geste,
/// pour reprendre au même score si l'app se ferme.
@MainActor
@Observable
final class MatchStore {
    private struct Saved: Codable {
        var current: Match?
        var startedAt: Date?
        var history: [MatchResult]
    }

    private(set) var current: Match?
    private(set) var startedAt: Date?
    private(set) var history: [MatchResult] = []

    private let fileURL: URL?

    /// `fileURL` nil : rien n'est lu ni écrit (tests d'interface).
    init(fileURL: URL?) {
        self.fileURL = fileURL
        load()
    }

    static var defaultFileURL: URL {
        URL.documentsDirectory.appending(path: "badscore.json")
    }

    // MARK: Déroulement

    func start(rules: Rules, firstServer: Side) {
        current = Match(rules: rules, firstServer: firstServer)
        startedAt = .now
        save()
    }

    func addPoint(_ side: Side) {
        guard current?.phase == .playing, let events = current?.addPoint(side) else { return }
        Haptics.play(pointFor: side, events: events)
        save()
    }

    func removePoint(_ side: Side) {
        guard current?.removePoint(side) == true else { return }
        Haptics.playMinusOne()
        save()
    }

    func giveServe(to side: Side) {
        guard current?.phase == .playing else { return }
        current?.giveServe(to: side)
        Haptics.playServe()
        save()
    }

    func startNextSet() {
        guard current?.startNextSet() == true else { return }
        Haptics.playServe()
        save()
    }

    /// Clôt le match et le range dans l'historique s'il a été joué.
    func finish() {
        if let match = current, let startedAt, match.hasStarted {
            let inProgress = SetScore(me: match.score(.me), opponent: match.score(.opponent))
            let isUnfinished = match.phase == .playing && inProgress.me + inProgress.opponent > 0
            history.insert(
                MatchResult(
                    id: UUID(),
                    startedAt: startedAt,
                    endedAt: .now,
                    sets: match.finishedSets,
                    unfinishedSet: isUnfinished ? inProgress : nil
                ),
                at: 0
            )
        }
        current = nil
        startedAt = nil
        save()
    }

    func deleteHistory(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) { history.remove(at: index) }
        save()
    }

    // MARK: Sauvegarde

    private func load() {
        guard let fileURL,
              let data = try? Data(contentsOf: fileURL),
              let saved = try? JSONDecoder().decode(Saved.self, from: data)
        else { return }
        current = saved.current
        startedAt = saved.startedAt
        history = saved.history
    }

    private func save() {
        guard let fileURL else { return }
        let saved = Saved(current: current, startedAt: startedAt, history: history)
        do {
            try JSONEncoder().encode(saved).write(to: fileURL, options: .atomic)
        } catch {
            print("Sauvegarde impossible : \(error)")
        }
    }
}

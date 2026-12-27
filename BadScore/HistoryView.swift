import ScoreKit
import SwiftUI

struct HistoryView: View {
    @Environment(MatchStore.self) private var store

    var body: some View {
        List {
            ForEach(store.history) { result in
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(title(for: result)).font(.headline)
                        Spacer()
                        Text("\(result.setsWonByMe)-\(result.setsWonByOpponent)")
                            .font(.headline.monospacedDigit())
                    }
                    Text(detail(for: result))
                        .font(.caption.monospacedDigit())
                    Text(result.startedAt, format: .dateTime.day().month().hour().minute())
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .onDelete { store.deleteHistory(at: $0) }
        }
        .navigationTitle("Historique")
    }

    private func title(for result: MatchResult) -> String {
        if result.setsWonByMe >= 2 { return "Gagné" }
        if result.setsWonByOpponent >= 2 { return "Perdu" }
        return "Arrêté"
    }

    private func detail(for result: MatchResult) -> String {
        var scores = result.sets.map { "\($0.me)-\($0.opponent)" }
        if let set = result.unfinishedSet { scores.append("(\(set.me)-\(set.opponent))") }
        return scores.joined(separator: "  ")
    }
}

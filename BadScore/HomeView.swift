import ScoreKit
import SwiftUI

struct HomeView: View {
    let onStart: (Rules, Side) -> Void

    @Environment(MatchStore.self) private var store
    @AppStorage("playTo21") private var playTo21 = false

    var body: some View {
        NavigationStack {
            List {
                Section("Qui sert ?") {
                    startButton("Moi", side: .me)
                    startButton("Adversaire", side: .opponent)
                }
                Section {
                    Toggle("Sets en 21", isOn: $playTo21)
                    if !store.history.isEmpty {
                        NavigationLink("Historique") { HistoryView() }
                    }
                } footer: {
                    Text(playTo21
                         ? "Ancien format, plafond à 30."
                         : "Sets en 15, plafond à 21.")
                }
            }
            .navigationTitle("BadScore")
        }
    }

    private func startButton(_ title: String, side: Side) -> some View {
        Button {
            onStart(playTo21 ? .twentyOne : .fifteen, side)
        } label: {
            Text(title)
                .font(.title3.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .listRowBackground(
            RoundedRectangle(cornerRadius: 12).fill(side.color)
        )
        .accessibilityIdentifier("serve-\(side.rawValue)")
    }
}

extension Side {
    var color: Color {
        switch self {
        case .me: Color(red: 0.07, green: 0.33, blue: 0.66)
        case .opponent: Color(red: 0.64, green: 0.29, blue: 0.04)
        }
    }

    var shortName: String {
        switch self {
        case .me: "MOI"
        case .opponent: "ADV"
        }
    }

    var spokenName: String {
        switch self {
        case .me: "moi"
        case .opponent: "adversaire"
        }
    }
}

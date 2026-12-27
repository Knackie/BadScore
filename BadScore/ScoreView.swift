import ScoreKit
import SwiftUI

struct ScoreView: View {
    let onFinish: () -> Void

    @Environment(MatchStore.self) private var store
    @State private var showsMenu = false

    /// Part de la hauteur de l'écran réservée aux touches -1.
    private let minusShare = 0.2

    var body: some View {
        if let match = store.current {
            GeometryReader { geometry in
                let insets = geometry.safeAreaInsets
                let fullWidth = geometry.size.width + insets.leading + insets.trailing
                let fullHeight = geometry.size.height + insets.top + insets.bottom
                VStack(spacing: 2) {
                    header(match)
                        .frame(height: max(insets.top - 10, 30))
                    middle(match)
                        .frame(maxHeight: .infinity)
                    minusBar(match)
                        .frame(height: fullHeight * minusShare)
                }
                // Occupe tout l'écran, bords compris : `ignoresSafeArea` laisse
                // ici une marge en bas qui agrandit la zone -1.
                .frame(width: fullWidth, height: fullHeight)
                .offset(x: -insets.leading, y: -insets.top)
            }
            .background(.black)
            .sheet(isPresented: $showsMenu) {
                MatchMenu(onFinish: onFinish)
            }
        }
    }

    // MARK: Haut

    /// L'heure est affichée par le système en haut à droite.
    private func header(_ match: Match) -> some View {
        HStack {
            Button { showsMenu = true } label: {
                Label(
                    "Sets \(match.setsWon(.me))-\(match.setsWon(.opponent))",
                    systemImage: "line.3.horizontal"
                )
                .font(.caption.weight(.semibold).monospacedDigit())
                .labelStyle(.titleAndIcon)
                .frame(maxHeight: .infinity)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("menu")
            Spacer()
        }
        .padding(.leading, 22)
    }

    // MARK: Milieu

    @ViewBuilder
    private func middle(_ match: Match) -> some View {
        switch match.phase {
        case .playing:
            HStack(spacing: 2) {
                scoreHalf(.me, match)
                    .handGestureShortcut(.primaryAction)
                scoreHalf(.opponent, match)
            }
        case .setOver(let winner):
            SetOverView(match: match, winner: winner, buttonTitle: "Set suivant") {
                store.startNextSet()
            }
        case .matchOver(let winner):
            SetOverView(match: match, winner: winner, buttonTitle: "Terminer", action: onFinish)
        }
    }

    private func scoreHalf(_ side: Side, _ match: Match) -> some View {
        Button {
            withAnimation(.snappy(duration: 0.15)) { store.addPoint(side) }
        } label: {
            ScoreHalfLabel(side: side, match: match)
        }
        .buttonStyle(TapOrHoldButtonStyle { store.giveServe(to: side) })
        .accessibilityIdentifier("plus-\(side.rawValue)")
        .accessibilityLabel("Plus un, \(side.spokenName)")
        .accessibilityValue("\(match.score(side))")
        .accessibilityAction(named: "Donner le service") { store.giveServe(to: side) }
    }

    // MARK: Bas

    private func minusBar(_ match: Match) -> some View {
        HStack(spacing: 2) {
            ForEach([Side.me, .opponent], id: \.self) { side in
                Button {
                    withAnimation(.snappy(duration: 0.15)) { store.removePoint(side) }
                } label: {
                    Text("-1")
                        .font(.title3.weight(.bold).monospacedDigit())
                        .foregroundStyle(match.score(side) == 0 ? .secondary : .primary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(side.color.opacity(0.4), ignoresSafeAreaEdges: [])
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("minus-\(side.rawValue)")
                .accessibilityLabel("Moins un, \(side.spokenName)")
            }
        }
    }
}

private struct ScoreHalfLabel: View {
    let side: Side
    let match: Match

    private var isServing: Bool { match.server == side }

    var body: some View {
        VStack(spacing: 0) {
            Text(side.shortName)
                .font(.caption.weight(.semibold))
            Text("\(match.score(side))")
                .font(.system(size: 76, weight: .bold, design: .rounded).monospacedDigit())
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .contentTransition(.numericText())
                .frame(maxHeight: .infinity)
            HStack(spacing: 4) {
                Circle().frame(width: 8, height: 8)
                Text(match.serviceCourt == .right ? "à droite" : "à gauche")
                    .font(.caption2.weight(.semibold))
            }
            .foregroundStyle(.yellow)
            .opacity(isServing ? 1 : 0)
        }
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(side.color, ignoresSafeAreaEdges: [])
        .contentShape(.rect)
    }
}

/// Toucher déclenche le bouton, garder appuyé déclenche `onHold`.
private struct TapOrHoldButtonStyle: PrimitiveButtonStyle {
    let onHold: () -> Void

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onTapGesture { configuration.trigger() }
            .onLongPressGesture(minimumDuration: 0.5, perform: onHold)
    }
}

private struct SetOverView: View {
    let match: Match
    let winner: Side
    let buttonTitle: String
    let action: () -> Void

    private var title: String {
        if case .matchOver = match.phase {
            return winner == .me ? "Match gagné" : "Match perdu"
        }
        return winner == .me ? "Set gagné" : "Set perdu"
    }

    var body: some View {
        VStack(spacing: 6) {
            Text(title).font(.headline)
            Text(match.finishedSets.map { "\($0.me)-\($0.opponent)" }.joined(separator: "  "))
                .font(.title3.weight(.bold).monospacedDigit())
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .accessibilityIdentifier("sets")
            Button(buttonTitle, action: action)
                .buttonStyle(.borderedProminent)
                .tint(winner.color)
                .accessibilityIdentifier("next")
        }
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct MatchMenu: View {
    let onFinish: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 8) {
            Button("Reprendre") { dismiss() }
            Button("Arrêter le match", role: .destructive) {
                dismiss()
                onFinish()
            }
            .accessibilityIdentifier("stop")
        }
    }
}

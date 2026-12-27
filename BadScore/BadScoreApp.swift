import SwiftUI

@main
struct BadScoreApp: App {
    @State private var store: MatchStore
    private let workout: WorkoutManager

    init() {
        let isUITest = ProcessInfo.processInfo.arguments.contains("-uitest")
        _store = State(initialValue: MatchStore(fileURL: isUITest ? nil : MatchStore.defaultFileURL))
        workout = WorkoutManager(isEnabled: !isUITest)
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if store.current == nil {
                    HomeView { rules, firstServer in
                        store.start(rules: rules, firstServer: firstServer)
                        Task { await workout.start() }
                    }
                } else {
                    ScoreView {
                        store.finish()
                        Task { await workout.end() }
                    }
                }
            }
            .environment(store)
            .task {
                if store.current != nil { await workout.resume() }
            }
        }
    }
}

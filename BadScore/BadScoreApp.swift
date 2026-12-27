import SwiftUI

@main
struct BadScoreApp: App {
    @State private var store: MatchStore
    private let workout: WorkoutManager

    init() {
        let arguments = ProcessInfo.processInfo.arguments
        let isUITest = arguments.contains("-uitest")
        let fileURL = isUITest ? MatchStore.uiTestFileURL : MatchStore.defaultFileURL
        if arguments.contains("-reset"), isUITest {
            try? FileManager.default.removeItem(at: fileURL)
        }
        _store = State(initialValue: MatchStore(fileURL: fileURL))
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

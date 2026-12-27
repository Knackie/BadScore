import Foundation
import HealthKit

/// Enregistre le match comme séance de badminton. La séance garde aussi le
/// score à l'écran quand on lève le poignet. Si Santé est refusé ou
/// indisponible, le comptage continue sans séance.
@MainActor
final class WorkoutManager {
    private let healthStore = HKHealthStore()
    private let isEnabled: Bool
    private var session: HKWorkoutSession?
    private var builder: HKLiveWorkoutBuilder?

    init(isEnabled: Bool) {
        self.isEnabled = isEnabled && HKHealthStore.isHealthDataAvailable()
    }

    func start() async {
        guard isEnabled, session == nil else { return }
        do {
            try await requestAuthorization()
            let configuration = HKWorkoutConfiguration()
            configuration.activityType = .badminton
            configuration.locationType = .indoor
            let session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            let builder = session.associatedWorkoutBuilder()
            builder.dataSource = HKLiveWorkoutDataSource(
                healthStore: healthStore,
                workoutConfiguration: configuration
            )
            self.session = session
            self.builder = builder
            let startDate = Date.now
            session.startActivity(with: startDate)
            try await builder.beginCollection(at: startDate)
        } catch {
            print("Séance indisponible : \(error)")
            session?.end()
            session = nil
            builder = nil
        }
    }

    /// Après une fermeture en plein match : reprend la séance encore active,
    /// ou en démarre une nouvelle.
    func resume() async {
        guard isEnabled, session == nil else { return }
        if let recovered = try? await healthStore.recoverActiveWorkoutSession() {
            session = recovered
            builder = recovered.associatedWorkoutBuilder()
        } else {
            await start()
        }
    }

    func end() async {
        guard let session, let builder else { return }
        self.session = nil
        self.builder = nil
        let endDate = Date.now
        session.end()
        do {
            try await builder.endCollection(at: endDate)
            _ = try await builder.finishWorkout()
        } catch {
            print("Séance non enregistrée : \(error)")
        }
    }

    private func requestAuthorization() async throws {
        try await healthStore.requestAuthorization(
            toShare: [HKQuantityType.workoutType()],
            read: [HKQuantityType(.heartRate), HKQuantityType(.activeEnergyBurned)]
        )
    }
}

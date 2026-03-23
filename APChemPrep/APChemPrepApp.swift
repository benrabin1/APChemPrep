import SwiftUI
import SwiftData

@main
struct APChemPrepApp: App {

    // The ModelContainer holds all four SwiftData model types.
    // It must list every @Model class the app uses.
    let container: ModelContainer

    init() {
        do {
            let schema = Schema([
                Topic.self,
                Flashcard.self,
                PracticeQuestion.self,
                UserProgress.self
            ])
            let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    // Seed the database the very first time the app launches
                    SeedManager.seedIfNeeded(context: container.mainContext)
                }
        }
        .modelContainer(container)
    }
}

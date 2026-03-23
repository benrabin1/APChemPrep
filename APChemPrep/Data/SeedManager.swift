import SwiftData
import Foundation

// SeedManager ensures the database is only seeded once.
// It uses UserDefaults to track whether seeding has happened.
struct SeedManager {

    private static let hasSeededKey = "hasSeededDatabase"

    // Call this on app launch. If the database hasn't been seeded yet, it seeds it now.
    static func seedIfNeeded(context: ModelContext) {
        let hasSeeded = UserDefaults.standard.bool(forKey: hasSeededKey)
        guard !hasSeeded else { return }

        DataLoader.seedDatabase(context: context)
        UserDefaults.standard.set(true, forKey: hasSeededKey)
        print("Database seeded successfully.")
    }

    // Call this during development to wipe everything and re-seed.
    // Remove this function (or don't call it) in production.
    static func resetAndReseed(context: ModelContext) {
        UserDefaults.standard.removeObject(forKey: hasSeededKey)

        // Delete all existing data
        try? context.delete(model: Topic.self)
        try? context.delete(model: Flashcard.self)
        try? context.delete(model: PracticeQuestion.self)
        try? context.delete(model: UserProgress.self)

        seedIfNeeded(context: context)
    }
}

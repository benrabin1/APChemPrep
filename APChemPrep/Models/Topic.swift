import SwiftData
import Foundation

// TopicSection is a plain Codable struct (not a @Model) because
// we never need to query sections independently — they always travel with their Topic.
struct TopicSection: Codable {
    var title: String
    var body: String
    var keyTerms: [String]
}

@Model
class Topic {
    var id: UUID
    var unitNumber: Int           // 1–9
    var title: String
    var unitDescription: String
    var colorHex: String          // e.g. "#4A90D9" — used for color coding in the UI

    // SwiftData stores Codable arrays as encoded blobs inside the parent model
    var sections: [TopicSection]

    @Relationship(deleteRule: .cascade)
    var flashcards: [Flashcard] = []

    @Relationship(deleteRule: .cascade)
    var questions: [PracticeQuestion] = []

    init(
        id: UUID = UUID(),
        unitNumber: Int,
        title: String,
        unitDescription: String,
        colorHex: String,
        sections: [TopicSection]
    ) {
        self.id = id
        self.unitNumber = unitNumber
        self.title = title
        self.unitDescription = unitDescription
        self.colorHex = colorHex
        self.sections = sections
    }

    // How many flashcards in this deck are due for review right now
    var dueFlashcardCount: Int {
        let now = Date()
        return flashcards.filter { $0.nextReviewDate <= now }.count
    }
}

import SwiftData
import Foundation

@Model
class Flashcard {
    var id: UUID
    var front: String        // The question / term shown first
    var back: String         // The answer / definition revealed on flip
    var topicID: UUID        // Which topic (unit) this card belongs to

    // --- Spaced Repetition (SM-2 algorithm) fields ---
    // interval: number of days until the next review
    var interval: Int
    // easeFactor: multiplier applied to the interval after each correct answer
    // Starts at 2.5, decreases when answers are hard, minimum 1.3
    var easeFactor: Double
    // repetitions: how many times in a row the user answered correctly
    var repetitions: Int
    // nextReviewDate: the absolute date when this card should appear again
    var nextReviewDate: Date
    var lastReviewDate: Date?

    init(id: UUID = UUID(), front: String, back: String, topicID: UUID) {
        self.id = id
        self.front = front
        self.back = back
        self.topicID = topicID
        self.interval = 1
        self.easeFactor = 2.5
        self.repetitions = 0
        self.nextReviewDate = Date()  // Due immediately when first created
        self.lastReviewDate = nil
    }
}

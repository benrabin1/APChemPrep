import SwiftData
import Foundation
import Observation

// Manages an active flashcard study session.
// Holds the current queue of cards and applies the SM-2 spaced repetition algorithm.
@Observable
class FlashcardSessionViewModel {

    // The cards still to be reviewed in this session
    private(set) var queue: [Flashcard] = []
    private(set) var currentIndex: Int = 0
    private(set) var sessionComplete: Bool = false
    private(set) var reviewedCount: Int = 0
    private var sessionStartTime: Date = Date()

    var currentCard: Flashcard? {
        guard currentIndex < queue.count else { return nil }
        return queue[currentIndex]
    }

    var progress: Double {
        guard !queue.isEmpty else { return 1.0 }
        return Double(reviewedCount) / Double(reviewedCount + queue.count - currentIndex)
    }

    // Load all cards that are due today for a given topic
    func startSession(for topic: Topic, context: ModelContext) {
        let now = Date()
        let topicID = topic.id
        let descriptor = FetchDescriptor<Flashcard>(
            predicate: #Predicate { card in
                card.topicID == topicID && card.nextReviewDate <= now
            },
            sortBy: [SortDescriptor(\.nextReviewDate)]
        )
        queue = (try? context.fetch(descriptor)) ?? []
        currentIndex = 0
        reviewedCount = 0
        sessionComplete = queue.isEmpty
        sessionStartTime = Date()
    }

    // The user rated the current card.
    // quality: 0 = Again, 1 = Hard, 2 = Good, 3 = Easy
    func rateCard(quality: Int) {
        guard let card = currentCard else { return }

        updateCard(card, quality: quality)
        reviewedCount += 1

        if quality < 2 {
            // "Again" or "Hard" — put the card back at the end of the queue
            // so the user sees it again this session
            queue.append(card)
        }

        currentIndex += 1

        if currentIndex >= queue.count {
            sessionComplete = true
        }
    }

    // Returns the duration of the session so far
    func sessionDuration() -> TimeInterval {
        return Date().timeIntervalSince(sessionStartTime)
    }

    // SM-2 algorithm: update the card's scheduling fields based on how well the user remembered it
    private func updateCard(_ card: Flashcard, quality: Int) {
        if quality < 2 {
            // Wrong or very hard — reset the schedule and show again soon
            card.repetitions = 0
            card.interval = 1
        } else {
            // Correct — advance the schedule
            switch card.repetitions {
            case 0:
                card.interval = 1
            case 1:
                card.interval = 6
            default:
                // Each subsequent correct answer multiplies the gap
                card.interval = Int(Double(card.interval) * card.easeFactor)
            }
            card.repetitions += 1
        }

        // Adjust ease factor: easy answers make the factor go up, hard ones bring it down
        let delta = 0.1 - Double(3 - quality) * (0.08 + Double(3 - quality) * 0.02)
        card.easeFactor = max(1.3, card.easeFactor + delta)  // Never below 1.3

        card.lastReviewDate = Date()
        card.nextReviewDate = Calendar.current.date(
            byAdding: .day,
            value: card.interval,
            to: Date()
        ) ?? Date()
    }
}

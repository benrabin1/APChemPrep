import SwiftData
import Foundation
import Observation

// Computes aggregate stats shown on the Progress tab.
// Reads from SwiftData but doesn't write — all mutations happen in session ViewModels.
@Observable
class ProgressViewModel {

    // Called to compute the accuracy for a given topic's questions
    func topicAccuracy(for topic: Topic) -> Double {
        let attempted = topic.questions.filter { $0.timesAttempted > 0 }
        guard !attempted.isEmpty else { return 0 }
        let correct = attempted.reduce(0) { $0 + $1.timesCorrect }
        let total = attempted.reduce(0) { $0 + $1.timesAttempted }
        return total > 0 ? Double(correct) / Double(total) : 0
    }

    // Overall accuracy across all questions in all topics
    func overallAccuracy(topics: [Topic]) -> Double {
        let allQuestions = topics.flatMap { $0.questions }
        let attempted = allQuestions.filter { $0.timesAttempted > 0 }
        guard !attempted.isEmpty else { return 0 }
        let correct = attempted.reduce(0) { $0 + $1.timesCorrect }
        let total = attempted.reduce(0) { $0 + $1.timesAttempted }
        return total > 0 ? Double(correct) / Double(total) : 0
    }

    // Topics where accuracy is below 50% — these are the "weak areas"
    func weakTopics(from topics: [Topic]) -> [Topic] {
        topics.filter { topic in
            let accuracy = topicAccuracy(for: topic)
            let hasAttempts = topic.questions.contains { $0.timesAttempted > 0 }
            return hasAttempts && accuracy < 0.5
        }
    }

    // How many flashcards across all topics are due today
    func totalDueFlashcards(from topics: [Topic]) -> Int {
        topics.reduce(0) { $0 + $1.dueFlashcardCount }
    }

    // Format a time interval as a human-readable string like "3m 42s"
    func formatDuration(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }
}

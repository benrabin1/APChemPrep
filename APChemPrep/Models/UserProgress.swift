import SwiftData
import Foundation

// StudySession is a Codable value type stored as a blob inside UserProgress.
// It records each completed study session for the history view.
struct StudySession: Codable {
    var date: Date
    var topicID: UUID
    var topicTitle: String      // Stored so we can show it without a join
    var sessionType: String     // "flashcard" or "practice"
    var score: Int?             // nil for flashcard sessions (no score)
    var totalItems: Int         // Cards reviewed or questions answered
    var duration: TimeInterval  // Seconds the session took
}

@Model
class UserProgress {
    var id: UUID
    var currentStreak: Int       // How many consecutive days the user has studied
    var longestStreak: Int
    var lastStudyDate: Date?

    var totalFlashcardsReviewed: Int
    var totalQuestionsAnswered: Int
    var totalQuestionsCorrect: Int

    // Full history of past sessions
    var studySessions: [StudySession]

    init() {
        self.id = UUID()
        self.currentStreak = 0
        self.longestStreak = 0
        self.lastStudyDate = nil
        self.totalFlashcardsReviewed = 0
        self.totalQuestionsAnswered = 0
        self.totalQuestionsCorrect = 0
        self.studySessions = []
    }

    // Call this after every study session to maintain the streak counter
    func recordStudyToday() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        if let last = lastStudyDate {
            let lastDay = calendar.startOfDay(for: last)
            let daysBetween = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0

            if daysBetween == 1 {
                // Studied yesterday — extend the streak
                currentStreak += 1
            } else if daysBetween > 1 {
                // Missed a day — reset
                currentStreak = 1
            }
            // daysBetween == 0 means already studied today, don't change streak
        } else {
            // First time ever studying
            currentStreak = 1
        }

        longestStreak = max(longestStreak, currentStreak)
        lastStudyDate = Date()
    }
}

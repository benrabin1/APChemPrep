import SwiftData
import Foundation
import Observation

// Manages an active practice (multiple choice) session.
// Tracks score, current question, and records results back to SwiftData.
@Observable
class PracticeSessionViewModel {

    private(set) var questions: [PracticeQuestion] = []
    private(set) var currentIndex: Int = 0
    private(set) var selectedAnswerIndex: Int? = nil  // nil means not yet answered
    private(set) var score: Int = 0
    private(set) var isFinished: Bool = false
    private var sessionStartTime: Date = Date()

    var currentQuestion: PracticeQuestion? {
        guard currentIndex < questions.count else { return nil }
        return questions[currentIndex]
    }

    var progress: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(currentIndex) / Double(questions.count)
    }

    var answeredCorrectly: Bool? {
        guard let selected = selectedAnswerIndex, let q = currentQuestion else { return nil }
        return selected == q.correctIndex
    }

    // Start a session for a specific topic. Pass nil topicID for a mixed-mode session.
    func startSession(topicID: UUID?, allQuestions: [PracticeQuestion], questionCount: Int = 10) {
        var pool = topicID == nil ? allQuestions : allQuestions.filter { $0.topicID == topicID }
        pool.shuffle()
        questions = Array(pool.prefix(questionCount))
        currentIndex = 0
        selectedAnswerIndex = nil
        score = 0
        isFinished = false
        sessionStartTime = Date()
    }

    // Called when the user taps an answer choice
    func selectAnswer(_ index: Int) {
        guard selectedAnswerIndex == nil, let q = currentQuestion else { return }

        selectedAnswerIndex = index
        let correct = index == q.correctIndex

        // Update the question's stats in SwiftData
        q.timesAttempted += 1
        if correct {
            q.timesCorrect += 1
            score += 1
        }
        q.lastAttemptDate = Date()
    }

    // Move to the next question (called after user reviews explanation)
    func advance() {
        currentIndex += 1
        selectedAnswerIndex = nil

        if currentIndex >= questions.count {
            isFinished = true
        }
    }

    // Build a StudySession record after the session ends
    func makeStudySession(topicID: UUID, topicTitle: String) -> StudySession {
        StudySession(
            date: Date(),
            topicID: topicID,
            topicTitle: topicTitle,
            sessionType: "practice",
            score: score,
            totalItems: questions.count,
            duration: Date().timeIntervalSince(sessionStartTime)
        )
    }

    var accuracyPercent: Int {
        guard !questions.isEmpty else { return 0 }
        return Int((Double(score) / Double(questions.count)) * 100)
    }

    // Which questions did the user get wrong?
    var incorrectQuestions: [PracticeQuestion] {
        questions.filter { $0.lastAttemptDate != nil && $0.accuracyRate < 1.0 }
    }
}

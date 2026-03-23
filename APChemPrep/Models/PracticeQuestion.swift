import SwiftData
import Foundation

@Model
class PracticeQuestion {
    var id: UUID
    var topicID: UUID
    var questionText: String
    var choices: [String]      // Always 4 choices
    var correctIndex: Int      // Index (0–3) of the correct choice
    var explanation: String    // Shown to the user after they answer
    var difficulty: String     // "easy", "medium", or "hard"

    // Tracks how the user has done on this specific question over time
    var timesAttempted: Int
    var timesCorrect: Int
    var lastAttemptDate: Date?

    init(
        id: UUID = UUID(),
        topicID: UUID,
        questionText: String,
        choices: [String],
        correctIndex: Int,
        explanation: String,
        difficulty: String = "medium"
    ) {
        self.id = id
        self.topicID = topicID
        self.questionText = questionText
        self.choices = choices
        self.correctIndex = correctIndex
        self.explanation = explanation
        self.difficulty = difficulty
        self.timesAttempted = 0
        self.timesCorrect = 0
        self.lastAttemptDate = nil
    }

    // What fraction of attempts were correct (0.0 to 1.0)
    var accuracyRate: Double {
        guard timesAttempted > 0 else { return 0 }
        return Double(timesCorrect) / Double(timesAttempted)
    }
}

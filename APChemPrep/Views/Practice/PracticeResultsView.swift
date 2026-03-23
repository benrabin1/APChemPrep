import SwiftUI

struct PracticeResultsView: View {
    let score: Int
    let total: Int
    let topicTitle: String
    let incorrectQuestions: [PracticeQuestion]
    let onDone: () -> Void

    var accuracy: Double {
        guard total > 0 else { return 0 }
        return Double(score) / Double(total)
    }

    var grade: String {
        switch accuracy {
        case 0.9...: return "5"
        case 0.75...: return "4"
        case 0.6...: return "3"
        case 0.45...: return "2"
        default: return "1"
        }
    }

    var gradeColor: Color {
        switch accuracy {
        case 0.75...: return .green
        case 0.6...: return .blue
        case 0.45...: return .orange
        default: return .red
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                // Score ring
                VStack(spacing: 12) {
                    ProgressRingView(progress: accuracy, color: gradeColor, lineWidth: 14, size: 120)

                    Text("\(score) / \(total) correct")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text("\(Int(accuracy * 100))% accuracy")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    // AP-style score prediction
                    HStack(spacing: 4) {
                        Text("Predicted AP Score:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(grade)
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(gradeColor)
                    }
                }
                .padding(.top)

                // Encouragement message
                Text(encouragementMessage)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                // Missed questions (if any)
                if !incorrectQuestions.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Review These Questions")
                            .font(.headline)
                            .padding(.horizontal)

                        ForEach(incorrectQuestions) { q in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(q.questionText)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .lineLimit(3)

                                Text("Correct: \(q.choices[q.correctIndex])")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                    }
                }

                Button("Done", action: onDone)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding(.horizontal, 40)
                    .padding(.bottom)
            }
        }
        .navigationTitle("Results")
        .navigationBarBackButtonHidden(true)
    }

    private var encouragementMessage: String {
        switch accuracy {
        case 0.9...: return "Excellent work! You have a strong grasp of \(topicTitle)."
        case 0.75...: return "Great job! Keep reviewing to lock in the details."
        case 0.6...: return "Good effort. Focus on the questions you missed."
        case 0.45...: return "Keep practicing — review the topic content and try again."
        default: return "This topic needs more study. Try the flashcards first."
        }
    }
}

import SwiftUI

// Shows a single multiple choice question with four answer buttons.
// After the user taps an answer, it highlights correct/wrong and shows an explanation.
struct QuestionView: View {
    let question: PracticeQuestion
    let selectedIndex: Int?          // nil = not yet answered
    let onSelect: (Int) -> Void      // Called when the user picks an answer

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Question text
                Text(question.questionText)
                    .font(.body)
                    .fontWeight(.medium)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)

                // Difficulty badge
                HStack {
                    Text(question.difficulty.capitalized)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(difficultyColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(difficultyColor.opacity(0.15))
                        .cornerRadius(6)
                    Spacer()
                }

                // Answer choices
                VStack(spacing: 10) {
                    ForEach(question.choices.indices, id: \.self) { i in
                        answerButton(index: i, text: question.choices[i])
                    }
                }

                // Explanation — shown after answering
                if selectedIndex != nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Explanation")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)

                        Text(question.explanation)
                            .font(.body)
                    }
                    .padding()
                    .background(Color(.tertiarySystemBackground))
                    .cornerRadius(12)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .padding()
        }
        .animation(.easeInOut(duration: 0.25), value: selectedIndex)
    }

    private func answerButton(index: Int, text: String) -> some View {
        let isSelected = selectedIndex == index
        let isCorrect = index == question.correctIndex
        let hasAnswered = selectedIndex != nil

        var backgroundColor: Color {
            if !hasAnswered { return Color(.secondarySystemBackground) }
            if isCorrect { return .green.opacity(0.2) }
            if isSelected && !isCorrect { return .red.opacity(0.2) }
            return Color(.secondarySystemBackground)
        }

        var borderColor: Color {
            if !hasAnswered { return .clear }
            if isCorrect { return .green }
            if isSelected && !isCorrect { return .red }
            return .clear
        }

        return Button {
            if selectedIndex == nil {
                onSelect(index)
            }
        } label: {
            HStack(spacing: 12) {
                // Letter label (A, B, C, D)
                Text(["A", "B", "C", "D"][index])
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .frame(width: 28, height: 28)
                    .background(hasAnswered && isCorrect ? Color.green : Color.accentColor.opacity(0.15))
                    .foregroundColor(hasAnswered && isCorrect ? .white : .accentColor)
                    .clipShape(Circle())

                Text(text)
                    .font(.body)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)

                Spacer()

                // Checkmark or X icon after answering
                if hasAnswered {
                    if isCorrect {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                    } else if isSelected {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.red)
                    }
                }
            }
            .padding(12)
            .background(backgroundColor)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: 2)
            )
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
        .disabled(selectedIndex != nil)
    }

    private var difficultyColor: Color {
        switch question.difficulty {
        case "easy": return .green
        case "hard": return .red
        default: return .orange
        }
    }
}

import SwiftUI
import SwiftData

struct PracticeSessionView: View {
    let topic: Topic?     // nil = mixed mode (all topics)
    let allQuestions: [PracticeQuestion]

    @Environment(\.dismiss) private var dismiss
    @Query private var progressRecords: [UserProgress]

    @State private var viewModel = PracticeSessionViewModel()
    @State private var showResults = false

    var sessionTopicTitle: String {
        topic?.title ?? "Mixed Mode"
    }

    var body: some View {
        Group {
            if showResults {
                PracticeResultsView(
                    score: viewModel.score,
                    total: viewModel.questions.count,
                    topicTitle: sessionTopicTitle,
                    incorrectQuestions: viewModel.incorrectQuestions
                ) {
                    recordSession()
                    dismiss()
                }
            } else if let question = viewModel.currentQuestion {
                VStack(spacing: 0) {
                    // Progress bar + question counter
                    VStack(spacing: 4) {
                        ProgressView(value: viewModel.progress)
                            .tint(topic.map { Color(hex: $0.colorHex) } ?? .accentColor)
                            .padding(.horizontal)

                        Text("Question \(viewModel.currentIndex + 1) of \(viewModel.questions.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top)

                    QuestionView(
                        question: question,
                        selectedIndex: viewModel.selectedAnswerIndex
                    ) { index in
                        viewModel.selectAnswer(index)
                    }

                    // Next button — visible after answering
                    if viewModel.selectedAnswerIndex != nil {
                        Button(viewModel.currentIndex + 1 < viewModel.questions.count ? "Next Question" : "See Results") {
                            if viewModel.currentIndex + 1 < viewModel.questions.count {
                                viewModel.advance()
                            } else {
                                viewModel.advance()
                                showResults = true
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .padding()
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: viewModel.selectedAnswerIndex)
            } else {
                EmptyStateView(
                    systemImage: "questionmark.circle",
                    title: "No Questions",
                    subtitle: "There are no questions for this topic yet."
                )
            }
        }
        .navigationTitle(sessionTopicTitle)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.startSession(topicID: topic?.id, allQuestions: allQuestions)
        }
    }

    private func recordSession() {
        guard let progress = progressRecords.first else { return }
        let topicID = topic?.id ?? UUID()
        let session = viewModel.makeStudySession(topicID: topicID, topicTitle: sessionTopicTitle)
        progress.studySessions.append(session)
        progress.totalQuestionsAnswered += viewModel.questions.count
        progress.totalQuestionsCorrect += viewModel.score
        progress.recordStudyToday()
    }
}

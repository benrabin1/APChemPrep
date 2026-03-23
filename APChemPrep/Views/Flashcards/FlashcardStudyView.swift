import SwiftUI
import SwiftData

struct FlashcardStudyView: View {
    let topic: Topic
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var progressRecords: [UserProgress]

    @State private var viewModel = FlashcardSessionViewModel()
    @State private var isFlipped = false

    var userProgress: UserProgress? { progressRecords.first }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.sessionComplete {
                    sessionCompleteView
                } else if let card = viewModel.currentCard {
                    studyView(card: card)
                } else {
                    EmptyStateView(
                        systemImage: "checkmark.circle.fill",
                        title: "All caught up!",
                        subtitle: "No cards due right now."
                    )
                }
            }
            .navigationTitle(topic.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .onAppear {
            viewModel.startSession(for: topic, context: context)
        }
    }

    // MARK: — Study view (card + rating buttons)
    private func studyView(card: Flashcard) -> some View {
        VStack(spacing: 24) {
            // Progress bar
            ProgressView(value: viewModel.progress)
                .padding(.horizontal)
                .tint(Color(hex: topic.colorHex))

            Text("Tap the card to reveal the answer")
                .font(.caption)
                .foregroundColor(.secondary)

            // The flip card
            CardFlipView(isFlipped: $isFlipped) {
                flashcardFace(text: card.front, isFront: true)
            } back: {
                flashcardFace(text: card.back, isFront: false)
            }
            .padding(.horizontal)

            // Rating buttons — only show after the card is flipped
            if isFlipped {
                ratingButtons
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            Spacer()
        }
        .padding(.top)
        .animation(.easeInOut(duration: 0.3), value: isFlipped)
        .onChange(of: viewModel.currentCard?.id) {
            // Reset flip state when moving to the next card
            isFlipped = false
        }
    }

    private func flashcardFace(text: String, isFront: Bool) -> some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(isFront ? Color(hex: topic.colorHex).gradient : Color.green.gradient)
            .overlay(
                VStack(spacing: 8) {
                    Text(isFront ? "Question" : "Answer")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white.opacity(0.8))

                    Text(text)
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                }
            )
            .frame(height: 260)
    }

    private var ratingButtons: some View {
        VStack(spacing: 8) {
            Text("How well did you remember?")
                .font(.caption)
                .foregroundColor(.secondary)

            HStack(spacing: 8) {
                ratingButton(label: "Again", color: .red, quality: 0)
                ratingButton(label: "Hard", color: .orange, quality: 1)
                ratingButton(label: "Good", color: .blue, quality: 2)
                ratingButton(label: "Easy", color: .green, quality: 3)
            }
            .padding(.horizontal)
        }
    }

    private func ratingButton(label: String, color: Color, quality: Int) -> some View {
        Button {
            viewModel.rateCard(quality: quality)
            recordProgress(quality: quality)
        } label: {
            Text(label)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(color)
                .cornerRadius(12)
        }
    }

    // MARK: — Session complete view
    private var sessionCompleteView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "star.fill")
                .font(.system(size: 60))
                .foregroundColor(.yellow)

            Text("Session Complete!")
                .font(.title)
                .fontWeight(.bold)

            Text("You reviewed \(viewModel.reviewedCount) cards from \(topic.title).")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Button("Done") { dismiss() }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.horizontal, 40)

            Spacer()
        }
    }

    private func recordProgress(quality: Int) {
        guard let progress = userProgress else { return }
        progress.totalFlashcardsReviewed += 1

        if viewModel.sessionComplete {
            let session = StudySession(
                date: Date(),
                topicID: topic.id,
                topicTitle: topic.title,
                sessionType: "flashcard",
                score: nil,
                totalItems: viewModel.reviewedCount,
                duration: viewModel.sessionDuration()
            )
            progress.studySessions.append(session)
            progress.recordStudyToday()
        }
    }
}

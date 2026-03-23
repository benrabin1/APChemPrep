import SwiftUI

// A single row in the flashcard deck list, showing one topic's deck.
struct FlashcardRowView: View {
    let topic: Topic

    var body: some View {
        HStack(spacing: 12) {
            TopicBadgeView(unitNumber: topic.unitNumber, colorHex: topic.colorHex)

            VStack(alignment: .leading, spacing: 2) {
                Text(topic.title)
                    .font(.headline)

                Text("\(topic.flashcards.count) cards total")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Due count badge — shown in orange/red if there are cards to review
            if topic.dueFlashcardCount > 0 {
                Text("\(topic.dueFlashcardCount) due")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.orange)
                    .cornerRadius(8)
            } else {
                Text("All done")
                    .font(.caption)
                    .foregroundColor(.green)
            }
        }
        .padding(.vertical, 4)
    }
}

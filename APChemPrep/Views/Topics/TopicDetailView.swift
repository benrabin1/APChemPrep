import SwiftUI

struct TopicDetailView: View {
    let topic: Topic

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header card
                VStack(alignment: .leading, spacing: 8) {
                    TopicBadgeView(unitNumber: topic.unitNumber, colorHex: topic.colorHex)
                    Text(topic.title)
                        .font(.title2)
                        .fontWeight(.bold)
                    Text(topic.unitDescription)
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(16)
                .padding(.horizontal)

                // Stats row
                HStack(spacing: 0) {
                    statItem(value: "\(topic.flashcards.count)", label: "Flashcards")
                    Divider().frame(height: 40)
                    statItem(value: "\(topic.questions.count)", label: "Questions")
                    Divider().frame(height: 40)
                    statItem(value: "\(topic.dueFlashcardCount)", label: "Due Today")
                }
                .padding(.horizontal)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
                .padding(.horizontal)

                // Expandable content sections
                VStack(spacing: 0) {
                    ForEach(topic.sections.indices, id: \.self) { i in
                        TopicSectionView(section: topic.sections[i])
                            .padding(.horizontal)
                            .padding(.vertical, 4)

                        if i < topic.sections.count - 1 {
                            Divider().padding(.horizontal)
                        }
                    }
                }
                .background(Color(.secondarySystemBackground))
                .cornerRadius(16)
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle("Unit \(topic.unitNumber)")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
    }
}

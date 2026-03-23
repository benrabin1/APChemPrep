import SwiftUI
import SwiftData

struct FlashcardDeckListView: View {
    @Query(sort: \Topic.unitNumber) private var topics: [Topic]
    @State private var selectedTopic: Topic? = nil

    var totalDue: Int {
        topics.reduce(0) { $0 + $1.dueFlashcardCount }
    }

    var body: some View {
        NavigationStack {
            Group {
                if topics.isEmpty {
                    EmptyStateView(
                        systemImage: "rectangle.on.rectangle",
                        title: "No Decks Yet",
                        subtitle: "Content is still loading."
                    )
                } else {
                    List(topics) { topic in
                        Button {
                            selectedTopic = topic
                        } label: {
                            FlashcardRowView(topic: topic)
                        }
                        .buttonStyle(.plain)
                        .disabled(topic.dueFlashcardCount == 0)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Flashcards")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if totalDue > 0 {
                    ToolbarItem(placement: .topBarTrailing) {
                        Text("\(totalDue) due today")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
            .sheet(item: $selectedTopic) { topic in
                FlashcardStudyView(topic: topic)
            }
        }
    }
}

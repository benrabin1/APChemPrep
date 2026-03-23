import SwiftUI
import SwiftData

struct TopicListView: View {
    @Query(sort: \Topic.unitNumber) private var topics: [Topic]

    var body: some View {
        NavigationStack {
            Group {
                if topics.isEmpty {
                    EmptyStateView(
                        systemImage: "book.closed",
                        title: "No Topics Yet",
                        subtitle: "Content is loading. Try restarting the app."
                    )
                } else {
                    List(topics) { topic in
                        NavigationLink(destination: TopicDetailView(topic: topic)) {
                            topicRow(topic)
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("AP Chemistry")
        }
    }

    private func topicRow(_ topic: Topic) -> some View {
        HStack(spacing: 12) {
            TopicBadgeView(unitNumber: topic.unitNumber, colorHex: topic.colorHex)

            VStack(alignment: .leading, spacing: 2) {
                Text(topic.title)
                    .font(.headline)
                Text(topic.unitDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

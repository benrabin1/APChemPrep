import SwiftUI
import SwiftData

struct PracticeTopicListView: View {
    @Query(sort: \Topic.unitNumber) private var topics: [Topic]
    @Query private var allQuestions: [PracticeQuestion]

    var body: some View {
        NavigationStack {
            Group {
                if topics.isEmpty {
                    EmptyStateView(
                        systemImage: "doc.text",
                        title: "No Questions Yet",
                        subtitle: "Content is still loading."
                    )
                } else {
                    List {
                        // Mixed mode row — pulls from all topics
                        Section {
                            NavigationLink {
                                PracticeSessionView(topic: nil, allQuestions: allQuestions)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "shuffle")
                                        .font(.title3)
                                        .foregroundColor(.white)
                                        .frame(width: 36, height: 36)
                                        .background(Color.purple)
                                        .cornerRadius(8)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Mixed Mode")
                                            .font(.headline)
                                        Text("Questions from all units · \(allQuestions.count) total")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }

                        // Per-topic rows
                        Section("By Unit") {
                            ForEach(topics) { topic in
                                NavigationLink {
                                    PracticeSessionView(topic: topic, allQuestions: topic.questions)
                                } label: {
                                    topicRow(topic)
                                }
                                .disabled(topic.questions.isEmpty)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Practice")
        }
    }

    private func topicRow(_ topic: Topic) -> some View {
        HStack(spacing: 12) {
            TopicBadgeView(unitNumber: topic.unitNumber, colorHex: topic.colorHex)

            VStack(alignment: .leading, spacing: 2) {
                Text(topic.title)
                    .font(.headline)

                let attempted = topic.questions.filter { $0.timesAttempted > 0 }
                if attempted.isEmpty {
                    Text("\(topic.questions.count) questions · Not started")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    let accuracy = Int(Double(attempted.reduce(0) { $0 + $1.timesCorrect }) / Double(attempted.reduce(0) { $0 + $1.timesAttempted }) * 100)
                    Text("\(topic.questions.count) questions · \(accuracy)% accuracy")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

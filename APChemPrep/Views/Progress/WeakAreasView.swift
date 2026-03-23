import SwiftUI
import SwiftData

// A simple struct to hold a weak question alongside its topic info.
// Using a struct (instead of a tuple) avoids Swift 6 concurrency issues.
private struct WeakQuestion: Identifiable {
    let id: UUID
    let topicUnitNumber: Int
    let topicColorHex: String
    let questionText: String
    let accuracyRate: Double
    let timesAttempted: Int
}

struct WeakAreasView: View {
    @Query(sort: \Topic.unitNumber) private var topics: [Topic]

    var weakQuestions: [WeakQuestion] {
        var result: [WeakQuestion] = []
        for topic in topics {
            for q in topic.questions where q.timesAttempted > 0 && q.accuracyRate < 0.6 {
                result.append(WeakQuestion(
                    id: q.id,
                    topicUnitNumber: topic.unitNumber,
                    topicColorHex: topic.colorHex,
                    questionText: q.questionText,
                    accuracyRate: q.accuracyRate,
                    timesAttempted: q.timesAttempted
                ))
            }
        }
        return result.sorted { $0.accuracyRate < $1.accuracyRate }
    }

    var body: some View {
        Group {
            if weakQuestions.isEmpty {
                EmptyStateView(
                    systemImage: "checkmark.seal.fill",
                    title: "No Weak Areas",
                    subtitle: "Complete some practice sessions and struggling questions will appear here."
                )
            } else {
                List(weakQuestions) { item in
                    VStack(alignment: .leading, spacing: 8) {
                        TopicBadgeView(unitNumber: item.topicUnitNumber, colorHex: item.topicColorHex, compact: true)

                        Text(item.questionText)
                            .font(.subheadline)
                            .lineLimit(3)

                        HStack {
                            Text("Accuracy: \(Int(item.accuracyRate * 100))%")
                                .font(.caption)
                                .foregroundColor(.red)

                            Spacer()

                            Text("\(item.timesAttempted) attempts")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Weak Areas")
    }
}

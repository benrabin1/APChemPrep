import SwiftUI
import SwiftData

struct StudyHistoryView: View {
    @Query private var progressRecords: [UserProgress]

    var sessions: [StudySession] {
        (progressRecords.first?.studySessions ?? [])
            .sorted { $0.date > $1.date }  // Most recent first
    }

    var body: some View {
        Group {
            if sessions.isEmpty {
                EmptyStateView(
                    systemImage: "clock",
                    title: "No History Yet",
                    subtitle: "Complete a study session to see your history here."
                )
            } else {
                List(sessions.indices, id: \.self) { i in
                    let session = sessions[i]
                    sessionRow(session)
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Study History")
    }

    private func sessionRow(_ session: StudySession) -> some View {
        HStack(spacing: 12) {
            // Icon: flashcard vs practice
            Image(systemName: session.sessionType == "flashcard" ? "rectangle.on.rectangle.fill" : "doc.text.fill")
                .font(.title3)
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(session.sessionType == "flashcard" ? Color.blue : Color.purple)
                .cornerRadius(10)

            VStack(alignment: .leading, spacing: 3) {
                Text(session.topicTitle)
                    .font(.subheadline)
                    .fontWeight(.medium)

                Text(session.date, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Score (practice) or card count (flashcard)
            VStack(alignment: .trailing, spacing: 2) {
                if let score = session.score {
                    Text("\(score)/\(session.totalItems)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text("score")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                } else {
                    Text("\(session.totalItems)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text("cards")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

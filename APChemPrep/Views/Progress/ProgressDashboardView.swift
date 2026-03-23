import SwiftUI
import SwiftData

struct ProgressDashboardView: View {
    @Query(sort: \Topic.unitNumber) private var topics: [Topic]
    @Query private var progressRecords: [UserProgress]

    private let progressVM = ProgressViewModel()

    var progress: UserProgress? { progressRecords.first }

    var overallAccuracy: Double {
        progressVM.overallAccuracy(topics: topics)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // Streak card
                    streakCard

                    // Overall stats
                    statsCard

                    // Per-unit accuracy rings
                    unitRingsCard

                    // Navigation links
                    VStack(spacing: 12) {
                        NavigationLink(destination: StudyHistoryView()) {
                            navRow(
                                icon: "clock.fill",
                                label: "Study History",
                                subtitle: "\(progress?.studySessions.count ?? 0) sessions",
                                color: .blue
                            )
                        }
                        .buttonStyle(.plain)

                        NavigationLink(destination: WeakAreasView()) {
                            navRow(
                                icon: "exclamationmark.triangle.fill",
                                label: "Weak Areas",
                                subtitle: "\(progressVM.weakTopics(from: topics).count) topics need work",
                                color: .orange
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Progress")
        }
    }

    // MARK: — Streak card
    private var streakCard: some View {
        HStack(spacing: 20) {
            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                    Text("\(progress?.currentStreak ?? 0)")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                }
                Text("Day Streak")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Divider().frame(height: 50)

            VStack(spacing: 4) {
                Text("\(progress?.longestStreak ?? 0)")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("Best Streak")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            ProgressRingView(progress: overallAccuracy, color: .blue, lineWidth: 8, size: 64)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
        .padding(.horizontal)
    }

    // MARK: — Stats card
    private var statsCard: some View {
        HStack(spacing: 0) {
            statItem(value: "\(progress?.totalFlashcardsReviewed ?? 0)", label: "Cards Reviewed")
            Divider().frame(height: 40)
            statItem(value: "\(progress?.totalQuestionsAnswered ?? 0)", label: "Questions Done")
            Divider().frame(height: 40)
            statItem(value: "\(Int(overallAccuracy * 100))%", label: "Overall Accuracy")
        }
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
        .padding(.horizontal)
    }

    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
    }

    // MARK: — Per-unit rings
    private var unitRingsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("By Unit")
                .font(.headline)
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(topics) { topic in
                        VStack(spacing: 6) {
                            ProgressRingView(
                                progress: progressVM.topicAccuracy(for: topic),
                                color: Color(hex: topic.colorHex),
                                size: 56
                            )
                            Text("Unit \(topic.unitNumber)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 12)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
        .padding(.horizontal)
    }

    // MARK: — Navigation row
    private func navRow(icon: String, label: String, subtitle: String, color: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(color)
                .cornerRadius(10)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.headline)
                    .foregroundColor(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
                .font(.caption)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
}

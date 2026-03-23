import SwiftUI
import SwiftData

struct ContentView: View {
    @Query(sort: \Topic.unitNumber) private var topics: [Topic]

    // Count of total flashcards due across all topics — shown as a badge on the Flashcards tab
    var totalDue: Int {
        topics.reduce(0) { $0 + $1.dueFlashcardCount }
    }

    var body: some View {
        TabView {
            FlashcardDeckListView()
                .tabItem {
                    Label("Flashcards", systemImage: "rectangle.on.rectangle")
                }
                .badge(totalDue > 0 ? totalDue : 0)

            PracticeTopicListView()
                .tabItem {
                    Label("Practice", systemImage: "doc.text")
                }

            TopicListView()
                .tabItem {
                    Label("Topics", systemImage: "book")
                }

            ProgressDashboardView()
                .tabItem {
                    Label("Progress", systemImage: "chart.bar")
                }
        }
    }
}

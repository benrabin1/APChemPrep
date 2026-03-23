import SwiftUI

// An expandable block showing one section of a topic's content.
// Used inside TopicDetailView as a DisclosureGroup.
struct TopicSectionView: View {
    let section: TopicSection
    @State private var isExpanded: Bool = false

    var body: some View {
        DisclosureGroup(
            isExpanded: $isExpanded,
            content: {
                VStack(alignment: .leading, spacing: 12) {
                    // Body text
                    Text(section.body)
                        .font(.body)
                        .padding(.top, 4)

                    // Key terms shown as chips in a wrapping row
                    if !section.keyTerms.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Key Terms")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)

                            // Horizontal scroll of term chips
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 6) {
                                    ForEach(section.keyTerms, id: \.self) { term in
                                        Text(term)
                                            .font(.caption)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.accentColor.opacity(0.15))
                                            .foregroundColor(.accentColor)
                                            .cornerRadius(8)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.vertical, 8)
            },
            label: {
                Text(section.title)
                    .font(.headline)
                    .foregroundColor(.primary)
            }
        )
    }
}

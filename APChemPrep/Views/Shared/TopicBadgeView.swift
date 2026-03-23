import SwiftUI

// A small color-coded badge showing a unit number.
// Used throughout the app to visually identify which AP Chem unit something belongs to.
struct TopicBadgeView: View {
    let unitNumber: Int
    let colorHex: String
    var compact: Bool = false  // true = smaller badge for tight spaces

    var body: some View {
        Text("Unit \(unitNumber)")
            .font(compact ? .caption2 : .caption)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding(.horizontal, compact ? 6 : 8)
            .padding(.vertical, compact ? 2 : 4)
            .background(Color(hex: colorHex))
            .cornerRadius(8)
    }
}

// Extends Color to accept a hex string like "#4A90D9"
extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)

        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

#Preview {
    HStack {
        TopicBadgeView(unitNumber: 1, colorHex: "#4A90D9")
        TopicBadgeView(unitNumber: 5, colorHex: "#E67E22")
        TopicBadgeView(unitNumber: 9, colorHex: "#8E44AD", compact: true)
    }
    .padding()
}

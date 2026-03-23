import SwiftUI

// A circular progress ring that fills from 0.0 to 1.0.
// Shows a percentage label in the center.
struct ProgressRingView: View {
    let progress: Double   // 0.0 to 1.0
    let color: Color
    var lineWidth: CGFloat = 8
    var size: CGFloat = 60

    var body: some View {
        ZStack {
            // Background ring (empty track)
            Circle()
                .stroke(color.opacity(0.2), lineWidth: lineWidth)

            // Filled portion
            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))  // Start at top
                .animation(.easeInOut(duration: 0.5), value: progress)

            // Percentage label
            Text("\(Int(progress * 100))%")
                .font(.system(size: size * 0.22, weight: .semibold))
                .foregroundColor(.primary)
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    HStack(spacing: 20) {
        ProgressRingView(progress: 0.25, color: .blue)
        ProgressRingView(progress: 0.65, color: .green, lineWidth: 10, size: 80)
        ProgressRingView(progress: 1.0, color: .orange)
    }
    .padding()
}

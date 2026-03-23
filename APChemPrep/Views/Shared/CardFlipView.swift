import SwiftUI

// A reusable card that animates a 3D flip to reveal its back side.
// Pass any SwiftUI views for the front and back content.
struct CardFlipView<Front: View, Back: View>: View {
    @Binding var isFlipped: Bool
    let front: () -> Front
    let back: () -> Back

    var body: some View {
        ZStack {
            // Back side — visible when isFlipped is true
            back()
                .opacity(isFlipped ? 1 : 0)
                .rotation3DEffect(
                    .degrees(isFlipped ? 0 : -180),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 0.5
                )

            // Front side — visible when isFlipped is false
            front()
                .opacity(isFlipped ? 0 : 1)
                .rotation3DEffect(
                    .degrees(isFlipped ? 180 : 0),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 0.5
                )
        }
        // Tap anywhere on the card to flip it
        .onTapGesture {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                isFlipped.toggle()
            }
        }
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var flipped = false

        var body: some View {
            CardFlipView(isFlipped: $flipped) {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.blue.gradient)
                    .overlay(Text("Front — Tap to flip").foregroundColor(.white).font(.title2))
                    .frame(height: 250)
                    .padding()
            } back: {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.green.gradient)
                    .overlay(Text("Back — Answer here").foregroundColor(.white).font(.title2))
                    .frame(height: 250)
                    .padding()
            }
        }
    }
    return PreviewWrapper()
}

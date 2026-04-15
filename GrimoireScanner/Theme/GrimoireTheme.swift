import SwiftUI

enum GrimoireTheme {
    // MARK: - Colors
    static let darkBg = Color(red: 0.06, green: 0.02, blue: 0.04)
    static let bloodRed = Color(red: 0.7, green: 0.1, blue: 0.1)
    static let darkRed = Color(red: 0.45, green: 0.05, blue: 0.05)
    static let antiqueGold = Color(red: 0.8, green: 0.65, blue: 0.2)
    static let boneWhite = Color(red: 0.92, green: 0.88, blue: 0.80)
    static let ashGray = Color(red: 0.45, green: 0.42, blue: 0.40)

    // MARK: - Gradients
    static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.08, green: 0.02, blue: 0.04),
            Color(red: 0.04, green: 0.01, blue: 0.02),
            Color(red: 0.10, green: 0.03, blue: 0.03)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let redGlow = RadialGradient(
        colors: [bloodRed.opacity(0.3), Color.clear],
        center: .center,
        startRadius: 0,
        endRadius: 200
    )
}

// MARK: - Background View
struct GrimoireBackground: View {
    @State private var rotation: Double = 0

    var body: some View {
        ZStack {
            GrimoireTheme.backgroundGradient
                .ignoresSafeArea()

            // Subtle pentagram pattern
            PentagramPatternView(rotation: rotation)
                .opacity(0.04)
                .ignoresSafeArea()
        }
        .onAppear {
            withAnimation(.linear(duration: 120).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}

struct PentagramPatternView: View {
    let rotation: Double

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let maxDim = max(size.width, size.height)

            // Draw outer circle
            drawCircle(context: context, center: center, radius: maxDim * 0.45, color: .white)

            // Draw pentagram
            drawPentagram(context: context, center: center, radius: maxDim * 0.42, color: .white)

            // Draw inner circle
            drawCircle(context: context, center: center, radius: maxDim * 0.28, color: .white)

            // Draw runes around the circle
            for i in 0..<12 {
                let angle = Double(i) * (360.0 / 12.0) * (.pi / 180.0)
                let x = center.x + cos(angle) * maxDim * 0.38
                let y = center.y + sin(angle) * maxDim * 0.38
                let runeCenter = CGPoint(x: x, y: y)
                drawSmallCircle(context: context, center: runeCenter, radius: 3, color: .white)
            }
        }
        .rotationEffect(.degrees(rotation))
    }

    private func drawCircle(context: GraphicsContext, center: CGPoint, radius: CGFloat, color: Color) {
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        let path = Path(ellipseIn: rect)
        context.stroke(path, with: .color(color), lineWidth: 1)
    }

    private func drawSmallCircle(context: GraphicsContext, center: CGPoint, radius: CGFloat, color: Color) {
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        let path = Path(ellipseIn: rect)
        context.fill(path, with: .color(color))
    }

    private func drawPentagram(context: GraphicsContext, center: CGPoint, radius: CGFloat, color: Color) {
        var path = Path()
        let points = (0..<5).map { i -> CGPoint in
            let angle = (Double(i) * 144.0 - 90.0) * (.pi / 180.0)
            return CGPoint(
                x: center.x + cos(angle) * radius,
                y: center.y + sin(angle) * radius
            )
        }
        path.move(to: points[0])
        for point in points.dropFirst() {
            path.addLine(to: point)
        }
        path.closeSubpath()
        context.stroke(path, with: .color(color), lineWidth: 1)
    }
}

// MARK: - Card Modifier
struct GrimoireCardModifier: ViewModifier {
    var glowIntensity: Double = 0.5

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 0.10, green: 0.03, blue: 0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                GrimoireTheme.bloodRed.opacity(glowIntensity),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: GrimoireTheme.bloodRed.opacity(glowIntensity * 0.6), radius: 8)
            )
    }
}

extension View {
    func grimoireCard(glowIntensity: Double = 0.5) -> some View {
        modifier(GrimoireCardModifier(glowIntensity: glowIntensity))
    }
}

// MARK: - Divider
struct GrimoireDivider: View {
    var body: some View {
        HStack {
            Rectangle()
                .fill(GrimoireTheme.bloodRed.opacity(0.4))
                .frame(height: 1)
            Image(systemName: "star.fill")
                .font(.system(size: 8))
                .foregroundColor(GrimoireTheme.antiqueGold.opacity(0.6))
            Rectangle()
                .fill(GrimoireTheme.bloodRed.opacity(0.4))
                .frame(height: 1)
        }
        .padding(.horizontal)
    }
}

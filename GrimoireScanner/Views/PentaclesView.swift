import SwiftUI

struct PentaclesView: View {
    @State private var selectedPentacle: SolomonPentacle?
    @State private var showDetail = false

    var body: some View {
        ZStack {
            GrimoireBackground()

            VStack(spacing: 0) {
                // Header
                VStack(spacing: 4) {
                    Text("PENTACLES OF SOLOMON")
                        .font(.system(size: 20, weight: .bold, design: .monospaced))
                        .foregroundColor(GrimoireTheme.antiqueGold)
                        .shadow(color: GrimoireTheme.antiqueGold.opacity(0.5), radius: 4)
                        .padding(.top, 16)

                    Text("The Key of Solomon — Clavicula Salomonis")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(GrimoireTheme.ashGray)

                    GrimoireDivider()
                        .padding(.top, 8)
                }

                ScrollView {
                    LazyVStack(spacing: 20) {
                        ForEach(ScannerDataStore.pentacles) { pentacle in
                            PentacleCard(pentacle: pentacle)
                                .onTapGesture {
                                    selectedPentacle = pentacle
                                    showDetail = true
                                }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 32)
                }
            }
        }
        .sheet(isPresented: $showDetail) {
            if let pentacle = selectedPentacle {
                PentacleDetailView(pentacle: pentacle)
            }
        }
    }
}

// MARK: - Pentacle Card
struct PentacleCard: View {
    let pentacle: SolomonPentacle
    @State private var rotation: Double = 0

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                // Drawn pentacle preview
                PentacleDrawingView(pentacle: pentacle, size: 80)
                    .frame(width: 80, height: 80)
                    .onAppear {
                        withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                            rotation = 360
                        }
                    }

                VStack(alignment: .leading, spacing: 6) {
                    Text(pentacle.name.uppercased())
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundColor(GrimoireTheme.antiqueGold)

                    Text(pentacle.purpose)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(GrimoireTheme.boneWhite)

                    Text(pentacle.element.rawValue.uppercased())
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(GrimoireTheme.ashGray)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(GrimoireTheme.bloodRed.opacity(0.1))
                        .cornerRadius(3)
                        .overlay(RoundedRectangle(cornerRadius: 3).stroke(GrimoireTheme.bloodRed.opacity(0.3), lineWidth: 1))
                }

                Spacer()
            }

            GrimoireDivider()

            Text(pentacle.whenToUse)
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(GrimoireTheme.ashGray)
                .lineSpacing(3)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .grimoireCard(glowIntensity: 0.5)
    }
}

// MARK: - Pentacle Detail View
struct PentacleDetailView: View {
    let pentacle: SolomonPentacle
    @Environment(\.dismiss) var dismiss
    @State private var rotation: Double = 0

    var body: some View {
        ZStack {
            GrimoireBackground()

            ScrollView {
                VStack(spacing: 24) {
                    // Large drawn pentacle
                    PentacleDrawingView(pentacle: pentacle, size: 220)
                        .frame(width: 220, height: 220)
                        .shadow(color: GrimoireTheme.bloodRed.opacity(0.4), radius: 20)
                        .onAppear {
                            withAnimation(.linear(duration: 30).repeatForever(autoreverses: false)) {
                                rotation = 360
                            }
                        }
                        .padding(.top, 24)

                    VStack(spacing: 6) {
                        Text(pentacle.name.uppercased())
                            .font(.system(size: 20, weight: .bold, design: .monospaced))
                            .foregroundColor(GrimoireTheme.antiqueGold)
                            .multilineTextAlignment(.center)
                            .shadow(color: GrimoireTheme.antiqueGold.opacity(0.5), radius: 4)

                        Text(pentacle.purpose)
                            .font(.system(size: 14, design: .monospaced))
                            .foregroundColor(GrimoireTheme.boneWhite)
                            .multilineTextAlignment(.center)
                    }

                    GrimoireDivider()

                    VStack(alignment: .leading, spacing: 8) {
                        Text("DESCRIPTION")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(GrimoireTheme.bloodRed)
                        Text(pentacle.description)
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(GrimoireTheme.boneWhite.opacity(0.85))
                            .lineSpacing(4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .grimoireCard(glowIntensity: 0.5)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("WHEN TO USE")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(GrimoireTheme.bloodRed)
                        Text(pentacle.whenToUse)
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(GrimoireTheme.boneWhite.opacity(0.85))
                            .lineSpacing(4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .grimoireCard(glowIntensity: 0.5)

                    HStack {
                        Image(systemName: pentacle.element.icon)
                            .foregroundColor(GrimoireTheme.antiqueGold)
                        Text("Element: \(pentacle.element.rawValue)")
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(GrimoireTheme.ashGray)
                    }

                    Button(action: { dismiss() }) {
                        Text("CLOSE GRIMOIRE")
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundColor(GrimoireTheme.boneWhite)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(GrimoireTheme.bloodRed.opacity(0.3))
                            .cornerRadius(8)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(GrimoireTheme.bloodRed, lineWidth: 1.5))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
    }
}

// MARK: - Pentacle Drawing View
struct PentacleDrawingView: View {
    let pentacle: SolomonPentacle
    let size: CGFloat
    @State private var outerRotation: Double = 0
    @State private var innerRotation: Double = 0

    var body: some View {
        Canvas { context, canvasSize in
            let center = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
            let r = min(canvasSize.width, canvasSize.height) / 2 - 4

            drawPentaclePattern(context: context, center: center, radius: r, pentacleId: pentacle.id)
        }
        .onAppear {
            withAnimation(.linear(duration: 25).repeatForever(autoreverses: false)) {
                outerRotation = 360
            }
            withAnimation(.linear(duration: 40).repeatForever(autoreverses: true)) {
                innerRotation = -180
            }
        }
    }

    private func drawPentaclePattern(context: GraphicsContext, center: CGPoint, radius: CGFloat, pentacleId: Int) {
        let gold = GrimoireTheme.antiqueGold
        let red = GrimoireTheme.bloodRed
        let bone = GrimoireTheme.boneWhite

        // Outer circle
        strokeCircle(context, center: center, radius: radius, color: gold, opacity: 0.8, width: 2)
        // Second circle
        strokeCircle(context, center: center, radius: radius * 0.85, color: red, opacity: 0.6, width: 1)

        switch pentacleId {
        case 0:
            // First pentacle: pentagram + inner circle + 4 symbols
            drawPentagram(context, center: center, radius: radius * 0.80, color: gold, opacity: 0.9, width: 2)
            strokeCircle(context, center: center, radius: radius * 0.45, color: gold, opacity: 0.7, width: 1.5)
            drawCross(context, center: center, radius: radius * 0.32, color: bone, opacity: 0.7)
            drawSmallDotsOnCircle(context, center: center, radius: radius * 0.62, count: 4, color: gold)
        case 1:
            // Second pentacle: hexagram
            drawHexagram(context, center: center, radius: radius * 0.75, color: gold, opacity: 0.85)
            strokeCircle(context, center: center, radius: radius * 0.5, color: red, opacity: 0.5, width: 1)
            drawSmallDotsOnCircle(context, center: center, radius: radius * 0.92, count: 6, color: gold)
        case 2:
            // Third pentacle: concentric circles + diagonal cross
            strokeCircle(context, center: center, radius: radius * 0.70, color: gold, opacity: 0.7, width: 1.5)
            strokeCircle(context, center: center, radius: radius * 0.50, color: red, opacity: 0.6, width: 1)
            drawDiagonalCross(context, center: center, radius: radius * 0.65, color: bone, opacity: 0.7)
            drawPentagram(context, center: center, radius: radius * 0.40, color: gold, opacity: 0.6, width: 1)
        case 3:
            // Fourth pentacle: Saturn seal + binding chains (octagram)
            drawOctagram(context, center: center, radius: radius * 0.78, color: gold, opacity: 0.85)
            strokeCircle(context, center: center, radius: radius * 0.48, color: red, opacity: 0.7, width: 1.5)
            drawCross(context, center: center, radius: radius * 0.38, color: bone, opacity: 0.6)
            drawSmallDotsOnCircle(context, center: center, radius: radius * 0.92, count: 8, color: gold)
        case 4:
            // Fifth pentacle: triple circle + pentagram
            strokeCircle(context, center: center, radius: radius * 0.72, color: gold, opacity: 0.7, width: 1)
            strokeCircle(context, center: center, radius: radius * 0.58, color: gold, opacity: 0.5, width: 1)
            drawPentagram(context, center: center, radius: radius * 0.68, color: red, opacity: 0.8, width: 1.5)
            drawPentagram(context, center: center, radius: radius * 0.38, color: gold, opacity: 0.7, width: 1)
        default:
            drawPentagram(context, center: center, radius: radius * 0.78, color: gold, opacity: 0.85, width: 2)
        }

        // Center dot
        let dotRect = CGRect(x: center.x - 3, y: center.y - 3, width: 6, height: 6)
        context.fill(Path(ellipseIn: dotRect), with: .color(gold.opacity(0.9)))
    }

    private func strokeCircle(_ ctx: GraphicsContext, center: CGPoint, radius: CGFloat,
                               color: Color, opacity: Double, width: CGFloat) {
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        ctx.stroke(Path(ellipseIn: rect), with: .color(color.opacity(opacity)), lineWidth: width)
    }

    private func drawPentagram(_ ctx: GraphicsContext, center: CGPoint, radius: CGFloat,
                                color: Color, opacity: Double, width: CGFloat = 1.5) {
        let indices = [0, 2, 4, 1, 3, 0]
        let points = (0..<5).map { i -> CGPoint in
            let angle = (Double(i) * 72.0 - 90.0) * (.pi / 180.0)
            return CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
        }
        var path = Path()
        path.move(to: points[0])
        for idx in indices.dropFirst() { path.addLine(to: points[idx]) }
        ctx.stroke(path, with: .color(color.opacity(opacity)), lineWidth: width)
    }

    private func drawHexagram(_ ctx: GraphicsContext, center: CGPoint, radius: CGFloat,
                               color: Color, opacity: Double) {
        // Two overlapping triangles
        for offset in [0.0, 60.0] {
            var path = Path()
            let points = (0..<3).map { i -> CGPoint in
                let angle = (Double(i) * 120.0 + offset - 90.0) * (.pi / 180.0)
                return CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
            }
            path.move(to: points[0])
            for p in points.dropFirst() { path.addLine(to: p) }
            path.closeSubpath()
            ctx.stroke(path, with: .color(color.opacity(opacity)), lineWidth: 1.5)
        }
    }

    private func drawOctagram(_ ctx: GraphicsContext, center: CGPoint, radius: CGFloat,
                               color: Color, opacity: Double) {
        for startAngle in [0.0, 45.0] {
            var path = Path()
            let points = (0..<4).map { i -> CGPoint in
                let angle = (Double(i) * 90.0 + startAngle - 90.0) * (.pi / 180.0)
                return CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
            }
            path.move(to: points[0])
            for p in points.dropFirst() { path.addLine(to: p) }
            path.closeSubpath()
            ctx.stroke(path, with: .color(color.opacity(opacity)), lineWidth: 1.5)
        }
    }

    private func drawCross(_ ctx: GraphicsContext, center: CGPoint, radius: CGFloat,
                            color: Color, opacity: Double) {
        let arms: [(CGPoint, CGPoint)] = [
            (CGPoint(x: center.x, y: center.y - radius), CGPoint(x: center.x, y: center.y + radius)),
            (CGPoint(x: center.x - radius, y: center.y), CGPoint(x: center.x + radius, y: center.y))
        ]
        for (p1, p2) in arms {
            var path = Path()
            path.move(to: p1)
            path.addLine(to: p2)
            ctx.stroke(path, with: .color(color.opacity(opacity)), lineWidth: 1.5)
        }
    }

    private func drawDiagonalCross(_ ctx: GraphicsContext, center: CGPoint, radius: CGFloat,
                                    color: Color, opacity: Double) {
        for angle in [45.0, 135.0] {
            let rad = angle * (.pi / 180.0)
            let p1 = CGPoint(x: center.x + cos(rad) * radius, y: center.y + sin(rad) * radius)
            let p2 = CGPoint(x: center.x - cos(rad) * radius, y: center.y - sin(rad) * radius)
            var path = Path()
            path.move(to: p1)
            path.addLine(to: p2)
            ctx.stroke(path, with: .color(color.opacity(opacity)), lineWidth: 1.5)
        }
    }

    private func drawSmallDotsOnCircle(_ ctx: GraphicsContext, center: CGPoint, radius: CGFloat,
                                        count: Int, color: Color) {
        for i in 0..<count {
            let angle = Double(i) * (360.0 / Double(count)) * (.pi / 180.0)
            let dotCenter = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
            let rect = CGRect(x: dotCenter.x - 3, y: dotCenter.y - 3, width: 6, height: 6)
            ctx.fill(Path(ellipseIn: rect), with: .color(color.opacity(0.8)))
        }
    }
}

#Preview {
    PentaclesView()
        .preferredColorScheme(.dark)
}

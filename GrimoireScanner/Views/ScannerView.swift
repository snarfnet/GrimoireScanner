import SwiftUI
import CoreMotion

struct ScannerView: View {
    @StateObject private var motionManager = EMFMotionManager()
    @State private var showPentacle = false
    @State private var selectedPentacle: SolomonPentacle?
    @State private var detectedSpirit: GoetiaSpirit?
    @State private var circleRotation: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var glowOpacity: Double = 0.3
    @State private var showRitual = false
    @State private var ritualStep = 0

    private var emfState: EMFState {
        ScannerDataStore.emfState(for: motionManager.emfReading)
    }

    private var gaugeColor: Color {
        switch emfState {
        case .calm: return Color(red: 0.2, green: 0.6, blue: 0.2)
        case .mild: return Color(red: 0.7, green: 0.7, blue: 0.1)
        case .moderate: return Color(red: 0.85, green: 0.45, blue: 0.05)
        case .strong: return GrimoireTheme.bloodRed
        case .intense: return Color(red: 0.9, green: 0.0, blue: 0.3)
        }
    }

    var body: some View {
        ZStack {
            GrimoireBackground()

            ScrollView {
                VStack(spacing: 24) {
                    headerView
                    emfGaugeSection
                    if emfState != .calm {
                        spiritDetectionSection
                    }
                    statusSection
                    actionButtons
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
        }
        .onAppear { motionManager.start() }
        .onDisappear { motionManager.stop() }
        .onChange(of: emfState) { _, newState in
            updateDetectedSpirit(for: newState)
            updateAnimations(for: newState)
        }
        .sheet(isPresented: $showPentacle) {
            if let pentacle = selectedPentacle {
                PentacleDetailView(pentacle: pentacle)
            }
        }
        .sheet(isPresented: $showRitual) {
            RitualView(ritualStep: $ritualStep)
        }
    }

    // MARK: - Header
    private var headerView: some View {
        VStack(spacing: 4) {
            Text("GRIMOIRE SCANNER")
                .font(.system(size: 22, weight: .bold, design: .monospaced))
                .foregroundColor(GrimoireTheme.antiqueGold)
                .shadow(color: GrimoireTheme.antiqueGold.opacity(0.5), radius: 4)

            Text("Electromagnetic Field Analysis")
                .font(.system(size: 11, weight: .regular, design: .monospaced))
                .foregroundColor(GrimoireTheme.ashGray)

            GrimoireDivider()
                .padding(.top, 8)
        }
    }

    // MARK: - EMF Gauge
    private var emfGaugeSection: some View {
        VStack(spacing: 16) {
            ZStack {
                // Outer magic circle - rotating
                MagicCircleView(rotation: circleRotation, glowColor: gaugeColor, glowOpacity: glowOpacity)
                    .frame(width: 260, height: 260)

                // Pulse ring
                Circle()
                    .stroke(gaugeColor.opacity(0.4), lineWidth: 2)
                    .frame(width: 200 * pulseScale, height: 200 * pulseScale)
                    .opacity(2 - pulseScale)

                // Inner gauge
                ZStack {
                    Circle()
                        .fill(Color(red: 0.06, green: 0.01, blue: 0.03))
                        .frame(width: 170, height: 170)

                    Circle()
                        .stroke(gaugeColor.opacity(0.3), lineWidth: 1)
                        .frame(width: 170, height: 170)

                    // EMF arc
                    let progress = min(motionManager.emfReading / 250.0, 1.0)
                    Circle()
                        .trim(from: 0.1, to: CGFloat(0.1 + progress * 0.8))
                        .stroke(
                            AngularGradient(
                                colors: [gaugeColor.opacity(0.3), gaugeColor],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 150, height: 150)
                        .rotationEffect(.degrees(-90))

                    VStack(spacing: 2) {
                        Text(String(format: "%.1f", motionManager.emfReading))
                            .font(.system(size: 36, weight: .bold, design: .monospaced))
                            .foregroundColor(gaugeColor)
                            .shadow(color: gaugeColor.opacity(0.8), radius: 6)

                        Text("μT")
                            .font(.system(size: 14, weight: .medium, design: .monospaced))
                            .foregroundColor(GrimoireTheme.ashGray)
                    }
                }
            }
            .frame(height: 280)
            .animation(.easeInOut(duration: 0.5), value: motionManager.emfReading)

            // Status label
            Text(emfState.rawValue.uppercased())
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(gaugeColor)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(gaugeColor.opacity(0.12))
                .cornerRadius(4)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(gaugeColor.opacity(0.4), lineWidth: 1)
                )
                .shadow(color: gaugeColor.opacity(0.3), radius: 4)
        }
    }

    // MARK: - Spirit Detection
    private var spiritDetectionSection: some View {
        VStack(spacing: 0) {
            if let spirit = detectedSpirit {
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(GrimoireTheme.bloodRed)
                        Text("ENTITY CLASSIFIED")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(GrimoireTheme.bloodRed)
                        Spacer()
                        Image(systemName: spirit.element.icon)
                            .foregroundColor(GrimoireTheme.antiqueGold)
                    }

                    GrimoireDivider()

                    HStack(alignment: .top, spacing: 16) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(spirit.name.uppercased())
                                .font(.system(size: 24, weight: .bold, design: .monospaced))
                                .foregroundColor(GrimoireTheme.boneWhite)
                                .shadow(color: GrimoireTheme.bloodRed.opacity(0.5), radius: 4)

                            Text(spirit.rank.rawValue.uppercased())
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .foregroundColor(GrimoireTheme.antiqueGold)

                            Text("\(spirit.legions) Legions • \(spirit.element.rawValue)")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(GrimoireTheme.ashGray)
                        }
                        Spacer()
                    }

                    Text(spirit.power)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(GrimoireTheme.boneWhite.opacity(0.8))
                        .italic()
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text(spirit.description)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(GrimoireTheme.ashGray)
                        .lineLimit(4)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Button(action: {
                        selectedPentacle = ScannerDataStore.pentacle(for: spirit)
                        showPentacle = true
                    }) {
                        HStack {
                            Image(systemName: "shield.lefthalf.filled")
                            Text("CAST PROTECTION")
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(GrimoireTheme.boneWhite)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(GrimoireTheme.bloodRed.opacity(0.3))
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(GrimoireTheme.bloodRed, lineWidth: 1.5)
                        )
                        .shadow(color: GrimoireTheme.bloodRed.opacity(0.4), radius: 6)
                    }
                }
                .padding(16)
                .grimoireCard(glowIntensity: 0.8)
                .transition(.opacity.combined(with: .scale))
            }
        }
        .animation(.easeInOut(duration: 0.4), value: detectedSpirit?.id)
    }

    // MARK: - Status Section
    private var statusSection: some View {
        VStack(spacing: 8) {
            HStack {
                statusRow(label: "X-AXIS", value: String(format: "%.2f μT", motionManager.rawX))
                Spacer()
                statusRow(label: "Y-AXIS", value: String(format: "%.2f μT", motionManager.rawY))
                Spacer()
                statusRow(label: "Z-AXIS", value: String(format: "%.2f μT", motionManager.rawZ))
            }
            .padding(12)
            .grimoireCard(glowIntensity: 0.3)

            HStack {
                Circle()
                    .fill(motionManager.isActive ? Color.green : GrimoireTheme.ashGray)
                    .frame(width: 8, height: 8)
                    .shadow(color: motionManager.isActive ? Color.green : .clear, radius: 4)
                Text(motionManager.isActive ? "MAGNETOMETER ACTIVE" : "SENSOR UNAVAILABLE")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(GrimoireTheme.ashGray)
                Spacer()
                Text("GoetiaDB v1.0")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(GrimoireTheme.ashGray.opacity(0.5))
            }
            .padding(.horizontal, 4)
        }
    }

    private func statusRow(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 9, design: .monospaced))
                .foregroundColor(GrimoireTheme.ashGray)
            Text(value)
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundColor(GrimoireTheme.boneWhite)
        }
    }

    // MARK: - Action Buttons
    private var actionButtons: some View {
        Button(action: {
            ritualStep = 0
            showRitual = true
        }) {
            HStack {
                Image(systemName: "sparkles")
                Text("LBRP BANISHING RITUAL")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
            }
            .foregroundColor(GrimoireTheme.antiqueGold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(GrimoireTheme.antiqueGold.opacity(0.08))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(GrimoireTheme.antiqueGold.opacity(0.4), lineWidth: 1)
            )
        }
    }

    // MARK: - Helpers
    private func updateDetectedSpirit(for state: EMFState) {
        if let element = state.element {
            detectedSpirit = ScannerDataStore.randomSpirit(for: element)
        } else {
            detectedSpirit = nil
        }
    }

    private func updateAnimations(for state: EMFState) {
        let speed: Double
        switch state {
        case .calm:
            speed = 30
            glowOpacity = 0.2
        case .mild:
            speed = 15
            glowOpacity = 0.4
        case .moderate:
            speed = 8
            glowOpacity = 0.6
        case .strong:
            speed = 4
            glowOpacity = 0.8
        case .intense:
            speed = 2
            glowOpacity = 1.0
        }

        withAnimation(.linear(duration: speed).repeatForever(autoreverses: false)) {
            circleRotation = 360
        }

        if state != .calm {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                pulseScale = 1.15
            }
        } else {
            pulseScale = 1.0
        }
    }
}

// MARK: - Magic Circle View
struct MagicCircleView: View {
    let rotation: Double
    let glowColor: Color
    let glowOpacity: Double

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let outerRadius = min(size.width, size.height) / 2 - 4

            // Outer circle
            drawCircle(context: context, center: center, radius: outerRadius,
                       color: glowColor, opacity: glowOpacity, lineWidth: 2)
            // Mid circle
            drawCircle(context: context, center: center, radius: outerRadius * 0.82,
                       color: glowColor, opacity: glowOpacity * 0.6, lineWidth: 1)
            // Inner circle
            drawCircle(context: context, center: center, radius: outerRadius * 0.62,
                       color: glowColor, opacity: glowOpacity * 0.4, lineWidth: 1)

            // Pentagram
            drawPentagram(context: context, center: center, radius: outerRadius * 0.78,
                          color: glowColor, opacity: glowOpacity * 0.7)

            // 8 tick marks
            for i in 0..<8 {
                let angle = Double(i) * 45.0 * (.pi / 180.0)
                let inner = outerRadius * 0.88
                let outer2 = outerRadius * 0.98
                let p1 = CGPoint(x: center.x + cos(angle) * inner, y: center.y + sin(angle) * inner)
                let p2 = CGPoint(x: center.x + cos(angle) * outer2, y: center.y + sin(angle) * outer2)
                var tickPath = Path()
                tickPath.move(to: p1)
                tickPath.addLine(to: p2)
                context.stroke(tickPath, with: .color(glowColor.opacity(glowOpacity * 0.8)), lineWidth: 1.5)
            }

            // 24 small dots on outer ring
            for i in 0..<24 {
                let angle = Double(i) * 15.0 * (.pi / 180.0)
                let r = outerRadius * 0.93
                let dotCenter = CGPoint(x: center.x + cos(angle) * r, y: center.y + sin(angle) * r)
                let dotRect = CGRect(x: dotCenter.x - 2, y: dotCenter.y - 2, width: 4, height: 4)
                context.fill(Path(ellipseIn: dotRect), with: .color(glowColor.opacity(glowOpacity * 0.5)))
            }
        }
        .rotationEffect(.degrees(rotation))
        .shadow(color: glowColor.opacity(glowOpacity * 0.6), radius: 12)
    }

    private func drawCircle(context: GraphicsContext, center: CGPoint, radius: CGFloat,
                             color: Color, opacity: Double, lineWidth: CGFloat) {
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        context.stroke(Path(ellipseIn: rect), with: .color(color.opacity(opacity)), lineWidth: lineWidth)
    }

    private func drawPentagram(context: GraphicsContext, center: CGPoint, radius: CGFloat,
                                color: Color, opacity: Double) {
        let indices = [0, 2, 4, 1, 3, 0]
        let points = (0..<5).map { i -> CGPoint in
            let angle = (Double(i) * 72.0 - 90.0) * (.pi / 180.0)
            return CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
        }
        var path = Path()
        path.move(to: points[indices[0]])
        for idx in indices.dropFirst() {
            path.addLine(to: points[idx])
        }
        context.stroke(path, with: .color(color.opacity(opacity)), lineWidth: 1.5)
    }
}

// MARK: - Ritual View
struct RitualView: View {
    @Binding var ritualStep: Int
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            GrimoireBackground()
            VStack(spacing: 24) {
                Text("LBRP BANISHING RITUAL")
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .foregroundColor(GrimoireTheme.antiqueGold)
                    .padding(.top, 32)

                GrimoireDivider()

                Text("Step \(ritualStep + 1) of \(BanishingRitual.lbrpAbbreviated.count)")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(GrimoireTheme.ashGray)

                Text(BanishingRitual.lbrpAbbreviated[ritualStep])
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundColor(GrimoireTheme.boneWhite)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(20)
                    .grimoireCard(glowIntensity: 0.6)
                    .padding(.horizontal, 20)

                Spacer()

                HStack(spacing: 16) {
                    if ritualStep > 0 {
                        Button("PREVIOUS") {
                            ritualStep -= 1
                        }
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(GrimoireTheme.ashGray)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(GrimoireTheme.ashGray.opacity(0.4), lineWidth: 1))
                    }

                    if ritualStep < BanishingRitual.lbrpAbbreviated.count - 1 {
                        Button("NEXT STEP") {
                            ritualStep += 1
                        }
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(GrimoireTheme.boneWhite)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 10)
                        .background(GrimoireTheme.bloodRed.opacity(0.3))
                        .cornerRadius(6)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(GrimoireTheme.bloodRed, lineWidth: 1))
                    } else {
                        Button("COMPLETE") {
                            dismiss()
                        }
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(GrimoireTheme.antiqueGold)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 10)
                        .background(GrimoireTheme.antiqueGold.opacity(0.1))
                        .cornerRadius(6)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(GrimoireTheme.antiqueGold.opacity(0.5), lineWidth: 1))
                    }
                }
                .padding(.bottom, 40)
            }
        }
    }
}

// MARK: - EMF Motion Manager
class EMFMotionManager: ObservableObject {
    private let manager = CMMotionManager()
    @Published var emfReading: Double = 0.0
    @Published var rawX: Double = 0.0
    @Published var rawY: Double = 0.0
    @Published var rawZ: Double = 0.0
    @Published var isActive: Bool = false

    func start() {
        guard manager.isMagnetometerAvailable else {
            isActive = false
            simulateSensor()
            return
        }
        manager.magnetometerUpdateInterval = 0.1
        manager.startMagnetometerUpdates(to: .main) { [weak self] data, error in
            guard let self = self, let data = data, error == nil else { return }
            let x = data.magneticField.x
            let y = data.magneticField.y
            let z = data.magneticField.z
            self.rawX = x
            self.rawY = y
            self.rawZ = z
            self.emfReading = sqrt(x * x + y * y + z * z)
            self.isActive = true
        }
    }

    func stop() {
        manager.stopMagnetometerUpdates()
        isActive = false
    }

    // Simulator fallback
    private func simulateSensor() {
        isActive = true
        Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let noise = Double.random(in: -5...5)
            let base = 35.0
            self.rawX = base + noise
            self.rawY = base * 0.6 + noise * 0.7
            self.rawZ = base * 0.4 + noise * 0.5
            let v = sqrt(self.rawX * self.rawX + self.rawY * self.rawY + self.rawZ * self.rawZ)
            withAnimation { self.emfReading = v }
        }
    }
}

#Preview {
    ScannerView()
        .preferredColorScheme(.dark)
}

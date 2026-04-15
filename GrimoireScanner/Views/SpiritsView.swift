import SwiftUI

struct SpiritsView: View {
    @State private var selectedSpirit: GoetiaSpirit?
    @State private var showDetail = false
    @State private var filterElement: Element?

    private var filteredSpirits: [GoetiaSpirit] {
        guard let filter = filterElement else { return ScannerDataStore.spirits }
        return ScannerDataStore.spirits.filter { $0.element == filter }
    }

    var body: some View {
        ZStack {
            GrimoireBackground()

            VStack(spacing: 0) {
                // Header
                VStack(spacing: 4) {
                    Text("GOETIA SPIRITS")
                        .font(.system(size: 22, weight: .bold, design: .monospaced))
                        .foregroundColor(GrimoireTheme.antiqueGold)
                        .shadow(color: GrimoireTheme.antiqueGold.opacity(0.5), radius: 4)
                        .padding(.top, 16)

                    Text("72 Spirits of Solomon's Lemegeton")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(GrimoireTheme.ashGray)

                    GrimoireDivider()
                        .padding(.top, 8)
                }

                // Filter bar
                elementFilterBar
                    .padding(.top, 12)
                    .padding(.horizontal, 20)

                // List
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredSpirits) { spirit in
                            SpiritCard(spirit: spirit)
                                .onTapGesture {
                                    selectedSpirit = spirit
                                    showDetail = true
                                }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                }
            }
        }
        .sheet(isPresented: $showDetail) {
            if let spirit = selectedSpirit {
                SpiritDetailView(spirit: spirit)
            }
        }
    }

    private var elementFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(label: "ALL", element: nil)
                ForEach(Element.allCases, id: \.self) { element in
                    filterChip(label: element.rawValue.uppercased(), element: element)
                }
            }
        }
    }

    private func filterChip(label: String, element: Element?) -> some View {
        let isActive = filterElement == element
        return Button(action: { filterElement = element }) {
            HStack(spacing: 4) {
                if let el = element {
                    Image(systemName: el.icon)
                        .font(.system(size: 10))
                }
                Text(label)
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
            }
            .foregroundColor(isActive ? GrimoireTheme.boneWhite : GrimoireTheme.ashGray)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isActive ? GrimoireTheme.bloodRed.opacity(0.3) : Color.clear)
            .cornerRadius(4)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(isActive ? GrimoireTheme.bloodRed : GrimoireTheme.ashGray.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

// MARK: - Spirit Card
struct SpiritCard: View {
    let spirit: GoetiaSpirit

    private var elementColor: Color {
        switch spirit.element {
        case .fire: return Color(red: 0.9, green: 0.35, blue: 0.1)
        case .water: return Color(red: 0.15, green: 0.45, blue: 0.85)
        case .air: return Color(red: 0.6, green: 0.8, blue: 0.9)
        case .earth: return Color(red: 0.45, green: 0.6, blue: 0.2)
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            // Element icon
            ZStack {
                Circle()
                    .fill(elementColor.opacity(0.15))
                    .frame(width: 44, height: 44)
                Circle()
                    .stroke(elementColor.opacity(0.5), lineWidth: 1)
                    .frame(width: 44, height: 44)
                Image(systemName: spirit.element.icon)
                    .font(.system(size: 18))
                    .foregroundColor(elementColor)
            }

            // Info
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(spirit.name.uppercased())
                        .font(.system(size: 16, weight: .bold, design: .monospaced))
                        .foregroundColor(GrimoireTheme.boneWhite)

                    Text("#\(spirit.id)")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(GrimoireTheme.ashGray)
                }

                Text("\(spirit.rank.rawValue) • \(spirit.legions) Legions")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(GrimoireTheme.antiqueGold.opacity(0.8))

                Text(spirit.power)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(GrimoireTheme.ashGray)
                    .lineLimit(1)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(GrimoireTheme.ashGray.opacity(0.5))
        }
        .padding(14)
        .grimoireCard(glowIntensity: 0.4)
    }
}

// MARK: - Spirit Detail View
struct SpiritDetailView: View {
    let spirit: GoetiaSpirit
    @Environment(\.dismiss) var dismiss
    @State private var showPentacle = false

    private var associatedPentacle: SolomonPentacle {
        ScannerDataStore.pentacle(for: spirit)
    }

    private var elementColor: Color {
        switch spirit.element {
        case .fire: return Color(red: 0.9, green: 0.35, blue: 0.1)
        case .water: return Color(red: 0.15, green: 0.45, blue: 0.85)
        case .air: return Color(red: 0.6, green: 0.8, blue: 0.9)
        case .earth: return Color(red: 0.45, green: 0.6, blue: 0.2)
        }
    }

    var body: some View {
        ZStack {
            GrimoireBackground()

            ScrollView {
                VStack(spacing: 20) {
                    // Spirit sigil placeholder
                    ZStack {
                        Circle()
                            .fill(GrimoireTheme.darkBg)
                            .frame(width: 120, height: 120)
                        Circle()
                            .stroke(GrimoireTheme.bloodRed.opacity(0.6), lineWidth: 2)
                            .frame(width: 120, height: 120)
                        Circle()
                            .stroke(GrimoireTheme.bloodRed.opacity(0.3), lineWidth: 1)
                            .frame(width: 96, height: 96)

                        Image(systemName: spirit.element.icon)
                            .font(.system(size: 40))
                            .foregroundColor(elementColor)
                            .shadow(color: elementColor.opacity(0.8), radius: 8)
                    }
                    .shadow(color: GrimoireTheme.bloodRed.opacity(0.3), radius: 16)

                    VStack(spacing: 6) {
                        Text(spirit.name.uppercased())
                            .font(.system(size: 28, weight: .bold, design: .monospaced))
                            .foregroundColor(GrimoireTheme.boneWhite)
                            .shadow(color: GrimoireTheme.bloodRed.opacity(0.5), radius: 4)

                        Text("Spirit #\(spirit.id) of the Lemegeton Goetia")
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(GrimoireTheme.ashGray)
                    }

                    GrimoireDivider()

                    // Stats
                    HStack(spacing: 0) {
                        statBlock(label: "RANK", value: spirit.rank.rawValue)
                        Divider().background(GrimoireTheme.bloodRed.opacity(0.3)).frame(height: 40)
                        statBlock(label: "LEGIONS", value: "\(spirit.legions)")
                        Divider().background(GrimoireTheme.bloodRed.opacity(0.3)).frame(height: 40)
                        statBlock(label: "ELEMENT", value: spirit.element.rawValue)
                    }
                    .padding(16)
                    .grimoireCard(glowIntensity: 0.4)

                    // Power
                    VStack(alignment: .leading, spacing: 8) {
                        Text("PRIMARY POWER")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(GrimoireTheme.bloodRed)
                        Text(spirit.power)
                            .font(.system(size: 14, design: .monospaced))
                            .foregroundColor(GrimoireTheme.boneWhite)
                            .italic()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .grimoireCard(glowIntensity: 0.5)

                    // Description
                    VStack(alignment: .leading, spacing: 8) {
                        Text("FROM THE LEMEGETON")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(GrimoireTheme.bloodRed)
                        Text(spirit.description)
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(GrimoireTheme.boneWhite.opacity(0.85))
                            .lineSpacing(4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .grimoireCard(glowIntensity: 0.4)

                    // Pentacle
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ASSOCIATED PENTACLE")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(GrimoireTheme.bloodRed)
                        Text(associatedPentacle.name)
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundColor(GrimoireTheme.antiqueGold)
                        Text(associatedPentacle.purpose)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(GrimoireTheme.ashGray)

                        Button(action: { showPentacle = true }) {
                            Text("VIEW PENTACLE")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(GrimoireTheme.antiqueGold)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(GrimoireTheme.antiqueGold.opacity(0.08))
                                .cornerRadius(6)
                                .overlay(RoundedRectangle(cornerRadius: 6).stroke(GrimoireTheme.antiqueGold.opacity(0.4), lineWidth: 1))
                        }
                        .padding(.top, 4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .grimoireCard(glowIntensity: 0.4)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showPentacle) {
            PentacleDetailView(pentacle: associatedPentacle)
        }
    }

    private func statBlock(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 9, design: .monospaced))
                .foregroundColor(GrimoireTheme.ashGray)
            Text(value)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(GrimoireTheme.boneWhite)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    SpiritsView()
        .preferredColorScheme(.dark)
}

import Foundation

// MARK: - Element
enum Element: String, CaseIterable, Codable {
    case fire = "Fire"
    case water = "Water"
    case air = "Air"
    case earth = "Earth"

    var icon: String {
        switch self {
        case .fire: return "flame.fill"
        case .water: return "drop.fill"
        case .air: return "wind"
        case .earth: return "mountain.2.fill"
        }
    }

    var color: String {
        switch self {
        case .fire: return "fireColor"
        case .water: return "waterColor"
        case .air: return "airColor"
        case .earth: return "earthColor"
        }
    }
}

// MARK: - Spirit Rank
enum SpiritRank: String, Codable {
    case king = "King"
    case duke = "Duke"
    case prince = "Prince"
    case president = "President"
    case marquis = "Marquis"
    case earl = "Earl"
    case knight = "Knight"
    case count = "Count"
}

// MARK: - Goetia Spirit
struct GoetiaSpirit: Identifiable, Codable {
    let id: Int
    let name: String
    let rank: SpiritRank
    let element: Element
    let legions: Int
    let power: String
    let description: String
    let pentacleIndex: Int
}

// MARK: - Solomon Pentacle
struct SolomonPentacle: Identifiable, Codable {
    let id: Int
    let name: String
    let purpose: String
    let description: String
    let whenToUse: String
    let element: Element
}

// MARK: - EMF Reading State
enum EMFState: String {
    case calm = "No Anomaly"
    case mild = "Mild Disturbance"
    case moderate = "Moderate Presence"
    case strong = "Strong Manifestation"
    case intense = "Intense Entity"

    var threshold: ClosedRange<Double> {
        switch self {
        case .calm: return 0...25
        case .mild: return 25...50
        case .moderate: return 50...100
        case .strong: return 100...200
        case .intense: return 200...999
        }
    }

    var element: Element? {
        switch self {
        case .calm: return nil
        case .mild: return .air
        case .moderate: return .water
        case .strong: return .fire
        case .intense: return .earth
        }
    }
}

// MARK: - Banishing Ritual
struct BanishingRitual {
    static let lbrpAbbreviated: [String] = [
        "QABALISTIC CROSS: Touch forehead — 'ATEH'. Touch chest — 'MALKUTH'. Touch right shoulder — 'VE-GEBURAH'. Touch left shoulder — 'VE-GEDULAH'. Clasp hands — 'LE-OLAHM, AMEN'.",
        "BANISHING EARTH PENTAGRAM: Face East. Draw pentagram of Earth. Vibrate 'YHVH'. Repeat facing South — 'ADONAI'. West — 'EHEIEH'. North — 'AGLA'.",
        "ARCHANGEL INVOCATION: 'Before me — RAPHAEL. Behind me — GABRIEL. On my right — MICHAEL. On my left — AURIEL. For about me flames the Pentagram, and in the column shines the six-rayed star.'",
        "REPEAT QABALISTIC CROSS to seal the ritual. The circle is cast. No spirit may enter without your will."
    ]
}

// MARK: - Data Store
class ScannerDataStore {

    static let spirits: [GoetiaSpirit] = [
        GoetiaSpirit(
            id: 13,
            name: "Beleth",
            rank: .king,
            element: .fire,
            legions: 85,
            power: "Causes love between man and woman",
            description: "The thirteenth spirit is a mighty King and terrible. He rideth on a pale horse with trumpets and other kinds of musical instruments playing before him. He is very furious at his first appearance. He causeth all the love that may be, both of men and women.",
            pentacleIndex: 0
        ),
        GoetiaSpirit(
            id: 12,
            name: "Sitri",
            rank: .prince,
            element: .water,
            legions: 60,
            power: "Inflames with love and reveals secrets",
            description: "The twelfth spirit is Sitri, a great Prince. He appeareth at first with a leopard's head, and the wings of a griffin, but after the commandment of the master he putteth on human shape, very beautiful. He enflameth men with women's love, and women with men's love; and causeth them also to show themselves naked.",
            pentacleIndex: 1
        ),
        GoetiaSpirit(
            id: 9,
            name: "Paimon",
            rank: .king,
            element: .air,
            legions: 200,
            power: "Teaches arts, sciences, and secret things",
            description: "The ninth spirit is Paimon, a great King, and very obedient unto Lucifer. He appeareth in the form of a man sitting upon a dromedary with a crown most glorious upon his head. He maketh men subject to the will of the Exorcist. He giveth good familiars, and such as can teach all arts.",
            pentacleIndex: 2
        ),
        GoetiaSpirit(
            id: 1,
            name: "Bael",
            rank: .king,
            element: .earth,
            legions: 66,
            power: "Grants invisibility and wisdom",
            description: "The first principal spirit is a King ruling in the East, called Bael. He maketh thee to go Invisible. He ruleth over 66 Legions of Infernal Spirits. He appeareth in divers shapes, sometimes like a Cat, sometimes like a Toad, and sometimes like a Man, and sometimes all these forms at once.",
            pentacleIndex: 3
        ),
        GoetiaSpirit(
            id: 29,
            name: "Astaroth",
            rank: .duke,
            element: .fire,
            legions: 40,
            power: "Teaches liberal sciences and reveals secrets",
            description: "The twenty-ninth spirit is Astaroth, a mighty, strong Duke. He is a false angel, appearing in the form of a hurtful angel riding on an infernal beast like a dragon, and carrying in his right hand a viper. He giveth true answers of things past, present, and to come, and can discover all secrets.",
            pentacleIndex: 0
        ),
        GoetiaSpirit(
            id: 5,
            name: "Marbas",
            rank: .president,
            element: .water,
            legions: 36,
            power: "Reveals hidden things and causes/cures disease",
            description: "The fifth spirit is Marbas. He is a great President, and appeareth at first in the form of a great Lion, but afterwards, at the request of the master, he putteth on human shape. He answereth truly of things hidden or secret. He causeth diseases and cureth them. He giveth great wisdom and knowledge in mechanical arts.",
            pentacleIndex: 1
        ),
        GoetiaSpirit(
            id: 6,
            name: "Valefor",
            rank: .duke,
            element: .air,
            legions: 10,
            power: "Teaches thievery and maintains familiars",
            description: "The sixth spirit is Valefor, a mighty Duke. He is a good familiar, but tempteth them he is a familiar of to steal. He appeareth in the form of a lion with an ass's head, bellowing. He hath under his command ten legions of spirits.",
            pentacleIndex: 2
        ),
        GoetiaSpirit(
            id: 7,
            name: "Amon",
            rank: .marquis,
            element: .fire,
            legions: 40,
            power: "Procures love and reconciles controversies",
            description: "The seventh spirit is Amon, a strong and powerful Marquis. He appeareth at first with a wolf's head vomiting out flames of fire, but at the command of the exorcist he putteth on the shape of a man with dog's teeth beset in a head like a raven. He discerneth past and future, and reconcileth controversies between friends and foes.",
            pentacleIndex: 3
        ),
        GoetiaSpirit(
            id: 8,
            name: "Barbatos",
            rank: .duke,
            element: .earth,
            legions: 30,
            power: "Understands animals and reveals treasures",
            description: "The eighth spirit is Barbatos, a great Duke. He appeareth when the sun is in Sagittary with four noble kings and their companies of great troops. He giveth understanding of the voices of birds, lowing of bullocks, barking of dogs, and other creatures. He discovereth all things past and hidden treasures.",
            pentacleIndex: 4
        ),
        GoetiaSpirit(
            id: 11,
            name: "Gusion",
            rank: .duke,
            element: .water,
            legions: 40,
            power: "Discerns all things and bestows honor",
            description: "The eleventh spirit is Gusion, a strong and great Duke. He appeareth like a xenopilus. He telleth all things past, present, and to come, and showeth the meaning and resolution of all questions thou mayest ask. He reconcileth and conciliateth friendships, and giveth honour and dignity.",
            pentacleIndex: 1
        ),
        GoetiaSpirit(
            id: 15,
            name: "Eligos",
            rank: .duke,
            element: .air,
            legions: 60,
            power: "Discovers hidden things and causes war",
            description: "The fifteenth spirit in order is Eligos, a great Duke, and appeareth in the form of a goodly knight, carrying a lance, an ensign, and a serpent. He discovereth hidden things, and knoweth things to come; and of wars, and how the soldiers will or shall meet. He causeth the love of lords and great persons.",
            pentacleIndex: 2
        ),
        GoetiaSpirit(
            id: 16,
            name: "Zepar",
            rank: .duke,
            element: .fire,
            legions: 26,
            power: "Causes women to love men and makes them barren",
            description: "The sixteenth spirit is Zepar, a great Duke. He appeareth in red apparel and armour, like a soldier. His office is to cause women to love men, and to bring them together in love. He also maketh them barren. He governeth twenty-six legions of inferior spirits.",
            pentacleIndex: 0
        )
    ]

    static let pentacles: [SolomonPentacle] = [
        SolomonPentacle(
            id: 0,
            name: "First Pentacle of Solomon",
            purpose: "Protection and Authority",
            description: "This pentacle bears the divine name YHVH surrounded by the four archangels. It grants protection from all evil spirits and gives authority over them. The Hebrew letters at each point command the spirits to obey.",
            whenToUse: "Use when first encountering an unknown spiritual presence. This pentacle establishes your authority as a conjurer under divine protection.",
            element: .fire
        ),
        SolomonPentacle(
            id: 1,
            name: "Second Pentacle of Solomon",
            purpose: "Control of Spirits",
            description: "Inscribed with divine names and the seal of the spirit Paimon, this pentacle compels spirits to manifest and answer questions truthfully. The outer ring bears words of binding in ancient Hebrew.",
            whenToUse: "Deploy when a spirit refuses to communicate or attempts to deceive. Forces truthful answers and compliance.",
            element: .water
        ),
        SolomonPentacle(
            id: 2,
            name: "Third Pentacle of Solomon",
            purpose: "Invisibility and Concealment",
            description: "This pentacle, when properly consecrated, conceals the operator from hostile spiritual forces. The interlaced triangles represent the union of upper and lower worlds, creating a veil between realms.",
            whenToUse: "When you sense hostile intent from a detected presence. Creates a spiritual shield that renders you imperceptible to malevolent entities.",
            element: .air
        ),
        SolomonPentacle(
            id: 3,
            name: "Fourth Pentacle of Solomon",
            purpose: "Binding and Banishment",
            description: "The most powerful pentacle for binding troublesome spirits. Features the seal of Saturn with binding chains represented in the geometric pattern. Forces spirits back to their proper realm.",
            whenToUse: "When an entity refuses to leave or becomes threatening. Binds it completely and enables forced banishment through the LBRP.",
            element: .earth
        ),
        SolomonPentacle(
            id: 4,
            name: "Fifth Pentacle of Solomon",
            purpose: "Opening the Way",
            description: "Used to open gateways between worlds for communication with beneficial spirits. The triple circle with pentagram at center creates a protected zone for spiritual dialogue.",
            whenToUse: "When seeking specific knowledge or guidance from a spirit you have already identified as non-threatening. Opens communication channels safely.",
            element: .water
        )
    ]

    static func emfState(for reading: Double) -> EMFState {
        switch reading {
        case 0..<25: return .calm
        case 25..<50: return .mild
        case 50..<100: return .moderate
        case 100..<200: return .strong
        default: return .intense
        }
    }

    static func spirits(for element: Element) -> [GoetiaSpirit] {
        spirits.filter { $0.element == element }
    }

    static func randomSpirit(for element: Element) -> GoetiaSpirit? {
        spirits(for: element).randomElement()
    }

    static func pentacle(for spirit: GoetiaSpirit) -> SolomonPentacle {
        pentacles[spirit.pentacleIndex % pentacles.count]
    }
}

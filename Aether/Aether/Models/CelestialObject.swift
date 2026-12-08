import SwiftUI
import simd

enum CelestialCategory: String, CaseIterable, Identifiable {
    case all = "All"
    case planet = "Planets"
    case star = "Stars"
    case constellation = "Constellations"
    case deepSky = "Deep Sky"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .all: return "sparkles"
        case .planet: return "globe.americas.fill"
        case .star: return "star.fill"
        case .constellation: return "point.3.connected.trianglepath.dotted"
        case .deepSky: return "hurricane"
        }
    }
}

struct HorizontalCoord {
    /// Degrees above horizon (-90...+90)
    let altitudeDeg: Double
    /// Degrees clockwise from True North (0...360)
    let azimuthDeg: Double

    /// Unit vector in CoreMotion NWU world frame (+X = North, +Y = West, +Z = Up)
    var worldVector: SIMD3<Double> {
        let alt = altitudeDeg * .pi / 180.0
        let az = azimuthDeg * .pi / 180.0
        let cosAlt = cos(alt)
        return SIMD3<Double>(
            cosAlt * cos(az),
            -cosAlt * sin(az),
            sin(alt)
        )
    }

    var compassLabel: String {
        let dirs = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let idx = Int(((azimuthDeg + 22.5).truncatingRemainder(dividingBy: 360.0)) / 45.0) & 7
        return dirs[idx]
    }
}

struct CelestialObject: Identifiable, Hashable {
    let id: String
    let name: String
    let subtitle: String
    let category: CelestialCategory
    /// Right Ascension in degrees (0...360)
    let raDeg: Double
    /// Declination in degrees (-90...+90)
    let decDeg: Double
    /// Apparent visual magnitude (lower = brighter)
    let magnitude: Double
    let distanceLabel: String
    let spectralOrTint: String
    let summary: String
    let hasRings: Bool

    init(
        id: String,
        name: String,
        subtitle: String,
        category: CelestialCategory,
        raDeg: Double,
        decDeg: Double,
        magnitude: Double,
        distanceLabel: String,
        spectralOrTint: String = "A",
        summary: String,
        hasRings: Bool = false
    ) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.category = category
        self.raDeg = raDeg
        self.decDeg = decDeg
        self.magnitude = magnitude
        self.distanceLabel = distanceLabel
        self.spectralOrTint = spectralOrTint
        self.summary = summary
        self.hasRings = hasRings
    }

    var displayColor: Color {
        switch id {
        case "sun": return Color(red: 1.00, green: 0.86, blue: 0.45)
        case "moon": return Color(red: 0.90, green: 0.93, blue: 0.98)
        case "mercury": return Color(red: 0.78, green: 0.77, blue: 0.75)
        case "venus": return Color(red: 1.00, green: 0.95, blue: 0.78)
        case "mars": return Color(red: 0.96, green: 0.49, blue: 0.34)
        case "jupiter": return Color(red: 0.94, green: 0.81, blue: 0.64)
        case "saturn": return Color(red: 0.95, green: 0.87, blue: 0.65)
        case "uranus": return Color(red: 0.60, green: 0.89, blue: 0.95)
        case "neptune": return Color(red: 0.38, green: 0.58, blue: 0.98)
        default:
            if category == .deepSky {
                return GeminiTheme.violet
            }
            if category == .constellation {
                return GeminiTheme.cyan
            }
            return GeminiTheme.spectralColor(spectralOrTint)
        }
    }

    var formattedRA: String {
        let totalHours = (raDeg / 15.0).truncatingRemainder(dividingBy: 24.0)
        let h = Int(totalHours)
        let m = Int((totalHours - Double(h)) * 60.0)
        return String(format: "%02dh %02dm", h, m)
    }

    var formattedDec: String {
        let sign = decDeg >= 0 ? "+" : "−"
        let absVal = abs(decDeg)
        let d = Int(absVal)
        let m = Int((absVal - Double(d)) * 60.0)
        return String(format: "%@%02d° %02d'", sign, d, m)
    }
}

struct ConstellationDefinition: Identifiable {
    let id: String
    let name: String
    let latinMeaning: String
    let summary: String
    /// Pairs of star IDs from StarCatalog.stars
    let segments: [(String, String)]
    let anchorRA: Double
    let anchorDec: Double

    var asCelestialObject: CelestialObject {
        CelestialObject(
            id: "const_\(id)",
            name: name,
            subtitle: latinMeaning,
            category: .constellation,
            raDeg: anchorRA,
            decDeg: anchorDec,
            magnitude: 1.0,
            distanceLabel: "Constellation",
            spectralOrTint: "B",
            summary: summary
        )
    }
}

struct ProjectedObject: Identifiable {
    let object: CelestialObject
    let horizontal: HorizontalCoord
    let screenPoint: CGPoint
    let isInFront: Bool
    let angularDistanceFromCenterDeg: Double
    let deviceVector: SIMD3<Double>

    var id: String { object.id }
}

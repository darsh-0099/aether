import SwiftUI

enum GeminiTheme {
    // Deep obsidian canvas matching modern dark Gemini aesthetic
    static let obsidian = Color(red: 0.043, green: 0.051, blue: 0.075)       // #0B0D13
    static let zenith = Color(red: 0.024, green: 0.031, blue: 0.055)         // #06080E
    static let horizonGlow = Color(red: 0.090, green: 0.125, blue: 0.215)    // #172037
    static let surface = Color(red: 0.098, green: 0.110, blue: 0.145)        // #191C25
    static let surfaceElevated = Color(red: 0.133, green: 0.149, blue: 0.196)
    static let borderSubtle = Color.white.opacity(0.11)
    static let textPrimary = Color(red: 0.945, green: 0.957, blue: 0.985)
    static let textSecondary = Color(red: 0.620, green: 0.665, blue: 0.755)

    // Signature Gemini iridescent spectrum
    static let blue = Color(red: 0.30, green: 0.56, blue: 0.98)
    static let cyan = Color(red: 0.42, green: 0.84, blue: 1.00)
    static let violet = Color(red: 0.62, green: 0.45, blue: 0.92)
    static let rose = Color(red: 0.86, green: 0.42, blue: 0.55)

    static let nightRed = Color(red: 0.92, green: 0.22, blue: 0.22)

    static var accentGradient: LinearGradient {
        LinearGradient(
            colors: [cyan, blue, violet, rose],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var subtleRingGradient: AngularGradient {
        AngularGradient(
            colors: [cyan, blue, violet, rose, cyan],
            center: .center
        )
    }

    static func spectralColor(_ code: String) -> Color {
        switch code.prefix(1).uppercased() {
        case "O": return Color(red: 0.62, green: 0.76, blue: 1.00)
        case "B": return Color(red: 0.72, green: 0.83, blue: 1.00)
        case "A": return Color(red: 0.90, green: 0.94, blue: 1.00)
        case "F": return Color(red: 0.99, green: 0.97, blue: 0.90)
        case "G": return Color(red: 1.00, green: 0.93, blue: 0.78)
        case "K": return Color(red: 1.00, green: 0.82, blue: 0.60)
        case "M": return Color(red: 1.00, green: 0.64, blue: 0.48)
        default:  return Color.white
        }
    }
}

struct GeminiSparkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let cx = rect.midX
        let cy = rect.midY
        let rx = rect.width * 0.5
        let ry = rect.height * 0.5
        let steps = 72

        for i in 0...steps {
            let theta = (Double(i) / Double(steps)) * 2.0 * .pi
            let ct = cos(theta)
            let st = sin(theta)
            let x = cx + rx * copysign(pow(abs(ct), 1.65), ct)
            let y = cy + ry * copysign(pow(abs(st), 1.65), st)
            let pt = CGPoint(x: x, y: y)
            if i == 0 {
                path.move(to: pt)
            } else {
                path.addLine(to: pt)
            }
        }
        path.closeSubpath()
        return path
    }
}

struct GeminiGlassPill: ViewModifier {
    var cornerRadius: CGFloat = 24
    var nightVision: Bool = false

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(nightVision ? Color(red: 0.14, green: 0.02, blue: 0.02).opacity(0.86) : GeminiTheme.surface.opacity(0.76))
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        nightVision ? GeminiTheme.nightRed.opacity(0.30) : GeminiTheme.borderSubtle,
                        lineWidth: 1
                    )
            )
    }
}

extension View {
    func geminiGlass(cornerRadius: CGFloat = 24, nightVision: Bool = false) -> some View {
        modifier(GeminiGlassPill(cornerRadius: cornerRadius, nightVision: nightVision))
    }
}

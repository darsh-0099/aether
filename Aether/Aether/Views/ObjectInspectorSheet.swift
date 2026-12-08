import SwiftUI

struct ObjectInspectorSheet: View {
    let object: CelestialObject
    let horizontal: HorizontalCoord
    let isTracked: Bool
    let nightVision: Bool
    let onToggleTrack: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Header row
            HStack(alignment: .center, spacing: 14) {
                ZStack {
                    Circle()
                        .fill((nightVision ? GeminiTheme.nightRed : object.displayColor).opacity(0.18))
                        .frame(width: 48, height: 48)
                    GeminiSparkShape()
                        .fill(nightVision
                              ? AnyShapeStyle(GeminiTheme.nightRed)
                              : AnyShapeStyle(object.displayColor))
                        .frame(width: 22, height: 22)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(object.name)
                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                        .foregroundStyle(nightVision ? GeminiTheme.nightRed : GeminiTheme.textPrimary)
                    Text(object.subtitle)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(nightVision ? GeminiTheme.nightRed.opacity(0.7) : GeminiTheme.textSecondary)
                }

                Spacer()

                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(GeminiTheme.textSecondary)
                        .frame(width: 32, height: 32)
                        .background(Color.white.opacity(0.08), in: Circle())
                }
            }

            // Live sky visibility pill
            HStack(spacing: 8) {
                Circle()
                    .fill(horizontal.altitudeDeg >= 0 ? Color.green : Color.orange)
                    .frame(width: 7, height: 7)
                Text(horizontal.altitudeDeg >= 0 ? "Visible Above Horizon" : "Currently Below Horizon")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(nightVision ? GeminiTheme.nightRed : GeminiTheme.textPrimary)
                Spacer()
                Text(object.distanceLabel)
                    .font(.system(size: 12.5, weight: .medium, design: .monospaced))
                    .foregroundStyle(GeminiTheme.textSecondary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            // Telemetry grid
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                metricTile(title: "ALTITUDE", value: String(format: "%+.1f°", horizontal.altitudeDeg))
                metricTile(title: "AZIMUTH", value: String(format: "%.1f° %@", horizontal.azimuthDeg, horizontal.compassLabel))
                metricTile(title: "RIGHT ASCENSION", value: object.formattedRA)
                metricTile(title: "DECLINATION", value: object.formattedDec)
            }

            // Description
            Text(object.summary)
                .font(.system(size: 14.5, weight: .regular))
                .lineSpacing(3)
                .foregroundStyle(nightVision ? GeminiTheme.nightRed.opacity(0.85) : GeminiTheme.textSecondary)

            // Primary Gemini-gradient action button
            Button(action: onToggleTrack) {
                HStack(spacing: 8) {
                    Image(systemName: isTracked ? "scope" : "location.north.line.fill")
                        .font(.system(size: 14, weight: .semibold))
                    Text(isTracked ? "Stop Guiding" : "Guide Me To \(object.name)")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    trackButtonStyle,
                    in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                )
            }
        }
        .padding(22)
        .background(nightVision ? Color(red: 0.08, green: 0.01, blue: 0.01) : GeminiTheme.obsidian)
    }

    private var trackButtonStyle: AnyShapeStyle {
        if nightVision {
            return AnyShapeStyle(GeminiTheme.nightRed.opacity(0.8))
        } else if isTracked {
            return AnyShapeStyle(GeminiTheme.surfaceElevated)
        } else {
            return AnyShapeStyle(GeminiTheme.accentGradient)
        }
    }

    private func metricTile(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .tracking(0.8)
                .foregroundStyle(GeminiTheme.textSecondary)
            Text(value)
                .font(.system(size: 15, weight: .semibold, design: .monospaced))
                .foregroundStyle(nightVision ? GeminiTheme.nightRed : GeminiTheme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

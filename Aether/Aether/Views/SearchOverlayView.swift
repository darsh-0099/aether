import SwiftUI

struct SearchOverlayView: View {
    let objects: [CelestialObject]
    let sensors: SkySensorManager
    let date: Date
    let nightVision: Bool
    let onSelect: (CelestialObject) -> Void
    let onClose: () -> Void

    @State private var query: String = ""
    @State private var selectedCategory: CelestialCategory = .all

    private var filteredObjects: [CelestialObject] {
        objects.filter { obj in
            let matchesCat = selectedCategory == .all || obj.category == selectedCategory
            let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty { return matchesCat }
            return matchesCat && (
                obj.name.localizedCaseInsensitiveContains(trimmed) ||
                obj.subtitle.localizedCaseInsensitiveContains(trimmed)
            )
        }
        .sorted { lhs, rhs in
            if lhs.category == .planet && rhs.category != .planet { return true }
            if lhs.category != .planet && rhs.category == .planet { return false }
            return lhs.magnitude < rhs.magnitude
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                // Gemini-style search bar
                HStack(spacing: 10) {
                    GeminiSparkShape()
                        .fill(nightVision ? AnyShapeStyle(GeminiTheme.nightRed) : AnyShapeStyle(GeminiTheme.accentGradient))
                        .frame(width: 16, height: 16)
                    TextField("Search Jupiter, Orion, Andromeda...", text: $query)
                        .textFieldStyle(.plain)
                        .foregroundStyle(nightVision ? GeminiTheme.nightRed : GeminiTheme.textPrimary)
                        .autocorrectionDisabled()
                    if !query.isEmpty {
                        Button { query = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(GeminiTheme.textSecondary)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
                .background(GeminiTheme.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(GeminiTheme.borderSubtle, lineWidth: 1)
                )
                .padding(.horizontal, 18)

                // Category chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(CelestialCategory.allCases) { category in
                            let isSelected = selectedCategory == category
                            Button {
                                withAnimation(.snappy) { selectedCategory = category }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: category.icon)
                                        .font(.system(size: 11, weight: .semibold))
                                    Text(category.rawValue)
                                        .font(.system(size: 13, weight: .medium, design: .rounded))
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .foregroundStyle(isSelected ? .white : GeminiTheme.textSecondary)
                                .background(
                                    isSelected
                                        ? (nightVision ? AnyShapeStyle(GeminiTheme.nightRed) : AnyShapeStyle(GeminiTheme.accentGradient))
                                        : AnyShapeStyle(GeminiTheme.surface),
                                    in: Capsule()
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                }

                // Results list
                List {
                    ForEach(filteredObjects) { obj in
                        let horiz = AstronomyEngine.horizontalCoordinates(
                            raDeg: obj.raDeg,
                            decDeg: obj.decDeg,
                            latitudeDeg: sensors.latitudeDeg,
                            longitudeDeg: sensors.longitudeDeg,
                            date: date
                        )
                        Button {
                            onSelect(obj)
                        } label: {
                            HStack(spacing: 14) {
                                Circle()
                                    .fill(nightVision ? GeminiTheme.nightRed : obj.displayColor)
                                    .frame(width: 11, height: 11)
                                    .shadow(color: (nightVision ? GeminiTheme.nightRed : obj.displayColor).opacity(0.7), radius: 5)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(obj.name)
                                        .font(.system(size: 15.5, weight: .semibold, design: .rounded))
                                        .foregroundStyle(nightVision ? GeminiTheme.nightRed : GeminiTheme.textPrimary)
                                    Text(obj.subtitle)
                                        .font(.system(size: 12.5))
                                        .foregroundStyle(GeminiTheme.textSecondary)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(horiz.altitudeDeg >= 0 ? String(format: "+%.0f° %@", horiz.altitudeDeg, horiz.compassLabel) : "Below")
                                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                        .foregroundStyle(horiz.altitudeDeg >= 0 ? GeminiTheme.cyan : GeminiTheme.textSecondary)
                                    Text(obj.distanceLabel)
                                        .font(.system(size: 11))
                                        .foregroundStyle(GeminiTheme.textSecondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .padding(.top, 12)
            .background(nightVision ? Color(red: 0.06, green: 0.01, blue: 0.01) : GeminiTheme.obsidian)
            .navigationTitle("Explore Sky")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done", action: onClose)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                }
            }
        }
    }
}

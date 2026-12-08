import SwiftUI
import Combine
import UIKit

struct ContentView: View {
    @State private var sensors = SkySensorManager()
    @State private var now = Date()

    // Viewfinder layers & modes
    @State private var showConstellations = true
    @State private var showGrid = false
    @State private var showLabels = true
    @State private var cameraAREnabled = false
    @State private var nightVision = false
    @State private var activeFilter: CelestialCategory = .all

    // Selection & sheets
    @State private var centeredObject: CelestialObject?
    @State private var inspectedObject: CelestialObject?
    @State private var trackedObject: CelestialObject?
    @State private var showSearch = false
    @State private var showLayerMenu = false

    private let clockTimer = Timer.publish(every: 10, on: .main, in: .common).autoconnect()

    private var allObjects: [CelestialObject] {
        AstronomyEngine.solarSystemObjects(for: now)
            + StarCatalog.stars
            + StarCatalog.deepSkyObjects
            + StarCatalog.constellations.map { $0.asCelestialObject }
    }

    var body: some View {
        ZStack {
            // Optional live AR camera layer behind the sky overlay
            if cameraAREnabled {
                CameraPreviewView(isActive: true)
                    .ignoresSafeArea()
            }

            // Interactive Sky Viewfinder
            SkyCanvasView(
                sensors: sensors,
                objects: allObjects,
                date: now,
                showConstellations: showConstellations,
                showGrid: showGrid,
                showLabels: showLabels,
                cameraAREnabled: cameraAREnabled,
                nightVision: nightVision,
                activeFilter: activeFilter,
                trackedObject: trackedObject,
                onTapObject: { obj in
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    inspectedObject = obj
                },
                onCenterLockChanged: { locked in
                    if locked?.id != centeredObject?.id, locked != nil {
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    }
                    centeredObject = locked
                }
            )

            // Minimalist Gemini-inspired Floating HUD
            VStack(spacing: 0) {
                topFloatingBar
                    .padding(.top, 10)
                    .padding(.horizontal, 16)

                if let tracked = trackedObject {
                    trackingBanner(for: tracked)
                        .padding(.top, 10)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                Spacer()

                // Live center-reticle pill when aimed at an object
                if let centered = centeredObject {
                    Button {
                        inspectedObject = centered
                    } label: {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(nightVision ? GeminiTheme.nightRed : centered.displayColor)
                                .frame(width: 8, height: 8)
                            Text(centered.name)
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundStyle(nightVision ? GeminiTheme.nightRed : GeminiTheme.textPrimary)
                            Text("•")
                                .foregroundStyle(GeminiTheme.textSecondary)
                            Text(centered.subtitle)
                                .font(.system(size: 12.5))
                                .foregroundStyle(GeminiTheme.textSecondary)
                                .lineLimit(1)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(GeminiTheme.textSecondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .geminiGlass(cornerRadius: 20, nightVision: nightVision)
                    }
                    .padding(.bottom, 12)
                    .transition(.scale(scale: 0.94).combined(with: .opacity))
                }

                bottomGeminiDock
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { sensors.start() }
        .onDisappear { sensors.stop() }
        .onReceive(clockTimer) { tick in now = tick }
        .sheet(item: $inspectedObject) { obj in
            let horiz = AstronomyEngine.horizontalCoordinates(
                raDeg: obj.raDeg,
                decDeg: obj.decDeg,
                latitudeDeg: sensors.latitudeDeg,
                longitudeDeg: sensors.longitudeDeg,
                date: now
            )
            ObjectInspectorSheet(
                object: obj,
                horizontal: horiz,
                isTracked: trackedObject?.id == obj.id,
                nightVision: nightVision,
                onToggleTrack: {
                    if trackedObject?.id == obj.id {
                        trackedObject = nil
                    } else {
                        trackedObject = obj
                    }
                    inspectedObject = nil
                },
                onDismiss: { inspectedObject = nil }
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showSearch) {
            SearchOverlayView(
                objects: allObjects,
                sensors: sensors,
                date: now,
                nightVision: nightVision,
                onSelect: { obj in
                    trackedObject = obj
                    showSearch = false
                },
                onClose: { showSearch = false }
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Top Floating Pill

    private var topFloatingBar: some View {
        HStack(spacing: 10) {
            // Brand + Live Azimuth/Altitude Pill
            HStack(spacing: 10) {
                GeminiSparkShape()
                    .fill(nightVision ? AnyShapeStyle(GeminiTheme.nightRed) : AnyShapeStyle(GeminiTheme.accentGradient))
                    .frame(width: 18, height: 18)

                VStack(alignment: .leading, spacing: 1) {
                    Text("Aether")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(nightVision ? GeminiTheme.nightRed : GeminiTheme.textPrimary)
                    Text(String(format: "AZ %03.0f°  ALT %+.0f°", sensors.pointingAzimuthDeg, sensors.pointingAltitudeDeg))
                        .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                        .foregroundStyle(nightVision ? GeminiTheme.nightRed.opacity(0.75) : GeminiTheme.textSecondary)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .geminiGlass(cornerRadius: 22, nightVision: nightVision)

            Spacer()

            // Quick Action Pill (Live Sensors, AR Camera, Night Red)
            HStack(spacing: 4) {
                hudIconButton(
                    systemName: sensors.isLiveSensorsEnabled ? "gyroscope" : "hand.draw",
                    isActive: sensors.isLiveSensorsEnabled
                ) {
                    sensors.setLiveSensors(!sensors.isLiveSensorsEnabled)
                }

                hudIconButton(
                    systemName: cameraAREnabled ? "camera.fill" : "camera",
                    isActive: cameraAREnabled
                ) {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        cameraAREnabled.toggle()
                    }
                }

                hudIconButton(
                    systemName: nightVision ? "eye.fill" : "moon.stars",
                    isActive: nightVision
                ) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        nightVision.toggle()
                    }
                }
            }
            .padding(5)
            .geminiGlass(cornerRadius: 22, nightVision: nightVision)
        }
    }

    private func hudIconButton(systemName: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(isActive ? .white : GeminiTheme.textSecondary)
                .frame(width: 34, height: 34)
                .background(
                    isActive
                        ? (nightVision ? AnyShapeStyle(GeminiTheme.nightRed.opacity(0.75)) : AnyShapeStyle(GeminiTheme.accentGradient))
                        : AnyShapeStyle(Color.clear),
                    in: Circle()
                )
        }
    }

    private func trackingBanner(for obj: CelestialObject) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "scope")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(nightVision ? GeminiTheme.nightRed : GeminiTheme.cyan)
            Text("Guiding to \(obj.name)")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(nightVision ? GeminiTheme.nightRed : GeminiTheme.textPrimary)
            Button {
                withAnimation { trackedObject = nil }
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(GeminiTheme.textSecondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .geminiGlass(cornerRadius: 18, nightVision: nightVision)
    }

    // MARK: - Bottom Gemini-Inspired Search & Filter Dock

    private var bottomGeminiDock: some View {
        VStack(spacing: 10) {
            // Optional compact layer toggles
            if showLayerMenu {
                HStack(spacing: 8) {
                    layerChip(title: "Lines", icon: "point.3.connected.trianglepath.dotted", isOn: $showConstellations)
                    layerChip(title: "Labels", icon: "textformat", isOn: $showLabels)
                    layerChip(title: "Grid", icon: "grid", isOn: $showGrid)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            // Category filter pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(CelestialCategory.allCases) { category in
                        let isSelected = activeFilter == category
                        Button {
                            withAnimation(.snappy) { activeFilter = category }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: category.icon)
                                    .font(.system(size: 11, weight: .semibold))
                                Text(category.rawValue)
                                    .font(.system(size: 12.5, weight: .medium, design: .rounded))
                            }
                            .padding(.horizontal, 13)
                            .padding(.vertical, 7)
                            .foregroundStyle(isSelected ? .white : GeminiTheme.textSecondary)
                            .background(
                                isSelected
                                    ? (nightVision ? AnyShapeStyle(GeminiTheme.nightRed.opacity(0.8)) : AnyShapeStyle(GeminiTheme.accentGradient))
                                    : AnyShapeStyle(GeminiTheme.surface.opacity(0.65)),
                                in: Capsule()
                            )
                            .overlay(
                                Capsule().strokeBorder(GeminiTheme.borderSubtle, lineWidth: isSelected ? 0 : 1)
                            )
                        }
                    }
                }
            }

            // Signature Gemini-style floating prompt/search bar
            HStack(spacing: 12) {
                Button {
                    showSearch = true
                } label: {
                    HStack(spacing: 10) {
                        GeminiSparkShape()
                            .fill(nightVision ? AnyShapeStyle(GeminiTheme.nightRed) : AnyShapeStyle(GeminiTheme.accentGradient))
                            .frame(width: 17, height: 17)
                        Text("Find planets, stars, constellations...")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundStyle(GeminiTheme.textSecondary)
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }

                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        showLayerMenu.toggle()
                    }
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(showLayerMenu ? .white : GeminiTheme.textSecondary)
                        .frame(width: 36, height: 36)
                        .background(
                            showLayerMenu
                                ? (nightVision ? AnyShapeStyle(GeminiTheme.nightRed.opacity(0.8)) : AnyShapeStyle(GeminiTheme.accentGradient))
                                : AnyShapeStyle(Color.white.opacity(0.08)),
                            in: Circle()
                        )
                }
            }
            .padding(.leading, 18)
            .padding(.trailing, 8)
            .padding(.vertical, 8)
            .geminiGlass(cornerRadius: 28, nightVision: nightVision)
        }
    }

    private func layerChip(title: String, icon: String, isOn: Binding<Bool>) -> some View {
        Button {
            withAnimation(.snappy) { isOn.wrappedValue.toggle() }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(title)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .foregroundStyle(isOn.wrappedValue ? .white : GeminiTheme.textSecondary)
            .geminiGlass(cornerRadius: 16, nightVision: nightVision)
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isOn.wrappedValue ? (nightVision ? GeminiTheme.nightRed : GeminiTheme.cyan) : .clear, lineWidth: 1.2)
            )
        }
    }
}

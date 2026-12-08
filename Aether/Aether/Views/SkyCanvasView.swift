import SwiftUI
import simd

struct SkyCanvasView: View {
    let sensors: SkySensorManager
    let objects: [CelestialObject]
    let date: Date
    let showConstellations: Bool
    let showGrid: Bool
    let showLabels: Bool
    let cameraAREnabled: Bool
    let nightVision: Bool
    let activeFilter: CelestialCategory
    let trackedObject: CelestialObject?
    let onTapObject: (CelestialObject) -> Void
    let onCenterLockChanged: (CelestialObject?) -> Void

    @State private var lastDragValue: CGSize = .zero
    @State private var lastMagnification: CGFloat = 1.0

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let projectedMap = computeProjections(viewport: size)
            let centered = findCenteredObject(from: projectedMap)

            ZStack {
                // Background sky gradient (translucent when Camera AR is active)
                skyBackground(viewport: size)

                // High-performance 60/120fps Canvas
                Canvas { context, canvasSize in
                    if showGrid {
                        drawAzimuthGrid(context: &context, size: canvasSize)
                    }
                    drawHorizon(context: &context, size: canvasSize)
                    if showConstellations {
                        drawConstellations(context: &context, size: canvasSize, projectedMap: projectedMap)
                    }
                    drawCelestialObjects(context: &context, size: canvasSize, projectedMap: projectedMap, centeredID: centered?.id)
                }
                .allowsHitTesting(false)

                // Precision Gemini-style center reticle
                centerReticle(lockedObject: centered)
                    .allowsHitTesting(false)

                // Directional target guidance arrow when searching/tracking an object off-screen
                if let tracked = trackedObject, let proj = projectedMap[tracked.id] {
                    targetGuidanceOverlay(target: proj, viewport: size)
                        .allowsHitTesting(false)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { location in
                if let hit = nearestTappedObject(at: location, in: projectedMap) {
                    onTapObject(hit)
                }
            }
            .gesture(
                DragGesture(minimumDistance: 4)
                    .onChanged { value in
                        let dx = value.translation.width - lastDragValue.width
                        let dy = value.translation.height - lastDragValue.height
                        lastDragValue = value.translation
                        let sensitivity = sensors.fieldOfViewDeg / max(size.width, 320.0)
                        sensors.panManually(deltaAzimuth: -dx * sensitivity, deltaAltitude: dy * sensitivity)
                    }
                    .onEnded { _ in
                        lastDragValue = .zero
                    }
            )
            .simultaneousGesture(
                MagnificationGesture()
                    .onChanged { value in
                        let delta = value / lastMagnification
                        lastMagnification = value
                        sensors.adjustZoom(scaleDelta: Double(delta))
                    }
                    .onEnded { _ in
                        lastMagnification = 1.0
                    }
            )
            .onChange(of: centered?.id) { _, _ in
                onCenterLockChanged(centered)
            }
        }
        .ignoresSafeArea()
    }

    @ViewBuilder
    private func skyBackground(viewport: CGSize) -> some View {
        if cameraAREnabled {
            LinearGradient(
                colors: [
                    Color.black.opacity(0.32),
                    Color.black.opacity(0.18),
                    Color.black.opacity(0.42)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        } else if nightVision {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.0, blue: 0.0),
                    Color(red: 0.08, green: 0.01, blue: 0.01)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            ZStack {
                LinearGradient(
                    colors: [GeminiTheme.zenith, GeminiTheme.obsidian, GeminiTheme.horizonGlow.opacity(0.75)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                // Soft Gemini ambient nebula tint
                RadialGradient(
                    colors: [GeminiTheme.blue.opacity(0.10), GeminiTheme.violet.opacity(0.06), .clear],
                    center: .init(x: 0.5, y: 0.28),
                    startRadius: 20,
                    endRadius: viewport.height * 0.65
                )
            }
        }
    }

    private func computeProjections(viewport: CGSize) -> [String: ProjectedObject] {
        var map: [String: ProjectedObject] = [:]
        map.reserveCapacity(objects.count)

        for obj in objects {
            let horiz = AstronomyEngine.horizontalCoordinates(
                raDeg: obj.raDeg,
                decDeg: obj.decDeg,
                latitudeDeg: sensors.latitudeDeg,
                longitudeDeg: sensors.longitudeDeg,
                date: date
            )
            let proj = sensors.project(horiz.worldVector, viewportSize: viewport)
            map[obj.id] = ProjectedObject(
                object: obj,
                horizontal: horiz,
                screenPoint: proj.point,
                isInFront: proj.inFront,
                angularDistanceFromCenterDeg: proj.angularDistDeg,
                deviceVector: proj.deviceVec
            )
        }
        return map
    }

    private func findCenteredObject(from map: [String: ProjectedObject]) -> CelestialObject? {
        let thresholdDeg = 4.2
        return map.values
            .filter { $0.isInFront && $0.angularDistanceFromCenterDeg < thresholdDeg && matchesFilter($0.object) }
            .min(by: { $0.angularDistanceFromCenterDeg < $1.angularDistanceFromCenterDeg })?
            .object
    }

    private func nearestTappedObject(at point: CGPoint, in map: [String: ProjectedObject]) -> CelestialObject? {
        let maxHitRadius: CGFloat = 44.0
        var best: (CelestialObject, CGFloat)?
        for proj in map.values where proj.isInFront && matchesFilter(proj.object) {
            let dist = hypot(proj.screenPoint.x - point.x, proj.screenPoint.y - point.y)
            if dist <= maxHitRadius {
                if let current = best {
                    if dist < current.1 { best = (proj.object, dist) }
                } else {
                    best = (proj.object, dist)
                }
            }
        }
        return best?.0
    }

    private func matchesFilter(_ obj: CelestialObject) -> Bool {
        activeFilter == .all || obj.category == activeFilter
    }

    // MARK: - Canvas Drawing

    private func drawAzimuthGrid(context: inout GraphicsContext, size: CGSize) {
        let gridColor = nightVision ? GeminiTheme.nightRed.opacity(0.14) : Color.white.opacity(0.065)

        // Altitude rings every 30 degrees
        for alt in stride(from: -30.0, through: 60.0, by: 30.0) where alt != 0 {
            var path = Path()
            var penDown = false
            for az in stride(from: 0.0, through: 360.0, by: 6.0) {
                let h = HorizontalCoord(altitudeDeg: alt, azimuthDeg: az)
                let p = sensors.project(h.worldVector, viewportSize: size)
                if p.inFront && abs(p.point.x) < size.width * 2.5 && abs(p.point.y) < size.height * 2.5 {
                    if !penDown { path.move(to: p.point); penDown = true }
                    else { path.addLine(to: p.point) }
                } else {
                    penDown = false
                }
            }
            context.stroke(path, with: .color(gridColor), lineWidth: 0.75)
        }

        // Azimuth meridians every 45 degrees
        for az in stride(from: 0.0, to: 360.0, by: 45.0) {
            var path = Path()
            var penDown = false
            for alt in stride(from: -60.0, through: 88.0, by: 5.0) {
                let h = HorizontalCoord(altitudeDeg: alt, azimuthDeg: az)
                let p = sensors.project(h.worldVector, viewportSize: size)
                if p.inFront && abs(p.point.x) < size.width * 2.5 && abs(p.point.y) < size.height * 2.5 {
                    if !penDown { path.move(to: p.point); penDown = true }
                    else { path.addLine(to: p.point) }
                } else {
                    penDown = false
                }
            }
            context.stroke(path, with: .color(gridColor), lineWidth: 0.75)
        }
    }

    private func drawHorizon(context: inout GraphicsContext, size: CGSize) {
        var horizonPath = Path()
        var penDown = false
        for az in stride(from: 0.0, through: 360.0, by: 3.0) {
            let h = HorizontalCoord(altitudeDeg: 0.0, azimuthDeg: az)
            let p = sensors.project(h.worldVector, viewportSize: size)
            if p.inFront && abs(p.point.x) < size.width * 2.2 && abs(p.point.y) < size.height * 2.2 {
                if !penDown { horizonPath.move(to: p.point); penDown = true }
                else { horizonPath.addLine(to: p.point) }
            } else {
                penDown = false
            }
        }
        let lineColor = nightVision ? GeminiTheme.nightRed.opacity(0.45) : GeminiTheme.cyan.opacity(0.32)
        context.stroke(horizonPath, with: .color(lineColor), style: StrokeStyle(lineWidth: 1.2, dash: [6, 6]))

        // Cardinal compass labels
        let cardinals: [(Double, String)] = [
            (0, "N"), (45, "NE"), (90, "E"), (135, "SE"),
            (180, "S"), (225, "SW"), (270, "W"), (315, "NW")
        ]
        for (az, label) in cardinals {
            let h = HorizontalCoord(altitudeDeg: 0.0, azimuthDeg: az)
            let p = sensors.project(h.worldVector, viewportSize: size)
            if p.inFront && p.point.x > -20 && p.point.x < size.width + 20 && p.point.y > -20 && p.point.y < size.height + 20 {
                let isPrimary = label.count == 1
                let textColor: Color = nightVision
                    ? GeminiTheme.nightRed.opacity(isPrimary ? 0.95 : 0.55)
                    : (label == "N" ? GeminiTheme.cyan : Color.white.opacity(isPrimary ? 0.78 : 0.42))
                let text = Text(label)
                    .font(.system(size: isPrimary ? 13 : 10, weight: isPrimary ? .semibold : .medium, design: .rounded))
                    .foregroundColor(textColor)
                context.draw(text, at: CGPoint(x: p.point.x, y: p.point.y + 14))
            }
        }
    }

    private func drawConstellations(context: inout GraphicsContext, size: CGSize, projectedMap: [String: ProjectedObject]) {
        let lineColor = nightVision
            ? GeminiTheme.nightRed.opacity(0.32)
            : GeminiTheme.blue.opacity(activeFilter == .constellation ? 0.62 : 0.34)

        for constellation in StarCatalog.constellations {
            var path = Path()
            for (aID, bID) in constellation.segments {
                guard let pa = projectedMap[aID], let pb = projectedMap[bID],
                      pa.isInFront, pb.isInFront else { continue }
                let margin: CGFloat = 320
                guard pa.screenPoint.x > -margin && pa.screenPoint.x < size.width + margin &&
                      pa.screenPoint.y > -margin && pa.screenPoint.y < size.height + margin else { continue }
                path.move(to: pa.screenPoint)
                path.addLine(to: pb.screenPoint)
            }
            context.stroke(path, with: .color(lineColor), style: StrokeStyle(lineWidth: 1.15, lineCap: .round))

            if showLabels, let anchor = projectedMap["const_\(constellation.id)"], anchor.isInFront {
                let pt = anchor.screenPoint
                if pt.x > 16 && pt.x < size.width - 16 && pt.y > 40 && pt.y < size.height - 40 {
                    let opacity = activeFilter == .constellation ? 0.92 : 0.54
                    let labelText = Text(constellation.name.uppercased())
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .tracking(1.6)
                        .foregroundColor(nightVision ? GeminiTheme.nightRed.opacity(opacity) : GeminiTheme.cyan.opacity(opacity))
                    context.draw(labelText, at: pt)
                }
            }
        }
    }

    private func drawCelestialObjects(
        context: inout GraphicsContext,
        size: CGSize,
        projectedMap: [String: ProjectedObject],
        centeredID: String?
    ) {
        for proj in projectedMap.values where proj.isInFront {
            let obj = proj.object
            if obj.category == .constellation { continue }
            let pt = proj.screenPoint
            guard pt.x > -40 && pt.x < size.width + 40 && pt.y > -40 && pt.y < size.height + 40 else { continue }

            let isDimmed = !matchesFilter(obj)
            let isBelowHorizon = proj.horizontal.altitudeDeg < 0
            let isTracked = trackedObject?.id == obj.id
            let isCentered = centeredID == obj.id
            let baseAlpha: Double = isDimmed ? 0.18 : (isBelowHorizon ? 0.34 : 1.0)
            let tint = nightVision ? GeminiTheme.nightRed : obj.displayColor

            switch obj.category {
            case .planet:
                let radius: CGFloat = (obj.id == "sun" || obj.id == "moon") ? 11.5 : 6.8
                // Soft outer bloom
                let glowRect = CGRect(x: pt.x - radius * 2.5, y: pt.y - radius * 2.5, width: radius * 5, height: radius * 5)
                context.fill(
                    Path(ellipseIn: glowRect),
                    with: .radialGradient(
                        Gradient(colors: [tint.opacity(0.42 * baseAlpha), .clear]),
                        center: pt,
                        startRadius: radius * 0.4,
                        endRadius: radius * 2.5
                    )
                )

                // Saturn's iconic ring
                if obj.hasRings {
                    var ringPath = Path(ellipseIn: CGRect(x: pt.x - radius * 2.2, y: pt.y - radius * 0.65, width: radius * 4.4, height: radius * 1.3))
                    let transform = CGAffineTransform(translationX: pt.x, y: pt.y)
                        .rotated(by: -0.35)
                        .translatedBy(x: -pt.x, y: -pt.y)
                    ringPath = ringPath.applying(transform)
                    context.stroke(ringPath, with: .color(tint.opacity(0.75 * baseAlpha)), lineWidth: 1.8)
                }

                // Planet disc
                let disc = CGRect(x: pt.x - radius, y: pt.y - radius, width: radius * 2, height: radius * 2)
                context.fill(Path(ellipseIn: disc), with: .color(tint.opacity(baseAlpha)))
                context.stroke(Path(ellipseIn: disc.insetBy(dx: -3, dy: -3)),
                               with: .color(tint.opacity((isTracked || isCentered ? 0.85 : 0.28) * baseAlpha)),
                               lineWidth: isTracked ? 1.6 : 0.9)

                if showLabels && !isDimmed {
                    let lbl = Text(obj.name)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor((nightVision ? GeminiTheme.nightRed : GeminiTheme.textPrimary).opacity(baseAlpha))
                    context.draw(lbl, at: CGPoint(x: pt.x, y: pt.y + radius + 14))
                }

            case .deepSky:
                let r: CGFloat = 9.0
                let oval = CGRect(x: pt.x - r * 1.25, y: pt.y - r * 0.8, width: r * 2.5, height: r * 1.6)
                context.stroke(Path(ellipseIn: oval),
                               with: .color(tint.opacity(0.78 * baseAlpha)),
                               style: StrokeStyle(lineWidth: 1.2, dash: [3, 2]))
                context.fill(Path(ellipseIn: CGRect(x: pt.x - 2.2, y: pt.y - 2.2, width: 4.4, height: 4.4)),
                             with: .color(tint.opacity(0.9 * baseAlpha)))
                if showLabels && !isDimmed {
                    let lbl = Text(obj.name)
                        .font(.system(size: 10.5, weight: .medium, design: .rounded))
                        .foregroundColor(tint.opacity(0.92 * baseAlpha))
                    context.draw(lbl, at: CGPoint(x: pt.x, y: pt.y + 17))
                }

            case .star:
                // Magnitude-scaled star size
                let sizeFactor = max(1.4, min(5.4, 4.3 - obj.magnitude * 0.82))
                let glowR = sizeFactor * 2.9
                context.fill(
                    Path(ellipseIn: CGRect(x: pt.x - glowR, y: pt.y - glowR, width: glowR * 2, height: glowR * 2)),
                    with: .radialGradient(
                        Gradient(colors: [tint.opacity(0.45 * baseAlpha), .clear]),
                        center: pt,
                        startRadius: 0.5,
                        endRadius: glowR
                    )
                )
                context.fill(
                    Path(ellipseIn: CGRect(x: pt.x - sizeFactor, y: pt.y - sizeFactor, width: sizeFactor * 2, height: sizeFactor * 2)),
                    with: .color(tint.opacity(baseAlpha))
                )
                // Bright core
                let core = sizeFactor * 0.52
                context.fill(
                    Path(ellipseIn: CGRect(x: pt.x - core, y: pt.y - core, width: core * 2, height: core * 2)),
                    with: .color(Color.white.opacity(0.88 * baseAlpha))
                )

                let shouldLabel = showLabels && !isDimmed && (obj.magnitude < 1.65 || isTracked || isCentered || sensors.fieldOfViewDeg < 40)
                if shouldLabel {
                    let lbl = Text(obj.name)
                        .font(.system(size: 10.5, weight: .medium, design: .rounded))
                        .foregroundColor((nightVision ? GeminiTheme.nightRed : GeminiTheme.textPrimary).opacity(0.86 * baseAlpha))
                    context.draw(lbl, at: CGPoint(x: pt.x, y: pt.y + sizeFactor + 11))
                }

            case .constellation, .all:
                break
            }

            if isTracked {
                let ring = CGRect(x: pt.x - 19, y: pt.y - 19, width: 38, height: 38)
                context.stroke(
                    Path(ellipseIn: ring),
                    with: .color(nightVision ? GeminiTheme.nightRed : GeminiTheme.cyan),
                    style: StrokeStyle(lineWidth: 1.5, dash: [5, 4])
                )
            }
        }
    }

    // MARK: - Reticle & Target Pointer

    @ViewBuilder
    private func centerReticle(lockedObject: CelestialObject?) -> some View {
        let isLocked = lockedObject != nil
        let ringStyle: AnyShapeStyle = isLocked
            ? (nightVision ? AnyShapeStyle(GeminiTheme.nightRed) : AnyShapeStyle(GeminiTheme.subtleRingGradient))
            : AnyShapeStyle(Color.white.opacity(nightVision ? 0.22 : 0.26))
        let sparkStyle: AnyShapeStyle = isLocked
            ? (nightVision ? AnyShapeStyle(GeminiTheme.nightRed) : AnyShapeStyle(GeminiTheme.accentGradient))
            : AnyShapeStyle(Color.white.opacity(0.45))

        ZStack {
            Circle()
                .strokeBorder(ringStyle, lineWidth: isLocked ? 1.8 : 1.0)
                .frame(width: isLocked ? 44 : 34, height: isLocked ? 44 : 34)
                .animation(.spring(response: 0.28, dampingFraction: 0.72), value: isLocked)

            GeminiSparkShape()
                .fill(sparkStyle)
                .frame(width: isLocked ? 10 : 6, height: isLocked ? 10 : 6)
        }
    }

    @ViewBuilder
    private func targetGuidanceOverlay(target: ProjectedObject, viewport: CGSize) -> some View {
        let isOnScreen = target.isInFront
            && target.screenPoint.x > 36 && target.screenPoint.x < viewport.width - 36
            && target.screenPoint.y > 110 && target.screenPoint.y < viewport.height - 150

        if !isOnScreen {
            // Compute screen-edge angle from device vector (d.x = right, d.y = up)
            let dx = target.deviceVector.x
            let dy = -target.deviceVector.y
            let angleRad = atan2(dy, dx)
            let radius = min(viewport.width, viewport.height) * 0.36
            let px = viewport.width * 0.5 + CGFloat(cos(angleRad)) * radius
            let py = viewport.height * 0.5 + CGFloat(sin(angleRad)) * radius

            VStack(spacing: 4) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(nightVision ? AnyShapeStyle(GeminiTheme.nightRed) : AnyShapeStyle(GeminiTheme.accentGradient))
                    .rotationEffect(.radians(angleRad + .pi / 2))
                Text("\(target.object.name) • \(Int(target.angularDistanceFromCenterDeg))°")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(nightVision ? GeminiTheme.nightRed : GeminiTheme.textPrimary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .geminiGlass(cornerRadius: 16, nightVision: nightVision)
            .position(x: px, y: py)
        }
    }
}

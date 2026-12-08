import Foundation
import CoreGraphics
import CoreMotion
import CoreLocation
import Observation
import simd

@MainActor
@Observable
final class SkySensorManager {
    // Live device-to-world rotation matrix (columns = device +X, +Y, +Z in world NWU frame)
    var rotationMatrix: simd_double3x3 = matrix_identity_double3x3

    // Sensor / exploration state
    var isLiveSensorsEnabled: Bool = true
    var isSensorHardwareAvailable: Bool = false
    var referenceFrameLabel: String = "Calibrating..."
    var locationLabel: String = "Default Sky"
    var latitudeDeg: Double = 28.665
    var longitudeDeg: Double = -82.113

    // Manual pan state (used on Simulator or when user toggles Explore mode)
    var manualAzimuthDeg: Double = 180.0
    var manualAltitudeDeg: Double = 32.0
    var fieldOfViewDeg: Double = 58.0

    // Live pointing telemetry for HUD
    var pointingAzimuthDeg: Double = 180.0
    var pointingAltitudeDeg: Double = 32.0

    private let motionManager = CMMotionManager()
    private let locationHelper = LocationDelegateHelper()
    private var lastSmoothedMatrix: simd_double3x3?

    init() {
        locationHelper.onLocationUpdate = { [weak self] lat, lon in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.latitudeDeg = lat
                self.longitudeDeg = lon
                self.locationLabel = String(format: "%.2f°%@, %.2f°%@",
                                            abs(lat), lat >= 0 ? "N" : "S",
                                            abs(lon), lon >= 0 ? "E" : "W")
            }
        }
        rebuildManualMatrix()
    }

    func start() {
        locationHelper.requestAndStart()
        isSensorHardwareAvailable = motionManager.isDeviceMotionAvailable

        guard isSensorHardwareAvailable else {
            isLiveSensorsEnabled = false
            referenceFrameLabel = "Explore Mode"
            rebuildManualMatrix()
            return
        }

        if isLiveSensorsEnabled {
            startMotionUpdates()
        } else {
            rebuildManualMatrix()
        }
    }

    func stop() {
        motionManager.stopDeviceMotionUpdates()
        locationHelper.stop()
    }

    func setLiveSensors(_ enabled: Bool) {
        if enabled && !motionManager.isDeviceMotionAvailable {
            isLiveSensorsEnabled = false
            referenceFrameLabel = "Explore Mode"
            rebuildManualMatrix()
            return
        }
        isLiveSensorsEnabled = enabled
        if enabled {
            startMotionUpdates()
        } else {
            motionManager.stopDeviceMotionUpdates()
            manualAzimuthDeg = pointingAzimuthDeg
            manualAltitudeDeg = pointingAltitudeDeg
            referenceFrameLabel = "Explore Mode"
            rebuildManualMatrix()
        }
    }

    func panManually(deltaAzimuth: Double, deltaAltitude: Double) {
        if isLiveSensorsEnabled {
            setLiveSensors(false)
        }
        var az = (manualAzimuthDeg + deltaAzimuth).truncatingRemainder(dividingBy: 360.0)
        if az < 0 { az += 360.0 }
        manualAzimuthDeg = az
        manualAltitudeDeg = max(-85.0, min(85.0, manualAltitudeDeg + deltaAltitude))
        rebuildManualMatrix()
    }

    func adjustZoom(scaleDelta: Double) {
        fieldOfViewDeg = max(22.0, min(92.0, fieldOfViewDeg / scaleDelta))
    }

    private func startMotionUpdates() {
        motionManager.stopDeviceMotionUpdates()
        motionManager.deviceMotionUpdateInterval = 1.0 / 60.0

        let available = CMMotionManager.availableAttitudeReferenceFrames()
        let frame: CMAttitudeReferenceFrame
        if available.contains(.xTrueNorthZVertical) {
            frame = .xTrueNorthZVertical
            referenceFrameLabel = "True North"
        } else if available.contains(.xMagneticNorthZVertical) {
            frame = .xMagneticNorthZVertical
            referenceFrameLabel = "Magnetic North"
        } else {
            frame = .xArbitraryCorrectedZVertical
            referenceFrameLabel = "Gyroscope"
        }

        motionManager.startDeviceMotionUpdates(using: frame, to: .main) { [weak self] motion, _ in
            guard let r = motion?.attitude.rotationMatrix else { return }
            let col0 = SIMD3<Double>(r.m11, r.m21, r.m31)
            let col1 = SIMD3<Double>(r.m12, r.m22, r.m32)
            let col2 = SIMD3<Double>(r.m13, r.m23, r.m33)
            let mat = simd_double3x3(columns: (col0, col1, col2))
            Task { @MainActor [weak self] in
                self?.applySensorMatrix(mat)
            }
        }
    }

    private func applySensorMatrix(_ raw: simd_double3x3) {
        guard isLiveSensorsEnabled else { return }

        // Light exponential smoothing on basis vectors for silky 60fps viewfinder feel
        let alpha = 0.28
        if let prev = lastSmoothedMatrix {
            let c0 = simd_normalize(prev.columns.0 * (1 - alpha) + raw.columns.0 * alpha)
            let c2 = simd_normalize(prev.columns.2 * (1 - alpha) + raw.columns.2 * alpha)
            let c1 = simd_normalize(simd_cross(c2, c0))
            let orthC0 = simd_normalize(simd_cross(c1, c2))
            let smoothed = simd_double3x3(columns: (orthC0, c1, c2))
            rotationMatrix = smoothed
            lastSmoothedMatrix = smoothed
        } else {
            rotationMatrix = raw
            lastSmoothedMatrix = raw
        }

        updatePointingTelemetry()
    }

    private func rebuildManualMatrix() {
        let alt = manualAltitudeDeg * .pi / 180.0
        let az = manualAzimuthDeg * .pi / 180.0

        // Forward vector (-Z_device) in NWU world frame
        let f = SIMD3<Double>(cos(alt) * cos(az), -cos(alt) * sin(az), sin(alt))
        // Right vector (+X_device)
        let r = SIMD3<Double>(-sin(az), -cos(az), 0.0)
        // Up vector (+Y_device) = r x f
        let u = simd_normalize(simd_cross(r, f))
        // +Z_device = -f
        rotationMatrix = simd_double3x3(columns: (r, u, -f))
        updatePointingTelemetry()
    }

    private func updatePointingTelemetry() {
        // Back camera points along -Z_device = -column 2 in world NWU frame
        let forward = -rotationMatrix.columns.2
        let altRad = asin(max(-1.0, min(1.0, forward.z)))
        // NWU: x = North, y = West -> East = -y
        var azDeg = atan2(-forward.y, forward.x) * 180.0 / .pi
        if azDeg < 0 { azDeg += 360.0 }
        pointingAzimuthDeg = azDeg
        pointingAltitudeDeg = altRad * 180.0 / .pi
    }

    /// Transform a world NWU unit vector into device space using R^T
    func worldToDevice(_ worldVec: SIMD3<Double>) -> SIMD3<Double> {
        let c0 = rotationMatrix.columns.0
        let c1 = rotationMatrix.columns.1
        let c2 = rotationMatrix.columns.2
        return SIMD3<Double>(
            simd_dot(c0, worldVec),
            simd_dot(c1, worldVec),
            simd_dot(c2, worldVec)
        )
    }

    /// Project a world NWU vector onto screen coordinates
    func project(_ worldVec: SIMD3<Double>, viewportSize: CGSize) -> (point: CGPoint, inFront: Bool, deviceVec: SIMD3<Double>, angularDistDeg: Double) {
        let d = worldToDevice(worldVec)
        let depth = -d.z
        let center = CGPoint(x: viewportSize.width * 0.5, y: viewportSize.height * 0.5)

        // Angular distance from optical axis (-Z_device)
        let clampedCos = max(-1.0, min(1.0, depth))
        let angDeg = acos(clampedCos) * 180.0 / .pi

        guard depth > 0.06 else {
            return (CGPoint(x: -1000, y: -1000), false, d, angDeg)
        }

        let fovRad = fieldOfViewDeg * .pi / 180.0
        let focal = (min(viewportSize.width, viewportSize.height) * 0.5) / tan(fovRad * 0.5)
        let sx = center.x + focal * (d.x / depth)
        let sy = center.y - focal * (d.y / depth)
        return (CGPoint(x: sx, y: sy), true, d, angDeg)
    }
}

private final class LocationDelegateHelper: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    var onLocationUpdate: ((Double, Double) -> Void)?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func requestAndStart() {
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }

    func stop() {
        manager.stopUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        onLocationUpdate?(loc.coordinate.latitude, loc.coordinate.longitude)
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.startUpdatingLocation()
        }
    }
}

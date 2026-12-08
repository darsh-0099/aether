import Foundation

enum AstronomyEngine {
    private static let deg2rad = Double.pi / 180.0
    private static let rad2deg = 180.0 / Double.pi

    private static func norm360(_ angle: Double) -> Double {
        let r = angle.truncatingRemainder(dividingBy: 360.0)
        return r < 0 ? r + 360.0 : r
    }

    /// Julian Date from Foundation Date
    static func julianDate(for date: Date) -> Double {
        date.timeIntervalSince1970 / 86400.0 + 2440587.5
    }

    /// Days since 2000 Jan 0.0 UT (Paul Schlyter epoch = JD 2451543.5)
    private static func daysSinceEpoch(for date: Date) -> Double {
        julianDate(for: date) - 2451543.5
    }

    /// Local Sidereal Time in degrees (0...360)
    static func localSiderealTimeDeg(date: Date, longitudeDeg: Double) -> Double {
        let dJ2000 = julianDate(for: date) - 2451545.0
        let gmst = norm360(280.46061837 + 360.98564736629 * dJ2000)
        return norm360(gmst + longitudeDeg)
    }

    /// Convert equatorial (RA, Dec in degrees) to local horizontal (Altitude, Azimuth in degrees)
    static func horizontalCoordinates(
        raDeg: Double,
        decDeg: Double,
        latitudeDeg: Double,
        longitudeDeg: Double,
        date: Date
    ) -> HorizontalCoord {
        let lst = localSiderealTimeDeg(date: date, longitudeDeg: longitudeDeg)
        let haRad = norm360(lst - raDeg) * deg2rad
        let decRad = decDeg * deg2rad
        let latRad = latitudeDeg * deg2rad

        let sinAlt = sin(latRad) * sin(decRad) + cos(latRad) * cos(decRad) * cos(haRad)
        let altRad = asin(max(-1.0, min(1.0, sinAlt)))

        let y = -sin(haRad) * cos(decRad)
        let x = sin(decRad) * cos(latRad) - cos(decRad) * sin(latRad) * cos(haRad)
        let azDeg = norm360(atan2(y, x) * rad2deg)

        return HorizontalCoord(altitudeDeg: altRad * rad2deg, azimuthDeg: azDeg)
    }

    /// Solve Kepler's equation E - e*sin(E) = M (angles in degrees)
    private static func solveKepler(Mdeg: Double, e: Double) -> Double {
        let M = norm360(Mdeg) * deg2rad
        var E = M + e * sin(M) * (1.0 + e * cos(M))
        for _ in 0..<5 {
            let dE = (E - e * sin(E) - M) / (1.0 - e * cos(E))
            E -= dE
        }
        return E
    }

    /// Heliocentric ecliptic coordinates (x, y, z) in AU from orbital elements
    private static func heliocentricXYZ(
        Ndeg: Double, iDeg: Double, wDeg: Double, a: Double, e: Double, Mdeg: Double
    ) -> (x: Double, y: Double, z: Double) {
        let E = solveKepler(Mdeg: Mdeg, e: e)
        let xv = a * (cos(E) - e)
        let yv = a * sqrt(1.0 - e * e) * sin(E)
        let v = atan2(yv, xv)
        let r = hypot(xv, yv)

        let N = norm360(Ndeg) * deg2rad
        let i = iDeg * deg2rad
        let vw = v + norm360(wDeg) * deg2rad

        let x = r * (cos(N) * cos(vw) - sin(N) * sin(vw) * cos(i))
        let y = r * (sin(N) * cos(vw) + cos(N) * sin(vw) * cos(i))
        let z = r * (sin(vw) * sin(i))
        return (x, y, z)
    }

    /// Compute real-time Solar System objects (Sun, Moon, 7 Planets)
    static func solarSystemObjects(for date: Date) -> [CelestialObject] {
        let d = daysSinceEpoch(for: date)
        let oblecl = (23.4393 - 3.563e-7 * d) * deg2rad

        // --- SUN (geocentric) ---
        let wSun = 282.9404 + 4.70935e-5 * d
        let eSun = 0.016709 - 1.151e-9 * d
        let MSun = norm360(356.0470 + 0.9856002585 * d)
        let ESun = solveKepler(Mdeg: MSun, e: eSun)
        let xvSun = cos(ESun) - eSun
        let yvSun = sqrt(1.0 - eSun * eSun) * sin(ESun)
        let rSun = hypot(xvSun, yvSun)
        let lonSun = atan2(yvSun, xvSun) + wSun * deg2rad
        let xs = rSun * cos(lonSun)
        let ys = rSun * sin(lonSun)

        let sunEq = eclipticToEquatorial(x: xs, y: ys, z: 0.0, oblecl: oblecl)

        // --- MOON (with major perturbations) ---
        let NMoon = norm360(125.1228 - 0.0529538083 * d)
        let iMoon = 5.1454
        let wMoon = norm360(318.0634 + 0.1643573223 * d)
        let aMoon = 60.2666 // Earth radii
        let eMoon = 0.054900
        let MMoon = norm360(115.3654 + 13.0649929509 * d)
        let moonHelio = heliocentricXYZ(Ndeg: NMoon, iDeg: iMoon, wDeg: wMoon, a: aMoon, e: eMoon, Mdeg: MMoon)

        var moonLon = atan2(moonHelio.y, moonHelio.x) * rad2deg
        var moonLat = atan2(moonHelio.z, hypot(moonHelio.x, moonHelio.y)) * rad2deg
        var moonDist = sqrt(moonHelio.x * moonHelio.x + moonHelio.y * moonHelio.y + moonHelio.z * moonHelio.z)

        let Ls = norm360(wSun + MSun)
        let Lm = norm360(NMoon + wMoon + MMoon)
        let D = norm360(Lm - Ls) * deg2rad
        let F = norm360(Lm - NMoon) * deg2rad
        let Mm = MMoon * deg2rad
        let Ms = MSun * deg2rad

        // Primary lunar perturbations (evection, variation, annual equation)
        moonLon += -1.274 * sin(Mm - 2.0 * D)
                 + 0.658 * sin(2.0 * D)
                 - 0.186 * sin(Ms)
                 - 0.059 * sin(2.0 * Mm - 2.0 * D)
                 - 0.057 * sin(Mm - 2.0 * D + Ms)
                 + 0.053 * sin(Mm + 2.0 * D)
                 + 0.046 * sin(2.0 * D - Ms)
                 + 0.041 * sin(Mm - Ms)
                 - 0.035 * sin(D)
                 - 0.031 * sin(Mm + Ms)
        moonLat += -0.173 * sin(F - 2.0 * D)
                 - 0.055 * sin(Mm - F - 2.0 * D)
                 - 0.046 * sin(Mm + F - 2.0 * D)
                 + 0.033 * sin(F + 2.0 * D)
        moonDist += -0.58 * cos(Mm - 2.0 * D) - 0.46 * cos(2.0 * D)

        let mLonR = moonLon * deg2rad
        let mLatR = moonLat * deg2rad
        let xm = moonDist * cos(mLonR) * cos(mLatR)
        let ym = moonDist * sin(mLonR) * cos(mLatR)
        let zm = moonDist * sin(mLatR)
        let moonEq = eclipticToEquatorial(x: xm, y: ym, z: zm, oblecl: oblecl)
        let moonKm = Int(moonDist * 6371.0)

        let phaseAngle = norm360(moonLon - (lonSun * rad2deg))
        let illuminationPct = Int(((1.0 - cos(phaseAngle * deg2rad)) * 0.5) * 100.0)

        var objects: [CelestialObject] = [
            CelestialObject(
                id: "sun", name: "Sun", subtitle: "G2V Main-Sequence Star", category: .planet,
                raDeg: sunEq.ra, decDeg: sunEq.dec, magnitude: -26.7,
                distanceLabel: String(format: "%.3f AU", rSun), spectralOrTint: "G",
                summary: "Our central star, holding 99.86% of the Solar System's mass. Never view directly through optics."
            ),
            CelestialObject(
                id: "moon", name: "Moon", subtitle: "Earth's Natural Satellite • \(illuminationPct)% lit", category: .planet,
                raDeg: moonEq.ra, decDeg: moonEq.dec, magnitude: -12.6,
                distanceLabel: "\(moonKm.formatted()) km", spectralOrTint: "A",
                summary: "Tidally locked to Earth at an average distance of 384,400 km. Currently about \(illuminationPct)% illuminated."
            )
        ]

        // --- PLANETS (Paul Schlyter J2000 elements) ---
        struct PlanetElements {
            let id: String
            let name: String
            let subtitle: String
            let mag: Double
            let summary: String
            let hasRings: Bool
            let N: Double
            let i: Double
            let w: Double
            let a: Double
            let e: Double
            let M: Double
        }

        let planets: [PlanetElements] = [
            PlanetElements(
                id: "mercury", name: "Mercury", subtitle: "Innermost Terrestrial Planet", mag: -0.4,
                summary: "Swift and cratered, orbiting closest to the Sun and visible low near dawn or dusk.",
                hasRings: false,
                N: 48.3313 + 3.24587e-5 * d, i: 7.0047 + 5.00e-8 * d, w: 29.1241 + 1.01444e-5 * d,
                a: 0.387098, e: 0.205635 + 5.59e-10 * d, M: 168.6562 + 4.0923344368 * d
            ),
            PlanetElements(
                id: "venus", name: "Venus", subtitle: "Morning & Evening Star", mag: -4.1,
                summary: "Shrouded in bright sulfuric acid clouds, making it the brightest planet in Earth's sky.",
                hasRings: false,
                N: 76.6799 + 2.46590e-5 * d, i: 3.3946 + 2.75e-8 * d, w: 54.8910 + 1.38374e-5 * d,
                a: 0.723330, e: 0.006773 - 1.302e-9 * d, M: 48.0052 + 1.6021302244 * d
            ),
            PlanetElements(
                id: "mars", name: "Mars", subtitle: "The Red Planet", mag: -0.6,
                summary: "Iron-oxide dust gives Mars its signature amber glow; home to Olympus Mons and Valles Marineris.",
                hasRings: false,
                N: 49.5574 + 2.11081e-5 * d, i: 1.8497 - 1.78e-8 * d, w: 286.5016 + 2.92961e-5 * d,
                a: 1.523688, e: 0.093405 + 2.516e-9 * d, M: 18.6021 + 0.5240207766 * d
            ),
            PlanetElements(
                id: "jupiter", name: "Jupiter", subtitle: "Gas Giant • King of Planets", mag: -2.4,
                summary: "The Solar System's largest planet, orbited by the four bright Galilean moons.",
                hasRings: false,
                N: 100.4542 + 2.76854e-5 * d, i: 1.3030 - 1.557e-7 * d, w: 273.8777 + 1.64505e-5 * d,
                a: 5.20256, e: 0.048498 + 4.469e-9 * d, M: 19.8950 + 0.0830853001 * d
            ),
            PlanetElements(
                id: "saturn", name: "Saturn", subtitle: "Ringed Gas Giant", mag: 0.5,
                summary: "Encircled by dazzling rings of water ice and accompanied by haze-shrouded Titan.",
                hasRings: true,
                N: 113.6634 + 2.38980e-5 * d, i: 2.4886 - 1.081e-7 * d, w: 339.3939 + 2.97661e-5 * d,
                a: 9.55475, e: 0.055546 - 9.499e-9 * d, M: 316.9670 + 0.0334442282 * d
            ),
            PlanetElements(
                id: "uranus", name: "Uranus", subtitle: "Ice Giant", mag: 5.7,
                summary: "A pale cyan ice giant rotating nearly on its side at a 98-degree axial tilt.",
                hasRings: false,
                N: 74.0005 + 1.3978e-5 * d, i: 0.7733 + 1.9e-8 * d, w: 96.6612 + 3.0565e-5 * d,
                a: 19.18171 - 1.55e-8 * d, e: 0.047318 + 7.45e-9 * d, M: 142.5905 + 0.011725806 * d
            ),
            PlanetElements(
                id: "neptune", name: "Neptune", subtitle: "Outermost Ice Giant", mag: 7.8,
                summary: "Deep azure giant swept by supersonic winds more than 4.3 billion kilometers away.",
                hasRings: false,
                N: 131.7806 + 3.0173e-5 * d, i: 1.7700 - 2.55e-7 * d, w: 272.8461 - 6.027e-6 * d,
                a: 30.05826 + 3.313e-8 * d, e: 0.008606 + 2.15e-9 * d, M: 260.2471 + 0.005995147 * d
            )
        ]

        for p in planets {
            let helio = heliocentricXYZ(Ndeg: p.N, iDeg: p.i, wDeg: p.w, a: p.a, e: p.e, Mdeg: p.M)
            // Geocentric ecliptic = heliocentric planet + geocentric Sun
            let gx = helio.x + xs
            let gy = helio.y + ys
            let gz = helio.z
            let distAU = sqrt(gx * gx + gy * gy + gz * gz)
            let eq = eclipticToEquatorial(x: gx, y: gy, z: gz, oblecl: oblecl)

            objects.append(CelestialObject(
                id: p.id,
                name: p.name,
                subtitle: p.subtitle,
                category: .planet,
                raDeg: eq.ra,
                decDeg: eq.dec,
                magnitude: p.mag,
                distanceLabel: String(format: "%.2f AU", distAU),
                spectralOrTint: "G",
                summary: p.summary,
                hasRings: p.hasRings
            ))
        }

        return objects
    }

    private static func eclipticToEquatorial(x: Double, y: Double, z: Double, oblecl: Double) -> (ra: Double, dec: Double) {
        let xe = x
        let ye = y * cos(oblecl) - z * sin(oblecl)
        let ze = y * sin(oblecl) + z * cos(oblecl)
        let ra = norm360(atan2(ye, xe) * rad2deg)
        let dec = atan2(ze, hypot(xe, ye)) * rad2deg
        return (ra, dec)
    }
}

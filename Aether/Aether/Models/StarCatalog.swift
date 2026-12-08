import Foundation

enum StarCatalog {
    // Helper: RA hours -> degrees
    private static func ra(_ h: Double, _ m: Double) -> Double {
        (h + m / 60.0) * 15.0
    }

    static let stars: [CelestialObject] = [
        // --- ORION ---
        CelestialObject(id: "betelgeuse", name: "Betelgeuse", subtitle: "Alpha Orionis", category: .star,
                        raDeg: ra(5, 55.2), decDeg: 7.41, magnitude: 0.42, distanceLabel: "548 ly", spectralOrTint: "M",
                        summary: "A colossal red supergiant marking Orion's eastern shoulder, hundreds of times wider than the Sun."),
        CelestialObject(id: "rigel", name: "Rigel", subtitle: "Beta Orionis", category: .star,
                        raDeg: ra(5, 14.5), decDeg: -8.20, magnitude: 0.13, distanceLabel: "863 ly", spectralOrTint: "B",
                        summary: "A luminous blue-white supergiant shining roughly 120,000 times brighter than the Sun."),
        CelestialObject(id: "bellatrix", name: "Bellatrix", subtitle: "Gamma Orionis", category: .star,
                        raDeg: ra(5, 25.1), decDeg: 6.35, magnitude: 1.64, distanceLabel: "250 ly", spectralOrTint: "B",
                        summary: "Known as the Amazon Star, forming Orion's western shoulder."),
        CelestialObject(id: "mintaka", name: "Mintaka", subtitle: "Delta Orionis", category: .star,
                        raDeg: ra(5, 32.0), decDeg: -0.30, magnitude: 2.23, distanceLabel: "1,200 ly", spectralOrTint: "O",
                        summary: "The westernmost star of Orion's Belt, sitting almost directly on the celestial equator."),
        CelestialObject(id: "alnilam", name: "Alnilam", subtitle: "Epsilon Orionis", category: .star,
                        raDeg: ra(5, 36.2), decDeg: -1.20, magnitude: 1.69, distanceLabel: "2,000 ly", spectralOrTint: "B",
                        summary: "The brilliant center star of Orion's Belt—a remote blue supergiant."),
        CelestialObject(id: "alnitak", name: "Alnitak", subtitle: "Zeta Orionis", category: .star,
                        raDeg: ra(5, 40.8), decDeg: -1.94, magnitude: 1.77, distanceLabel: "1,260 ly", spectralOrTint: "O",
                        summary: "A triple star system at the eastern edge of Orion's Belt, near the Horsehead Nebula."),
        CelestialObject(id: "saiph", name: "Saiph", subtitle: "Kappa Orionis", category: .star,
                        raDeg: ra(5, 47.8), decDeg: -9.67, magnitude: 2.09, distanceLabel: "650 ly", spectralOrTint: "B",
                        summary: "A hot blue supergiant forming the southeastern knee of Orion."),

        // --- CANIS MAJOR & MINOR ---
        CelestialObject(id: "sirius", name: "Sirius", subtitle: "Alpha Canis Majoris", category: .star,
                        raDeg: ra(6, 45.1), decDeg: -16.72, magnitude: -1.46, distanceLabel: "8.6 ly", spectralOrTint: "A",
                        summary: "The brightest star in Earth's night sky—a nearby binary system with a white dwarf companion."),
        CelestialObject(id: "mirzam", name: "Mirzam", subtitle: "Beta Canis Majoris", category: .star,
                        raDeg: ra(6, 22.7), decDeg: -17.96, magnitude: 1.98, distanceLabel: "490 ly", spectralOrTint: "B",
                        summary: "The Herald star that rises just ahead of Sirius across the eastern horizon."),
        CelestialObject(id: "wezen", name: "Wezen", subtitle: "Delta Canis Majoris", category: .star,
                        raDeg: ra(7, 8.4), decDeg: -26.39, magnitude: 1.83, distanceLabel: "1,600 ly", spectralOrTint: "F",
                        summary: "A yellow-white supergiant in the torso of the Great Dog."),
        CelestialObject(id: "adhara", name: "Adhara", subtitle: "Epsilon Canis Majoris", category: .star,
                        raDeg: ra(6, 58.6), decDeg: -28.97, magnitude: 1.50, distanceLabel: "430 ly", spectralOrTint: "B",
                        summary: "One of the brightest ultraviolet sources in the night sky."),
        CelestialObject(id: "aludra", name: "Aludra", subtitle: "Eta Canis Majoris", category: .star,
                        raDeg: ra(7, 24.1), decDeg: -29.30, magnitude: 2.45, distanceLabel: "2,000 ly", spectralOrTint: "B",
                        summary: "A blue supergiant marking the tail of Canis Major."),
        CelestialObject(id: "procyon", name: "Procyon", subtitle: "Alpha Canis Minoris", category: .star,
                        raDeg: ra(7, 39.3), decDeg: 5.22, magnitude: 0.34, distanceLabel: "11.5 ly", spectralOrTint: "F",
                        summary: "Part of the Winter Triangle alongside Sirius and Betelgeuse."),

        // --- URSA MAJOR (BIG DIPPER) ---
        CelestialObject(id: "dubhe", name: "Dubhe", subtitle: "Alpha Ursae Majoris", category: .star,
                        raDeg: ra(11, 3.7), decDeg: 61.75, magnitude: 1.79, distanceLabel: "123 ly", spectralOrTint: "K",
                        summary: "With Merak, forms the famous Pointer Stars leading directly to Polaris."),
        CelestialObject(id: "merak", name: "Merak", subtitle: "Beta Ursae Majoris", category: .star,
                        raDeg: ra(11, 1.8), decDeg: 56.38, magnitude: 2.37, distanceLabel: "79.7 ly", spectralOrTint: "A",
                        summary: "The lower Pointer Star of the Big Dipper's bowl."),
        CelestialObject(id: "phecda", name: "Phecda", subtitle: "Gamma Ursae Majoris", category: .star,
                        raDeg: ra(11, 53.8), decDeg: 53.69, magnitude: 2.44, distanceLabel: "83.2 ly", spectralOrTint: "A",
                        summary: "Forms the bottom inner corner of the Big Dipper's bowl."),
        CelestialObject(id: "megrez", name: "Megrez", subtitle: "Delta Ursae Majoris", category: .star,
                        raDeg: ra(12, 15.4), decDeg: 57.03, magnitude: 3.31, distanceLabel: "80.5 ly", spectralOrTint: "A",
                        summary: "Connects the handle of the Big Dipper to its bowl."),
        CelestialObject(id: "alioth", name: "Alioth", subtitle: "Epsilon Ursae Majoris", category: .star,
                        raDeg: ra(12, 54.0), decDeg: 55.96, magnitude: 1.77, distanceLabel: "82.6 ly", spectralOrTint: "A",
                        summary: "The brightest star in Ursa Major, first in the Big Dipper's handle."),
        CelestialObject(id: "mizar", name: "Mizar", subtitle: "Zeta Ursae Majoris", category: .star,
                        raDeg: ra(13, 23.9), decDeg: 54.93, magnitude: 2.23, distanceLabel: "82.9 ly", spectralOrTint: "A",
                        summary: "Famous visual double star paired with Alcor at the bend of the Dipper's handle."),
        CelestialObject(id: "alkaid", name: "Alkaid", subtitle: "Eta Ursae Majoris", category: .star,
                        raDeg: ra(13, 47.5), decDeg: 49.31, magnitude: 1.86, distanceLabel: "104 ly", spectralOrTint: "B",
                        summary: "The hot blue-white star tipping the handle of the Big Dipper."),

        // --- URSA MINOR (LITTLE DIPPER) ---
        CelestialObject(id: "polaris", name: "Polaris", subtitle: "Alpha Ursae Minoris • North Star", category: .star,
                        raDeg: ra(2, 31.8), decDeg: 89.26, magnitude: 1.98, distanceLabel: "433 ly", spectralOrTint: "F",
                        summary: "The North Star, positioned less than a degree from Earth's north celestial pole."),
        CelestialObject(id: "yildun", name: "Yildun", subtitle: "Delta Ursae Minoris", category: .star,
                        raDeg: ra(17, 32.2), decDeg: 86.59, magnitude: 4.35, distanceLabel: "172 ly", spectralOrTint: "A",
                        summary: "Part of the curved handle of the Little Dipper."),
        CelestialObject(id: "eps_umi", name: "Urodelus", subtitle: "Epsilon Ursae Minoris", category: .star,
                        raDeg: ra(16, 46.0), decDeg: 82.04, magnitude: 4.21, distanceLabel: "300 ly", spectralOrTint: "G",
                        summary: "An eclipsing binary along the Little Dipper's handle."),
        CelestialObject(id: "zeta_umi", name: "Alifa al Farkadain", subtitle: "Zeta Ursae Minoris", category: .star,
                        raDeg: ra(15, 44.1), decDeg: 77.79, magnitude: 4.29, distanceLabel: "370 ly", spectralOrTint: "A",
                        summary: "Marks where the handle joins the bowl of the Little Dipper."),
        CelestialObject(id: "eta_umi", name: "Anwar al Farkadain", subtitle: "Eta Ursae Minoris", category: .star,
                        raDeg: ra(16, 17.5), decDeg: 75.76, magnitude: 4.95, distanceLabel: "97 ly", spectralOrTint: "F",
                        summary: "Inner lower corner of the Little Dipper's bowl."),
        CelestialObject(id: "pherkad", name: "Pherkad", subtitle: "Gamma Ursae Minoris", category: .star,
                        raDeg: ra(15, 20.7), decDeg: 71.83, magnitude: 3.00, distanceLabel: "487 ly", spectralOrTint: "A",
                        summary: "Together with Kochab, known as the Guardians of the Pole."),
        CelestialObject(id: "kochab", name: "Kochab", subtitle: "Beta Ursae Minoris", category: .star,
                        raDeg: ra(14, 50.7), decDeg: 74.16, magnitude: 2.08, distanceLabel: "131 ly", spectralOrTint: "K",
                        summary: "An orange giant that served as the North Star around 1000 BCE."),

        // --- CASSIOPEIA ---
        CelestialObject(id: "caph", name: "Caph", subtitle: "Beta Cassiopeiae", category: .star,
                        raDeg: ra(0, 9.2), decDeg: 59.15, magnitude: 2.28, distanceLabel: "54.7 ly", spectralOrTint: "F",
                        summary: "A rapidly spinning white-yellow giant at the western end of Cassiopeia's 'W'."),
        CelestialObject(id: "schedar", name: "Schedar", subtitle: "Alpha Cassiopeiae", category: .star,
                        raDeg: ra(0, 40.5), decDeg: 56.54, magnitude: 2.24, distanceLabel: "228 ly", spectralOrTint: "K",
                        summary: "A cool orange giant anchoring the lower-right peak of Cassiopeia."),
        CelestialObject(id: "gamma_cas", name: "Navi", subtitle: "Gamma Cassiopeiae", category: .star,
                        raDeg: ra(0, 56.7), decDeg: 60.72, magnitude: 2.15, distanceLabel: "550 ly", spectralOrTint: "B",
                        summary: "The eruptive blue variable star at the center of Cassiopeia's 'W'."),
        CelestialObject(id: "ruchbah", name: "Ruchbah", subtitle: "Delta Cassiopeiae", category: .star,
                        raDeg: ra(1, 25.8), decDeg: 60.24, magnitude: 2.68, distanceLabel: "99.4 ly", spectralOrTint: "A",
                        summary: "An eclipsing binary forming the lower-left bend of Cassiopeia."),
        CelestialObject(id: "segin", name: "Segin", subtitle: "Epsilon Cassiopeiae", category: .star,
                        raDeg: ra(1, 54.4), decDeg: 63.67, magnitude: 3.35, distanceLabel: "410 ly", spectralOrTint: "B",
                        summary: "The easternmost star completing the iconic 'W' of Cassiopeia."),

        // --- CYGNUS (NORTHERN CROSS) ---
        CelestialObject(id: "deneb", name: "Deneb", subtitle: "Alpha Cygni", category: .star,
                        raDeg: ra(20, 41.4), decDeg: 45.28, magnitude: 1.25, distanceLabel: "2,615 ly", spectralOrTint: "A",
                        summary: "One of the most luminous stars visible to the naked eye, anchoring the Summer Triangle."),
        CelestialObject(id: "sadr", name: "Sadr", subtitle: "Gamma Cygni", category: .star,
                        raDeg: ra(20, 22.2), decDeg: 40.26, magnitude: 2.23, distanceLabel: "1,800 ly", spectralOrTint: "F",
                        summary: "Sits at the heart of the Northern Cross surrounded by glowing hydrogen nebulae."),
        CelestialObject(id: "gienah_cyg", name: "Aljanah", subtitle: "Epsilon Cygni", category: .star,
                        raDeg: ra(20, 46.2), decDeg: 33.97, magnitude: 2.48, distanceLabel: "72.7 ly", spectralOrTint: "K",
                        summary: "Marks the southern wing of Cygnus the Swan."),
        CelestialObject(id: "delta_cyg", name: "Fawaris", subtitle: "Delta Cygni", category: .star,
                        raDeg: ra(19, 45.0), decDeg: 45.13, magnitude: 2.86, distanceLabel: "165 ly", spectralOrTint: "B",
                        summary: "A triple star forming the northern wing of Cygnus."),
        CelestialObject(id: "albireo", name: "Albireo", subtitle: "Beta Cygni", category: .star,
                        raDeg: ra(19, 30.7), decDeg: 27.96, magnitude: 3.05, distanceLabel: "430 ly", spectralOrTint: "K",
                        summary: "Famous for its stunning gold-and-sapphire color contrast in small telescopes."),

        // --- LYRA & AQUILA (SUMMER TRIANGLE) ---
        CelestialObject(id: "vega", name: "Vega", subtitle: "Alpha Lyrae", category: .star,
                        raDeg: ra(18, 36.9), decDeg: 38.78, magnitude: 0.03, distanceLabel: "25.0 ly", spectralOrTint: "A",
                        summary: "Fifth-brightest star in the night sky and the historical zero-point of stellar magnitude."),
        CelestialObject(id: "sheliak", name: "Sheliak", subtitle: "Beta Lyrae", category: .star,
                        raDeg: ra(18, 50.1), decDeg: 33.36, magnitude: 3.52, distanceLabel: "960 ly", spectralOrTint: "B",
                        summary: "An interacting close binary system distorting both stars into egg shapes."),
        CelestialObject(id: "sulafat", name: "Sulafat", subtitle: "Gamma Lyrae", category: .star,
                        raDeg: ra(18, 58.9), decDeg: 32.69, magnitude: 3.25, distanceLabel: "620 ly", spectralOrTint: "B",
                        summary: "Sits just beside the famous Ring Nebula (M57) in Lyra."),
        CelestialObject(id: "altair", name: "Altair", subtitle: "Alpha Aquilae", category: .star,
                        raDeg: ra(19, 50.8), decDeg: 8.87, magnitude: 0.76, distanceLabel: "16.7 ly", spectralOrTint: "A",
                        summary: "Spins so rapidly—every ~9 hours—that it flattens noticeably at its poles."),
        CelestialObject(id: "tarazed", name: "Tarazed", subtitle: "Gamma Aquilae", category: .star,
                        raDeg: ra(19, 46.3), decDeg: 10.61, magnitude: 2.72, distanceLabel: "395 ly", spectralOrTint: "K",
                        summary: "A bright orange giant flanking Altair to the north."),
        CelestialObject(id: "alshain", name: "Alshain", subtitle: "Beta Aquilae", category: .star,
                        raDeg: ra(19, 55.3), decDeg: 6.41, magnitude: 3.71, distanceLabel: "44.7 ly", spectralOrTint: "G",
                        summary: "Flanks Altair to the south in the constellation Aquila."),

        // --- TAURUS ---
        CelestialObject(id: "aldebaran", name: "Aldebaran", subtitle: "Alpha Tauri", category: .star,
                        raDeg: ra(4, 35.9), decDeg: 16.51, magnitude: 0.86, distanceLabel: "65.3 ly", spectralOrTint: "K",
                        summary: "The fiery orange eye of Taurus the Bull, appearing in front of the Hyades cluster."),
        CelestialObject(id: "elnath", name: "Elnath", subtitle: "Beta Tauri", category: .star,
                        raDeg: ra(5, 26.3), decDeg: 28.61, magnitude: 1.65, distanceLabel: "134 ly", spectralOrTint: "B",
                        summary: "A bright blue-white giant tipping the northern horn of Taurus."),
        CelestialObject(id: "zeta_tau", name: "Tianguan", subtitle: "Zeta Tauri", category: .star,
                        raDeg: ra(5, 37.6), decDeg: 21.14, magnitude: 2.97, distanceLabel: "440 ly", spectralOrTint: "B",
                        summary: "Marks the southern horn of Taurus right next to the Crab Nebula (M1)."),
        CelestialObject(id: "ain", name: "Ain", subtitle: "Epsilon Tauri", category: .star,
                        raDeg: ra(4, 28.6), decDeg: 19.18, magnitude: 3.53, distanceLabel: "147 ly", spectralOrTint: "K",
                        summary: "An orange giant in the Hyades open cluster hosting a known gas giant exoplanet."),
        CelestialObject(id: "hyadum1", name: "Prima Hyadum", subtitle: "Gamma Tauri", category: .star,
                        raDeg: ra(4, 19.8), decDeg: 15.63, magnitude: 3.65, distanceLabel: "154 ly", spectralOrTint: "K",
                        summary: "The tip of the V-shaped Hyades face of Taurus."),

        // --- GEMINI ---
        CelestialObject(id: "pollux", name: "Pollux", subtitle: "Beta Geminorum", category: .star,
                        raDeg: ra(7, 45.3), decDeg: 28.03, magnitude: 1.14, distanceLabel: "33.8 ly", spectralOrTint: "K",
                        summary: "The closest giant star to Earth and the brighter of the Gemini twins."),
        CelestialObject(id: "castor", name: "Castor", subtitle: "Alpha Geminorum", category: .star,
                        raDeg: ra(7, 34.6), decDeg: 31.89, magnitude: 1.58, distanceLabel: "50.9 ly", spectralOrTint: "A",
                        summary: "A remarkable sextuple star system—six stars bound together in gravity."),
        CelestialObject(id: "alhena", name: "Alhena", subtitle: "Gamma Geminorum", category: .star,
                        raDeg: ra(6, 37.7), decDeg: 16.40, magnitude: 1.93, distanceLabel: "109 ly", spectralOrTint: "A",
                        summary: "Marks the southern foot of the twin Pollux."),
        CelestialObject(id: "wasat", name: "Wasat", subtitle: "Delta Geminorum", category: .star,
                        raDeg: ra(7, 20.1), decDeg: 21.98, magnitude: 3.53, distanceLabel: "60.5 ly", spectralOrTint: "F",
                        summary: "Located right along the ecliptic—Pluto was discovered nearby in 1930."),
        CelestialObject(id: "mebsuta", name: "Mebsuta", subtitle: "Epsilon Geminorum", category: .star,
                        raDeg: ra(6, 43.9), decDeg: 25.13, magnitude: 3.06, distanceLabel: "840 ly", spectralOrTint: "G",
                        summary: "A yellow supergiant marking the outstretched leg of Castor."),

        // --- LEO ---
        CelestialObject(id: "regulus", name: "Regulus", subtitle: "Alpha Leonis", category: .star,
                        raDeg: ra(10, 8.4), decDeg: 11.97, magnitude: 1.35, distanceLabel: "79.3 ly", spectralOrTint: "B",
                        summary: "The Heart of the Lion—a quadruple star system sitting almost right on the ecliptic."),
        CelestialObject(id: "algieba", name: "Algieba", subtitle: "Gamma Leonis", category: .star,
                        raDeg: ra(10, 20.0), decDeg: 19.84, magnitude: 2.01, distanceLabel: "130 ly", spectralOrTint: "K",
                        summary: "A golden double giant in the Sickle of Leo."),
        CelestialObject(id: "adhafar", name: "Adhafera", subtitle: "Zeta Leonis", category: .star,
                        raDeg: ra(10, 16.7), decDeg: 23.42, magnitude: 3.44, distanceLabel: "274 ly", spectralOrTint: "F",
                        summary: "Curves the lion's mane in the Sickle asterism."),
        CelestialObject(id: "rasalas", name: "Rasalas", subtitle: "Mu Leonis", category: .star,
                        raDeg: ra(9, 52.8), decDeg: 26.01, magnitude: 3.88, distanceLabel: "124 ly", spectralOrTint: "K",
                        summary: "Marks the brow of Leo the Lion."),
        CelestialObject(id: "zosma", name: "Zosma", subtitle: "Delta Leonis", category: .star,
                        raDeg: ra(11, 14.1), decDeg: 20.52, magnitude: 2.56, distanceLabel: "58.4 ly", spectralOrTint: "A",
                        summary: "A fast-rotating white star on the lion's hindquarters."),
        CelestialObject(id: "denebola", name: "Denebola", subtitle: "Beta Leonis", category: .star,
                        raDeg: ra(11, 49.1), decDeg: 14.57, magnitude: 2.14, distanceLabel: "35.9 ly", spectralOrTint: "A",
                        summary: "The Tail of the Lion, surrounded by a dusty debris disk."),

        // --- SCORPIUS ---
        CelestialObject(id: "antares", name: "Antares", subtitle: "Alpha Scorpii", category: .star,
                        raDeg: ra(16, 29.4), decDeg: -26.43, magnitude: 0.96, distanceLabel: "550 ly", spectralOrTint: "M",
                        summary: "The 'Rival of Mars'—a glowing crimson supergiant at the heart of Scorpius."),
        CelestialObject(id: "graffias", name: "Acrab", subtitle: "Beta Scorpii", category: .star,
                        raDeg: ra(16, 5.4), decDeg: -19.81, magnitude: 2.62, distanceLabel: "400 ly", spectralOrTint: "B",
                        summary: "A multi-star system at the top of the scorpion's claws."),
        CelestialObject(id: "dschubba", name: "Dschubba", subtitle: "Delta Scorpii", category: .star,
                        raDeg: ra(16, 0.3), decDeg: -22.62, magnitude: 2.32, distanceLabel: "490 ly", spectralOrTint: "B",
                        summary: "A dramatic brightening blue binary at the scorpion's forehead."),
        CelestialObject(id: "sargas", name: "Sargas", subtitle: "Theta Scorpii", category: .star,
                        raDeg: ra(17, 37.3), decDeg: -43.00, magnitude: 1.86, distanceLabel: "300 ly", spectralOrTint: "F",
                        summary: "A bright yellow-white giant near the bend of Scorpius's tail."),
        CelestialObject(id: "shaula", name: "Shaula", subtitle: "Lambda Scorpii", category: .star,
                        raDeg: ra(17, 33.6), decDeg: -37.10, magnitude: 1.62, distanceLabel: "570 ly", spectralOrTint: "B",
                        summary: "The stinger of the scorpion, glowing brightly near the Milky Way core."),

        // --- PEGASUS (GREAT SQUARE) ---
        CelestialObject(id: "markab", name: "Markab", subtitle: "Alpha Pegasi", category: .star,
                        raDeg: ra(23, 4.8), decDeg: 15.21, magnitude: 2.49, distanceLabel: "133 ly", spectralOrTint: "B",
                        summary: "The southwestern corner of the Great Square of Pegasus."),
        CelestialObject(id: "scheat", name: "Scheat", subtitle: "Beta Pegasi", category: .star,
                        raDeg: ra(23, 3.8), decDeg: 28.08, magnitude: 2.44, distanceLabel: "196 ly", spectralOrTint: "M",
                        summary: "A cool red giant at the northwestern corner of the Great Square."),
        CelestialObject(id: "algenib", name: "Algenib", subtitle: "Gamma Pegasi", category: .star,
                        raDeg: ra(0, 13.2), decDeg: 15.18, magnitude: 2.83, distanceLabel: "390 ly", spectralOrTint: "B",
                        summary: "The southeastern corner of the Great Square of Pegasus."),
        CelestialObject(id: "alpheratz", name: "Alpheratz", subtitle: "Alpha Andromedae", category: .star,
                        raDeg: ra(0, 8.4), decDeg: 29.09, magnitude: 2.07, distanceLabel: "97 ly", spectralOrTint: "B",
                        summary: "Shared visually between Andromeda and the northeastern corner of Pegasus."),

        // --- CRUX (SOUTHERN CROSS) ---
        CelestialObject(id: "acrux", name: "Acrux", subtitle: "Alpha Crucis", category: .star,
                        raDeg: ra(12, 26.6), decDeg: -63.10, magnitude: 0.76, distanceLabel: "321 ly", spectralOrTint: "B",
                        summary: "The southernmost first-magnitude star, marking the foot of the Southern Cross."),
        CelestialObject(id: "mimosa", name: "Mimosa", subtitle: "Beta Crucis", category: .star,
                        raDeg: ra(12, 47.7), decDeg: -59.69, magnitude: 1.25, distanceLabel: "280 ly", spectralOrTint: "B",
                        summary: "A blazing hot blue-white giant on the eastern arm of Crux."),
        CelestialObject(id: "gacrux", name: "Gacrux", subtitle: "Gamma Crucis", category: .star,
                        raDeg: ra(12, 31.2), decDeg: -57.11, magnitude: 1.64, distanceLabel: "88.6 ly", spectralOrTint: "M",
                        summary: "The nearest red giant star to Earth, crowning the top of the Southern Cross."),
        CelestialObject(id: "imai", name: "Imai", subtitle: "Delta Crucis", category: .star,
                        raDeg: ra(12, 15.1), decDeg: -58.75, magnitude: 2.79, distanceLabel: "345 ly", spectralOrTint: "B",
                        summary: "Marks the western crossbar of the Southern Cross."),

        // --- OTHER FIRST-MAGNITUDE LANDMARK STARS ---
        CelestialObject(id: "arcturus", name: "Arcturus", subtitle: "Alpha Boötis", category: .star,
                        raDeg: ra(14, 15.7), decDeg: 19.18, magnitude: -0.05, distanceLabel: "36.7 ly", spectralOrTint: "K",
                        summary: "Brightest star in the northern celestial hemisphere—an ancient orange giant."),
        CelestialObject(id: "capella", name: "Capella", subtitle: "Alpha Aurigae", category: .star,
                        raDeg: ra(5, 16.7), decDeg: 46.00, magnitude: 0.08, distanceLabel: "42.9 ly", spectralOrTint: "G",
                        summary: "A golden quadruple star system dominated by two Sun-colored giants."),
        CelestialObject(id: "spica", name: "Spica", subtitle: "Alpha Virginis", category: .star,
                        raDeg: ra(13, 25.2), decDeg: -11.16, magnitude: 0.97, distanceLabel: "250 ly", spectralOrTint: "B",
                        summary: "A tight pair of scorching blue giants orbiting each other every four days."),
        CelestialObject(id: "fomalhaut", name: "Fomalhaut", subtitle: "Alpha Piscis Austrini", category: .star,
                        raDeg: ra(22, 57.6), decDeg: -29.62, magnitude: 1.16, distanceLabel: "25.1 ly", spectralOrTint: "A",
                        summary: "The 'Lonely Star' of autumn skies, encircled by icy debris rings."),
        CelestialObject(id: "canopus", name: "Canopus", subtitle: "Alpha Carinae", category: .star,
                        raDeg: ra(6, 24.0), decDeg: -52.70, magnitude: -0.74, distanceLabel: "310 ly", spectralOrTint: "A",
                        summary: "The second-brightest star in the entire night sky, used by spacecraft for navigation."),
        CelestialObject(id: "alpha_cen", name: "Rigil Kentaurus", subtitle: "Alpha Centauri", category: .star,
                        raDeg: ra(14, 39.6), decDeg: -60.84, magnitude: -0.27, distanceLabel: "4.37 ly", spectralOrTint: "G",
                        summary: "The closest star system to our Sun, home to Proxima Centauri."),
        CelestialObject(id: "achernar", name: "Achernar", subtitle: "Alpha Eridani", category: .star,
                        raDeg: ra(1, 37.7), decDeg: -57.24, magnitude: 0.46, distanceLabel: "139 ly", spectralOrTint: "B",
                        summary: "The flattest known star in the Milky Way due to its extreme spin.")
    ]

    static let starByID: [String: CelestialObject] = {
        Dictionary(uniqueKeysWithValues: stars.map { ($0.id, $0) })
    }()

    static let deepSkyObjects: [CelestialObject] = [
        CelestialObject(id: "m31", name: "Andromeda Galaxy", subtitle: "Messier 31 • Spiral Galaxy", category: .deepSky,
                        raDeg: ra(0, 42.7), decDeg: 41.27, magnitude: 3.44, distanceLabel: "2.54M ly", spectralOrTint: "A",
                        summary: "The nearest major spiral galaxy to the Milky Way, containing roughly a trillion stars."),
        CelestialObject(id: "m42", name: "Orion Nebula", subtitle: "Messier 42 • Diffuse Nebula", category: .deepSky,
                        raDeg: ra(5, 35.3), decDeg: -5.39, magnitude: 4.0, distanceLabel: "1,344 ly", spectralOrTint: "B",
                        summary: "A bustling stellar nursery visible to the naked eye just below Orion's Belt."),
        CelestialObject(id: "m45", name: "Pleiades", subtitle: "Messier 45 • Seven Sisters", category: .deepSky,
                        raDeg: ra(3, 47.4), decDeg: 24.12, magnitude: 1.6, distanceLabel: "444 ly", spectralOrTint: "B",
                        summary: "A glittering open cluster of hot young blue stars wrapped in gossamer reflection dust."),
        CelestialObject(id: "m13", name: "Hercules Cluster", subtitle: "Messier 13 • Globular Cluster", category: .deepSky,
                        raDeg: ra(16, 41.7), decDeg: 36.46, magnitude: 5.8, distanceLabel: "22,200 ly", spectralOrTint: "F",
                        summary: "A dense sphere of over 300,000 ancient stars orbiting the halo of the Milky Way."),
        CelestialObject(id: "m8", name: "Lagoon Nebula", subtitle: "Messier 8 • Emission Nebula", category: .deepSky,
                        raDeg: ra(18, 3.6), decDeg: -24.38, magnitude: 6.0, distanceLabel: "4,100 ly", spectralOrTint: "M",
                        summary: "A giant interstellar cloud of glowing gas and newborn stars in Sagittarius."),
        CelestialObject(id: "lmc", name: "Large Magellanic Cloud", subtitle: "Satellite Dwarf Galaxy", category: .deepSky,
                        raDeg: ra(5, 23.6), decDeg: -69.76, magnitude: 0.9, distanceLabel: "163,000 ly", spectralOrTint: "A",
                        summary: "Our Milky Way's largest bright satellite galaxy, prominent in southern skies.")
    ]

    static let constellations: [ConstellationDefinition] = [
        ConstellationDefinition(
            id: "orion", name: "Orion", latinMeaning: "The Hunter",
            summary: "One of the most unmistakable constellations on Earth, framed by Betelgeuse, Rigel, and the three-star Belt.",
            segments: [
                ("betelgeuse", "bellatrix"), ("betelgeuse", "alnitak"), ("bellatrix", "mintaka"),
                ("mintaka", "alnilam"), ("alnilam", "alnitak"),
                ("mintaka", "rigel"), ("alnitak", "saiph"), ("rigel", "saiph")
            ],
            anchorRA: ra(5, 35), anchorDec: 1.5
        ),
        ConstellationDefinition(
            id: "ursa_major", name: "Ursa Major", latinMeaning: "The Great Bear • Big Dipper",
            summary: "Home to the iconic Big Dipper asterism whose outer bowl stars point straight to Polaris.",
            segments: [
                ("dubhe", "merak"), ("merak", "phecda"), ("phecda", "megrez"), ("megrez", "dubhe"),
                ("megrez", "alioth"), ("alioth", "mizar"), ("mizar", "alkaid")
            ],
            anchorRA: ra(12, 10), anchorDec: 56.5
        ),
        ConstellationDefinition(
            id: "ursa_minor", name: "Ursa Minor", latinMeaning: "The Little Bear • Little Dipper",
            summary: "Anchors the northern night sky around Polaris at the tip of the Little Dipper's handle.",
            segments: [
                ("polaris", "yildun"), ("yildun", "eps_umi"), ("eps_umi", "zeta_umi"),
                ("zeta_umi", "kochab"), ("kochab", "pherkad"), ("pherkad", "eta_umi"), ("eta_umi", "zeta_umi")
            ],
            anchorRA: ra(15, 20), anchorDec: 78.5
        ),
        ConstellationDefinition(
            id: "cassiopeia", name: "Cassiopeia", latinMeaning: "The Seated Queen",
            summary: "A bright northern circumpolar 'W' or 'M' perched directly across the pole from the Big Dipper.",
            segments: [
                ("caph", "schedar"), ("schedar", "gamma_cas"), ("gamma_cas", "ruchbah"), ("ruchbah", "segin")
            ],
            anchorRA: ra(1, 0), anchorDec: 60.0
        ),
        ConstellationDefinition(
            id: "cygnus", name: "Cygnus", latinMeaning: "The Swan • Northern Cross",
            summary: "Soars directly along the summer Milky Way with Deneb at its tail and Albireo at its beak.",
            segments: [
                ("deneb", "sadr"), ("sadr", "albireo"), ("delta_cyg", "sadr"), ("sadr", "gienah_cyg")
            ],
            anchorRA: ra(20, 20), anchorDec: 40.5
        ),
        ConstellationDefinition(
            id: "lyra", name: "Lyra", latinMeaning: "The Harp",
            summary: "A compact northern constellation led by dazzling blue-white Vega.",
            segments: [
                ("vega", "sheliak"), ("sheliak", "sulafat"), ("sulafat", "vega")
            ],
            anchorRA: ra(18, 48), anchorDec: 35.0
        ),
        ConstellationDefinition(
            id: "aquila", name: "Aquila", latinMeaning: "The Eagle",
            summary: "Flies along the celestial equator with bright Altair flanked by Tarazed and Alshain.",
            segments: [
                ("tarazed", "altair"), ("altair", "alshain")
            ],
            anchorRA: ra(19, 51), anchorDec: 9.0
        ),
        ConstellationDefinition(
            id: "canis_major", name: "Canis Major", latinMeaning: "The Great Dog",
            summary: "Follows at Orion's heels, led by Sirius—the brightest star in the entire night sky.",
            segments: [
                ("mirzam", "sirius"), ("sirius", "wezen"), ("wezen", "adhara"), ("wezen", "aludra")
            ],
            anchorRA: ra(6, 52), anchorDec: -22.5
        ),
        ConstellationDefinition(
            id: "taurus", name: "Taurus", latinMeaning: "The Bull",
            summary: "A zodiac constellation framing the glowing Hyades V-shape, red Aldebaran, and the Pleiades.",
            segments: [
                ("elnath", "ain"), ("ain", "hyadum1"), ("hyadum1", "aldebaran"), ("aldebaran", "zeta_tau")
            ],
            anchorRA: ra(4, 48), anchorDec: 18.0
        ),
        ConstellationDefinition(
            id: "gemini", name: "Gemini", latinMeaning: "The Twins",
            summary: "Recognizable by twin bright heads Castor and Pollux standing high in winter skies.",
            segments: [
                ("castor", "pollux"), ("castor", "mebsuta"), ("pollux", "wasat"), ("wasat", "alhena")
            ],
            anchorRA: ra(7, 10), anchorDec: 24.5
        ),
        ConstellationDefinition(
            id: "leo", name: "Leo", latinMeaning: "The Lion",
            summary: "A classic spring zodiac constellation marked by the backward question-mark Sickle and Regulus.",
            segments: [
                ("rasalas", "adhafar"), ("adhafar", "algieba"), ("algieba", "regulus"),
                ("algieba", "zosma"), ("regulus", "denebola"), ("zosma", "denebola")
            ],
            anchorRA: ra(10, 42), anchorDec: 18.0
        ),
        ConstellationDefinition(
            id: "scorpius", name: "Scorpius", latinMeaning: "The Scorpion",
            summary: "A sweeping summer constellation curling toward the Milky Way center around crimson Antares.",
            segments: [
                ("graffias", "dschubba"), ("dschubba", "antares"), ("antares", "sargas"), ("sargas", "shaula")
            ],
            anchorRA: ra(16, 48), anchorDec: -29.0
        ),
        ConstellationDefinition(
            id: "pegasus", name: "Pegasus", latinMeaning: "The Winged Horse",
            summary: "Dominates autumn skies with the vast Great Square of Pegasus pointing toward Andromeda.",
            segments: [
                ("markab", "scheat"), ("scheat", "alpheratz"), ("alpheratz", "algenib"), ("algenib", "markab")
            ],
            anchorRA: ra(23, 35), anchorDec: 22.0
        ),
        ConstellationDefinition(
            id: "crux", name: "Crux", latinMeaning: "The Southern Cross",
            summary: "The smallest yet most famous constellation of the southern sky, pointing toward the south celestial pole.",
            segments: [
                ("gacrux", "acrux"), ("imai", "mimosa")
            ],
            anchorRA: ra(12, 30), anchorDec: -60.0
        )
    ]
}

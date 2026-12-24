// Written by tools/generate.py of astroeph-c: do not edit.

import CAstroEph

/// The number that `aeph_interface` of the matching compiled library returns.
let interfaceNumber: Int32 = 1838789185

/// Kinds of error, as in `AstroEphError.code`.
public enum ErrorCode: Int32, CaseIterable, Codable, Sendable {
    /// An argument was NaN or infinite.
    case notFinite = 1
    /// The date or time of day does not exist.
    case invalidDate = 2
    /// UTC is only defined from 1961; before that use UT1.
    case utcRange = 3
    /// The data file is damaged or of another kind.
    case invalidFile = 4
    /// The NASA file uses a segment type that cannot be read.
    case unsupported = 5
    /// No loaded data covers this body at this time.
    case noCoverage = 6
    /// The calculation did not converge (damaged data).
    case noConvergence = 7
    /// The file could not be read.
    case io = 8
    /// An argument is outside its valid range.
    case outOfRange = 9
    /// No body, house system or ayanamsha has this name.
    case unknownName = 10
    /// Nothing matches: no such event in the period, no such star.
    case notFound = 100
    /// A required pointer was nil.
    case null = 101
    /// A text was not valid UTF-8.
    case utf8 = 102
    /// A number does not name a body, system, ayanamsha or option.
    case badCode = 103
    /// Out of memory.
    case memory = 104
    /// An error inside the library; please report it.
    case panic = 105
}

/// A body.
public struct Body: RawRepresentable, Hashable, Codable, Sendable {
    /// NAIF ID, or a number from 2000000001 for calculated points.
    public let rawValue: Int32

    /// Any NAIF ID in a loaded data file.
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }

    /// The Sun.
    public static let sun = Body(rawValue: 10)
    /// The Moon.
    public static let moon = Body(rawValue: 301)
    /// Mercury.
    public static let mercury = Body(rawValue: 199)
    /// Venus.
    public static let venus = Body(rawValue: 299)
    /// Earth.
    public static let earth = Body(rawValue: 399)
    /// Mars.
    public static let mars = Body(rawValue: 499)
    /// Jupiter: its centre. 5 is the barycenter of Jupiter and its moons.
    public static let jupiter = Body(rawValue: 599)
    /// Saturn: its centre. 6 is the barycenter of Saturn and its moons.
    public static let saturn = Body(rawValue: 699)
    /// Uranus.
    public static let uranus = Body(rawValue: 799)
    /// Neptune.
    public static let neptune = Body(rawValue: 899)
    /// Pluto: its centre. 9 is the barycenter of Pluto and its moons.
    public static let pluto = Body(rawValue: 999)
    /// Earth–Moon barycenter.
    public static let earthMoonBarycenter = Body(rawValue: 3)
    /// Solar System barycenter, the origin of the ephemeris.
    public static let solarSystemBarycenter = Body(rawValue: 0)
    /// Chiron.
    public static let chiron = Body(rawValue: 20002060)
    /// Ceres.
    public static let ceres = Body(rawValue: 20000001)
    /// Pallas.
    public static let pallas = Body(rawValue: 20000002)
    /// Juno.
    public static let juno = Body(rawValue: 20000003)
    /// Vesta.
    public static let vesta = Body(rawValue: 20000004)
    /// Pholus.
    public static let pholus = Body(rawValue: 20005145)
    /// Eris.
    public static let eris = Body(rawValue: 20136199)
    /// Sedna.
    public static let sedna = Body(rawValue: 20090377)
    /// Haumea.
    public static let haumea = Body(rawValue: 20136108)
    /// Makemake.
    public static let makemake = Body(rawValue: 20136472)
    /// Quaoar.
    public static let quaoar = Body(rawValue: 20050000)
    /// Orcus.
    public static let orcus = Body(rawValue: 20090482)
    /// Nessus.
    public static let nessus = Body(rawValue: 20007066)
    /// Chariklo.
    public static let chariklo = Body(rawValue: 20010199)
    /// Eros.
    public static let eros = Body(rawValue: 20000433)
    /// Psyche.
    public static let psyche = Body(rawValue: 20000016)
    /// Hygiea.
    public static let hygiea = Body(rawValue: 20000010)
    /// Astraea.
    public static let astraea = Body(rawValue: 20000005)
    /// The asteroid Lilith (1181); not the Moon's apogee of the same name.
    public static let asteroidLilith = Body(rawValue: 20001181)
    /// The Moon's true (osculating) ascending node: Rahu.
    public static let trueNode = Body(rawValue: 2000000001)
    /// The Moon's mean ascending node: mean Rahu.
    public static let meanNode = Body(rawValue: 2000000002)
    /// The Moon's mean apogee: Lilith, the Black Moon.
    public static let lilith = Body(rawValue: 2000000003)
    /// The Moon's osculating apogee ("true" Lilith), which swings up to 30° around the mean one.
    public static let trueLilith = Body(rawValue: 2000000004)
    /// The Moon's apogee interpolated between its actual passages, up to about 5° from the mean
    /// one ("interpolated" or "natural" Lilith). Needs data for about six and a half months on
    /// each side.
    public static let interpolatedLilith = Body(rawValue: 2000000005)
    /// Hypothetical: Cupido (Hamburg School).
    public static let cupido = Body(rawValue: 2000000006)
    /// Hypothetical: Hades (Hamburg School).
    public static let hades = Body(rawValue: 2000000007)
    /// Hypothetical: Zeus (Hamburg School).
    public static let zeus = Body(rawValue: 2000000008)
    /// Hypothetical: Kronos (Hamburg School).
    public static let kronos = Body(rawValue: 2000000009)
    /// Hypothetical: Apollon (Hamburg School).
    public static let apollon = Body(rawValue: 2000000010)
    /// Hypothetical: Admetos (Hamburg School).
    public static let admetos = Body(rawValue: 2000000011)
    /// Hypothetical: Vulkanus (Hamburg School).
    public static let vulkanus = Body(rawValue: 2000000012)
    /// Hypothetical: Poseidon (Hamburg School).
    public static let poseidon = Body(rawValue: 2000000013)
    /// Hypothetical: Transpluto (Sevin 1946).
    public static let transpluto = Body(rawValue: 2000000014)

    /// All bodies with a name here.
    public static let all: [Body] = [
        .sun, .moon, .mercury, .venus, .earth, .mars, .jupiter, .saturn, .uranus, .neptune, .pluto,
        .earthMoonBarycenter, .solarSystemBarycenter, .chiron, .ceres, .pallas, .juno, .vesta,
        .pholus, .eris, .sedna, .haumea, .makemake, .quaoar, .orcus, .nessus, .chariklo, .eros,
        .psyche, .hygiea, .astraea, .asteroidLilith, .trueNode, .meanNode, .lilith, .trueLilith,
        .interpolatedLilith, .cupido, .hades, .zeus, .kronos, .apollon, .admetos, .vulkanus,
        .poseidon, .transpluto,
    ]
}

/// House systems.
public enum HouseSystem: Int32, CaseIterable, Codable, Sendable {
    /// Whole-sign houses.
    case wholeSign = 1
    /// Equal houses from the Ascendant.
    case equal = 2
    /// Equal houses from the MC.
    case equalMc = 3
    /// Equal houses with the Ascendant in the middle of house 1.
    case vehlow = 4
    /// Porphyry (trisected quadrants).
    case porphyry = 5
    /// Sripati (midpoints of Porphyry cusps).
    case sripati = 6
    /// Placidus (time-trisected semi-arcs of each degree).
    case placidus = 7
    /// Koch (birthplace system).
    case koch = 8
    /// Regiomontanus (equator divided).
    case regiomontanus = 9
    /// Campanus (prime vertical divided).
    case campanus = 10
    /// Alcabitius (semi-arc of the Ascendant divided).
    case alcabitius = 11
    /// Meridian / axial (equator projected along hour circles).
    case meridian = 12
    /// Morinus (equator projected along ecliptic meridians).
    case morinus = 13
    /// Topocentric (Polich–Page).
    case topocentric = 14
    /// Equal houses from 0° Aries (natural houses).
    case equalAries = 15
    /// Carter's poli-equatorial houses.
    case carter = 16
    /// Krusinski–Pisa (circle through Ascendant and zenith).
    case krusinski = 17
    /// Horizontal / azimuthal (horizon divided by vertical circles).
    case horizontal = 18
    /// APC: Ascendant parallel circle (Knegt).
    case apc = 19
    /// Pullen sinusoidal delta.
    case pullenSd = 20
    /// Pullen sinusoidal ratio.
    case pullenSr = 21
    /// Sunshine (Makransky).
    case sunshine = 22
}

/// Ayanamshas.
public enum Ayanamsha: Int32, CaseIterable, Codable, Sendable {
    /// Lahiri.
    case lahiri = 1
    /// Fagan-Bradley.
    case faganBradley = 2
    /// Sri Yukteshwar.
    case yukteshwar = 3
    /// B. V. Raman.
    case raman = 4
    /// Krishnamurti (KP).
    case krishnamurti = 5
    /// True Chitra.
    case trueChitra = 6
    /// True Revati.
    case trueRevati = 7
    /// True Pushya.
    case truePushya = 8
    /// True Mula.
    case trueMula = 9
    /// Aldebaran 15 Taurus.
    case aldebaran15Tau = 10
    /// Galactic Centre 0 Sagittarius.
    case galacticCenter0Sag = 11
    /// Galactic Centre mid-Mula (Wilhelm).
    case galacticCenterMidMula = 12
    /// Galactic Centre 0 Capricorn (Cochrane).
    case galacticCenter0Cap = 13
    /// Galactic equator node 0 Sagittarius.
    case galacticEquator0Sag = 14
    /// Babylonian (Huber).
    case babylonianHuber = 15
    /// Babylonian (Britton).
    case babylonianBritton = 16
    /// Surya Siddhanta (libration).
    case suryaSiddhantaLibration = 17
    /// J2000.
    case j2000 = 18
    /// J1900.
    case j1900 = 19
    /// B1950.
    case b1950 = 20
    /// Babylonian (Kugler).
    case babylonianKugler = 21
    /// Lahiri (Indian Astronomical Ephemeris).
    case lahiriIae = 22
    /// DeLuce.
    case deLuce = 23
    /// Surya Siddhanta (Chitra).
    case suryaSiddhantaChitra = 24
    /// Surya Siddhanta (Revati).
    case suryaSiddhantaRevati = 25
    /// Chandra Hari (AD 238).
    case chandraHari = 26
    /// True Sheoran.
    case trueSheoran = 27
    /// Hipparchus (-127).
    case hipparchus = 28
    /// Aryabhata (499).
    case aryabhata = 29
    /// Babylonian (Kugler 2).
    case babylonianKugler2 = 30
    /// Babylonian (Kugler 3).
    case babylonianKugler3 = 31
    /// Djwhal Khul.
    case djwhalKhul = 32
    /// Galactic Centre (Gil Brand).
    case galacticCenterGilBrand = 33
    /// Galactic equator (Fiorenza).
    case galacticEquatorFiorenza = 34
    /// Lahiri (1940, Panchanga Darpan).
    case lahiri1940 = 35
    /// Lahiri (VP285).
    case lahiriVp285 = 36
    /// KP (Senthilathiban).
    case krishnamurtiSenthilathiban = 37
    /// Aryabhata (499, mean Sun).
    case aryabhataMeanSun = 38
    /// Surya Siddhanta (mean Sun).
    case suryaSiddhantaMeanSun = 39
    /// Galactic equator mid-Mula.
    case galacticEquatorMidMula = 40
    /// Galactic equator 0 Sagittarius (2017 pole).
    case galacticEquatorModern0Sag = 41
    /// Aryabhata (522, Saka 444).
    case aryabhata522 = 42
}

/// Time scales.
public enum TimeScale: Int32, CaseIterable, Codable, Sendable {
    /// Terrestrial Time.
    case tt = 0
    /// Barycentric Dynamical Time (the JPL ephemeris time argument).
    case tdb = 1
    /// Universal Time UT1 (Earth rotation).
    case ut1 = 2
}

/// Calendars.
public enum CalendarSystem: Int32, CaseIterable, Codable, Sendable {
    /// Julian calendar before 1582-10-15 and Gregorian from then on, as used in most historical
    /// astronomy. (Julian 1582-10-04 is followed by Gregorian 1582-10-15; the dates in between do
    /// not exist.)
    case standard = 0
    /// Proleptic Gregorian calendar for all dates (ISO 8601 style).
    case gregorian = 1
    /// Proleptic Julian calendar for all dates.
    case julian = 2
}

/// Where a Delta T value comes from.
public enum DeltaTSource: Int32, CaseIterable, Codable, Sendable {
    /// Interpolated from IERS measurements (1962 to the end of the bundled table).
    case measured = 0
    /// Espenak–Meeus / Morrison–Stephenson model of historical observations.
    case historicalModel = 1
    /// Extrapolation beyond the last measurement.
    case prediction = 2
    /// A fixed value, from fixed.
    case user = 3
}

/// Corrections.
public enum Correction: Int32, CaseIterable, Codable, Sendable {
    /// Geometric: both bodies at the same instant. Same as state.
    case none = 0
    /// Astrometric: the target where it was when the light now arriving left it (light-time
    /// correction). Matches JPL/NAIF "LT".
    case lightTime = 1
    /// Apparent direction: light-time plus stellar aberration due to the observer's barycentric
    /// velocity (relativistic formula). Matches JPL/NAIF "LT+S" to within second-order aberration
    /// terms (< 1 mas). Gravitational light deflection is not applied.
    case lightTimeAberration = 2
    /// Apparent place: light-time, gravitational light deflection by the Sun, Jupiter and Saturn,
    /// then stellar aberration. This is what an (airless) telescope sees; JPL Horizons' "apparent"
    /// quantities use the same corrections.
    case apparent = 3
}

/// Axes.
public enum Frame: Int32, CaseIterable, Codable, Sendable {
    /// ICRF axes (the frame of the JPL ephemerides; for geocentric vectors, the GCRS).
    case icrf = 0
    /// J2000 mean ecliptic and equinox (IAU 2006 obliquity, with frame bias).
    case eclipticJ2000 = 1
    /// Mean equator and mean equinox of date (IAU 2006 precession).
    case meanEquatorOfDate = 2
    /// True equator and true equinox of date (IAU 2006 precession, IAU 2000A_R06 nutation): the
    /// frame of apparent right ascension and declination.
    case trueEquatorOfDate = 3
    /// Ecliptic of date, mean equinox of date (precession only).
    case meanEclipticOfDate = 4
    /// Ecliptic of date, true equinox of date (precession and nutation in longitude): the frame of
    /// apparent ("tropical") ecliptic longitude.
    case trueEclipticOfDate = 5
}

/// Rising, setting and transits.
public enum RiseSetKind: Int32, CaseIterable, Codable, Sendable {
    /// Rising (or start of morning twilight).
    case rise = 0
    /// Setting (or end of evening twilight).
    case set = 1
    /// Upper transit (culmination on the meridian).
    case upperTransit = 2
    /// Lower transit.
    case lowerTransit = 3
}

/// Which edge of the disc.
public enum Limb: Int32, CaseIterable, Codable, Sendable {
    /// Top edge (the usual almanac sunrise and moonrise).
    case upper = 0
    /// Centre of the disc (used by some Hindu almanacs).
    case center = 1
    /// Bottom edge.
    case lower = 2
}

/// Refraction.
public enum Refraction: Int32, CaseIterable, Codable, Sendable {
    /// The almanac convention: 34 arcminutes at the horizon.
    case standard = 0
    /// No refraction.
    case none = 1
    /// Bennett's formula, from the pressure and temperature given.
    case bennett = 2
}

/// Twilight.
public enum Twilight: Int32, CaseIterable, Codable, Sendable {
    /// Sun's centre 6° below the horizon.
    case civil = 0
    /// 12° below.
    case nautical = 1
    /// 18° below.
    case astronomical = 2
}

/// Moon phases.
public enum MoonPhaseKind: Int32, CaseIterable, Codable, Sendable {
    /// Moon − Sun longitude = 0°.
    case new = 0
    /// 90°.
    case firstQuarter = 1
    /// 180°.
    case full = 2
    /// 270°.
    case lastQuarter = 3
}

/// Seasons.
public enum SeasonKind: Int32, CaseIterable, Codable, Sendable {
    /// 0°: March equinox.
    case marchEquinox = 0
    /// 90°: June solstice.
    case juneSolstice = 1
    /// 180°: September equinox.
    case septemberEquinox = 2
    /// 270°: December solstice.
    case decemberSolstice = 3
}

/// Kinds of eclipse.
public enum EclipseKind: Int32, CaseIterable, Codable, Sendable {
    /// No eclipse at this moment.
    case none = 0
    /// Partial.
    case partial = 1
    /// Total.
    case total = 2
    /// Annular: a ring of Sun remains (solar only).
    case annular = 3
    /// Total along part of the path, annular at the ends (solar only).
    case hybrid = 4
    /// Only the penumbra touches the Moon (lunar only).
    case penumbral = 5
}

/// How the air enlarges the Earth's shadow.
public enum ShadowRule: Int32, CaseIterable, Codable, Sendable {
    /// Earth's radius enlarged by 1/85 (Danjon 1951).
    case danjon = 0
    /// Shadow radii enlarged by 1/50 (Chauvenet 1891).
    case chauvenet = 1
    /// No enlargement (geometric shadow).
    case none = 2
}

/// First and last visibility.
public enum HeliacalKind: Int32, CaseIterable, Codable, Sendable {
    /// First morning visibility (heliacal rising).
    case morningFirst = 0
    /// Last morning visibility (Mercury, Venus); acronychal rising for outer planets and stars (an
    /// evening event).
    case morningLast = 1
    /// First evening visibility (Mercury, Venus); cosmic setting for outer planets and stars (a
    /// morning event).
    case eveningFirst = 2
    /// Last evening visibility (heliacal setting).
    case eveningLast = 3
}

/// When to look for the crescent Moon.
public enum CrescentSession: Int32, CaseIterable, Codable, Sendable {
    /// After sunset.
    case evening = 0
    /// Before sunrise.
    case morning = 1
}

/// Where a star's position comes from.
public enum StarCatalogue: Int32, CaseIterable, Codable, Sendable {
    /// Fifth Fundamental Catalogue (1988, 1991): about 0.2″ today.
    case fk5 = 0
    /// L. Boss, Preliminary General Catalogue (1910), for stars the FK5 leaves out: about 1″ today
    /// (a few double stars up to 4″), growing by 1″ to 2″ per century. No parallax or radial
    /// velocity. Good for charts, not for occultations.
    case boss1910 = 1
}

/// A date (Gregorian calendar, unless another one was asked for) and clock time.
public struct CivilTime: Hashable, Codable, Sendable, FromC {
    /// Seconds, 0 to below 60 (up to 61 in a leap second).
    public let second: Double
    /// Year (0 = 1 BC).
    public let year: Int
    /// Month, 1-12.
    public let month: Int
    /// Day, 1-31.
    public let day: Int
    /// Hour, 0-23.
    public let hour: Int
    /// Minute, 0-59.
    public let minute: Int

    init(_ c: aeph_date_time) {
        second = c.second
        year = Int(c.year)
        month = Int(c.month)
        day = Int(c.day)
        hour = Int(c.hour)
        minute = Int(c.minute)
    }
}

/// Delta T = TT - UT1.
public struct DeltaT: Hashable, Codable, Sendable, FromC {
    /// Delta T, seconds.
    public let seconds: Double
    /// Its 1-sigma uncertainty, seconds.
    public let uncertaintyS: Double
    public let source: DeltaTSource

    init(_ c: aeph_delta_t) {
        seconds = c.seconds
        uncertaintyS = c.uncertainty_s
        source = code(c.source)
    }
}

/// The catalogue position and motion of a star.
public struct Star: Hashable, Codable, Sendable, FromC {
    /// Right ascension at the epoch, degrees (ICRS).
    public let raDeg: Double
    /// Declination at the epoch, degrees (ICRS).
    public let decDeg: Double
    /// Epoch, Julian date (TT): 2451545.0 for J2000.
    public let epochJd: Double
    /// Proper motion in right ascension times cos(declination), mas a year.
    public let pmRaMasYr: Double
    /// Proper motion in declination, mas a year.
    public let pmDecMasYr: Double
    /// Parallax, mas (0: unknown).
    public let parallaxMas: Double
    /// Radial velocity, km/s (positive: going away).
    public let radialVelocityKmS: Double

    init(_ c: aeph_star) {
        raDeg = c.ra_deg
        decDeg = c.dec_deg
        epochJd = c.epoch_jd
        pmRaMasYr = c.pm_ra_mas_yr
        pmDecMasYr = c.pm_dec_mas_yr
        parallaxMas = c.parallax_mas
        radialVelocityKmS = c.radial_velocity_km_s
    }

    var c: aeph_star {
        var c = aeph_star()
        c.ra_deg = raDeg
        c.dec_deg = decDeg
        c.epoch_jd = epochJd
        c.pm_ra_mas_yr = pmRaMasYr
        c.pm_dec_mas_yr = pmDecMasYr
        c.parallax_mas = parallaxMas
        c.radial_velocity_km_s = radialVelocityKmS
        return c
    }
}

/// A built-in star.
public struct NamedStar: Hashable, Codable, Sendable, FromC {
    /// Position and motion.
    public let star: Star
    /// V magnitude.
    public let magnitude: Double
    /// Where the position comes from: StarCatalogue
    public let catalogue: StarCatalogue
    /// IAU name, zero-terminated; empty if none.
    public let name: String
    /// Bayer, Flamsteed or other designation ("alpha Vir", "61 Cyg", "HD 2696"), zero-terminated;
    /// empty if none.
    public let bayer: String

    init(_ c: aeph_named_star) {
        star = Star(c.star)
        magnitude = c.magnitude
        catalogue = code(c.catalogue)
        name = string(c.name)
        bayer = string(c.bayer)
    }
}

/// One of the 88 constellations.
public struct Constellation: Hashable, Codable, Sendable, FromC {
    /// Latin name, e.g. "Ophiuchus"; UTF-8, zero-terminated.
    public let name: String
    /// The IAU's abbreviation, e.g. "Oph"; zero-terminated.
    public let abbreviation: String

    init(_ c: aeph_constellation) {
        name = string(c.name)
        abbreviation = string(c.abbreviation)
    }
}

/// Where a body is in the zodiac and how it moves.
public struct Position: Hashable, Codable, Sendable, FromC {
    /// Apparent ecliptic longitude, degrees, 0 to 360, in the zodiac asked for.
    public let longitudeDeg: Double
    /// Apparent ecliptic latitude, degrees, north positive.
    public let latitudeDeg: Double
    /// Distance, AU (0 for points without one, such as the nodes).
    public let distanceAu: Double
    /// Change of longitude, degrees a day (negative: retrograde).
    public let longitudeSpeedDegDay: Double
    /// Change of latitude, degrees a day.
    public let latitudeSpeedDegDay: Double
    /// Change of distance, AU a day.
    public let distanceSpeedAuDay: Double
    /// Right ascension, degrees, 0 to 360 (equator of date, any zodiac).
    public let rightAscensionDeg: Double
    /// Declination, degrees, north positive.
    public let declinationDeg: Double
    /// Change of right ascension, degrees a day.
    public let rightAscensionSpeedDegDay: Double
    /// Change of declination, degrees a day.
    public let declinationSpeedDegDay: Double
    /// True if the longitude is decreasing, else false.
    public let isRetrograde: Bool

    init(_ c: aeph_position) {
        longitudeDeg = c.longitude_deg
        latitudeDeg = c.latitude_deg
        distanceAu = c.distance_au
        longitudeSpeedDegDay = c.longitude_speed_deg_day
        latitudeSpeedDegDay = c.latitude_speed_deg_day
        distanceSpeedAuDay = c.distance_speed_au_day
        rightAscensionDeg = c.right_ascension_deg
        declinationDeg = c.declination_deg
        rightAscensionSpeedDegDay = c.right_ascension_speed_deg_day
        declinationSpeedDegDay = c.declination_speed_deg_day
        isRetrograde = c.is_retrograde != 0
    }
}

/// House cusps and angles, in the zodiac asked for.
public struct Houses: Hashable, Codable, Sendable, FromC {
    /// Starts of houses 1-12, degrees (the first is house 1).
    public let cuspsDeg: [Double]
    /// Ascendant, degrees.
    public let ascendantDeg: Double
    /// Midheaven, degrees.
    public let mcDeg: Double
    /// Right ascension of the meridian (sidereal time), degrees.
    public let armcDeg: Double
    /// Vertex, degrees.
    public let vertexDeg: Double
    /// East point (equatorial ascendant), degrees.
    public let eastPointDeg: Double
    /// True obliquity of the ecliptic, degrees.
    public let obliquityDeg: Double

    init(_ c: aeph_houses) {
        cuspsDeg = doubles(c.cusps_deg)
        ascendantDeg = c.ascendant_deg
        mcDeg = c.mc_deg
        armcDeg = c.armc_deg
        vertexDeg = c.vertex_deg
        eastPointDeg = c.east_point_deg
        obliquityDeg = c.obliquity_deg
    }

    var c: aeph_houses {
        var c = aeph_houses()
        fill(&c.cusps_deg, cuspsDeg)
        c.ascendant_deg = ascendantDeg
        c.mc_deg = mcDeg
        c.armc_deg = armcDeg
        c.vertex_deg = vertexDeg
        c.east_point_deg = eastPointDeg
        c.obliquity_deg = obliquityDeg
        return c
    }
}

/// How fast cusps and angles move, degrees a day.
public struct HouseSpeeds: Hashable, Codable, Sendable, FromC {
    /// Houses 1-12 (0 for whole signs, which jump).
    public let cuspsDegDay: [Double]
    /// Ascendant.
    public let ascendantDegDay: Double
    /// Midheaven.
    public let mcDegDay: Double
    /// Sidereal time.
    public let armcDegDay: Double
    /// Vertex.
    public let vertexDegDay: Double
    /// East point.
    public let eastPointDegDay: Double

    init(_ c: aeph_house_speeds) {
        cuspsDegDay = doubles(c.cusps_deg_day)
        ascendantDegDay = c.ascendant_deg_day
        mcDegDay = c.mc_deg_day
        armcDegDay = c.armc_deg_day
        vertexDegDay = c.vertex_deg_day
        eastPointDegDay = c.east_point_deg_day
    }
}

/// An ayanamsha at a moment.
public struct AyanamshaValue: Hashable, Codable, Sendable, FromC {
    /// From the mean equinox of date, degrees.
    public let meanDeg: Double
    /// With nutation, degrees: the one subtracted from apparent longitudes.
    public let trueDeg: Double

    init(_ c: aeph_ayanamsha_value) {
        meanDeg = c.mean_deg
        trueDeg = c.true_deg
    }
}

/// Position and velocity, with the same direction in angles.
public struct StateVector: Hashable, Codable, Sendable, FromC {
    /// Position x, y, z, km.
    public let positionKm: [Double]
    /// Velocity x, y, z, km/s.
    public let velocityKmS: [Double]
    /// Longitude, or right ascension for equator axes, degrees, 0 to 360.
    public let longitudeDeg: Double
    /// Latitude, or declination for equator axes, degrees.
    public let latitudeDeg: Double
    /// Distance, AU.
    public let distanceAu: Double

    init(_ c: aeph_state) {
        positionKm = doubles(c.position_km)
        velocityKmS = doubles(c.velocity_km_s)
        longitudeDeg = c.longitude_deg
        latitudeDeg = c.latitude_deg
        distanceAu = c.distance_au
    }
}

/// Where a body is in the sky of a place.
public struct Horizontal: Hashable, Codable, Sendable, FromC {
    /// Altitude without refraction, degrees.
    public let altitudeDeg: Double
    /// Azimuth from north through east, degrees, 0 to 360.
    public let azimuthDeg: Double
    /// Hour angle, degrees, -180 to 180 (negative: east of the meridian).
    public let hourAngleDeg: Double
    /// Distance from the place, km.
    public let distanceKm: Double

    init(_ c: aeph_horizontal) {
        altitudeDeg = c.altitude_deg
        azimuthDeg = c.azimuth_deg
        hourAngleDeg = c.hour_angle_deg
        distanceKm = c.distance_km
    }
}

/// How a planet or the Moon looks.
public struct Appearance: Hashable, Codable, Sendable, FromC {
    /// Angle Sun-body-Earth, degrees.
    public let phaseAngleDeg: Double
    /// Lit fraction of the disc, 0 to 1.
    public let illuminatedFraction: Double
    /// Angle from the Sun, degrees.
    public let elongationDeg: Double
    /// Distance from the Sun, AU.
    public let sunDistanceAu: Double
    /// Distance from the Earth, AU.
    public let earthDistanceAu: Double
    /// V magnitude; NaN if unknown.
    public let magnitude: Double
    /// Saturn's magnitude without its rings; NaN for other bodies.
    public let saturnGlobeMagnitude: Double
    /// Apparent diameter, arcseconds.
    public let angularDiameterArcsec: Double

    init(_ c: aeph_appearance) {
        phaseAngleDeg = c.phase_angle_deg
        illuminatedFraction = c.illuminated_fraction
        elongationDeg = c.elongation_deg
        sunDistanceAu = c.sun_distance_au
        earthDistanceAu = c.earth_distance_au
        magnitude = c.magnitude
        saturnGlobeMagnitude = c.saturn_globe_magnitude
        angularDiameterArcsec = c.angular_diameter_arcsec
    }
}

/// When something happens.
public struct EventTime: Hashable, Codable, Sendable, FromC {
    /// The moment.
    public let time: Time
    /// 1-sigma uncertainty on a civil clock, from Delta T, seconds.
    public let utUncertaintyS: Double

    init(_ c: aeph_event_time) {
        time = Time(c.time)
        utUncertaintyS = c.ut_uncertainty_s
    }
}

/// A body entering a sign or another equal division of the zodiac.
public struct Ingress: Hashable, Codable, Sendable, FromC {
    /// When.
    public let at: EventTime
    /// The division entered, from 0 (for signs: 0 = Aries, 11 = Pisces).
    public let division: Int
    /// True moving forward, false moving back (retrograde).
    public let isDirect: Bool

    init(_ c: aeph_ingress) {
        at = EventTime(c.at)
        division = Int(c.division)
        isDirect = c.is_direct != 0
    }
}

/// A planet standing still before turning.
public struct Station: Hashable, Codable, Sendable, FromC {
    /// When.
    public let at: EventTime
    /// Longitude then, degrees.
    public let longitudeDeg: Double
    /// True if it turns retrograde, false if it turns direct.
    public let isTurningRetrograde: Bool

    init(_ c: aeph_station) {
        at = EventTime(c.at)
        longitudeDeg = c.longitude_deg
        isTurningRetrograde = c.is_turning_retrograde != 0
    }
}

/// Two bodies at one of the angles asked for.
public struct Aspect: Hashable, Codable, Sendable, FromC {
    /// When.
    public let at: EventTime
    /// The body that comes first in the list asked for.
    public let first: Body
    /// The other body.
    public let second: Body
    /// The angle between their longitudes, as asked for, degrees (0-180).
    public let angleDeg: Double

    init(_ c: aeph_aspect) {
        at = EventTime(c.at)
        first = code(c.first)
        second = code(c.second)
        angleDeg = c.angle_deg
    }
}

/// A phase of the Moon.
public struct MoonPhase: Hashable, Codable, Sendable, FromC {
    /// When.
    public let at: EventTime
    public let phase: MoonPhaseKind

    init(_ c: aeph_moon_phase) {
        at = EventTime(c.at)
        phase = code(c.phase)
    }
}

/// An equinox or solstice.
public struct Season: Hashable, Codable, Sendable, FromC {
    /// When.
    public let at: EventTime
    public let season: SeasonKind

    init(_ c: aeph_season) {
        at = EventTime(c.at)
        season = code(c.season)
    }
}

/// A closest or farthest point.
public struct DistanceExtreme: Hashable, Codable, Sendable, FromC {
    /// When.
    public let at: EventTime
    /// Distance then, km.
    public let distanceKm: Double
    /// True for the farthest point (apogee, aphelion), false for the closest.
    public let isFarthest: Bool

    init(_ c: aeph_distance_extreme) {
        at = EventTime(c.at)
        distanceKm = c.distance_km
        isFarthest = c.is_farthest != 0
    }
}

/// A crossing of the ecliptic, or a greatest latitude.
public struct LatitudeEvent: Hashable, Codable, Sendable, FromC {
    /// When.
    public let at: EventTime
    /// Tropical longitude then, degrees.
    public let longitudeDeg: Double
    /// Latitude then, degrees.
    public let latitudeDeg: Double
    /// True going north, or at the northernmost point; else false.
    public let isNorth: Bool

    init(_ c: aeph_latitude_event) {
        at = EventTime(c.at)
        longitudeDeg = c.longitude_deg
        latitudeDeg = c.latitude_deg
        isNorth = c.is_north != 0
    }
}

/// A rising, setting or transit.
public struct RiseSetEvent: Hashable, Codable, Sendable, FromC {
    /// When.
    public let time: Time
    /// Where the body is then.
    public let horizontal: Horizontal
    public let kind: RiseSetKind

    init(_ c: aeph_rise_set_event) {
        time = Time(c.time)
        horizontal = Horizontal(c.horizontal)
        kind = code(c.kind)
    }
}

/// Begin and end of a phase of an eclipse.
public struct EclipsePhase: Hashable, Codable, Sendable, FromC {
    /// Begin.
    public let begin: EventTime
    /// End.
    public let end: EventTime

    init(_ c: aeph_eclipse_phase) {
        begin = EventTime(c.begin)
        end = EventTime(c.end)
    }
}

/// A solar eclipse, for the whole Earth.
public struct SolarEclipse: Hashable, Codable, Sendable, FromC {
    /// Greatest eclipse.
    public let greatest: EventTime
    /// Begin and end anywhere on Earth.
    public let partial: EclipsePhase
    /// Begin and end of the central line; nil if there is none.
    public let centralLine: EclipsePhase?
    /// Distance of the shadow axis from the Earth's centre, Earth radii, positive north.
    public let gamma: Double
    /// Greatest magnitude.
    public let magnitude: Double
    public let kind: EclipseKind
    /// Saros series.
    public let saros: Int
    /// True if the shadow axis meets the Earth.
    public let isCentral: Bool

    init(_ c: aeph_solar_eclipse) {
        greatest = EventTime(c.greatest)
        partial = EclipsePhase(c.partial)
        centralLine = c.has_central_line != 0 ? EclipsePhase(c.central_line) : nil
        gamma = c.gamma
        magnitude = c.magnitude
        kind = code(c.kind)
        saros = Int(c.saros)
        isCentral = c.is_central != 0
    }
}

/// A solar eclipse seen from one place.
public struct LocalSolarEclipse: Hashable, Codable, Sendable, FromC {
    /// Greatest eclipse here.
    public let maximum: EventTime
    /// First and last contact.
    public let partial: EclipsePhase
    /// Begin and end of totality or the ring; nil if there is none.
    public let central: EclipsePhase?
    /// Covered fraction of the Sun's diameter.
    public let magnitude: Double
    /// Covered fraction of the Sun's disc.
    public let obscuration: Double
    /// Sun's altitude at maximum, degrees (negative: below the horizon).
    public let sunAltitudeDeg: Double
    /// EclipseKind, as seen here.
    public let kind: EclipseKind
    /// Saros series.
    public let saros: Int

    init(_ c: aeph_local_solar_eclipse) {
        maximum = EventTime(c.maximum)
        partial = EclipsePhase(c.partial)
        central = c.has_central != 0 ? EclipsePhase(c.central) : nil
        magnitude = c.magnitude
        obscuration = c.obscuration
        sunAltitudeDeg = c.sun_altitude_deg
        kind = code(c.kind)
        saros = Int(c.saros)
    }
}

/// What a solar eclipse looks like from a place at one moment.
public struct SolarEclipseView: Hashable, Codable, Sendable, FromC {
    /// Covered fraction of the Sun's diameter.
    public let magnitude: Double
    /// Covered fraction of the Sun's disc.
    public let obscuration: Double
    /// Moon's apparent diameter divided by the Sun's.
    public let diameterRatio: Double
    /// Distance between the centres, degrees.
    public let separationDeg: Double
    /// Sun's altitude, degrees.
    public let sunAltitudeDeg: Double
    /// Sun's azimuth, degrees.
    public let sunAzimuthDeg: Double
    /// EclipseKind (`EclipseKind.none` if the Moon is off the Sun).
    public let kind: EclipseKind

    init(_ c: aeph_solar_eclipse_view) {
        magnitude = c.magnitude
        obscuration = c.obscuration
        diameterRatio = c.diameter_ratio
        separationDeg = c.separation_deg
        sunAltitudeDeg = c.sun_altitude_deg
        sunAzimuthDeg = c.sun_azimuth_deg
        kind = code(c.kind)
    }
}

/// A point of the central line of a solar eclipse.
public struct CentralPoint: Hashable, Codable, Sendable, FromC {
    /// Latitude, degrees.
    public let latitudeDeg: Double
    /// Longitude, degrees, east positive.
    public let longitudeDeg: Double
    /// Sun's altitude there, degrees.
    public let sunAltitudeDeg: Double
    /// Width of the path there, km.
    public let pathWidthKm: Double
    /// True where total, false where annular.
    public let isTotal: Bool

    init(_ c: aeph_central_point) {
        latitudeDeg = c.latitude_deg
        longitudeDeg = c.longitude_deg
        sunAltitudeDeg = c.sun_altitude_deg
        pathWidthKm = c.path_width_km
        isTotal = c.is_total != 0
    }
}

/// A point of the northern or southern limit of an eclipse's path.
public struct PathLimit: Hashable, Codable, Sendable, FromC {
    /// Latitude, degrees.
    public let latitudeDeg: Double
    /// Longitude, degrees, east positive.
    public let longitudeDeg: Double
    /// Sun's altitude there, degrees.
    public let sunAltitudeDeg: Double

    init(_ c: aeph_path_limit) {
        latitudeDeg = c.latitude_deg
        longitudeDeg = c.longitude_deg
        sunAltitudeDeg = c.sun_altitude_deg
    }
}

/// The edges of the path of a total or annular eclipse at a moment.
public struct PathLimits: Hashable, Codable, Sendable, FromC {
    /// Northern limit, on the left of the shadow's motion; nil if there is none.
    public let north: PathLimit?
    /// Southern limit, on the right; nil if there is none.
    public let south: PathLimit?
    /// True where total, false where annular.
    public let isTotal: Bool

    init(_ c: aeph_path_limits) {
        north = c.has_north != 0 ? PathLimit(c.north) : nil
        south = c.has_south != 0 ? PathLimit(c.south) : nil
        isTotal = c.is_total != 0
    }
}

/// A lunar eclipse.
public struct LunarEclipse: Hashable, Codable, Sendable, FromC {
    /// Greatest eclipse.
    public let greatest: EventTime
    /// Penumbral phase (P1, P4).
    public let penumbral: EclipsePhase
    /// Partial phase (U1, U4); nil if there is none.
    public let partial: EclipsePhase?
    /// Totality (U2, U3); nil if there is none.
    public let total: EclipsePhase?
    /// Fraction of the Moon's diameter in the umbra (negative: outside).
    public let umbralMagnitude: Double
    /// The same for the penumbra.
    public let penumbralMagnitude: Double
    public let kind: EclipseKind
    /// Saros series.
    public let saros: Int

    init(_ c: aeph_lunar_eclipse) {
        greatest = EventTime(c.greatest)
        penumbral = EclipsePhase(c.penumbral)
        partial = c.has_partial != 0 ? EclipsePhase(c.partial) : nil
        total = c.has_total != 0 ? EclipsePhase(c.total) : nil
        umbralMagnitude = c.umbral_magnitude
        penumbralMagnitude = c.penumbral_magnitude
        kind = code(c.kind)
        saros = Int(c.saros)
    }
}

/// A lunar eclipse seen from one place.
public struct LocalLunarEclipse: Hashable, Codable, Sendable, FromC {
    /// The eclipse; its times are the same everywhere.
    public let eclipse: LunarEclipse
    /// Moon's altitude at greatest eclipse, degrees.
    public let moonAltitudeDeg: Double
    /// Moonrise during the eclipse; nil if there is none.
    public let moonrise: Time?
    /// Moonset during the eclipse; nil if there is none.
    public let moonset: Time?
    /// True if the Moon is up at some moment of the eclipse.
    public let isVisible: Bool

    init(_ c: aeph_local_lunar_eclipse) {
        eclipse = LunarEclipse(c.eclipse)
        moonAltitudeDeg = c.moon_altitude_deg
        moonrise = c.has_moonrise != 0 ? Time(c.moonrise) : nil
        moonset = c.has_moonset != 0 ? Time(c.moonset) : nil
        isVisible = c.is_visible != 0
    }
}

/// How deep the Moon is in the Earth's shadow at one moment.
public struct LunarEclipseView: Hashable, Codable, Sendable, FromC {
    /// Fraction of the Moon's diameter in the umbra (negative: outside).
    public let umbralMagnitude: Double
    /// The same for the penumbra.
    public let penumbralMagnitude: Double
    /// Distance from the centre of the shadow, degrees.
    public let separationDeg: Double
    public let kind: EclipseKind

    init(_ c: aeph_lunar_eclipse_view) {
        umbralMagnitude = c.umbral_magnitude
        penumbralMagnitude = c.penumbral_magnitude
        separationDeg = c.separation_deg
        kind = code(c.kind)
    }
}

/// The Moon covering a planet or star, somewhere on Earth.
public struct Occultation: Hashable, Codable, Sendable, FromC {
    /// The Moon closest to the target, from the Earth's centre.
    public let greatest: EventTime
    /// Distance of the line from the Earth's centre, Earth radii: positive if it passes north,
    /// negative if south.
    public let gamma: Double

    init(_ c: aeph_occultation) {
        greatest = EventTime(c.greatest)
        gamma = c.gamma
    }
}

/// Mercury or Venus in front of the Sun.
public struct Transit: Hashable, Codable, Sendable, FromC {
    /// The planet closest to the centre of the Sun.
    public let greatest: EventTime
    /// From the first touch of the discs to the last (contacts I and IV).
    public let exterior: EclipsePhase
    /// While the whole planet is in front of the Sun (contacts II and III); nil if there is none.
    public let interior: EclipsePhase?
    /// Least distance between the two centres, arcseconds.
    public let separationArcsec: Double
    /// The same in units of the Sun's semi-diameter.
    public let separationSunRadii: Double

    init(_ c: aeph_transit) {
        greatest = EventTime(c.greatest)
        exterior = EclipsePhase(c.exterior)
        interior = c.has_interior != 0 ? EclipsePhase(c.interior) : nil
        separationArcsec = c.separation_arcsec
        separationSunRadii = c.separation_sun_radii
    }
}

/// Mercury or Venus in front of the Sun, seen from one place.
public struct LocalTransit: Hashable, Codable, Sendable, FromC {
    /// Times and distance as seen from the place.
    public let transit: Transit
    /// Sun's altitude at the first touch, degrees.
    public let sunAltitudeBeginDeg: Double
    /// Sun's altitude at the middle, degrees.
    public let sunAltitudeDeg: Double
    /// Sun's altitude at the last touch, degrees.
    public let sunAltitudeEndDeg: Double
    /// True if the Sun is up during some of it.
    public let isVisible: Bool

    init(_ c: aeph_local_transit) {
        transit = Transit(c.transit)
        sunAltitudeBeginDeg = c.sun_altitude_begin_deg
        sunAltitudeDeg = c.sun_altitude_deg
        sunAltitudeEndDeg = c.sun_altitude_end_deg
        isVisible = c.is_visible != 0
    }
}

/// The Moon covering a planet or star, seen from one place.
public struct LocalOccultation: Hashable, Codable, Sendable, FromC {
    /// Middle of the event.
    public let maximum: EventTime
    /// Target disappears; nil if there is none.
    public let disappearance: EventTime?
    /// Target reappears; nil if there is none.
    public let reappearance: EventTime?
    /// Least distance from the Moon's centre, in Moon radii.
    public let minSeparationMoonRadii: Double
    /// Moon's altitude at the middle, degrees.
    public let moonAltitudeDeg: Double
    /// Sun's altitude at the middle, degrees.
    public let sunAltitudeDeg: Double
    /// True if the target is wholly covered.
    public let isCentral: Bool

    init(_ c: aeph_local_occultation) {
        maximum = EventTime(c.maximum)
        disappearance = c.has_disappearance != 0 ? EventTime(c.disappearance) : nil
        reappearance = c.has_reappearance != 0 ? EventTime(c.reappearance) : nil
        minSeparationMoonRadii = c.min_separation_moon_radii
        moonAltitudeDeg = c.moon_altitude_deg
        sunAltitudeDeg = c.sun_altitude_deg
        isCentral = c.is_central != 0
    }
}

/// First or last visibility of a planet or star.
public struct HeliacalEvent: Hashable, Codable, Sendable, FromC {
    /// The body's rising or setting on that day.
    public let at: EventTime
    /// Sun's altitude then, degrees.
    public let sunAltitudeDeg: Double
    public let kind: HeliacalKind

    init(_ c: aeph_heliacal_event) {
        at = EventTime(c.at)
        sunAltitudeDeg = c.sun_altitude_deg
        kind = code(c.kind)
    }
}

/// Can the thin crescent Moon be seen? Yallop's method.
public struct Crescent: Hashable, Codable, Sendable, FromC {
    /// Sunset (evening) or sunrise (morning).
    public let sunEvent: Time
    /// Moonset (evening) or moonrise (morning).
    public let moonEvent: Time
    /// Best time to look.
    public let bestTime: Time
    /// Time between the two, minutes.
    public let lagMinutes: Double
    /// Angle between Sun and Moon, degrees.
    public let arclDeg: Double
    /// Difference of altitude, degrees.
    public let arcvDeg: Double
    /// Difference of azimuth, degrees.
    public let dazDeg: Double
    /// Width of the crescent, arcminutes.
    public let widthArcmin: Double
    /// Yallop's q.
    public let q: Double
    /// Yallop's category, 0 = A (easily visible) to 5 = F (not visible).
    public let category: Int

    init(_ c: aeph_crescent) {
        sunEvent = Time(c.sun_event)
        moonEvent = Time(c.moon_event)
        bestTime = Time(c.best_time)
        lagMinutes = c.lag_minutes
        arclDeg = c.arcl_deg
        arcvDeg = c.arcv_deg
        dazDeg = c.daz_deg
        widthArcmin = c.width_arcmin
        q = c.q
        category = Int(c.category)
    }
}

/// Can the thin crescent Moon be seen? Odeh's method.
public struct CrescentOdeh: Hashable, Codable, Sendable, FromC {
    /// Best time to look.
    public let time: Time
    /// Difference of altitude, degrees.
    public let arcvDeg: Double
    /// Difference of azimuth, degrees.
    public let dazDeg: Double
    /// Angle between Sun and Moon, degrees.
    public let arclDeg: Double
    /// Width of the crescent, arcminutes.
    public let widthArcmin: Double
    /// Odeh's V.
    public let v: Double
    /// Odeh's zone, 0 = A (visible to the naked eye) to 3 = D (not visible).
    public let zone: Int

    init(_ c: aeph_crescent_odeh) {
        time = Time(c.time)
        arcvDeg = c.arcv_deg
        dazDeg = c.daz_deg
        arclDeg = c.arcl_deg
        widthArcmin = c.width_arcmin
        v = c.v
        zone = Int(c.zone)
    }
}

/// Orbit of a body at a moment. Values without meaning for an open orbit are NaN.
public struct Orbit: Hashable, Codable, Sendable, FromC {
    /// Semi-major axis, AU.
    public let semiMajorAxisAu: Double
    /// Eccentricity.
    public let eccentricity: Double
    /// Inclination, degrees.
    public let inclinationDeg: Double
    /// Longitude of the ascending node, degrees.
    public let nodeDeg: Double
    /// Argument of the perihelion, degrees.
    public let argPerihelionDeg: Double
    /// Longitude of the perihelion, degrees.
    public let perihelionLongitudeDeg: Double
    /// Mean anomaly, degrees.
    public let meanAnomalyDeg: Double
    /// True anomaly, degrees.
    public let trueAnomalyDeg: Double
    /// Mean longitude, degrees.
    public let meanLongitudeDeg: Double
    /// Mean motion, degrees a day.
    public let meanMotionDegDay: Double
    /// Period, days.
    public let periodDays: Double
    /// Closest distance, AU.
    public let perihelionDistanceAu: Double
    /// Farthest distance, AU.
    public let aphelionDistanceAu: Double
    /// Perihelion passage, Julian date (TDB).
    public let perihelionTimeJdTdb: Double

    init(_ c: aeph_orbit) {
        semiMajorAxisAu = c.semi_major_axis_au
        eccentricity = c.eccentricity
        inclinationDeg = c.inclination_deg
        nodeDeg = c.node_deg
        argPerihelionDeg = c.arg_perihelion_deg
        perihelionLongitudeDeg = c.perihelion_longitude_deg
        meanAnomalyDeg = c.mean_anomaly_deg
        trueAnomalyDeg = c.true_anomaly_deg
        meanLongitudeDeg = c.mean_longitude_deg
        meanMotionDegDay = c.mean_motion_deg_day
        periodDays = c.period_days
        perihelionDistanceAu = c.perihelion_distance_au
        aphelionDistanceAu = c.aphelion_distance_au
        perihelionTimeJdTdb = c.perihelion_time_jd_tdb
    }
}

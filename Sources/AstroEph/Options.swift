import CAstroEph

/// A place on the Earth.
public struct Place: Hashable, Codable, Sendable {
    /// Degrees, north positive.
    public var latitudeDeg: Double
    /// Degrees, east positive.
    public var longitudeDeg: Double
    /// Metres above sea level.
    public var heightM: Double

    public init(latitudeDeg: Double, longitudeDeg: Double, heightM: Double = 0) {
        self.latitudeDeg = latitudeDeg
        self.longitudeDeg = longitudeDeg
        self.heightM = heightM
    }

    var c: aeph_place {
        aeph_place(latitude_deg: latitudeDeg, longitude_deg: longitudeDeg, height_m: heightM)
    }
}

extension Star {
    /// A star by its catalogue data: degrees, mas a year, mas and km/s.
    public init(
        raDeg: Double,
        decDeg: Double,
        epochJd: Double = 2_451_545,
        pmRaMasYr: Double = 0,
        pmDecMasYr: Double = 0,
        parallaxMas: Double = 0,
        radialVelocityKmS: Double = 0
    ) {
        self.init(
            aeph_star(
                ra_deg: raDeg,
                dec_deg: decDeg,
                epoch_jd: epochJd,
                pm_ra_mas_yr: pmRaMasYr,
                pm_dec_mas_yr: pmDecMasYr,
                parallax_mas: parallaxMas,
                radial_velocity_km_s: radialVelocityKmS))
    }
}

/// Orbit of an asteroid or comet (ecliptic and equinox of J2000).
public struct Elements: Hashable, Codable, Sendable {
    /// Epoch, Julian date (TDB).
    public var epochJd: Double
    /// Semi-major axis times (1 - eccentricity), AU.
    public var perihelionDistanceAu: Double
    public var eccentricity: Double
    public var inclinationDeg: Double
    /// Longitude of the ascending node, degrees.
    public var nodeDeg: Double
    /// Argument of the perihelion, degrees.
    public var argPerihelionDeg: Double
    /// Perihelion passage, Julian date (TDB).
    public var perihelionTimeJd: Double

    public init(
        epochJd: Double,
        perihelionDistanceAu: Double,
        eccentricity: Double,
        inclinationDeg: Double,
        nodeDeg: Double,
        argPerihelionDeg: Double,
        perihelionTimeJd: Double
    ) {
        self.epochJd = epochJd
        self.perihelionDistanceAu = perihelionDistanceAu
        self.eccentricity = eccentricity
        self.inclinationDeg = inclinationDeg
        self.nodeDeg = nodeDeg
        self.argPerihelionDeg = argPerihelionDeg
        self.perihelionTimeJd = perihelionTimeJd
    }

    var c: aeph_elements {
        aeph_elements(
            epoch_jd: epochJd,
            q_au: perihelionDistanceAu,
            eccentricity: eccentricity,
            i_deg: inclinationDeg,
            node_deg: nodeDeg,
            peri_deg: argPerihelionDeg,
            tp_jd: perihelionTimeJd)
    }
}

/// How rising and setting are defined.
public struct RiseSetOptions: Hashable, Codable, Sendable {
    public var refraction: Refraction
    /// Edge of the disc.
    public var limb: Limb
    /// Apparent altitude of the horizon, degrees.
    public var horizonAltitudeDeg: Double
    /// For `Refraction.bennett`.
    public var pressureHpa: Double
    /// For `Refraction.bennett`.
    public var temperatureC: Double

    /// The upper edge on the horizon, with the usual refraction, unless you say otherwise.
    public init(
        refraction: Refraction = .standard,
        limb: Limb = .upper,
        horizonAltitudeDeg: Double = 0,
        pressureHpa: Double = 1010,
        temperatureC: Double = 10
    ) {
        self.refraction = refraction
        self.limb = limb
        self.horizonAltitudeDeg = horizonAltitudeDeg
        self.pressureHpa = pressureHpa
        self.temperatureC = temperatureC
    }

    /// The Sun's "rise" and "set" are the begin of morning twilight and the end of evening
    /// twilight.
    public static func twilight(_ twilight: Twilight) -> RiseSetOptions {
        RiseSetOptions(
            refraction: .none,
            limb: .center,
            horizonAltitudeDeg: -6 * Double(twilight.rawValue + 1))
    }

    var c: aeph_rise_set_options {
        aeph_rise_set_options(
            refraction: refraction.rawValue,
            limb: limb.rawValue,
            horizon_altitude_deg: horizonAltitudeDeg,
            pressure_hpa: pressureHpa,
            temperature_c: temperatureC)
    }
}

/// The zodiac longitudes are measured in.
public enum Zodiac: Hashable, Sendable {
    /// From the equinox of date.
    case tropical
    /// With a named ayanamsha.
    case sidereal(Ayanamsha)
    /// With this mean ayanamsha (degrees) at a Julian date (TT), moved by precession.
    case custom(epochJd: Double, valueDeg: Double)
    /// With the ayanamsha (year - zeroYear) times a yearly rate.
    case linear(zeroYear: Double, arcsecPerYear: Double)
    /// With a star fixed at a sidereal longitude.
    case star(Star, longitudeDeg: Double)
    /// With a star fixed at a polar longitude (dhruvaka).
    case polarStar(Star, longitudeDeg: Double)

    var c: aeph_zodiac {
        var c = aeph_zodiac()
        switch self {
        case .tropical:
            break
        case .sidereal(let ayanamsha):
            c.kind = ayanamsha.rawValue
        case .custom(let epochJd, let valueDeg):
            c.kind = -1
            c.epoch = epochJd
            c.value = valueDeg
        case .linear(let zeroYear, let arcsecPerYear):
            c.kind = -2
            c.epoch = zeroYear
            c.value = arcsecPerYear
        case .star(let star, let longitudeDeg):
            c.kind = -3
            c.value = longitudeDeg
            c.star = star.c
        case .polarStar(let star, let longitudeDeg):
            c.kind = -4
            c.value = longitudeDeg
            c.star = star.c
        }
        return c
    }

    /// The ayanamsha at a moment (0 for the tropical zodiac).
    public func ayanamsha(at time: Time) throws -> AyanamshaValue {
        var z = c
        var t = time.c
        return try one { aeph_get_ayanamsha(&z, &t, $0) }
    }
}

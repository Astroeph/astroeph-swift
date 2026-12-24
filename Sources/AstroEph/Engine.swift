import CAstroEph
import Foundation

/// Loaded ephemeris data and everything calculated from it.
///
/// Keep one and use it for everything. Several threads may use it at the same time, except while
/// one of them adds data or changes Delta T.
public final class Engine: @unchecked Sendable {
    private let handle: OpaquePointer

    private init(_ run: (UnsafeMutablePointer<OpaquePointer?>) -> Int32) throws {
        ready()
        var out: OpaquePointer?
        try check(run(&out))
        handle = out!
    }

    deinit {
        aeph_close(handle)
    }

    // MARK: Data

    /// The data inside this package.
    public static func loadBuiltIn() throws -> Engine {
        try Engine { aeph_load_built_in($0) }
    }

    /// A data file on disk: .aeph, or a NASA .bsp file.
    public static func loadFile(_ path: String) throws -> Engine {
        try Engine { aeph_load_file(path, $0) }
    }

    /// A data file already in memory.
    public static func loadBytes(_ bytes: Data) throws -> Engine {
        try bytes.withUnsafeBytes { b in
            try withAddress(b) { p in try Engine { aeph_load_bytes(p, b.count, $0) } }
        }
    }

    /// Adds another data file; where files overlap, the later one is used.
    public func addFile(_ path: String) throws {
        try check(aeph_add_file(handle, path))
    }

    /// As `addFile`, from memory.
    public func addBytes(_ bytes: Data) throws {
        try bytes.withUnsafeBytes { b in
            try withAddress(b) { p in try check(aeph_add_bytes(handle, p, b.count)) }
        }
    }

    /// Unpacks the data for the Sun, the Moon and the planets from `start` to `end` (up to 500
    /// years) ahead of time. Without it the first query there takes some milliseconds longer. It
    /// returns when it is done: about half a second for a century. Other threads can use the
    /// engine meanwhile, so run it in the background, never on the main actor of an app:
    ///
    /// ```swift
    /// Task.detached { try engine.prepare(from: start, to: end) }
    /// ```
    ///
    /// All engines of the process with the built-in data share what is unpacked; an engine with a
    /// data file keeps its own.
    public func prepare(from start: Time, to end: Time) throws {
        var a = start.c
        var b = end.c
        try check(aeph_prepare(handle, &a, &b))
    }

    /// The time for which the data give a body and everything it is given relative to; nil if there
    /// is none. Seen from the Earth it needs data from minutes to hours earlier, as light takes time.
    public func coverage(of body: Body) throws -> (start: Time, end: Time)? {
        var start = aeph_time()
        var end = aeph_time()
        guard try found(aeph_coverage(handle, body.rawValue, &start, &end)) else {
            return nil
        }
        return (Time(start), Time(end))
    }

    /// Delta T (TT - UT1) and its uncertainty.
    public func deltaT(at time: Time) throws -> DeltaT {
        var t = time.c
        return try one { aeph_get_delta_t(handle, &t, $0) }
    }

    /// Uses the same Delta T (seconds) at every time.
    public func setFixedDeltaT(_ seconds: Double) throws {
        try check(aeph_set_fixed_delta_t(handle, seconds))
    }

    /// Uses the built-in Delta T again.
    public func resetDeltaT() throws {
        try check(aeph_reset_delta_t(handle))
    }

    /// Adjusts historical Delta T to another tidal acceleration of the Moon (arcsec/century²).
    public func setTidalAcceleration(_ arcsecPerCentury2: Double) throws {
        try check(aeph_set_tidal_acceleration(handle, arcsecPerCentury2))
    }

    // MARK: Positions

    /// Where a body is in the zodiac and how it moves, seen from the Earth's centre or
    /// from a place.
    public func position(
        of body: Body, at time: Time, place: Place? = nil, zodiac: Zodiac = .tropical
    ) throws -> Position {
        var t = time.c
        var z = zodiac.c
        return try withOptional(place?.c) { p in
            try one { aeph_get_position(handle, body.rawValue, &t, p, &z, $0) }
        }
    }

    /// Several bodies at once, e.g. a whole chart: faster than one by one.
    public func positions(
        of bodies: [Body], at time: Time, place: Place? = nil, zodiac: Zodiac = .tropical
    ) throws -> [Position] {
        let codes = bodies.map(\.rawValue)
        var t = time.c
        var z = zodiac.c
        var out = [aeph_position](repeating: aeph_position(), count: codes.count)
        try withOptional(place?.c) { p in
            try check(aeph_positions(handle, codes, codes.count, &t, p, &z, &out))
        }
        return out.map { Position($0) }
    }

    /// Position and velocity in space, seen from another body.
    public func observe(
        _ body: Body, at time: Time, from center: Body, correction: Correction, frame: Frame
    ) throws -> StateVector {
        var t = time.c
        return try one {
            aeph_observe(
                handle, body.rawValue, center.rawValue, &t, correction.rawValue, frame.rawValue, $0)
        }
    }

    /// Position and velocity in space, seen from a place on the Earth.
    public func observe(
        _ body: Body, at time: Time, from place: Place, correction: Correction, frame: Frame
    ) throws -> StateVector {
        var t = time.c
        var p = place.c
        return try one {
            aeph_observe_at(
                handle, body.rawValue, &p, &t, correction.rawValue, frame.rawValue, $0)
        }
    }

    /// Longitude seen from the Sun, degrees.
    public func heliocentricLongitude(
        of body: Body, at time: Time, zodiac: Zodiac = .tropical
    ) throws -> Double {
        var t = time.c
        var z = zodiac.c
        return try number { aeph_heliocentric_longitude(handle, body.rawValue, &t, &z, $0) }
    }

    /// Phase, brightness and size of the Moon or a planet.
    public func appearance(of body: Body, at time: Time) throws -> Appearance {
        var t = time.c
        return try one { aeph_get_appearance(handle, body.rawValue, &t, $0) }
    }

    /// The constellation a body is in, seen from the Earth's centre.
    public func constellation(of body: Body, at time: Time) throws -> Constellation {
        var t = time.c
        return try one { aeph_get_constellation(handle, body.rawValue, &t, nil, $0) }
    }

    /// The constellation a body is in; the place matters only for the Moon.
    public func constellation(of body: Body, place: Place, at time: Time) throws -> Constellation {
        var t = time.c
        var p = place.c
        return try one { aeph_get_constellation(handle, body.rawValue, &t, &p, $0) }
    }

    /// The orbit of a body at this moment.
    public func orbit(of body: Body, at time: Time, frame: Frame = .eclipticJ2000) throws -> Orbit {
        var t = time.c
        return try one { aeph_get_orbit(handle, body.rawValue, &t, frame.rawValue, $0) }
    }

    /// Altitude and azimuth of a body or star.
    public func altitudeAzimuth(of body: Body, place: Place, at time: Time) throws -> Horizontal {
        var p = place.c
        var t = time.c
        return try one { aeph_altitude_azimuth(handle, body.rawValue, nil, &p, &t, $0) }
    }

    /// Altitude and azimuth of a body or star.
    public func altitudeAzimuth(of star: Star, place: Place, at time: Time) throws -> Horizontal {
        var s = star.c
        var p = place.c
        var t = time.c
        return try one { aeph_altitude_azimuth(handle, 0, &s, &p, &t, $0) }
    }

    /// Apparent place of a star.
    public func starPosition(
        of star: Star, at time: Time, place: Place? = nil, zodiac: Zodiac = .tropical
    ) throws -> Position {
        var s = star.c
        var t = time.c
        var z = zodiac.c
        return try withOptional(place?.c) { p in
            try one { aeph_star_position(handle, &s, &t, p, &z, $0) }
        }
    }

    /// Follows an asteroid or comet from its published orbit, for use between `start` and `end`.
    public func smallBody(
        _ elements: Elements, from start: Time, to end: Time
    ) throws -> SmallBody {
        var e = elements.c
        var a = start.c
        var b = end.c
        var out: OpaquePointer?
        try check(aeph_small_body_open(handle, &e, &a, &b, &out))
        return SmallBody(out!)
    }

    /// Apparent position of an asteroid or comet.
    public func smallBodyPosition(
        of body: SmallBody, at time: Time, place: Place? = nil, zodiac: Zodiac = .tropical
    ) throws -> Position {
        var t = time.c
        var z = zodiac.c
        return try withOptional(place?.c) { p in
            try one { aeph_small_body_position(handle, body.handle, &t, p, &z, $0) }
        }
    }

    // MARK: Houses and local time

    /// House cusps and angles. Some systems do not exist near the poles.
    public func houses(
        place: Place, at time: Time, system: HouseSystem, zodiac: Zodiac = .tropical
    ) throws -> Houses {
        var p = place.c
        var t = time.c
        var z = zodiac.c
        return try one { aeph_get_houses(handle, &p, &t, system.rawValue, &z, $0) }
    }

    /// How fast the cusps and angles move.
    public func houseSpeeds(
        place: Place, at time: Time, system: HouseSystem, zodiac: Zodiac = .tropical
    ) throws -> HouseSpeeds {
        var p = place.c
        var t = time.c
        var z = zodiac.c
        return try one { aeph_get_house_speeds(handle, &p, &t, system.rawValue, &z, $0) }
    }

    /// House of a body from its true place in the sky: 4.5 is the middle of house 4.
    public func housePosition(
        of body: Body, place: Place, at time: Time, system: HouseSystem
    ) throws -> Double {
        var p = place.c
        var t = time.c
        return try number {
            aeph_house_position(handle, body.rawValue, &p, &t, system.rawValue, $0)
        }
    }

    /// Gauquelin sector of a body, from 1 to below 37.
    public func gauquelinSector(of body: Body, place: Place, at time: Time) throws -> Double {
        var p = place.c
        var t = time.c
        return try number { aeph_gauquelin_sector(handle, body.rawValue, &p, &t, $0) }
    }

    /// Local apparent sidereal time, degrees.
    public func siderealTime(at time: Time, longitudeDeg: Double) throws -> Double {
        var t = time.c
        return try number { aeph_sidereal_time(handle, &t, longitudeDeg, $0) }
    }

    /// Sundial time minus mean solar time, seconds.
    public func equationOfTime(at time: Time) throws -> Double {
        var t = time.c
        return try number { aeph_equation_of_time(handle, &t, $0) }
    }

    // MARK: Events

    /// Times when a body enters a new sign (or another equal division).
    public func ingresses(
        of body: Body,
        from start: Time,
        to end: Time,
        divisionDeg: Double = 30,
        zodiac: Zodiac = .tropical
    ) throws -> [Ingress] {
        var a = start.c
        var b = end.c
        var z = zodiac.c
        return try many { aeph_ingresses(handle, body.rawValue, divisionDeg, &a, &b, &z, $0, $1) }
    }

    /// Times when a body is at a longitude, e.g. returns to its birth place.
    public func longitudeCrossings(
        of body: Body,
        longitudeDeg: Double,
        from start: Time,
        to end: Time,
        zodiac: Zodiac = .tropical
    ) throws -> [EventTime] {
        var a = start.c
        var b = end.c
        var z = zodiac.c
        return try many {
            aeph_longitude_crossings(handle, body.rawValue, longitudeDeg, &a, &b, &z, $0, $1)
        }
    }

    /// The same for longitudes seen from the Sun.
    public func heliocentricCrossings(
        of body: Body,
        longitudeDeg: Double,
        from start: Time,
        to end: Time,
        zodiac: Zodiac = .tropical
    ) throws -> [EventTime] {
        var a = start.c
        var b = end.c
        var z = zodiac.c
        return try many {
            aeph_heliocentric_crossings(handle, body.rawValue, longitudeDeg, &a, &b, &z, $0, $1)
        }
    }

    /// Times when `first` is exactly this angle ahead of `second`. For an aspect on
    /// either side, also search 360 minus the angle; for several bodies or angles `allAspects` is
    /// much faster.
    public func aspects(
        _ first: Body, _ second: Body, angleDeg: Double, from start: Time, to end: Time
    ) throws -> [EventTime] {
        var a = start.c
        var b = end.c
        return try many {
            aeph_aspects(handle, first.rawValue, second.rawValue, angleDeg, &a, &b, $0, $1)
        }
    }

    /// Every aspect between any two of `bodies`, in time order: when their longitudes are one of
    /// `anglesDeg` (0 to 180) apart, whichever is ahead.
    public func allAspects(
        _ bodies: [Body], anglesDeg: [Double], from start: Time, to end: Time
    ) throws -> [Aspect] {
        let codes = bodies.map(\.rawValue)
        var a = start.c
        var b = end.c
        return try many {
            aeph_all_aspects(
                handle, codes, codes.count, anglesDeg, anglesDeg.count, &a, &b, $0, $1)
        }
    }

    /// New, quarter and full Moons.
    public func moonPhases(from start: Time, to end: Time) throws -> [MoonPhase] {
        var a = start.c
        var b = end.c
        return try many { aeph_moon_phases(handle, &a, &b, $0, $1) }
    }

    /// Equinoxes and solstices.
    public func seasons(from start: Time, to end: Time) throws -> [Season] {
        var a = start.c
        var b = end.c
        return try many { aeph_seasons(handle, &a, &b, $0, $1) }
    }

    /// Times when a planet turns retrograde or direct.
    public func stations(
        of body: Body, from start: Time, to end: Time, zodiac: Zodiac = .tropical
    ) throws -> [Station] {
        var a = start.c
        var b = end.c
        var z = zodiac.c
        return try many { aeph_stations(handle, body.rawValue, &a, &b, &z, $0, $1) }
    }

    /// Closest and farthest points, e.g. the Moon from the Earth.
    public func closestAndFarthest(
        of body: Body, from center: Body, from start: Time, to end: Time
    ) throws -> [DistanceExtreme] {
        var a = start.c
        var b = end.c
        return try many {
            aeph_closest_and_farthest(handle, body.rawValue, center.rawValue, &a, &b, $0, $1)
        }
    }

    /// Times when a body crosses the ecliptic.
    public func nodeCrossings(
        of body: Body, from start: Time, to end: Time
    ) throws -> [LatitudeEvent] {
        var a = start.c
        var b = end.c
        return try many { aeph_node_crossings(handle, body.rawValue, &a, &b, $0, $1) }
    }

    /// Greatest northern and southern latitudes of a body.
    public func latitudeExtremes(
        of body: Body, from start: Time, to end: Time
    ) throws -> [LatitudeEvent] {
        var a = start.c
        var b = end.c
        return try many { aeph_latitude_extremes(handle, body.rawValue, &a, &b, $0, $1) }
    }

    // MARK: Rising and setting

    /// The next rising, setting or transit; nil if there is none.
    public func nextRiseSet(
        of body: Body,
        place: Place,
        after time: Time,
        kind: RiseSetKind,
        options: RiseSetOptions = RiseSetOptions()
    ) throws -> RiseSetEvent? {
        var p = place.c
        var t = time.c
        var o = options.c
        return try maybe {
            aeph_next_rise_set(handle, body.rawValue, &p, &t, kind.rawValue, &o, $0)
        }
    }

    /// All risings, settings and transits of a body or star in a period.
    public func riseSet(
        of body: Body,
        place: Place,
        from start: Time,
        to end: Time,
        options: RiseSetOptions = RiseSetOptions()
    ) throws -> [RiseSetEvent] {
        var p = place.c
        var a = start.c
        var b = end.c
        var o = options.c
        return try many { aeph_rise_set(handle, body.rawValue, nil, &p, &a, &b, &o, $0, $1) }
    }

    /// All risings, settings and transits of a body or star in a period.
    public func riseSet(
        of star: Star,
        place: Place,
        from start: Time,
        to end: Time,
        options: RiseSetOptions = RiseSetOptions()
    ) throws -> [RiseSetEvent] {
        var s = star.c
        var p = place.c
        var a = start.c
        var b = end.c
        var o = options.c
        return try many { aeph_rise_set(handle, 0, &s, &p, &a, &b, &o, $0, $1) }
    }

    // MARK: Eclipses, occultations and transits

    /// Solar eclipses anywhere on Earth.
    public func solarEclipses(from start: Time, to end: Time) throws -> [SolarEclipse] {
        var a = start.c
        var b = end.c
        return try many { aeph_solar_eclipses(handle, &a, &b, $0, $1) }
    }

    /// Solar eclipses with their maximum at the place between `start` and `end`; the Sun may be below
    /// the horizon.
    public func solarEclipsesAt(
        place: Place, from start: Time, to end: Time
    ) throws -> [LocalSolarEclipse] {
        var p = place.c
        var a = start.c
        var b = end.c
        return try many { aeph_solar_eclipses_at(handle, &p, &a, &b, $0, $1) }
    }

    /// How much of the Sun is covered at a place and moment.
    public func solarEclipseView(place: Place, at time: Time) throws -> SolarEclipseView {
        var p = place.c
        var t = time.c
        return try one { aeph_get_solar_eclipse_view(handle, &p, &t, $0) }
    }

    /// Where the middle of the Moon's shadow is; nil if it misses the Earth.
    public func solarEclipseCenter(at time: Time) throws -> CentralPoint? {
        var t = time.c
        return try maybe { aeph_solar_eclipse_center(handle, &t, $0) }
    }

    /// The edges of the path of totality (or of the annular eclipse) at a moment; nil outside.
    public func solarEclipseLimits(at time: Time) throws -> PathLimits? {
        var t = time.c
        return try maybe { aeph_solar_eclipse_limits(handle, &t, $0) }
    }

    /// Lunar eclipses.
    public func lunarEclipses(
        from start: Time, to end: Time, shadow: ShadowRule = .danjon
    ) throws -> [LunarEclipse] {
        var a = start.c
        var b = end.c
        return try many { aeph_lunar_eclipses(handle, &a, &b, shadow.rawValue, $0, $1) }
    }

    /// Lunar eclipses with what a place sees; check its visibility.
    public func lunarEclipsesAt(
        place: Place, from start: Time, to end: Time, shadow: ShadowRule = .danjon
    ) throws -> [LocalLunarEclipse] {
        var p = place.c
        var a = start.c
        var b = end.c
        return try many { aeph_lunar_eclipses_at(handle, &p, &a, &b, shadow.rawValue, $0, $1) }
    }

    /// How deep the Moon is in the Earth's shadow at a moment.
    public func lunarEclipseView(
        at time: Time, shadow: ShadowRule = .danjon
    ) throws -> LunarEclipseView {
        var t = time.c
        return try one { aeph_get_lunar_eclipse_view(handle, &t, shadow.rawValue, $0) }
    }

    /// Times when the Moon covers a planet or star somewhere on Earth.
    public func occultations(
        of body: Body, from start: Time, to end: Time
    ) throws -> [Occultation] {
        var a = start.c
        var b = end.c
        return try many { aeph_occultations(handle, body.rawValue, nil, &a, &b, $0, $1) }
    }

    /// Times when the Moon covers a planet or star somewhere on Earth.
    public func occultations(
        of star: Star, from start: Time, to end: Time
    ) throws -> [Occultation] {
        var s = star.c
        var a = start.c
        var b = end.c
        return try many { aeph_occultations(handle, 0, &s, &a, &b, $0, $1) }
    }

    /// Times when the Moon covers a planet or star at a place.
    public func occultationsAt(
        of body: Body, place: Place, from start: Time, to end: Time
    ) throws -> [LocalOccultation] {
        var p = place.c
        var a = start.c
        var b = end.c
        return try many { aeph_occultations_at(handle, body.rawValue, nil, &p, &a, &b, $0, $1) }
    }

    /// Times when the Moon covers a planet or star at a place.
    public func occultationsAt(
        of star: Star, place: Place, from start: Time, to end: Time
    ) throws -> [LocalOccultation] {
        var s = star.c
        var p = place.c
        var a = start.c
        var b = end.c
        return try many { aeph_occultations_at(handle, 0, &s, &p, &a, &b, $0, $1) }
    }

    /// Transits of Mercury or Venus across the Sun, seen from the Earth's centre.
    public func transits(
        of planet: Body, from start: Time, to end: Time
    ) throws -> [Transit] {
        var a = start.c
        var b = end.c
        return try many { aeph_transits(handle, planet.rawValue, &a, &b, $0, $1) }
    }

    /// Transits of Mercury or Venus across the Sun, seen from a place.
    public func transitsAt(
        of planet: Body, place: Place, from start: Time, to end: Time
    ) throws -> [LocalTransit] {
        var p = place.c
        var a = start.c
        var b = end.c
        return try many { aeph_transits_at(handle, planet.rawValue, &p, &a, &b, $0, $1) }
    }

    // MARK: First and last visibility

    /// First and last visibility of a planet or star. The arcus visionis is how far below
    /// the horizon the Sun must be; Mercury to Saturn have a default.
    public func heliacalEvents(
        of body: Body, place: Place, from start: Time, to end: Time, arcusVisionisDeg: Double = 0
    ) throws -> [HeliacalEvent] {
        var p = place.c
        var a = start.c
        var b = end.c
        return try many {
            aeph_heliacal_events(handle, body.rawValue, nil, &p, &a, &b, arcusVisionisDeg, $0, $1)
        }
    }

    /// First and last visibility of a planet or star. The arcus visionis is how far below
    /// the horizon the Sun must be; Mercury to Saturn have a default.
    public func heliacalEvents(
        of star: Star, place: Place, from start: Time, to end: Time, arcusVisionisDeg: Double = 0
    ) throws -> [HeliacalEvent] {
        var s = star.c
        var p = place.c
        var a = start.c
        var b = end.c
        return try many {
            aeph_heliacal_events(handle, 0, &s, &p, &a, &b, arcusVisionisDeg, $0, $1)
        }
    }

    /// Can the thin Moon be seen at the next sunset? Yallop's method.
    public func crescent(
        place: Place, from start: Time, session: CrescentSession = .evening
    ) throws -> Crescent? {
        var p = place.c
        var a = start.c
        return try maybe { aeph_get_crescent(handle, &p, &a, session.rawValue, $0) }
    }

    /// The same by Odeh's method.
    public func crescentOdeh(
        place: Place, from start: Time, session: CrescentSession = .evening
    ) throws -> CrescentOdeh? {
        var p = place.c
        var a = start.c
        return try maybe { aeph_get_crescent_odeh(handle, &p, &a, session.rawValue, $0) }
    }
}

/// An asteroid or comet followed along its orbit; from `Engine.smallBody`.
public final class SmallBody: @unchecked Sendable {
    let handle: OpaquePointer

    init(_ handle: OpaquePointer) {
        self.handle = handle
    }

    deinit {
        aeph_small_body_close(handle)
    }
}

/// Empty data may have no address, which the library does not accept.
private func withAddress<R>(
    _ bytes: UnsafeRawBufferPointer, _ run: (UnsafePointer<UInt8>) throws -> R
) rethrows -> R {
    if let address = bytes.bindMemory(to: UInt8.self).baseAddress {
        return try run(address)
    }
    return try withUnsafePointer(to: 0) { try run($0) }
}

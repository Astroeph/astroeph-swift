@testable import AstroEph
import Foundation
import XCTest

/// Results taken directly from the Rust library; every language package has the same file.
private struct Reference: Decodable {
    struct Chart: Decodable {
        let date: [Double]
        let zone: Double
        let time: [Double]
        let deltaT: [Double]
        let place: [Double]
        let bodies: [Int32]
        let tropical: [[Double]]
        let lahiriFromPlace: [[Double]]
        let lahiriHouses: [[Double]]
        let ayanamshas: [[Double]]
        let sunrise: [Double]
        let marsFromSun: [Double]
    }
    let charts: [Chart]
    let events: [String: [[Double]]]
    let spicaLahiri: Double
}

private let reference: Reference = {
    let url = Bundle.module.resourceURL!.appendingPathComponent("Data/reference.json")
    return try! JSONDecoder().decode(Reference.self, from: Data(contentsOf: url))
}()

/// Degrees, AU or days: far below anything visible, above rounding.
private let close = 1e-9
private let eph = try! Engine.loadBuiltIn()
private let kathmandu = Place(latitudeDeg: 27.7172, longitudeDeg: 85.324, heightM: 1400)
private let lahiri = Zodiac.sidereal(.lahiri)

private func near(
    _ want: Double, _ got: Double, _ tolerance: Double, _ what: String = "",
    file: StaticString = #filePath, line: UInt = #line
) {
    let full = abs(want) > 180 && abs(got - want) > 180 ? 360.0 : 0
    let ok = abs(abs(got - want) - full) <= tolerance * max(1, abs(want) / 1000)
    XCTAssert(ok, "\(what): \(got) is not \(want)", file: file, line: line)
}

private func assertCode<T>(
    _ code: ErrorCode, _ run: @autoclosure () throws -> T,
    file: StaticString = #filePath, line: UInt = #line
) {
    XCTAssertThrowsError(try run(), file: file, line: line) { error in
        XCTAssertEqual((error as? AstroEphError)?.code, code, file: file, line: line)
        XCTAssert("\(error)".contains(" "), "\(error)", file: file, line: line)
    }
}

final class AstroEphTests: XCTestCase {
    func testCharts() throws {
        XCTAssertEqual(reference.charts.count, 6)
        for chart in reference.charts {
            let d = chart.date.map { Int($0) }
            let t = try Time.local(
                d[0], d[1], d[2], d[3], d[4], chart.date[5], utcOffsetHours: chart.zone)
            XCTAssertEqual(t, Time(jd1: chart.time[0], jd2: chart.time[1]))
            let back = try t.toLocal(utcOffsetHours: chart.zone)
            let parts = [back.year, back.month, back.day, back.hour, back.minute]
            XCTAssertEqual(parts, Array(d[..<5]))
            near(chart.date[5], back.second, 2e-5)
            let deltaT = try eph.deltaT(at: t)
            near(chart.deltaT[0], deltaT.seconds, close)
            near(chart.deltaT[1], deltaT.uncertaintyS, close)

            let p = chart.place
            let place = Place(latitudeDeg: p[0], longitudeDeg: p[1], heightM: p[2])
            let bodies = chart.bodies.map { Body(rawValue: $0) }
            let tropical = try eph.positions(of: bodies, at: t)
            compare(tropical, chart.tropical)
            XCTAssertEqual(tropical[4], try eph.position(of: bodies[4], at: t))
            let sidereal = try eph.positions(of: bodies, at: t, place: place, zodiac: lahiri)
            compare(sidereal, chart.lahiriFromPlace)
            XCTAssertEqual(
                sidereal[4], try eph.position(of: bodies[4], at: t, place: place, zodiac: lahiri))

            for want in chart.lahiriHouses {
                let system = HouseSystem(rawValue: Int32(want[0]))!
                let h = try eph.houses(place: place, at: t, system: system, zodiac: lahiri)
                let got = h.cuspsDeg + [h.ascendantDeg, h.mcDeg, h.vertexDeg]
                for (w, g) in zip(want.dropFirst(), got) {
                    near(w, g, 1e-8, "\(system)")
                }
            }
            XCTAssertEqual(chart.ayanamshas.count, Ayanamsha.allCases.count)
            for want in chart.ayanamshas {
                let a = Ayanamsha(rawValue: Int32(want[0]))!
                near(want[1], try Zodiac.sidereal(a).ayanamsha(at: t).trueDeg, close, "\(a)")
            }
            let rise = try eph.nextRiseSet(of: .sun, place: place, after: t, kind: .rise)
            let sunrise = Time(jd1: chart.sunrise[0], jd2: chart.sunrise[1])
            near(0, try XCTUnwrap(rise).time.days(since: sunrise), 2e-8, "sunrise")
            let mars = try eph.observe(
                .mars, at: t, from: .sun, correction: .none, frame: .eclipticJ2000)
            for (w, g) in zip(chart.marsFromSun, mars.positionKm) {
                near(w, g, 1e-6, "Mars from the Sun")
            }
        }
    }

    private func compare(_ got: [Position], _ want: [[Double]]) {
        XCTAssertEqual(got.count, want.count)
        for (p, w) in zip(got, want) {
            let values = [
                p.longitudeDeg, p.latitudeDeg, p.distanceAu, p.longitudeSpeedDegDay,
                p.rightAscensionDeg, p.declinationDeg,
            ]
            for (k, value) in values.enumerated() {
                // Speeds are differences over two minutes: less exact.
                near(w[k], value, k == 3 ? 1e-7 : close, "value \(k)")
            }
            XCTAssertEqual(p.longitudeSpeedDegDay < 0, p.isRetrograde)
        }
    }

    func testEvents() throws {
        let a = try Time.utc(2026, 1, 1)
        let b = try Time.utc(2028, 1, 1)
        func row(_ t: Time, _ values: Double...) -> [Double] {
            [t.jd1, t.jd2] + values
        }
        func number(_ x: Bool) -> Double {
            x ? 1 : 0
        }
        var found: [String: [[Double]]] = [:]
        found["moonPhases"] = try eph.moonPhases(from: a, to: b).map {
            row($0.at.time, Double($0.phase.rawValue))
        }
        found["seasons"] = try eph.seasons(from: a, to: b).map {
            row($0.at.time, Double($0.season.rawValue))
        }
        found["mercuryStations"] = try eph.stations(of: .mercury, from: a, to: b, zodiac: lahiri)
            .map { row($0.at.time, $0.longitudeDeg, number($0.isTurningRetrograde)) }
        found["marsIngresses"] = try eph.ingresses(of: .mars, from: a, to: b, zodiac: lahiri).map {
            row($0.at.time, Double($0.division), number($0.isDirect))
        }
        let eclipses = try eph.solarEclipses(from: a, to: b)
        found["solarEclipses"] = eclipses.map {
            row(
                $0.greatest.time, $0.gamma, $0.magnitude, Double($0.saros),
                number($0.centralLine != nil))
        }
        found["solarEclipsesAtKathmandu"] =
            try eph.solarEclipsesAt(place: kathmandu, from: a, to: b)
            .map { row($0.maximum.time, $0.magnitude, $0.sunAltitudeDeg) }
        found["lunarEclipsesAtKathmandu"] =
            try eph.lunarEclipsesAt(place: kathmandu, from: a, to: b)
            .map {
                row(
                    $0.eclipse.greatest.time, $0.eclipse.umbralMagnitude, $0.moonAltitudeDeg,
                    number($0.isVisible))
            }
        XCTAssertEqual(Set(found.keys), Set(reference.events.keys))
        for (name, want) in reference.events {
            let got = try XCTUnwrap(found[name])
            XCTAssertEqual(want.count, got.count, name)
            for (w, g) in zip(want, got) {
                // A millisecond; other values change by at most 1e-5 in that time.
                let difference = Time(jd1: g[0], jd2: g[1]).days(since: Time(jd1: w[0], jd2: w[1]))
                near(0, difference, 2e-8, name)
                for k in 2..<w.count {
                    near(w[k], g[k], 1e-5, name)
                }
            }
        }
        XCTAssertEqual(eclipses[1].kind, .total)
        let center = try eph.solarEclipseCenter(at: eclipses[1].greatest.time)
        XCTAssertEqual(center?.isTotal, true)
        XCTAssertNil(try eph.solarEclipseCenter(at: a))
        let limits = try XCTUnwrap(eph.solarEclipseLimits(at: eclipses[1].greatest.time))
        XCTAssertTrue(limits.isTotal)
        let north = try XCTUnwrap(limits.north)
        let south = try XCTUnwrap(limits.south)
        XCTAssertGreaterThan(north.longitudeDeg, south.longitudeDeg)
        XCTAssertNil(try eph.solarEclipseLimits(at: a))
    }

    func testTransitsAndConstellations() throws {
        let a = try Time.utc(2032, 1, 1)
        let b = try Time.utc(2033, 1, 1)
        let found = try eph.transits(of: .mercury, from: a, to: b)
        XCTAssertEqual(found.count, 1)
        near(572.1, found[0].separationArcsec, 0.1)
        XCTAssertNotNil(found[0].interior)
        let here = try eph.transitsAt(of: .mercury, place: kathmandu, from: a, to: b)[0]
        XCTAssertTrue(here.isVisible)
        XCTAssertGreaterThan(here.sunAltitudeBeginDeg, here.sunAltitudeEndDeg)
        XCTAssertTrue(try eph.transits(of: .venus, from: a, to: b).isEmpty)
        let t = try Time.utc(2026, 12, 10)
        XCTAssertEqual(try eph.constellation(of: .sun, at: t).name, "Ophiuchus")
        let moon = try eph.constellation(of: .moon, place: kathmandu, at: t)
        XCTAssertEqual(moon.abbreviation.count, 3)
        let arcturus = try findConstellation(rightAscensionDeg: 213.915, declinationDeg: 19.182)
        XCTAssertEqual(arcturus.name, "Boötes")
    }

    func testTime() throws {
        for seconds in [818_500_515.25, 0, -1, -3_187_274_400, 59.999_999_9] {
            let date = Date(timeIntervalSinceReferenceDate: seconds)
            let back = try Time(date).toDate().timeIntervalSinceReferenceDate
            near(0, back - seconds, 2e-5, "\(date)")
        }
        let known = try Time(Date(timeIntervalSince1970: 946_728_000))
        near(0, known.days(since: try .utc(2000, 1, 1, 12)), 1e-10)
        XCTAssertEqual(try Time.utc(2026, 1, 1).adding(days: 1).toUtc().day, 2)
        XCTAssertGreaterThan(try Time.calendar(1500, 2, 29, scale: .ut1).jd1, 0)
        let j2000 = try Time.julianDate(2_451_545, scale: .tt)
        near(2_451_545, try j2000.toJulianDate(.tt), close)
        XCTAssertLessThan(abs(try Time.now().days(since: .utc(2026, 1, 1))), 36525)
        assertCode(.invalidDate, try Time.utc(2026, 2, 30))
        assertCode(.invalidDate, try Time.utc(2026, .max, 1))
        let coded = try JSONDecoder().decode(Time.self, from: JSONEncoder().encode(j2000))
        XCTAssertEqual(coded, j2000)
    }

    func testStarsAndOwnAyanamshas() throws {
        let t = try Time.utc(2026, 1, 1)
        let spica = try XCTUnwrap(try findStar("Chitra"))
        XCTAssertEqual(spica.name, "Spica")
        XCTAssertNil(try findStar("nothing"))
        XCTAssertEqual(try namedStars().count, 1935)
        XCTAssertEqual(try findStar("61 Cyg")?.bayer, "61 Cyg")
        let p = try eph.starPosition(of: spica.star, at: t, zodiac: lahiri)
        near(reference.spicaLahiri, p.longitudeDeg, close)
        let own: [(Ayanamsha, Zodiac)] = [
            (.trueChitra, .star(spica.star, longitudeDeg: 180)),
            (.suryaSiddhantaChitra, .polarStar(spica.star, longitudeDeg: 180)),
            (.raman, .linear(zeroYear: 397, arcsecPerYear: 50 + 1.0 / 3)),
        ]
        for (named, custom) in own {
            let want = try Zodiac.sidereal(named).ayanamsha(at: t).trueDeg
            near(want, try custom.ayanamsha(at: t).trueDeg, 1e-6, "\(named)")
        }
        let j2000 = try Time.julianDate(2_451_545, scale: .ut1)
        let custom = Zodiac.custom(epochJd: 2_451_545, valueDeg: 20)
        near(20, try custom.ayanamsha(at: j2000).meanDeg, 1e-6)
        XCTAssertEqual(try Zodiac.tropical.ayanamsha(at: t).trueDeg, 0)

        let again = Star(
            raDeg: spica.star.raDeg,
            decDeg: spica.star.decDeg,
            epochJd: spica.star.epochJd,
            pmRaMasYr: spica.star.pmRaMasYr,
            pmDecMasYr: spica.star.pmDecMasYr,
            parallaxMas: spica.star.parallaxMas,
            radialVelocityKmS: spica.star.radialVelocityKmS)
        XCTAssertEqual(again, spica.star)
        let altitude = try eph.altitudeAzimuth(of: spica.star, place: kathmandu, at: t).altitudeDeg
        XCTAssertLessThan(altitude, 90)
        let week = try t.adding(days: 2)
        XCTAssertGreaterThan(
            try eph.riseSet(of: spica.star, place: kathmandu, from: t, to: week).count, 6)
        let later = try t.adding(days: 730)
        _ = try eph.occultations(of: spica.star, from: t, to: later)
        _ = try eph.occultationsAt(of: .venus, place: kathmandu, from: t, to: later)
        XCTAssertFalse(
            try eph.heliacalEvents(of: .venus, place: kathmandu, from: t, to: later).isEmpty)
    }

    func testSmallBody() throws {
        let t = try Time.utc(2026, 1, 1)
        let o = try eph.orbit(of: .ceres, at: t)
        let elements = Elements(
            epochJd: try t.toJulianDate(.tdb),
            perihelionDistanceAu: o.perihelionDistanceAu,
            eccentricity: o.eccentricity,
            inclinationDeg: o.inclinationDeg,
            nodeDeg: o.nodeDeg,
            argPerihelionDeg: o.argPerihelionDeg,
            perihelionTimeJd: o.perihelionTimeJdTdb)
        let ceres = try eph.smallBody(elements, from: t, to: t.adding(days: 100))
        let later = try t.adding(days: 60)
        let want = try eph.position(of: .ceres, at: later).longitudeDeg
        near(want, try eph.smallBodyPosition(of: ceres, at: later).longitudeDeg, 1e-4)
    }

    func testHousesAndSky() throws {
        let t = try Time.utc(2026, 6, 1, 12)
        let h = try eph.houses(place: kathmandu, at: t, system: .placidus)
        near(7, try houseOf(h, longitudeDeg: h.cuspsDeg[6]), close)
        let speeds = try eph.houseSpeeds(place: kathmandu, at: t, system: .placidus)
        XCTAssertGreaterThan(speeds.ascendantDegDay, 100)
        let house = try eph.housePosition(of: .sun, place: kathmandu, at: t, system: .placidus)
        XCTAssert((1..<13).contains(house))
        XCTAssertLessThan(try eph.gauquelinSector(of: .sun, place: kathmandu, at: t), 37)
        let sidereal = try eph.siderealTime(at: t, longitudeDeg: kathmandu.longitudeDeg)
        near(h.armcDeg, sidereal, 1e-6)
        XCTAssertLessThan(abs(try eph.equationOfTime(at: t)), 1000)
        XCTAssertLessThan(try eph.appearance(of: .venus, at: t).magnitude, -3)
        for twilight in Twilight.allCases {
            let dark = try eph.nextRiseSet(
                of: .sun, place: kathmandu, after: t, kind: .set, options: .twilight(twilight))
            let sun = try eph.altitudeAzimuth(
                of: .sun, place: kathmandu, at: XCTUnwrap(dark).time)
            near(-6 * Double(twilight.rawValue + 1), sun.altitudeDeg, 1e-3)
        }
        let pole = Place(latitudeDeg: 89.9, longitudeDeg: 0)
        assertCode(.outOfRange, try eph.houses(place: pole, at: t, system: .placidus))
        XCTAssertEqual(try bodyFromName("true node"), .trueNode)
        XCTAssertEqual(try bodyName(.meanNode), "Mean Node")
        XCTAssertEqual(try bodyFromName("apollo").rawValue, 20_001_862)
        XCTAssertEqual(try bodyName(Body(rawValue: 20_001_862)), "Apollo")
        assertCode(.unknownName, try bodyFromName("nothing"))
        assertCode(.badCode, try bodyName(Body(rawValue: 2_000_000_099)))
        XCTAssertEqual(try houseSystemFromName("koch"), .koch)
        XCTAssertEqual(try houseSystemName(.koch), "Koch")
        XCTAssertEqual(try ayanamshaFromName("lahiri"), .lahiri)
        XCTAssertFalse(try ayanamshaName(.lahiri).isEmpty)
        XCTAssertEqual(libraryVersion().split(separator: ".").count, 3)

        let end = try t.adding(days: 31)
        XCTAssertEqual(
            try eph.closestAndFarthest(of: .moon, from: .earth, from: t, to: end).count, 2)
        XCTAssertFalse(try eph.nodeCrossings(of: .moon, from: t, to: end).isEmpty)
        XCTAssertFalse(try eph.latitudeExtremes(of: .moon, from: t, to: end).isEmpty)
        XCTAssertFalse(try eph.aspects(.moon, .sun, angleDeg: 120, from: t, to: end).isEmpty)
        // The great conjunction of 2020 December 21.
        let (first, last) = try (Time.utc(2020, 12, 1), Time.utc(2021, 1, 1))
        let three: [Body] = [.sun, .jupiter, .saturn]
        let found = try eph.allAspects(three, anglesDeg: [0, 90, 180], from: first, to: last)
        XCTAssertEqual(found.count, 1)
        XCTAssertEqual(found[0].first, .jupiter)
        XCTAssertEqual(found[0].second, .saturn)
        XCTAssertEqual(found[0].angleDeg, 0)
        XCTAssertEqual(try found[0].at.time.toUtc().day, 21)
        XCTAssertTrue(try eph.allAspects([], anglesDeg: [0], from: first, to: last).isEmpty)
        XCTAssertTrue(try eph.allAspects(three, anglesDeg: [], from: first, to: last).isEmpty)
        assertCode(
            .outOfRange, try eph.allAspects(three, anglesDeg: [181], from: first, to: last))
        XCTAssertFalse(
            try eph.longitudeCrossings(of: .moon, longitudeDeg: 100, from: t, to: end).isEmpty)
        let again = try eph.heliocentricCrossings(
            of: .earth, longitudeDeg: 10, from: t, to: t.adding(days: 365))
        near(10, try eph.heliocentricLongitude(of: .earth, at: again[0].time), 1e-6)
        let new = try eph.moonPhases(from: t, to: end).first { $0.phase == .new }
        let evening = try XCTUnwrap(new).at.time.adding(days: 1)
        XCTAssertNotNil(try eph.crescent(place: kathmandu, from: evening))
        XCTAssertNotNil(try eph.crescentOdeh(place: kathmandu, from: evening))
        XCTAssertEqual(try eph.solarEclipseView(place: kathmandu, at: t).kind, EclipseKind.none)
        XCTAssertEqual(try eph.lunarEclipseView(at: t).kind, EclipseKind.none)
        let moon = try eph.observe(
            .moon, at: t, from: kathmandu, correction: .apparent, frame: .trueEclipticOfDate)
        XCTAssertEqual(moon.positionKm.count, 3)
    }

    func testDataAndErrors() throws {
        let mars = try XCTUnwrap(try eph.coverage(of: .mars))
        XCTAssertLessThanOrEqual(try mars.start.toLocal(utcOffsetHours: 0).year, 1850)
        XCTAssertGreaterThanOrEqual(try mars.end.toLocal(utcOffsetHours: 0).year, 2149)
        XCTAssertNil(try eph.coverage(of: Body(rawValue: 123456)))
        let t = try Time.utc(2026, 1, 1)
        let before = try Time.local(1200, 1, 1, utcOffsetHours: 0)
        assertCode(.noCoverage, try eph.position(of: .mars, at: before))
        assertCode(.badCode, try eph.position(of: Body(rawValue: 2_000_000_099), at: before))
        assertCode(.notFinite, try eph.position(of: .mars, at: Time(jd1: .nan, jd2: 0)))
        assertCode(.io, try Engine.loadFile("no such.aeph"))
        assertCode(.invalidFile, try Engine.loadBytes(Data(count: 10)))
        assertCode(.invalidFile, try Engine.loadBytes(Data()))
        XCTAssertEqual(try eph.positions(of: [], at: t), [])
        let many = try eph.positions(of: Array(repeating: .moon, count: 1000), at: t)
        XCTAssertEqual(many.first, many.last)

        let fixed = try Engine.loadBuiltIn()
        try fixed.setFixedDeltaT(100)
        XCTAssertEqual(try fixed.deltaT(at: t).seconds, 100)
        try fixed.resetDeltaT()
        XCTAssertEqual(try fixed.deltaT(at: t), try eph.deltaT(at: t))
        try fixed.setTidalAcceleration(-25.858)

        if let file = ProcessInfo.processInfo.environment["AEPH_FILE"] {
            let bytes = try Data(contentsOf: URL(fileURLWithPath: file))
            let one = try Engine.loadFile(file)
            let two = try Engine.loadBytes(bytes)
            XCTAssertEqual(try one.coverage(of: .mars)?.start, try two.coverage(of: .mars)?.start)
            try one.addBytes(bytes)
            try one.addFile(file)
        }
    }

    func testDatesReadBackInTheirCalendar() throws {
        // A birth long ago, when the Julian calendar was in use.
        let t = try Time.calendar(1452, 4, 15, 21, 40, scale: .ut1)
        let d = try t.toCalendar()
        XCTAssertEqual([d.year, d.month, d.day, d.hour, d.minute], [1452, 4, 15, 21, 40])
        XCTAssertEqual(try t.toCalendar(calendar: .gregorian).day, 24)
        XCTAssertEqual(try t.toLocal(utcOffsetHours: 0).day, 24)
        let ides = try Time.calendar(-43, 3, 15, scale: .tt).toCalendar(scale: .tt)
        XCTAssertEqual([ides.year, ides.month, ides.day, ides.hour], [-43, 3, 15, 0])
    }

    func testOnlyNumbersOfTheLibrary() {
        assertCode(.invalidDate, try Time.utc(4_294_967_296 + 2026, 1, 1))
        assertCode(.invalidDate, try Time.utc(2026, 1, 1, 4_294_967_296 + 18))
    }

    func testUsualAir() throws {
        let dusk = RiseSetOptions.twilight(.civil)
        XCTAssertEqual([dusk.pressureHpa, dusk.temperatureC], [1010, 10])
        func rise(_ options: RiseSetOptions) throws -> Time? {
            try eph.nextRiseSet(
                of: .sun, place: kathmandu, after: Time.utc(2026, 1, 1), kind: .rise,
                options: options)?.time
        }
        XCTAssertEqual(
            try rise(RiseSetOptions(refraction: .bennett, pressureHpa: 0, temperatureC: 0)),
            try rise(RiseSetOptions(refraction: .bennett)))
    }

    func testLibraryOfAnotherVersionIsNoticed() {
        XCTAssertTrue(belongs(interfaceNumber))
        XCTAssertFalse(belongs(interfaceNumber + 1))
    }

    /// A task prepares while this one asks the same engine.
    func testPrepareBesideQueries() async throws {
        let eph = eph
        let (start, end) = try (Time.utc(1961, 1, 1), Time.utc(2011, 1, 1))
        let work = Task.detached { try eph.prepare(from: start, to: end) }
        let days = try (0..<40).map { try start.adding(days: 450 * Double($0)) }
        let during = try days.map { try eph.position(of: .mars, at: $0) }
        try await work.value
        XCTAssertEqual(during, try days.map { try eph.position(of: .mars, at: $0) })
        assertCode(.outOfRange, try eph.prepare(from: end, to: start))
        assertCode(
            .outOfRange, try eph.prepare(from: start, to: start.adding(days: 501 * 366)))
    }

    func testThreads() throws {
        let t = try Time.utc(2000, 1, 1)
        let want = try (0..<2000).map {
            try eph.position(of: .moon, at: t.adding(days: Double($0)))
        }
        @Sendable func work(_ i: Int) {
            if i % 10 == 0 {
                let old = Time(jd1: 1000.5, jd2: 0)
                assertCode(.noCoverage, try eph.position(of: .mars, at: old))
            }
            let got = try? eph.position(of: .moon, at: t.adding(days: Double(i)))
            XCTAssertEqual(got, want[i])
            let engine = try? Engine.loadBuiltIn()
            XCTAssertNotNil(try? engine?.position(of: .sun, at: t))
        }
        DispatchQueue.concurrentPerform(iterations: 2000, execute: work)
    }
}

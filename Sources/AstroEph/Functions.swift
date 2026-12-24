import CAstroEph

// Things that need no data: houses of longitudes, stars and names.

/// The house a longitude is in: 4.5 is the middle of house 4.
public func houseOf(_ houses: Houses, longitudeDeg: Double) throws -> Double {
    var h = houses.c
    return try number { aeph_house_of(&h, longitudeDeg, $0) }
}

/// A built-in star by name, "alpha Vir", "61 Cyg" or "HD 116658"; nil if unknown.
public func findStar(_ name: String) throws -> NamedStar? {
    try maybe { aeph_find_star(name, $0) }
}

/// The constellation at a right ascension and declination of J2000 (ICRS).
public func findConstellation(
    rightAscensionDeg: Double, declinationDeg: Double
) throws -> Constellation {
    try one { aeph_find_constellation(rightAscensionDeg, declinationDeg, $0) }
}

/// All built-in stars.
public func namedStars() throws -> [NamedStar] {
    try (0..<aeph_star_count()).map { i in try one { aeph_star_at(i, $0) } }
}

/// English name.
public func bodyName(_ body: Body) throws -> String {
    try name { aeph_body_name(body.rawValue, $0, $1) }
}

/// English name.
public func houseSystemName(_ system: HouseSystem) throws -> String {
    try name { aeph_house_system_name(system.rawValue, $0, $1) }
}

/// English name.
public func ayanamshaName(_ ayanamsha: Ayanamsha) throws -> String {
    try name { aeph_ayanamsha_name(ayanamsha.rawValue, $0, $1) }
}

/// The body with this English name.
public func bodyFromName(_ name: String) throws -> Body {
    Body(rawValue: try integer { aeph_body_from_name(name, $0) })
}

/// The house system with this English name.
public func houseSystemFromName(_ name: String) throws -> HouseSystem {
    code(try integer { aeph_house_system_from_name(name, $0) })
}

/// The ayanamsha with this English name.
public func ayanamshaFromName(_ name: String) throws -> Ayanamsha {
    code(try integer { aeph_ayanamsha_from_name(name, $0) })
}

/// Version of the calculation library.
public func libraryVersion() -> String {
    writtenText { aeph_version($0, $1) }
}

private func name(_ run: (UnsafeMutablePointer<CChar>, Int) -> Int32) throws -> String {
    var status: Int32 = 0
    let name = writtenText {
        status = run($0, $1)
        return status
    }
    try check(status)
    return name
}

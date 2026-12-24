import AstroEph
import Foundation

// A sidereal (Lahiri) birth chart with sunrise and the next solar eclipse.

let eph = try Engine.loadBuiltIn()
let place = Place(latitudeDeg: 27.7172, longitudeDeg: 85.324, heightM: 1400)

var calendar = Calendar(identifier: .gregorian)
calendar.timeZone = TimeZone(identifier: "Asia/Kathmandu")!
let moment = DateComponents(year: 1990, month: 7, day: 4, hour: 18, minute: 45)
let birth = try Time(calendar.date(from: moment)!)

let lahiri = Zodiac.sidereal(.lahiri)
let houses = try eph.houses(place: place, at: birth, system: .placidus, zodiac: lahiri)
print(String(format: "Ascendant %.4f", houses.ascendantDeg))

let bodies: [Body] = [.sun, .moon, .mercury, .venus, .mars, .jupiter, .saturn, .trueNode]
let positions = try eph.positions(of: bodies, at: birth, place: place, zodiac: lahiri)
for (body, p) in zip(bodies, positions) {
    let name = try bodyName(body).padding(toLength: 10, withPad: " ", startingAt: 0)
    let house = Int(try houseOf(houses, longitudeDeg: p.longitudeDeg))
    let longitude = String(format: "%.4f", p.longitudeDeg)
    print(name, longitude, p.isRetrograde ? "R" : " ", "house", house)
}

if let rise = try eph.nextRiseSet(of: .sun, place: place, after: birth, kind: .rise) {
    print("Next sunrise", try rise.time.toDate())
}
let eclipses = try eph.solarEclipses(from: birth, to: birth.adding(days: 400))
print("Next solar eclipse", try eclipses[0].greatest.time.toDate())

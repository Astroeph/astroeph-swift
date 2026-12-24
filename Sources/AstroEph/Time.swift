import CAstroEph
import Foundation

/// A moment. It never changes; methods return new ones.
public struct Time: Hashable, Codable, Sendable, FromC {
    /// Julian date of a midnight, Terrestrial Time.
    public let jd1: Double
    /// Fraction of the day to add, Terrestrial Time.
    public let jd2: Double

    public init(jd1: Double, jd2: Double) {
        self.jd1 = jd1
        self.jd2 = jd2
    }

    init(_ c: aeph_time) {
        self.init(jd1: c.jd1, jd2: c.jd2)
    }

    var c: aeph_time {
        aeph_time(jd1: jd1, jd2: jd2)
    }

    /// A part of a date for the library, whose numbers are smaller.
    private static func whole(_ part: Int) throws -> Int32 {
        guard let part = Int32(exactly: part) else {
            throw AstroEphError(code: .invalidDate, message: "\(part) is too large")
        }
        return part
    }

    /// From a UTC date and time (Gregorian calendar, from 1961).
    public static func utc(
        _ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0,
        _ second: Double = 0
    ) throws -> Time {
        try one {
            try aeph_time_from_utc(
                whole(year), whole(month), whole(day),
                whole(hour), whole(minute), second, $0)
        }
    }

    /// From a date (Gregorian calendar) and a local clock that is `utcOffsetHours` ahead of UTC:
    /// 5.75 for Nepal, -5 for New York in winter. Daylight saving time must be in the offset.
    /// Works for any year, so use it for birth times; but dates before 15 October 1582 are usually
    /// written in the Julian calendar: use `calendar` for them.
    public static func local(
        _ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0,
        _ second: Double = 0, utcOffsetHours: Double
    ) throws -> Time {
        try one {
            try aeph_time_from_local(
                whole(year), whole(month), whole(day),
                whole(hour), whole(minute), second, utcOffsetHours, $0)
        }
    }

    /// From a date in another time scale or calendar, e.g. long ago.
    public static func calendar(
        _ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0,
        _ second: Double = 0, scale: TimeScale, calendar: CalendarSystem = .standard
    ) throws -> Time {
        try one {
            try aeph_time_from_calendar(
                scale.rawValue, whole(year), whole(month),
                whole(day), whole(hour), whole(minute), second,
                calendar.rawValue, $0)
        }
    }

    /// From a Julian date; `fraction` is added, for full precision.
    public static func julianDate(
        _ jd: Double, fraction: Double = 0, scale: TimeScale
    ) throws -> Time {
        try one { aeph_time_from_jd(scale.rawValue, jd, fraction, $0) }
    }

    /// Julian date at 0h of 2001-01-01, where Foundation counts from.
    private static let reference = 2_451_910.5

    /// From a Foundation date.
    public init(_ date: Date) throws {
        let seconds = date.timeIntervalSinceReferenceDate
        let days = (seconds / 86400).rounded(.down)
        let rest = seconds - days * 86400
        let d: CivilTime = try one {
            aeph_jd_to_date(Time.reference, days, CalendarSystem.gregorian.rawValue, $0)
        }
        // In this order nothing can round up to 60.
        let minutes = (rest / 60).rounded(.down)
        self = try Time.local(
            d.year, d.month, d.day, Int(minutes) / 60, Int(minutes) % 60, rest - minutes * 60,
            utcOffsetHours: 0)
    }

    /// Now, from the system clock.
    public static func now() throws -> Time {
        try Time(Date())
    }

    /// The UTC date and time (Gregorian calendar, from 1961).
    public func toUtc() throws -> CivilTime {
        var t = c
        return try one { aeph_time_to_utc(&t, $0) }
    }

    /// The date (Gregorian calendar, in every year) and time on a clock `utcOffsetHours` ahead of
    /// UTC.
    public func toLocal(utcOffsetHours: Double) throws -> CivilTime {
        var t = c
        return try one { aeph_time_to_local(&t, utcOffsetHours, $0) }
    }

    /// The date in another time scale or calendar: the reverse of `calendar`.
    public func toCalendar(
        scale: TimeScale = .ut1, calendar: CalendarSystem = .standard
    ) throws -> CivilTime {
        var t = c
        return try one { aeph_time_to_calendar(&t, scale.rawValue, calendar.rawValue, $0) }
    }

    /// As a Foundation date.
    public func toDate() throws -> Date {
        let d = try toLocal(utcOffsetHours: 0)
        let day = try number {
            aeph_date_to_jd(
                Int32(d.year), Int32(d.month), Int32(d.day),
                CalendarSystem.gregorian.rawValue, $0)
        }
        let seconds = Double(d.hour * 3600 + d.minute * 60) + d.second
        return Date(timeIntervalSinceReferenceDate: (day - Time.reference) * 86400 + seconds)
    }

    /// Julian date in a time scale.
    public func toJulianDate(_ scale: TimeScale) throws -> Double {
        var t = c
        var a = 0.0
        var b = 0.0
        try check(aeph_time_to_jd(&t, scale.rawValue, &a, &b))
        return a + b
    }

    /// This moment and `seconds` more.
    public func adding(seconds: Double) throws -> Time {
        var t = c
        return try one { aeph_time_add_seconds(&t, seconds, $0) }
    }

    /// This moment and `days` more.
    public func adding(days: Double) throws -> Time {
        try adding(seconds: days * 86400)
    }

    /// Days from another moment to this one.
    public func days(since other: Time) -> Double {
        (jd1 - other.jd1) + (jd2 - other.jd2)
    }
}

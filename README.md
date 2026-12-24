# AstroEph for Swift

Positions of the Sun, Moon, planets and asteroids from NASA JPL data, houses,
ayanamshas, rising and setting, eclipses and more. Works offline: the data for
1850–2149 are built in.

iOS 13, macOS 11 and Linux; Swift 6.2 (Xcode 26) and later.

```swift
import AstroEph

let eph = try Engine.loadBuiltIn()
let place = Place(latitudeDeg: 27.7172, longitudeDeg: 85.324)
let t = try Time.local(1990, 7, 4, 18, 45, utcOffsetHours: 5.75)

let moon = try eph.position(of: .moon, at: t, zodiac: .sidereal(.lahiri))
print(moon.longitudeDeg, moon.isRetrograde)

let houses = try eph.houses(place: place, at: t, system: .placidus)
print(houses.ascendantDeg, houses.cuspsDeg)
```

A complete chart is in
[`Examples/BirthChart`](Examples/BirthChart/main.swift).

## Good to know

- Longitudes are tropical unless you give `zodiac`, and seen from the centre
  of the Earth unless you give `place`.
- For birth times use `Time(date)` with a `Date` from a `Calendar` in the right
  time zone, which knows daylight saving time, or `Time.local` with the clock's
  offset from UTC. `Time.utc` starts in 1961.
- Dates before 15 October 1582 are usually written in the Julian calendar: use
  `Time.calendar` and `toCalendar` for them. All other functions mean the
  Gregorian calendar, in every year.
- Searches that find nothing return `nil` or an empty array. Everything else
  that goes wrong throws an `AstroEphError` with a `code`.
- Several threads may use one `Engine` at the same time, except while one of
  them adds data or changes Delta T.
- The first chart in a part of the data takes some milliseconds longer, because
  that part is unpacked then. `Task.detached { try engine.prepare(from: a, to: b) }`
  does it ahead of time in the background: half a second for a century.
- `allAspects` finds the aspects between several bodies at once, much faster than
  `aspects` pair by pair.
- `Engine.loadFile` opens a larger data file, or a NASA `.bsp` file.

## Build

Needs Rust, and the `astroeph` and `astroeph-c` repositories beside this one:

```sh
tools/build.sh           # the compiled library
swift test
swift run BirthChart
```

### Release

`tools/build.sh` puts the compiled library into this folder, and `Package.swift`
uses it from there; it is too large for git. Who adds this package to an app has
no such folder: for them `Package.swift` names files to download.

1. Start the CI run by hand, and download what it made:
   `gh run download RUN -D made`.
2. `tools/release.sh made ADDRESS`, where `ADDRESS` is the folder in which the
   files will be, e.g. `https://github.com/Astroeph/astroeph-swift/releases/download/0.1.0`.
   It makes `CAstroEph.xcframework.zip` and `CAstroEph.artifactbundle.zip`, and
   prints lines for `Package.swift`.
3. Put these lines into `Package.swift`, commit and tag.
4. Upload the two files to the release with this tag. Never replace them later:
   their checksums are in the tagged `Package.swift`.

`Types.swift` is written by `tools/update-wrappers.sh` of `astroeph-c`.

## Author and licence

Written by [Laxman Adhikari](https://github.com/prolaxu).

GNU AGPL v3, or a commercial licence for closed-source products:
[`COMMERCIAL.md`](COMMERCIAL.md). Keep [`NOTICE`](NOTICE) with your app.

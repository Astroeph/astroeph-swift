import CAstroEph

/// Made from a structure of the C interface.
protocol FromC {
    associatedtype C
    init(_ c: C)
}

/// Every error of the calculation library.
public struct AstroEphError: Error, Hashable, Sendable, CustomStringConvertible {
    /// The kind of error.
    public let code: ErrorCode
    /// What went wrong.
    public let message: String

    public var description: String {
        message
    }
}

/// Whether the compiled library, which has its own copy of the C header, is of the same version
/// as these files.
func belongs(_ interface: Int32) -> Bool {
    interface == interfaceNumber
}

/// Every first call of the library goes through here; the check runs once.
private let checked: Void = precondition(
    belongs(aeph_interface()),
    "The compiled library does not belong to this version of AstroEph: build it again with "
        + "tools/build.sh, or resolve the package again.")

func ready() {
    _ = checked
}

/// Throws unless the status is 0.
func check(_ status: Int32) throws {
    if status == 0 {
        return
    }
    let message = writtenText { aeph_last_error($0, $1) }
    throw AstroEphError(code: ErrorCode(rawValue: status) ?? .panic, message: message)
}

/// As `check`, but false if nothing was found.
func found(_ status: Int32) throws -> Bool {
    if status == ErrorCode.notFound.rawValue {
        return false
    }
    try check(status)
    return true
}

/// The structure a function writes.
func one<T: FromC>(_ run: (UnsafeMutablePointer<T.C>) throws -> Int32) throws -> T {
    ready()
    return try withUnsafeTemporaryAllocation(of: T.C.self, capacity: 1) { out in
        try check(run(out.baseAddress!))
        return T(out[0])
    }
}

/// As `one`, or nil if nothing was found.
func maybe<T: FromC>(_ run: (UnsafeMutablePointer<T.C>) -> Int32) throws -> T? {
    ready()
    return try withUnsafeTemporaryAllocation(of: T.C.self, capacity: 1) { out in
        try found(run(out.baseAddress!)) ? T(out[0]) : nil
    }
}

/// The list a function returns, read and released.
func many<T: FromC>(
    _ run: (UnsafeMutablePointer<UnsafeMutablePointer<T.C>?>, UnsafeMutablePointer<Int>) -> Int32
) throws -> [T] {
    ready()
    var list: UnsafeMutablePointer<T.C>?
    var count = 0
    try check(run(&list, &count))
    defer { aeph_free(list) }
    return UnsafeBufferPointer(start: list, count: count).map { T($0) }
}

/// The number a function writes.
func number(_ run: (UnsafeMutablePointer<Double>) -> Int32) throws -> Double {
    ready()
    var out = 0.0
    try check(run(&out))
    return out
}

/// The whole number a function writes.
func integer(_ run: (UnsafeMutablePointer<Int32>) -> Int32) throws -> Int32 {
    ready()
    var out: Int32 = 0
    try check(run(&out))
    return out
}

/// The text a function writes.
func writtenText(_ run: (UnsafeMutablePointer<CChar>, Int) -> Int32) -> String {
    ready()
    return withUnsafeTemporaryAllocation(of: CChar.self, capacity: 512) { buffer in
        buffer.initialize(repeating: 0)
        _ = run(buffer.baseAddress!, buffer.count)
        return String(cString: buffer.baseAddress!)
    }
}

/// Calls with the address of a value, or nil.
func withOptional<T, R>(_ value: T?, _ run: (UnsafePointer<T>?) throws -> R) rethrows -> R {
    if let value {
        return try withUnsafePointer(to: value) { try run($0) }
    }
    return try run(nil)
}

// C arrays inside structures arrive as tuples.

func doubles<Tuple>(_ tuple: Tuple) -> [Double] {
    withUnsafeBytes(of: tuple) { Array($0.bindMemory(to: Double.self)) }
}

func string<Tuple>(_ tuple: Tuple) -> String {
    withUnsafeBytes(of: tuple) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
}

func fill<Tuple>(_ tuple: inout Tuple, _ values: [Double]) {
    withUnsafeMutableBytes(of: &tuple) { out in
        values.withUnsafeBytes { out.copyBytes(from: $0.prefix(out.count)) }
    }
}

/// The library only returns numbers that have a name here.
func code<T: RawRepresentable>(_ value: Int32) -> T where T.RawValue == Int32 {
    guard let code = T(rawValue: value) else {
        preconditionFailure("no \(T.self) has the number \(value)")
    }
    return code
}

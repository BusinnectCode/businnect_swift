import Foundation

/// Thrown for every non-success answer, with the HTTP status and the raw response body.
public struct BusinnectApiError: Error, CustomStringConvertible {
    public let message: String
    public let status: Int
    public let body: Data
    public var description: String { "BusinnectApiError(\(status)): \(message)" }
}

import Foundation

public struct WebhookEndpoint: Decodable {
    public let id: String
    public let name: String
    public let url: String
    public let eventTypes: [String]
    public let isActive: Bool
    /// Only in the answers of `create` and `rotateSecret`.
    public let secret: String?
    public let createdAt: String?
    public let updatedAt: String?
}

public struct WebhookDelivery: Decodable {
    public let id: String
    public let endpointId: String?
    public let eventId: String?
    public let eventType: String?
    /// The JSON body that was sent.
    public let payload: JSONValue
    public let responseStatusCode: Int?
    public let responseBody: String?
    public let attemptCount: Int
    public let dispatchedAt: String?
    public let succeededAt: String?
    public let failedAt: String?
    public let lastError: String?
}

/// Any JSON value. Read into an object with `value["key"]`.
public enum JSONValue: Decodable, Equatable {
    case null
    case bool(Bool)
    case number(Double)
    case string(String)
    case array([JSONValue])
    case object([String: JSONValue])

    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { self = .null }
        else if let v = try? c.decode(Bool.self) { self = .bool(v) }
        else if let v = try? c.decode(Double.self) { self = .number(v) }
        else if let v = try? c.decode(String.self) { self = .string(v) }
        else if let v = try? c.decode([JSONValue].self) { self = .array(v) }
        else { self = .object(try c.decode([String: JSONValue].self)) }
    }

    public subscript(key: String) -> JSONValue? {
        if case .object(let o) = self { return o[key] }
        return nil
    }
}

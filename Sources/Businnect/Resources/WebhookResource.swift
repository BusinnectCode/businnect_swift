import Foundation

public struct WebhookResource {
    let http: HTTP
    private let path = "/api/v1/client/outbound-webhooks"

    init(http: HTTP) { self.http = http }

    private func one(_ id: String) -> String { path + "/" + escape(id) }

    public func list() async throws -> [WebhookEndpoint] { try await http.get(path) }

    /// The answer holds the signing secret. Store it at once; later reads leave it out.
    public func create(name: String, url: String, eventTypes: [String], isActive: Bool? = nil) async throws -> WebhookEndpoint {
        try await http.json("POST", path, ["name": name, "url": url, "event_types": eventTypes, "is_active": isActive])
    }

    public func get(_ id: String) async throws -> WebhookEndpoint { try await http.get(one(id)) }

    /// Changes only the fields you pass.
    public func update(_ id: String, name: String? = nil, url: String? = nil, eventTypes: [String]? = nil, isActive: Bool? = nil) async throws -> WebhookEndpoint {
        try await http.json("PATCH", one(id), ["name": name, "url": url, "event_types": eventTypes, "is_active": isActive])
    }

    public func delete(_ id: String) async throws { try await http.send("DELETE", one(id)) }

    public func deliveries(_ id: String, limit: Int? = nil, offset: Int? = nil) async throws -> [WebhookDelivery] {
        struct Answer: Decodable { let list: [WebhookDelivery] }
        let answer: Answer = try await http.get(one(id) + "/deliveries", [("limit", limit), ("offset", offset)])
        return answer.list
    }

    /// Makes a new signing secret. The old one stops working.
    public func rotateSecret(_ id: String) async throws -> WebhookEndpoint { try await http.json("POST", one(id) + "/rotate-secret", [:]) }
}

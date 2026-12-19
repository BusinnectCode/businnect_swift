import Foundation

public struct AccountResource {
    let http: HTTP

    /// The username the token belongs to.
    public func me() async throws -> Me { try await http.get("/api/v1/client/me") }

    /// The communities you are a member of.
    public func communities(skip: Int? = nil, limit: Int? = nil) async throws -> Page<Community> {
        try await http.get("/api/v1/client/community/list", [("skip", skip), ("limit", limit)])
    }

    /// Revokes the token this client uses. Every later call answers 401.
    public func revokeToken() async throws { try await http.send("DELETE", "/api/v1/client/api-token") }
}

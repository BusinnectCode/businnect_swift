import Foundation

public struct ChatResource {
    let http: HTTP

    /// Sends a text message as you to a group you belong to. The id is the one in its address, /chat/thread/{id}.
    public func sendMessage(_ threadPublicId: String, _ message: String) async throws -> Created {
        try await http.json("POST", "/api/v1/client/chat/thread/message", ["thread_public_id": threadPublicId, "message": message])
    }
}

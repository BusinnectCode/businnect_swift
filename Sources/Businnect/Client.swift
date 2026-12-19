import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public let defaultBaseURL = "https://api.businnect.com"

/// Create it on a server; the token stays there.
public struct BusinnectClient {
    public let account: AccountResource
    public let blog: BlogResource
    public let chat: ChatResource
    public let file: FileResource
    public let micropost: MicropostResource
    public let webhook: WebhookResource

    public init(apiToken: String, baseURL: String = defaultBaseURL, session: URLSession = .shared) {
        var base = baseURL
        while base.hasSuffix("/") { base.removeLast() }
        let http = HTTP(apiToken: apiToken, baseURL: base, session: session)
        account = AccountResource(http: http)
        blog = BlogResource(http: http)
        chat = ChatResource(http: http)
        file = FileResource(http: http)
        micropost = MicropostResource(http: http)
        webhook = WebhookResource(http: http)
    }
}

/// Creates a client in the same style as the other SDKs.
public func createClient(apiToken: String, baseURL: String = defaultBaseURL, session: URLSession = .shared) -> BusinnectClient {
    BusinnectClient(apiToken: apiToken, baseURL: baseURL, session: session)
}

/// Sends the requests. Every resource uses the same one.
struct HTTP {
    let apiToken: String
    let baseURL: String
    let session: URLSession

    func get<T: Decodable>(_ path: String, _ query: [(String, Any?)] = []) async throws -> T {
        try decode(await send("GET", path, query))
    }

    /// Sends a JSON body. Values that are nil are left out.
    func json<T: Decodable>(_ method: String, _ path: String, _ body: [String: Any?]) async throws -> T {
        let data = try JSONSerialization.data(withJSONObject: body.compactMapValues { $0 }, options: [.sortedKeys])
        return try decode(await send(method, path, body: data, contentType: "application/json"))
    }

    func form<T: Decodable>(_ path: String, _ form: Multipart) async throws -> T {
        try decode(await send("POST", path, body: form.finished(), contentType: "multipart/form-data; boundary=\(form.boundary)"))
    }

    func decode<T: Decodable>(_ data: Data) throws -> T {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(T.self, from: data)
    }

    @discardableResult
    func send(_ method: String, _ path: String, _ query: [(String, Any?)] = [], body: Data? = nil, contentType: String? = nil) async throws -> Data {
        let pairs = query.compactMap { name, value in value.map { "\(name)=\(escape("\($0)"))" } }
        guard let url = URL(string: baseURL + path + (pairs.isEmpty ? "" : "?" + pairs.joined(separator: "&"))) else {
            throw BusinnectApiError(message: "Bad address", status: 0, body: Data())
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue(apiToken, forHTTPHeaderField: "USER-API-TOKEN")
        if let contentType = contentType { req.setValue(contentType, forHTTPHeaderField: "Content-Type") }
        req.httpBody = body
        let (data, res) = try await session.data(for: req)
        let status = (res as? HTTPURLResponse)?.statusCode ?? 0
        if status >= 400 {
            let message = ((try? JSONSerialization.jsonObject(with: data)) as? [String: Any])?["detail"] as? String
            throw BusinnectApiError(message: message ?? "Request failed with \(status)", status: status, body: data)
        }
        return data
    }
}

/// Escapes a value for a path or a query.
func escape(_ value: String) -> String {
    value.addingPercentEncoding(withAllowedCharacters: CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")) ?? value
}

import Foundation

/// Builds a multipart form.
struct Multipart {
    let boundary = "businnect" + UUID().uuidString
    private var body = Data()

    /// Adds a field, unless the value is nil.
    mutating func field(_ name: String, _ value: Any?) {
        if let value = value { part("name=\"\(name)\"", Data("\(value)".utf8)) }
    }

    /// Adds a list as a JSON array, unless it is nil.
    mutating func list(_ name: String, _ value: [String]?) throws {
        guard let value = value else { return }
        field(name, String(decoding: try JSONEncoder().encode(value), as: UTF8.self))
    }

    mutating func file(_ name: String, _ file: FilePayload) {
        let filename = file.filename.filter { $0 != "\"" && !$0.isNewline }
        part("name=\"\(name)\"; filename=\"\(filename)\"\r\nContent-Type: \(file.mimeType)", file.data)
    }

    private mutating func part(_ head: String, _ data: Data) {
        body.append(Data("--\(boundary)\r\nContent-Disposition: form-data; \(head)\r\n\r\n".utf8))
        body.append(data)
        body.append(Data("\r\n".utf8))
    }

    func finished() -> Data { body + Data("--\(boundary)--\r\n".utf8) }
}

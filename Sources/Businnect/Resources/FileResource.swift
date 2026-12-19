import Foundation

public struct FileResource {
    let http: HTTP

    /// Stores an image and returns its link, for a blog cover or an image inside an article.
    public func upload(_ data: Data, mimeType: String = "image/png") async throws -> UploadedFile {
        var form = Multipart()
        form.field("file", "data:\(mimeType);base64,\(data.base64EncodedString())")
        return try await http.form("/api/v1/client/file", form)
    }
}

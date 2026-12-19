import Foundation

public struct BlogResource {
    let http: HTTP
    private let path = "/api/v1/client/blog"

    init(http: HTTP) { self.http = http }

    /// Lists published articles. This is public data, read through the public route.
    public func list(title: String? = nil, category: String? = nil, language: String? = nil, skip: Int? = nil, limit: Int? = nil) async throws -> Page<PublishedBlog> {
        try await http.get("/api/public/admin/blog/list", [("title", title), ("category", category), ("language", language), ("skip", skip), ("limit", limit)])
    }

    /// Reads one published article, or nil when there is none with this slug.
    public func get(_ slug: String) async throws -> PublishedBlog? {
        try await http.get("/api/public/admin/blog", [("slug", slug)])
    }

    /// Writes an article of your own. The body is Markdown. `submitForReview` true publishes at once, false keeps a private
    /// draft. `coverImage` is a link, such as the one from `file.upload`, or a base64 data URL.
    public func create(title: String, category: String, body: String, coverImage: String? = nil, submitForReview: Bool = false, isUnlisted: Bool? = nil, language: String? = nil) async throws -> MyBlog {
        try await http.json("POST", path, [
            "title": title, "category": category, "body": body, "cover_image": coverImage,
            "submit_for_review": submitForReview, "is_unlisted": isUnlisted, "language": language,
        ])
    }

    /// Edits an article of your own. Title, category and body are sent in full, and `submitForReview` decides the new status.
    public func update(id: String, title: String, category: String, body: String, submitForReview: Bool, coverImage: String? = nil, isUnlisted: Bool? = nil, language: String? = nil) async throws -> MyBlog {
        try await http.json("PATCH", path, [
            "id": id, "title": title, "category": category, "body": body, "cover_image": coverImage,
            "submit_for_review": submitForReview, "is_unlisted": isUnlisted, "language": language,
        ])
    }

    /// Lists your own articles in every status, newest first.
    public func listMine(skip: Int? = nil, limit: Int? = nil) async throws -> Page<MyBlog> {
        try await http.get(path + "/list", [("skip", skip), ("limit", limit)])
    }
}

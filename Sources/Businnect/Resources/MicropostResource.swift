import Foundation

public struct MicropostResource {
    let http: HTTP
    private let path = "/api/v1/client/micropost"

    init(http: HTTP) { self.http = http }

    /// Creates a post, a comment or a nested response.
    public func create(_ r: CreateMicropostRequest) async throws -> Created {
        var form = Multipart()
        form.field("body", r.body)
        form.field("title", r.title)
        form.field("post_type", r.postType.rawValue)
        form.field("community_name", r.communityName)
        form.field("parent_micropost_public_id", r.parentMicropostPublicId)
        form.field("parent_micropost_comment_public_id", r.parentMicropostCommentPublicId)
        form.field("allow_comments", r.allowComments)
        form.field("is_draft", r.isDraft)
        form.field("is_ai_generated", r.isAiGenerated)
        form.field("is_promotion", r.isPromotion)
        try form.list("tags", r.tags)
        form.field("external_link", r.externalLink)
        try form.list("poll_options", r.pollOptions)
        form.field("poll_multiple", r.pollMultiple)
        form.field("poll_duration_hours", r.pollDurationHours)
        form.field("ama_starts_at", r.amaStartsAt)
        form.field("ama_duration_hours", r.amaDurationHours)
        form.field("language", r.language)
        if let file = r.file { form.file("file", file) }
        return try await http.form(path, form)
    }

    /// Deletes a post or a comment you own.
    public func delete(_ publicId: String) async throws {
        try await http.send("DELETE", path, [("public_id", publicId)])
    }

    /// Votes, or takes your vote back when you already voted.
    public func vote(_ publicId: String) async throws -> Vote {
        try http.decode(await http.send("PATCH", path + "/vote", [("public_id", publicId)]))
    }
}

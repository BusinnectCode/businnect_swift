import Foundation

public enum PostType: String {
    case text = "TEXT"
    case media = "MEDIA"
    case poll = "POLL"
    case ama = "AMA"
    case link = "LINK"
}

/// The image or video of a media post.
public struct FilePayload {
    public var filename: String
    public var data: Data
    public var mimeType: String

    public init(filename: String, data: Data, mimeType: String = "application/octet-stream") {
        self.filename = filename
        self.data = data
        self.mimeType = mimeType
    }
}

/// Only `body` is needed on a comment. A post also needs a `title`. Set the other fields after creating it; nil ones are not
/// sent.
public struct CreateMicropostRequest {
    public var body: String
    public var title: String?
    public var postType: PostType
    public var communityName: String?
    /// The post this comments on.
    public var parentMicropostPublicId: String?
    /// The comment this responds to, sent together with the post's id.
    public var parentMicropostCommentPublicId: String?
    /// Left out, your own account setting decides.
    public var allowComments: Bool?
    public var isDraft: Bool?
    public var isAiGenerated: Bool?
    public var isPromotion: Bool?
    /// Up to three keys from the fixed tag list in the API guide.
    public var tags: [String]?
    /// The address of a link post.
    public var externalLink: String?
    /// Two to six options of a poll.
    public var pollOptions: [String]?
    public var pollMultiple: Bool?
    public var pollDurationHours: Int?
    /// RFC 3339 start time of an AMA. Left out, it starts now.
    public var amaStartsAt: String?
    public var amaDurationHours: Int?
    /// A language code such as EN. Left out, it is detected from the text.
    public var language: String?
    public var file: FilePayload?

    public init(body: String, title: String? = nil, postType: PostType = .text) {
        self.body = body
        self.title = title
        self.postType = postType
    }
}

public struct Vote: Decodable {
    public let userVoted: Bool
}

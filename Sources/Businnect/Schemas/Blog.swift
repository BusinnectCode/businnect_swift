import Foundation

/// A published article, as any reader sees it. The body is empty in a list.
public struct PublishedBlog: Decodable {
    public let id: String?
    public let title: String
    public let slug: String
    public let body: String
    public let category: String
    public let summary: String?
    public let cover: String?
    public let isFeatured: Bool?
    public let isUnlisted: Bool?
    public let language: String?
    public let publishedAt: String?
    public let updatedAt: String?
    public let voteCount: Int?
    /// Nil when the article is by the platform itself.
    public let author: BlogAuthor?
}

public struct BlogAuthor: Decodable {
    public let username: String
    public let businessName: String?
    public let profileImage: String?
    public let isVerified: Bool?
}

/// One of your own articles. `status` is DRAFT, PENDING_REVIEW, APPROVED or REJECTED.
public struct MyBlog: Decodable {
    public let id: String
    public let title: String
    public let slug: String
    public let body: String
    public let category: String
    public let summary: String?
    public let cover: String?
    public let isFeatured: Bool?
    public let isUnlisted: Bool?
    public let language: String?
    public let status: String
    public let rejectionReason: String?
    public let createdAt: String?
    public let updatedAt: String?
    public let publishedAt: String?
}

public struct UploadedFile: Decodable {
    public let id: String
    /// The link of the stored image.
    public let file: String
    public let filePublicId: String?
    public let fileType: String?
    public let name: String?
    public let description: String?
    public let priority: Int?
    public let createdAt: String?
}

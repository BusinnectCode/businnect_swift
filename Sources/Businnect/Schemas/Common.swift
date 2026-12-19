import Foundation

/// A public id and a link, the answer to a new post or a sent message.
public struct Created: Decodable {
    public let publicId: String
    public let link: String
}

public struct Page<T: Decodable>: Decodable {
    public let list: [T]
    public let totalList: Int
    public let totalPages: Int
}

public struct Me: Decodable {
    public let username: String
}

public struct Community: Decodable {
    public let id: String?
    public let name: String
    public let displayName: String?
    public let description: String?
    public let image: String?
    public let isPrivate: Bool?
    public let userIsOwner: Bool?
    public let totalMembers: Int?
    /// MEMBERS, or MODERATORS when only the owner and moderators may start a post.
    public let postPolicy: String?
    /// Empty means every tag may be used.
    public let allowedTags: [String]?
    public let createdAt: String?
}

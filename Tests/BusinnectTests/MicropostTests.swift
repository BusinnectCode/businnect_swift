import XCTest
@testable import Businnect

final class MicropostTests: XCTestCase {
    let created = "{\"public_id\":\"p1\",\"link\":\"/post/p1\"}"

    func testCreateSendsAFormAndLeavesOutWhatIsNotSet() async throws {
        var r = CreateMicropostRequest(body: "First post", title: "Hello")
        r.tags = ["product", "ai"]
        r.isPromotion = true
        let post = try await mock(201, created).micropost.create(r)
        XCTAssertEqual([post.publicId, post.link, Mock.line], ["p1", "/post/p1", "POST /api/v1/client/micropost"])
        assertField("title", "Hello")
        assertField("post_type", "TEXT")
        assertField("tags", "[\"product\",\"ai\"]")
        assertField("is_promotion", "true")
        XCTAssertFalse(Mock.body.contains("allow_comments"))
    }

    func testCreateSendsAFileAndTheParentIds() async throws {
        var r = CreateMicropostRequest(body: "Nice", postType: .media)
        r.parentMicropostPublicId = "p1"
        r.parentMicropostCommentPublicId = "c1"
        r.file = FilePayload(filename: "a.png", data: Data("abc".utf8), mimeType: "image/png")
        _ = try await mock(201, created).micropost.create(r)
        assertField("parent_micropost_public_id", "p1")
        assertField("parent_micropost_comment_public_id", "c1")
        XCTAssertTrue(Mock.body.contains("name=\"file\"; filename=\"a.png\"\r\nContent-Type: image/png\r\n\r\nabc\r\n"))
    }

    func testDeleteAndVoteNameThePostInTheQuery() async throws {
        try await mock(204, "").micropost.delete("a b")
        XCTAssertEqual(Mock.line, "DELETE /api/v1/client/micropost?public_id=a%20b")
        let vote = try await mock(200, "{\"user_voted\":true}").micropost.vote(id)
        XCTAssertTrue(vote.userVoted)
        XCTAssertEqual(Mock.line, "PATCH /api/v1/client/micropost/vote?public_id=\(id)")
    }

    func testChatSendsAGroupMessage() async throws {
        let m = try await mock(201, "{\"public_id\":\"m1\",\"link\":\"/chat/thread/7\"}").chat.sendMessage("7", "Hello")
        XCTAssertEqual([m.link, Mock.line], ["/chat/thread/7", "POST /api/v1/client/chat/thread/message"])
        XCTAssertEqual(Mock.body, "{\"message\":\"Hello\",\"thread_public_id\":\"7\"}")
    }
}

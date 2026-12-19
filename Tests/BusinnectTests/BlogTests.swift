import XCTest
@testable import Businnect

final class BlogTests: XCTestCase {
    let blog = "{\"id\":\"\(id)\",\"title\":\"T\",\"slug\":\"t\",\"body\":\"B\",\"category\":\"GUIDE\",\"status\":\"DRAFT\",\"vote_count\":2}"

    func testPublishedArticlesComeFromThePublicRoute() async throws {
        let r = try await mock(200, page(blog)).blog.list(category: "GUIDE", language: "EN", limit: 5)
        XCTAssertEqual(r.list[0].voteCount, 2)
        XCTAssertEqual(Mock.line, "GET /api/public/admin/blog/list?category=GUIDE&language=EN&limit=5")
        let none = try await mock(200, "null").blog.get("none")
        XCTAssertNil(none)
        XCTAssertEqual(Mock.line, "GET /api/public/admin/blog?slug=none")
    }

    func testOwnArticles() async throws {
        let b = try await mock(201, blog).blog.create(title: "T", category: "GUIDE", body: "B")
        XCTAssertEqual([b.status, Mock.line], ["DRAFT", "POST /api/v1/client/blog"])
        XCTAssertEqual(Mock.body, "{\"body\":\"B\",\"category\":\"GUIDE\",\"submit_for_review\":false,\"title\":\"T\"}")
        _ = try await mock(200, blog).blog.update(id: id, title: "T", category: "GUIDE", body: "B", submitForReview: true)
        XCTAssertEqual(Mock.line, "PATCH /api/v1/client/blog")
        XCTAssertTrue(Mock.body.contains("\"id\":\"\(id)\"") && Mock.body.contains("\"submit_for_review\":true"))
        let mine = try await mock(200, page(blog)).blog.listMine(skip: 0, limit: 20)
        XCTAssertEqual([mine.list[0].id, Mock.line], [id, "GET /api/v1/client/blog/list?skip=0&limit=20"])
    }

    func testUploadSendsTheImageAsABase64DataURL() async throws {
        let f = try await mock(201, "{\"id\":\"1\",\"file\":\"https://x.test/a.png\"}").file.upload(Data("abc".utf8), mimeType: "image/jpeg")
        XCTAssertEqual([f.file, Mock.line], ["https://x.test/a.png", "POST /api/v1/client/file"])
        assertField("file", "data:image/jpeg;base64,YWJj")
    }
}
